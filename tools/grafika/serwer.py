"""Przegląd pomysłów na grafiki Hit5: ikony, skiny tarcz, ramki osiągnięć.

Lokalnie:     python3 tools/grafika/serwer.py          (http://localhost:8770)
W sieci LAN:  GRAFIKA_HOST=0.0.0.0 python3 tools/grafika/serwer.py

Strona tylko czyta grafiki gry (app/assets/art) i wygenerowane szkice
(tools/art/out/skins). Opinie użytkownika (wybór, notatka) zapisuje do
tools/grafika/opinie.json; Claude czyta je przy produkcji.
"""

import datetime
import json
import mimetypes
import os
import shutil
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
ROOTS = {
    '/art/': os.path.join(REPO, 'app', 'assets', 'art'),
    '/gen/': os.path.join(REPO, 'tools', 'art', 'out', 'skins'),
    '/docs/': os.path.join(REPO, 'docs'),
    '/postacie/': os.path.join(REPO, 'tools', 'art', 'out', 'postacie'),
    '/out/': os.path.join(REPO, 'tools', 'art', 'out'),
}
OPINIONS = os.path.join(HERE, 'opinie.json')
PORT = int(os.environ.get('GRAFIKA_PORT', '8770'))
HOST = os.environ.get('GRAFIKA_HOST', '127.0.0.1')
LOCK = threading.Lock()
mimetypes.add_type('text/markdown; charset=utf-8', '.md')
mimetypes.add_type('image/webp', '.webp')


def load_opinions():
    try:
        with open(OPINIONS, encoding='utf8') as f:
            return json.load(f)
    except (FileNotFoundError, ValueError):
        return {}


def save_opinions(data):
    if os.path.exists(OPINIONS):
        shutil.copyfile(OPINIONS, OPINIONS + '.bak')
    tmp = OPINIONS + '.tmp'
    with open(tmp, 'w', encoding='utf8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1, sort_keys=True)
    os.replace(tmp, OPINIONS)


def safe_join(root, rel):
    path = os.path.realpath(os.path.join(root, rel))
    if not path.startswith(os.path.realpath(root) + os.sep):
        return None
    return path


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def send(self, code, body, ctype='application/json; charset=utf-8'):
        if isinstance(body, str):
            body = body.encode('utf8')
        self.send_response(code)
        self.send_header('Content-Type', ctype)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = unquote(urlparse(self.path).path)
        if path == '/api/opinie':
            with LOCK:
                return self.send(200, json.dumps(load_opinions(), ensure_ascii=False))
        root, rel = HERE, path.lstrip('/') or 'index.html'
        for prefix, r in ROOTS.items():
            if path.startswith(prefix):
                root, rel = r, path[len(prefix):]
        full = safe_join(root, rel)
        if not full or not os.path.isfile(full) or os.path.basename(full).startswith('opinie'):
            return self.send(404, 'nie ma', 'text/plain; charset=utf-8')
        ctype = mimetypes.guess_type(full)[0] or 'application/octet-stream'
        if ctype.startswith('text/') and 'charset' not in ctype:
            ctype += '; charset=utf-8'
        if ctype == 'application/javascript':
            ctype += '; charset=utf-8'
        with open(full, 'rb') as f:
            self.send(200, f.read(), ctype)

    def do_POST(self):
        if urlparse(self.path).path != '/api/opinie':
            return self.send(404, '{}')
        try:
            n = int(self.headers.get('Content-Length', '0'))
            if n > 20000:
                raise ValueError('za duże')
            body = json.loads(self.rfile.read(n).decode('utf8'))
            key = str(body['id'])[:80]
            entry = {
                k: (str(body[k])[:4000] if body.get(k) is not None else None)
                for k in ('choice', 'option', 'note')
            }
        except (ValueError, KeyError) as e:
            return self.send(400, json.dumps({'error': str(e)}))
        with LOCK:
            data = load_opinions()
            entry['at'] = datetime.datetime.now().isoformat(timespec='seconds')
            if not any(entry[k] for k in ('choice', 'option', 'note')):
                data.pop(key, None)
            else:
                data[key] = entry
            save_opinions(data)
        self.send(200, json.dumps({'ok': True}))


if __name__ == '__main__':
    srv = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f'Przegląd grafik: http://{HOST}:{PORT}', flush=True)
    srv.serve_forever()
