"""Edytor polskich tekstów Hit5 (tools/teksty/README.md).

Lokalnie:    py -3 tools/teksty/serwer.py   (otwiera http://localhost:8765)
Na serwerze: TEKSTY_HOST=0.0.0.0 TEKSTY_PASSWORD=... python3 tools/teksty/serwer.py

Kod gry (app/lib/l10n/app_pl.arb) jest tylko czytany. Poprawki i notatki
idą do tools/teksty/poprawki.json (Claude wpisuje je potem do kodu);
znaczniki „sprawdzone” do tools/teksty/sprawdzone.json.
"""

import base64
import datetime
import hmac
import json
import mimetypes
import os
import re
import sys
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
APP = os.path.join(REPO, 'app')
PL = os.path.join(APP, 'lib', 'l10n', 'app_pl.arb')
EN = os.path.join(APP, 'lib', 'l10n', 'app_en.arb')
ASSETS = os.path.join(APP, 'assets')
CHECKED = os.path.join(HERE, 'sprawdzone.json')
PROPOSALS = os.path.join(HERE, 'poprawki.json')
# Propozycje Claude'a (tylko do czytania przez stronę): wersje do wyboru, komentarze, raport.
SUGGESTIONS = os.path.join(HERE, 'propozycje.json')
# Które propozycje Claude'a już rozpatrzono (wybór, własna wersja, notatka albo „zostaw”).
REVIEWED = os.path.join(HERE, 'rozpatrzone.json')
BACKUPS = os.path.join(HERE, 'kopie')
PORT = int(os.environ.get('TEKSTY_PORT', os.environ.get('PORT', '8765')))
HOST = os.environ.get('TEKSTY_HOST', '127.0.0.1')
# Hasło (dowolna nazwa użytkownika). Bez niego serwer słucha tylko lokalnie.
PASSWORD = os.environ.get('TEKSTY_PASSWORD', '')
# TEKSTY_NO_PASSWORD=1: świadomie bez hasła poza localhost (np. tylko w zaufanym VPN/LAN).
NO_PASSWORD = os.environ.get('TEKSTY_NO_PASSWORD') == '1'

# Ten sam wzorzec co app/test/l10n_test.dart: nazwy argumentów, bez treści gałęzi.
PLACEHOLDER = re.compile(r'(?<![=\w])\{(\w+)(?=[,}])')
LOCK = threading.Lock()


def load(path):
    with open(path, encoding='utf8') as f:
        return json.load(f)


def placeholders(s):
    return set(PLACEHOLDER.findall(s))


def braces_ok(s):
    depth = 0
    for ch in s:
        if ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth < 0:
                return False
    return depth == 0


def load_proposals():
    try:
        with open(PROPOSALS, encoding='utf8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def write_json(path, data):
    tmp = path + '.tmp'
    with open(tmp, 'w', encoding='utf8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')
    os.replace(tmp, path)


def load_suggestions():
    try:
        with open(SUGGESTIONS, encoding='utf8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def check_text(key, new, pl, en):
    if not braces_ok(new):
        return 'Nawiasy { } się nie domykają.'
    want = placeholders(en.get(key, pl[key]))
    got = placeholders(new)
    # Propozycja może zapowiadać nowe zmienne (Claude doda je w kodzie).
    planned = (load_suggestions().get('keys', {}).get(key) or {}).get('vars')
    if planned is not None and got <= want | set(planned):
        return None
    if want != got:
        miss = ', '.join('{%s}' % p for p in sorted(want - got))
        extra = ', '.join('{%s}' % p for p in sorted(got - want))
        msg = []
        if miss:
            msg.append('brakuje: ' + miss)
        if extra:
            msg.append('nieznane: ' + extra)
        return 'Zmienne się nie zgadzają (' + '; '.join(msg) + ').'
    return None


def save(changes):
    """changes: {key: {"old": str, "new"?: str, "note"?: str}} -> (saved, problems, proposals).

    Nic nie zmienia w kodzie gry: poprawka (tekst inny niż w app_pl.arb)
    i notatka trafiają do poprawki.json. Tekst równy oryginałowi i pusta
    notatka usuwają wpis."""
    with LOCK:
        pl = load(PL)
        en = load(EN)
        props = load_proposals()
        problems = {}
        saved = []
        now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')
        for key, ch in changes.items():
            if key.startswith('@') or key not in pl:
                problems[key] = 'Nieznany klucz.'
                continue
            entry = dict(props.get(key, {}))
            current = entry.get('text', pl[key])
            if 'new' in ch:
                new = ch['new']
                if not isinstance(new, str):
                    problems[key] = 'Zły tekst.'
                    continue
                if ch.get('old') != current:
                    problems[key] = ('Ktoś zmienił ten tekst w międzyczasie. '
                                     'Odśwież stronę i spróbuj jeszcze raz.')
                    continue
                err = check_text(key, new, pl, en)
                if err:
                    problems[key] = err
                    continue
                if new == pl[key]:
                    entry.pop('text', None)
                else:
                    entry['text'] = new
            if 'note' in ch and isinstance(ch['note'], str):
                if ch['note'].strip():
                    entry['note'] = ch['note'].strip()
                else:
                    entry.pop('note', None)
            if 'text' in entry or 'note' in entry:
                entry['orig'] = pl[key]
                entry['when'] = now
                props[key] = entry
            else:
                props.pop(key, None)
            saved.append(key)
        if saved:
            write_json(PROPOSALS, props)
            sugg = load_suggestions().get('keys', {})
            done = {k: True for k in saved if k in sugg}
            if done:
                save_reviewed(done)
        return sorted(saved), problems, props


def load_checked():
    try:
        with open(CHECKED, encoding='utf8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def load_reviewed():
    try:
        with open(REVIEWED, encoding='utf8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_reviewed(changes):
    """changes: {key: true/false} -> cały stan (pod LOCK-iem wołającego albo własnym)."""
    data = load_reviewed()
    for k, v in changes.items():
        if v:
            data[k] = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')
        else:
            data.pop(k, None)
    write_json(REVIEWED, data)
    return data


def save_checked(changes):
    """changes: {key: true/false} -> cały stan."""
    with LOCK:
        data = load_checked()
        # Zbiorcza zmiana (cały ekran): najpierw kopia, żeby dało się cofnąć.
        if len(changes) >= 5 and data:
            os.makedirs(BACKUPS, exist_ok=True)
            stamp = datetime.datetime.now().strftime('%Y-%m-%d_%H-%M-%S')
            write_json(os.path.join(BACKUPS, f'sprawdzone_{stamp}.json'), data)
        for k, v in changes.items():
            if v:
                data[k] = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')
            else:
                data.pop(k, None)
        write_json(CHECKED, data)
        return data


class Handler(BaseHTTPRequestHandler):
    def authorized(self):
        if not PASSWORD:
            return True
        head = self.headers.get('Authorization', '')
        if head.startswith('Basic '):
            try:
                _, _, given = base64.b64decode(head[6:]).decode('utf8').partition(':')
            except (ValueError, UnicodeDecodeError):
                given = ''
            if hmac.compare_digest(given.encode('utf8'), PASSWORD.encode('utf8')):
                return True
        self.send_response(401)
        self.send_header('WWW-Authenticate', 'Basic realm="Hit5 teksty", charset="UTF-8"')
        self.send_header('Content-Length', '0')
        self.end_headers()
        return False

    def log_message(self, fmt, *args):
        if '/api/' in (self.path or ''):
            sys.stderr.write('%s\n' % (fmt % args))

    def send(self, code, body, ctype='application/json; charset=utf-8'):
        if isinstance(body, (dict, list)):
            body = json.dumps(body, ensure_ascii=False).encode('utf8')
        elif isinstance(body, str):
            body = body.encode('utf8')
        self.send_response(code)
        self.send_header('Content-Type', ctype)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def file(self, root, rel):
        path = os.path.normpath(os.path.join(root, rel))
        if not path.startswith(os.path.normpath(root) + os.sep) or not os.path.isfile(path):
            return self.send(404, {'error': 'not found'})
        ctype = mimetypes.guess_type(path)[0] or 'application/octet-stream'
        if ctype.startswith('text/') or ctype.endswith('javascript'):
            ctype += '; charset=utf-8'
        with open(path, 'rb') as f:
            self.send(200, f.read(), ctype)

    def do_GET(self):
        if not self.authorized():
            return
        url = unquote(urlparse(self.path).path)
        if url == '/api/data':
            pl = load(PL)
            en = load(EN)
            return self.send(200, {
                'order': [k for k in pl if not k.startswith('@')],
                'pl': {k: v for k, v in pl.items() if not k.startswith('@')},
                'en': {k: v for k, v in en.items() if not k.startswith('@')},
                'file': os.path.relpath(PROPOSALS, REPO).replace(os.sep, '/'),
                'props': load_proposals(),
                'sugg': load_suggestions(),
            })
        if url == '/api/checked':
            return self.send(200, load_checked())
        if url == '/api/reviewed':
            return self.send(200, load_reviewed())
        if url.startswith('/assets/'):
            return self.file(ASSETS, url[len('/assets/'):])
        if url == '/':
            url = '/index.html'
        return self.file(HERE, url.lstrip('/'))

    def do_POST(self):
        if not self.authorized():
            return
        path = urlparse(self.path).path
        if path not in ('/api/save', '/api/checked', '/api/reviewed'):
            return self.send(404, {'error': 'not found'})
        # Tylko z tej strony (chroni przed zapisem z innych kart przeglądarki).
        origin = self.headers.get('Origin', '')
        if origin and urlparse(origin).netloc != self.headers.get('Host', ''):
            return self.send(403, {'error': 'forbidden'})
        try:
            n = int(self.headers.get('Content-Length', '0'))
            body = json.loads(self.rfile.read(n).decode('utf8'))
            if path == '/api/reviewed':
                with LOCK:
                    return self.send(200, save_reviewed(body.get('changes', {})))
            if path == '/api/checked':
                return self.send(200, save_checked(body.get('changes', {})))
            saved, problems, props = save(body.get('changes', {}))
        except Exception as e:  # noqa: BLE001
            return self.send(500, {'error': str(e)})
        return self.send(200, {'saved': saved, 'problems': problems, 'props': props})


def main():
    local = HOST in ('127.0.0.1', 'localhost', '::1')
    if not local and not PASSWORD and not NO_PASSWORD:
        sys.exit('Poza localhost ustaw hasło: TEKSTY_PASSWORD=... (inaczej każdy '
                 'w sieci mógłby zmieniać teksty gry) albo świadomie TEKSTY_NO_PASSWORD=1.')
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    url = f'http://{"localhost" if local else HOST}:{PORT}/'
    print(f'Edytor tekstów Hit5: {url}' + ('' if local or not PASSWORD else '  (z hasłem)'))
    print(f'Poprawki zapisuje do: {PROPOSALS} (kod gry tylko czyta)')
    print('Zatrzymaj: Ctrl+C')
    if local and '--no-browser' not in sys.argv:
        threading.Timer(0.6, lambda: webbrowser.open(url)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == '__main__':
    main()
