#!/usr/bin/env python3
"""Serve the static chat frontend. No dependencies beyond the stdlib."""
import http.server
import os

PORT = int(os.environ.get("FRONTEND_PORT", "3000"))
DIRECTORY = os.path.dirname(os.path.abspath(__file__))


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)


if __name__ == "__main__":
    with http.server.ThreadingHTTPServer(("0.0.0.0", PORT), Handler) as httpd:
        print(f"Serving frontend on http://0.0.0.0:{PORT}")
        httpd.serve_forever()
