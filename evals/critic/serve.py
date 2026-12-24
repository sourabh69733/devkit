#!/usr/bin/env python3
"""Serves the page of one case of the critic trial on this machine only.

    evals/critic/serve.py <case> [<port>]

Prints the port. With no port it takes a free one. It gives out index.html and
nothing else, so nobody who uses the app can read the label next to it.
"""

import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

page = (Path(__file__).parent / sys.argv[1] / "index.html").read_bytes()


class OnePage(BaseHTTPRequestHandler):
    """Answers "/" with the page and everything else with 404."""

    def do_GET(self) -> None:
        """Send the page."""
        found = self.path.partition("?")[0] == "/"
        self.send_response(200 if found else 404)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(page if found else b"not found")

    def log_message(self, *_: object) -> None:
        """Keep quiet."""


server = ThreadingHTTPServer(("127.0.0.1", int(sys.argv[2]) if sys.argv[2:] else 0), OnePage)
print(server.server_port, flush=True)
server.serve_forever()
