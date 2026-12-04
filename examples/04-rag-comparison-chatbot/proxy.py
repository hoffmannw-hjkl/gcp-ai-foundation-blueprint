import http.server
import os
import subprocess
import urllib.error
import urllib.parse
import urllib.request

BIND_HOST = "127.0.0.1"
PORT = int(os.environ.get("PROXY_PORT", "8085"))
TARGET = os.environ.get("TARGET_URL", "").rstrip("/")
GCLOUD_ACCOUNT = os.environ.get("GCLOUD_ACCOUNT", "")
MAX_BODY_BYTES = int(os.environ.get("PROXY_MAX_BODY_BYTES", str(10 * 1024 * 1024)))
REQUEST_TIMEOUT_SEC = int(os.environ.get("PROXY_TIMEOUT_SEC", "60"))

if not TARGET:
    raise SystemExit(
        "Erreur: definissez TARGET_URL (ex: https://<service>-<hash>-ew.a.run.app)"
    )

TARGET_PARSED = urllib.parse.urlparse(TARGET)
if (
    TARGET_PARSED.scheme != "https"
    or not TARGET_PARSED.netloc
    or TARGET_PARSED.username
    or TARGET_PARSED.password
    or TARGET_PARSED.query
    or TARGET_PARSED.fragment
):
    raise SystemExit(
        "Erreur: TARGET_URL doit etre une URL HTTPS valide sans identifiants ni query string."
    )

TARGET_ORIGIN = f"{TARGET_PARSED.scheme}://{TARGET_PARSED.netloc}"
IDENTITY_TOKEN_AUDIENCE = os.environ.get("IDENTITY_TOKEN_AUDIENCE", TARGET_ORIGIN)

HOP_BY_HOP_HEADERS = frozenset(
    {
        "content-length",
        "transfer-encoding",
        "connection",
        "keep-alive",
        "proxy-authenticate",
        "proxy-authorization",
        "te",
        "trailers",
        "upgrade",
    }
)


class NoRedirectHandler(urllib.request.HTTPRedirectHandler):
    """Refuse automatic redirects so Authorization headers are never leaked cross-host."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


OPENER = urllib.request.build_opener(NoRedirectHandler())


class ProxyHandler(http.server.BaseHTTPRequestHandler):
    def _build_safe_target_url(self):
        path = self.path or ""
        if (
            not path.startswith("/")
            or path.startswith("//")
            or "\\" in path
            or "\r" in path
            or "\n" in path
        ):
            return None

        url = TARGET + path
        parsed = urllib.parse.urlparse(url)
        if (
            parsed.scheme != TARGET_PARSED.scheme
            or parsed.netloc != TARGET_PARSED.netloc
            or parsed.username
            or parsed.password
        ):
            return None
        return url

    def _get_token(self):
        cmd = ["gcloud", "auth", "print-identity-token"]
        if IDENTITY_TOKEN_AUDIENCE:
            cmd.append(f"--audiences={IDENTITY_TOKEN_AUDIENCE}")
        if GCLOUD_ACCOUNT:
            cmd.append(f"--account={GCLOUD_ACCOUNT}")
        try:
            return (
                subprocess.check_output(cmd, timeout=10, stderr=subprocess.DEVNULL)
                .decode("utf-8")
                .strip()
            )
        except Exception as exc:
            self.log_error("Echec recuperation identity token: %s", type(exc).__name__)
            return ""

    def _send_error_text(self, status_code, message):
        payload = message.encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def _forward_headers(self, headers):
        for header, val in headers:
            if header.lower() not in HOP_BY_HOP_HEADERS:
                self.send_header(header, val)

    def do_GET(self):
        url = self._build_safe_target_url()
        if not url:
            self._send_error_text(400, "Invalid request path")
            return

        req = urllib.request.Request(url, method="GET")
        token = self._get_token()
        if token:
            req.add_header("Authorization", f"Bearer {token}")

        try:
            with OPENER.open(req, timeout=REQUEST_TIMEOUT_SEC) as response:
                self.send_response(response.status)
                self._forward_headers(response.getheaders())
                self.end_headers()

                while True:
                    chunk = response.read(4096)
                    if not chunk:
                        break
                    self.wfile.write(chunk)
                    self.wfile.flush()
        except urllib.error.HTTPError as err:
            body = err.read()
            self.send_response(err.code)
            self._forward_headers(err.headers.items() if err.headers else [])
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        except Exception as exc:
            self.log_error("Erreur proxy GET: %s", type(exc).__name__)
            self._send_error_text(502, "Bad Gateway")

    def do_POST(self):
        url = self._build_safe_target_url()
        if not url:
            self._send_error_text(400, "Invalid request path")
            return

        raw_length = self.headers.get("Content-Length", "0")
        try:
            length = int(raw_length)
        except ValueError:
            self._send_error_text(400, "Invalid Content-Length")
            return

        if length < 0:
            self._send_error_text(400, "Invalid Content-Length")
            return
        if length > MAX_BODY_BYTES:
            self._send_error_text(413, "Payload Too Large")
            return

        body = self.rfile.read(length) if length > 0 else None

        req = urllib.request.Request(url, data=body, method="POST")
        token = self._get_token()
        if token:
            req.add_header("Authorization", f"Bearer {token}")
        if self.headers.get("Content-Type"):
            req.add_header("Content-Type", self.headers.get("Content-Type"))

        try:
            with OPENER.open(req, timeout=REQUEST_TIMEOUT_SEC) as response:
                resp_body = response.read(MAX_BODY_BYTES + 1)
                if len(resp_body) > MAX_BODY_BYTES:
                    self._send_error_text(502, "Upstream response too large")
                    return
                self.send_response(response.status)
                self._forward_headers(response.getheaders())
                self.send_header("Content-Length", str(len(resp_body)))
                self.end_headers()
                self.wfile.write(resp_body)
        except urllib.error.HTTPError as err:
            err_body = err.read(MAX_BODY_BYTES)
            self.send_response(err.code)
            self._forward_headers(err.headers.items() if err.headers else [])
            self.send_header("Content-Length", str(len(err_body)))
            self.end_headers()
            self.wfile.write(err_body)
        except Exception as exc:
            self.log_error("Erreur proxy POST: %s", type(exc).__name__)
            self._send_error_text(502, "Bad Gateway")


class ReusableThreadingHTTPServer(http.server.ThreadingHTTPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with ReusableThreadingHTTPServer((BIND_HOST, PORT), ProxyHandler) as httpd:
        print(f"Proxy local securise demarre sur http://{BIND_HOST}:{PORT} -> {TARGET_ORIGIN}")
        httpd.serve_forever()
