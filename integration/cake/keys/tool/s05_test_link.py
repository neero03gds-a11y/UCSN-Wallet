"""Loopback-only test cable. A cut closes existing sockets and refuses new traffic."""
from contextlib import contextmanager, suppress
import socket
import json
import socketserver
import threading
import time


class Relay(socketserver.ThreadingTCPServer):
    daemon_threads = True
    allow_reuse_address = True

    def __init__(self, port, delay, response_delay=0):
        self.target = port
        self.delay = delay
        self.response_delay = response_delay
        self.online = True
        self.lock = threading.Lock()
        self.sockets = set()
        self.rejected = 0
        self.requests = self.bytes = self.peak = 0
        self.probes = []
        super().__init__(("127.0.0.1", 0), Forward)

    def metrics(self):
        with self.lock:
            return dict(refused=self.rejected, forwarded=self.requests, app_bytes=self.bytes,
                        peak_connections=self.peak, probes=list(self.probes))

    def cut(self):
        with self.lock:
            self.online = False
            for sock in self.sockets:
                with suppress(OSError):
                    sock.shutdown(socket.SHUT_RDWR)

    def restore(self):
        with self.lock:
            self.online = True


class Forward(socketserver.BaseRequestHandler):
    def handle(self):
        relay = self.server
        with relay.lock:
            if not relay.online:
                relay.rejected += 1
                return
            upstream = socket.create_connection(("127.0.0.1", relay.target), timeout=12)
            relay.sockets.update((self.request, upstream))
            relay.peak = max(relay.peak, len(relay.sockets)//2)
        try:
            with upstream, self.request.makefile("rb") as client, upstream.makefile("rb") as remote:
                request = client.readline()
                start = time.monotonic()
                time.sleep(relay.delay)
                upstream.sendall(request)
                response = remote.readline()
                if relay.response_delay:
                    time.sleep(relay.response_delay)
                self.request.sendall(response)
                with relay.lock:
                    relay.requests += 1
                    relay.bytes += len(request) + len(response)
                    if b'"route-probe"' in request:
                        relay.probes.append(dict(request_bytes=len(request), reply_bytes=len(response),
                            relay_us=round((time.monotonic()-start)*1e6), reply=json.loads(response)))
        except OSError:
            pass
        finally:
            with relay.lock:
                relay.sockets.difference_update((self.request, upstream))


@contextmanager
def link(port, delay=0, response_delay=0):
    with Relay(port, delay, response_delay) as relay:
        thread = threading.Thread(target=relay.serve_forever, daemon=True)
        thread.start()
        try:
            yield relay
        finally:
            relay.cut()
            relay.shutdown()
            thread.join()
