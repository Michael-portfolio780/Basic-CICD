"""Minimal HTTP service with a health-check endpoint."""

from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os


def health_response() -> tuple[int, dict[str, str]]:
    """Return the status and payload for the health endpoint."""
    return 200, {"status": "ok"}


class RequestHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        if self.path != "/health":
            self.send_error(404, "Not found")
            return

        status, payload = health_response()
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main() -> None:
    port = int(os.environ.get("PORT", "8080"))
    server = HTTPServer(("0.0.0.0", port), RequestHandler)
    print(f"Serving on port {port}")
    server.serve_forever()


if __name__ == "__main__":
    main()
