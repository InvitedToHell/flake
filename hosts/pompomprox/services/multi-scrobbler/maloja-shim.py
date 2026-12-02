import http.server
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

UPSTREAM = "http://127.0.0.1:9078/ms/api/lastfm/cider"
TOKEN = os.environ.get("MS_LFM_TOKEN", "")


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def reply(self, status, body, content_type="application/json"):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length) if length else b""
        params = urllib.parse.parse_qsl(
            urllib.parse.urlsplit(self.path).query, keep_blank_values=True
        )
        if "application/x-www-form-urlencoded" in self.headers.get("Content-Type", ""):
            params += urllib.parse.parse_qsl(
                raw.decode("utf-8", "replace"), keep_blank_values=True
            )
        if not TOKEN or dict(params).get("sk") != TOKEN:
            self.reply(401, b'{"error":"invalid token"}')
            return
        request = urllib.request.Request(
            UPSTREAM,
            data=urllib.parse.urlencode(params).encode("utf-8"),
            headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "Accept": "application/json",
                "Host": self.headers.get("Host", "localhost"),
                "User-Agent": self.headers.get("User-Agent", "cider"),
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                self.reply(
                    response.status,
                    response.read(),
                    response.headers.get("Content-Type", "application/json"),
                )
        except urllib.error.HTTPError as error:
            self.reply(
                error.code,
                error.read(),
                error.headers.get("Content-Type", "text/plain"),
            )
        except Exception as error:
            self.reply(502, str(error).encode("utf-8"), "text/plain")

    def do_GET(self):
        self.reply(404, b"not found", "text/plain")

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


http.server.ThreadingHTTPServer(("127.0.0.1", 9079), Handler).serve_forever()
