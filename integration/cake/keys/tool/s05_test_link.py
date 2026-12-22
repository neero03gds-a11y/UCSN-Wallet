"""Loopback-only test cable. A cut closes existing sockets and refuses new traffic."""
from contextlib import contextmanager, suppress
import socket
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
        super().__init__(("127.0.0.1", 0), Forward)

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
        try:
            with upstream, self.request.makefile("rb") as client, upstream.makefile("rb") as remote:
                request = client.readline()
                time.sleep(relay.delay)
                upstream.sendall(request)
                response = remote.readline()
                if relay.response_delay:
                    time.sleep(relay.response_delay)
                self.request.sendall(response)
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
