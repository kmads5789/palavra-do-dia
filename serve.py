"""Static server for Palavra do Dia.

On the Mac Mini this is kept alive by launchd (see deploy/install.sh).
Defaults to serving on all interfaces so phones on the same network can reach it.
For local-only testing: python3 serve.py --bind 127.0.0.1
"""
import argparse
import http.server
import os
import socketserver

APP_DIR = os.path.dirname(os.path.abspath(__file__))


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=APP_DIR, **kwargs)

    def end_headers(self):
        # The word list changes when new words are added; don't let phones cache stale copies.
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


class Server(socketserver.TCPServer):
    allow_reuse_address = True


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8471)
    parser.add_argument("--bind", default="0.0.0.0")
    args = parser.parse_args()

    with Server((args.bind, args.port), Handler) as httpd:
        print(f"Serving {APP_DIR} on {args.bind}:{args.port}")
        httpd.serve_forever()
