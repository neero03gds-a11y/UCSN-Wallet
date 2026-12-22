import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Trust only the leaf certificate provisioned alongside the member key.
/// Unencrypted sockets are restricted to a literal local loopback address.
Future<Socket> openTrialSocket(String host, int port, String? tlsDer) async {
  const timeout = Duration(seconds: 5);
  if (tlsDer == null) {
    final ip = InternetAddress.tryParse(host);
    if (ip == null || !ip.isLoopback) {
      throw const FormatException(
        'Remote UCSN endpoint requires a TLS certificate',
      );
    }
    return Socket.connect(ip, port, timeout: timeout);
  }
  if (tlsDer.isEmpty || tlsDer.length > 16384)
    throw const FormatException('Invalid TLS identity');
  final der = base64.decode(tlsDer);
  final ctx = SecurityContext(withTrustedRoots: false)
    ..minimumTlsProtocolVersion = TlsProtocolVersion.tls1_3
    ..setTrustedCertificatesBytes(
      Platform.isIOS ? der : ascii.encode(pemCertificate(tlsDer)),
    );
  final socket = await SecureSocket.connect(
    host,
    port,
    context: ctx,
    timeout: timeout,
  );
  final certificate = socket.peerCertificate;
  if (certificate == null || base64.encode(certificate.der) != tlsDer) {
    socket.destroy();
    throw const HandshakeException('Untrusted UCSN TLS endpoint');
  }
  return socket;
}

String pemCertificate(String der) =>
    '-----BEGIN CERTIFICATE-----\n'
    '${RegExp(r".{1,64}").allMatches(der).map((m) => m[0]).join("\n")}\n'
    '-----END CERTIFICATE-----\n';

String cardCertificate(Uint8List pem) => base64.encode(
  base64.decode(
    ascii
        .decode(pem)
        .replaceAll('-----BEGIN CERTIFICATE-----', '')
        .replaceAll('-----END CERTIFICATE-----', '')
        .replaceAll(RegExp(r'\s'), ''),
  ),
);
