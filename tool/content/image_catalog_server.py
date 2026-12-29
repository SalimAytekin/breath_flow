"""Görsel kataloğunu açar ve notları yazıldığı anda dosyaya kaydeder.

Çalıştırma:  python tool/content/image_catalog_server.py   (--ac: tarayıcıda da açar)
Adres:       http://localhost:8765
Notlar:      docs/design/gorsel_notlari.json

Yalnız bu bilgisayardan erişilir. Sayfa dosyadan açılırsa notlar tarayıcı
hafızasında kalır ve panel kapanınca silinebilir; bu yüzden buradan açılır.
"""
import json
import os
import sys
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
PAGE = ROOT / 'docs/design/gorsel_katalogu.html'
NOTES = ROOT / 'docs/design/gorsel_notlari.json'
PORT = 8765
HOSTS = {f'localhost:{PORT}', f'127.0.0.1:{PORT}'}
TYPES = {'.webp': 'image/webp', '.png': 'image/png', '.jpg': 'image/jpeg'}
lock = threading.Lock()


def read():
    return json.loads(NOTES.read_text(encoding='utf-8')) if NOTES.exists() else {}


def merge(changes):
    """Yalnız değişen notları işler: açık kalmış eski bir sekme ötekinin notunu silmez."""
    with lock:
        notes = read()
        for k, v in changes.items():
            if v is None:
                notes.pop(k, None)
            else:
                notes[k] = str(v)
        tmp = NOTES.with_suffix('.tmp')
        tmp.write_text(json.dumps(notes, ensure_ascii=False, indent=1), encoding='utf-8', newline='\n')
        os.replace(tmp, NOTES)
        return len(notes)


class Handler(BaseHTTPRequestHandler):
    def send(self, code, body=b'', kind='text/plain; charset=utf-8'):
        self.send_response(code)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store' if kind.startswith(('text', 'application')) else 'max-age=60')
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.headers.get('Host') not in HOSTS:
            return self.send(403)
        path = unquote(urlsplit(self.path).path)
        if path == '/':
            notes = json.dumps(read(), ensure_ascii=False).replace('</', '<\\/')
            return self.send(200, PAGE.read_text(encoding='utf-8').replace('/*NOTLAR*/null', notes, 1).encode(), 'text/html; charset=utf-8')
        f = (ROOT / path.lstrip('/')).resolve()
        if f.is_relative_to(ROOT / 'assets') and f.suffix in TYPES and f.is_file():
            return self.send(200, f.read_bytes(), TYPES[f.suffix])
        self.send(404)

    def do_POST(self):
        # Başka bir site bu adrese yazamasın.
        if self.headers.get('Host') not in HOSTS or self.headers.get('Origin') not in {f'http://{h}' for h in HOSTS} or self.path != '/notlar':
            return self.send(403)
        try:
            changes = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
            n = merge(dict(changes))
        except (ValueError, TypeError, OSError) as e:
            return self.send(500, str(e).encode())
        self.send(200, str(n).encode())

    def log_message(self, *a):
        pass


if __name__ == '__main__':
    server = ThreadingHTTPServer(('127.0.0.1', PORT), Handler)
    print(f'Katalog: http://localhost:{PORT}  |  {len(read())} not: {NOTES}', flush=True)
    if '--ac' in sys.argv:
        webbrowser.open(f'http://localhost:{PORT}')
    server.serve_forever()
