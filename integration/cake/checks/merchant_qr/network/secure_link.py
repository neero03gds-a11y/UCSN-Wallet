"""TLS 1.3 for the isolated S05 LAN. Raw Coin RPC stays on loopback."""
import asyncio
import base64
import ipaddress
import os
import ssl
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec


def identity(root, host):
    """Reuse the local TLS identity. Never rotate silently on partial loss."""
    ip = ipaddress.ip_address(host)
    if not ip.is_private or ip.is_unspecified or ip.is_multicast:
        raise ValueError("Expected a designated local test interface")
    root = Path(root)
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    keyfile, certfile = root / "server.key", root / "server.pem"
    now = datetime.now(timezone.utc)
    if not keyfile.exists() and not certfile.exists():
        private = ec.generate_private_key(ec.SECP256R1())
        name = x509.Name([x509.NameAttribute(x509.NameOID.COMMON_NAME, "UCSN test endpoint")])
        cert = (x509.CertificateBuilder().subject_name(name).issuer_name(name)
                .serial_number(x509.random_serial_number()).public_key(private.public_key())
                .not_valid_before(now - timedelta(minutes=5)).not_valid_after(now + timedelta(days=60))
                .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=True)
                .add_extension(x509.SubjectAlternativeName([x509.IPAddress(ip)]), critical=False)
                .add_extension(x509.ExtendedKeyUsage([x509.ExtendedKeyUsageOID.SERVER_AUTH]), critical=False)
                .sign(private, hashes.SHA256()))
        with os.fdopen(os.open(keyfile, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600), "wb") as out:
            out.write(private.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                                            serialization.NoEncryption()))
        with certfile.open("xb") as out:
            out.write(cert.public_bytes(serialization.Encoding.PEM))
    cert = x509.load_pem_x509_certificate(certfile.read_bytes())
    sans = cert.extensions.get_extension_for_class(x509.SubjectAlternativeName).value
    if ip not in sans.get_values_for_type(x509.IPAddress) or not cert.not_valid_before_utc <= now < cert.not_valid_after_utc:
        raise ValueError("Provision a new TLS identity and redistribute the public profile")
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.minimum_version = ssl.TLSVersion.TLSv1_3
    ctx.load_cert_chain(certfile, keyfile)
    return ctx, base64.b64encode(cert.public_bytes(serialization.Encoding.DER)).decode("ascii")


def trust(profile):
    der = base64.b64decode(profile["tls_der"], validate=True)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    ctx.minimum_version = ssl.TLSVersion.TLSv1_3
    ctx.load_verify_locations(cadata=der)
    return ctx, der


async def bridge(profile, limit):
    """Adapt only the local node's one-line RPC to the pinned remote TLS listener."""
    ctx, expected = trust(profile)
    host, port = profile["host"], profile["port"]

    async def forward(reader, writer):
        remote = None
        try:
            async with asyncio.timeout(125):
                line = await reader.readline()
                if not line.endswith(b"\n"):
                    return
                reply, remote = await asyncio.open_connection(
                    host, port, ssl=ctx, server_hostname=host, limit=limit, ssl_handshake_timeout=5)
                if remote.get_extra_info("ssl_object").getpeercert(binary_form=True) != expected:
                    raise ssl.SSLError("TLS identity mismatch")
                remote.write(line)
                await remote.drain()
                writer.write(await reply.readline())
                await writer.drain()
        except (OSError, ValueError, TimeoutError):
            pass
        finally:
            if remote is not None:
                remote.close()
            writer.close()

    return await asyncio.start_server(forward, "127.0.0.1", 0, limit=limit)


if __name__ == "__main__":
    identity(sys.argv[1], sys.argv[2])
    print("Local test TLS identity ready")
