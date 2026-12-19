"""Serve the audit kit on loopback. Never expose the checkout or build cache."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import mimetypes
from pathlib import Path
import shutil
import sys
import subprocess
from urllib.parse import urlsplit, unquote

root = Path(__file__).resolve().parent
if __name__ == '__main__' and not (root/'downloads/riemann.zip').exists():
    subprocess.run([sys.executable, str(root/'scripts/build.py')],check=True)
allowed = {line.split('  ',1)[1] for line in (root/'SHA256SUMS').read_text().splitlines()}
allowed.update(['SHA256SUMS', 'downloads/riemann.zip'])
types = {'.lean':'text/plain', '.log':'text/plain', '.md':'text/plain',
         '.py':'text/plain', '.sh':'text/plain', '.woff2':'font/woff2'}

class Page(BaseHTTPRequestHandler):
    def send_page(self, body):
        name = unquote(urlsplit(self.path).path)[1:] or 'index.html'
        path = (root/name).resolve()
        if (name not in allowed or not path.is_relative_to(root) or not path.is_file()
                or path != root/name):
            self.send_error(404)
            return
        kind = types.get(path.suffix) or mimetypes.guess_type(name)[0] or 'text/plain'
        if kind.startswith('text/'):
            kind += '; charset=utf-8'
        self.send_response(200)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(path.stat().st_size))
        self.send_header('X-Content-Type-Options', 'nosniff')
        self.send_header('Content-Security-Policy', "default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'none'; frame-ancestors 'none'; base-uri 'none'; object-src 'none'")
        self.send_header('Cache-Control', 'no-cache')
        self.end_headers()
        if body:
            with path.open('rb') as f:
                shutil.copyfileobj(f,self.wfile)

    def do_GET(self):
        self.send_page(True)

    def do_HEAD(self):
        self.send_page(False)

if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv)>1 else 8765
    with ThreadingHTTPServer(('127.0.0.1',port),Page) as server:
        print(f'Zeta Audit at http://127.0.0.1:{port}/',flush=True)
        server.serve_forever()
