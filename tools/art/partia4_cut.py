"""Tnie partię 4 (skiny rzadkie, tło i twarz magentowe).

tools/art/.venv/bin/python -I tools/art/partia4_cut.py -> out/partia4/cut/*.png + meta.json (środek i promień twarzy)
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia4'
C = D / 'cut'
C.mkdir(exist_ok=True)
meta = {}


def bezel(name, out):
    img = Image.open(D / f'{name}.png').convert('RGB')
    a = np.asarray(img).astype(np.int16)
    mag = (np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) > 120
    lab, n = ndi.label(mag)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    sizes = ndi.sum(mag, lab, range(1, n + 1))
    # twarz = największa magentowa plama, która nie dotyka brzegu (tło też jest magentowe)
    inner = [(s, i + 1) for i, s in enumerate(sizes) if i + 1 not in border]
    face = ndi.binary_fill_holes(lab == max(inner)[1])
    im = demagenta(key(img, tol=70, holes=1))
    w, h = im.size
    ys, xs = np.nonzero(face)
    cx, cy = xs.mean(), ys.mean()
    r = np.sqrt(face.sum() / np.pi)
    im.save(C / f'{out}.png')
    # dokładny okrąg otworu: promienie od środka do pierwszego kryjącego piksela ramki, dopasowanie koła
    # metodą najmniejszych kwadratów z odrzucaniem punktów wchodzących do środka (bluszcz Bukietu)
    al = np.asarray(im)[..., 3] > 128
    pts = []
    for t in np.linspace(0, 2 * np.pi, 720, endpoint=False):
        for rr in np.arange(r * .6, r * 1.4):
            x, y = int(cx + np.cos(t) * rr), int(cy + np.sin(t) * rr)
            if al[y, x]:
                pts.append((x, y))
                break
    P = np.array(pts, float)
    keep = np.ones(len(P), bool)
    for _ in range(6):
        Q = P[keep]
        (x0, y0, c), *_ = np.linalg.lstsq(np.c_[2 * Q, np.ones(len(Q))], (Q ** 2).sum(1), rcond=None)
        r0 = np.sqrt(c + x0 * x0 + y0 * y0)
        keep = np.hypot(P[:, 0] - x0, P[:, 1] - y0) - r0 > -2.5
    cx, cy, r = x0, y0, r0
    x0, y0, x1, y1 = im.getbbox()
    meta[out] = {'cx': round(float(cx) / w, 4), 'cy': round(float(cy) / h, 4), 'r': round(float(r) / w, 4),
                 'bbox': [round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)]}


def sheet(name, cols, rows, outs):
    img = Image.open(D / f'{name}.png').convert('RGB')
    w, h = img.size
    for i, o in enumerate(outs):
        x, y = i % cols, i // cols
        cell = img.crop((x * w // cols, y * h // rows, (x + 1) * w // cols, (y + 1) * h // rows))
        bbox_crop(demagenta(drop_strays(key(cell, tol=70, holes=1))), pad=6).save(C / f'{o}.png')


bezel('p41_mosiadz', 'mosiadz_ramka')
bezel('p42_pozytywka_ramka', 'pozytywka_ramka')
bezel('p43_oltarz_ramka', 'oltarz_ramka')
bezel('p44_bukiet_ramka', 'bukiet_ramka_wieniec')   # v1, odrzucony: jak wieniec
sheet('p42_pozytywka_czesci', 3, 2, ['poz_kluczyk', 'poz_nuta1', 'poz_nuta2', 'poz_nuta3', 'poz_falsz', 'poz_iskry'])
sheet('p43_oltarz_czesci', 3, 2, ['olt_swieca', 'olt_swieca_zgaszona', 'olt_plomien', 'olt_plomien_duzy', 'olt_dym', 'olt_kreda'])
sheet('p44_bukiet_czesci', 3, 2, ['buk_tulipan', 'buk_paczek', 'buk_stokrotka', 'buk_roza', 'buk_platek_rozy', 'buk_platek_stokrotki'])
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta)

# Bukiet v2 (1.12, po uwadze „wygląda jak wieniec”): goła emaliowana ramka + osobny bukiecik.
# Model rysował bukiet zawsze z pierścieniem, więc bukiecik to różnica między wersją z bukietem a gołą.
bezel('p44_bukiet_ramka_gola', 'bukiet_ramka')
_a = np.asarray(Image.open(D / 'p44_bukiecik.png').convert('RGB')).astype(np.int16)
_b = np.asarray(Image.open(D / 'p44_bukiet_ramka_gola.png').convert('RGB')).astype(np.int16)
_m = (np.abs(_a - _b).sum(-1) > 90) & ((np.minimum(_a[..., 0], _a[..., 2]) - _a[..., 1]) < 90)
_m = ndi.binary_opening(_m, iterations=2)
_lab, _n = ndi.label(_m)
_m = _lab == (np.argmax(ndi.sum(_m, _lab, range(1, _n + 1))) + 1)
_m = ndi.binary_fill_holes(ndi.binary_closing(_m, iterations=3))
_rgba = np.dstack([_a.astype(np.uint8), (_m * 255).astype(np.uint8)])
_im = demagenta(Image.fromarray(_rgba, 'RGBA'))
_w = _im.width
_x0, _y0, _x1, _y1 = _im.getbbox()
# pozycja bukieciku względem środka twarzy, w promieniach (kod może go przesunąć na zewnątrz)
_f = meta['bukiet_ramka']
meta['bukiecik'] = {'x': round(((_x0 + _x1) / 2 / _w - _f['cx']) / _f['r'], 3), 'y': round(((_y0 + _y1) / 2 / _w - _f['cy']) / _f['r'], 3),
                    'h': round((_y1 - _y0) / _w / _f['r'], 3)}
bbox_crop(_im, pad=6).save(C / 'buk_bukiecik.png')
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta['bukiecik'])

# Kluczyk Pozytywki: 6 klatek obrotu wokół trzonka (0–150°), druga połowa obrotu = odbicie w pionie.
# Każda klatka cięta tak, żeby koniec trzonka (lewy brzeg, środek trzonka) był w tym samym miejscu.
_img = Image.open(D / 'p42_kluczyk_obrot.png').convert('RGB')
_W, _H = _img.size
_frames = []
for i in range(6):
    x, y = i % 3, i // 3
    cell = demagenta(drop_strays(key(_img.crop((x * _W // 3, y * _H // 2, (x + 1) * _W // 3, (y + 1) * _H // 2)), tol=70, holes=1)))
    a = np.asarray(cell)[..., 3] > 128
    cols = np.nonzero(a.any(0))[0]
    tip_x = cols[0]
    rows = np.nonzero(a[:, tip_x:tip_x + 25].any(1))[0]   # trzonek przy lewym końcu
    _frames.append((cell, tip_x, (rows[0] + rows[-1]) / 2))
_cw, _ch = _frames[0][0].size
# wspólne płótno: koniec trzonka w (0, ch/2), płótno sięga w prawo
_out_w = max(cell.width - tx for cell, tx, _ in _frames)
for i, (cell, tx, ty) in enumerate(_frames):
    can = Image.new('RGBA', (_out_w, _ch), (0, 0, 0, 0))
    can.paste(cell, (int(-tx), int(_ch / 2 - ty)), cell)
    can.save(C / f'poz_klucz_{i}.png')
# gniazdo na ramce: najbardziej wysunięty w prawo punkt ramki w pasie wokół środka twarzy
_r = np.asarray(Image.open(C / 'pozytywka_ramka.png'))[..., 3] > 128
_f = meta['pozytywka_ramka']
_cy = int(_f['cy'] * _r.shape[0])
_band = _r[_cy - 40:_cy + 40]
_xr = np.nonzero(_band.any(0))[0][-1]
meta['pozytywka_gniazdo'] = {'x': round((_xr / _r.shape[1] - _f['cx']) / _f['r'], 3), 'y': 0.0}
meta['poz_klucz'] = {'h': round(_ch / _out_w, 3)}
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta['pozytywka_gniazdo'], meta['poz_klucz'])

# Bukiet v3 (1.12): ramka obrośnięta bluszczem i kwiatami (po uwadze „za mało kwiatów, jak bluszcz, nie wieniec”)
bezel('p44_bukiet_bluszcz', 'bukiet_ramka')
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta['bukiet_ramka'])

# Kluczyk od przodu (1.12): gniazdo na ramce jest od przodu, więc kluczyk też; obrót wokół osi trzonka
# to zwykły obrót obrazka wokół piasty. Zapisujemy pełne płótno i położenie piasty (pivot) jako ułamek.
_k = demagenta(key(Image.open(D / 'p42_kluczyk_przod.png').convert('RGB'), tol=70, holes=1))
_ka = np.asarray(_k).astype(np.int16)
# piasta: okrągły guzik najbliżej środka; szukamy najjaśniejszej okrągłej plamy w środkowym pasie
_h, _w = _ka.shape[:2]
_x0, _y0, _x1, _y1 = _k.getbbox()
_k = _k.crop((_x0 - 8, _y0 - 8, _x1 + 8, _y1 + 8))
_hub = (512 - (_x0 - 8), 490 - (_y0 - 8))   # piasta na oryginale ~ (512, 490), sprawdzone na podglądzie
_k.save(C / 'poz_klucz_przod.png')
# otwór gniazda na ramce: najciemniejsza plama na prawym boku ramki, w pasie wokół środka twarzy
_r = np.asarray(Image.open(C / 'pozytywka_ramka.png')).astype(np.int16)
_f = meta['pozytywka_ramka']; _W = _r.shape[1]
_cx, _cy, _rr = _f['cx'] * _W, _f['cy'] * _W, _f['r'] * _W
_dark = (_r[..., :3].sum(-1) < 150) & (_r[..., 3] > 200)
_yy, _xx = np.mgrid[0:_r.shape[0], 0:_W]
_zone = _dark & (_xx > _cx + _rr * 1.0) & (np.abs(_yy - _cy) < _rr * .25)
_lab, _n = ndi.label(_zone)
_big = np.argmax(ndi.sum(_zone, _lab, range(1, _n + 1))) + 1
_ys, _xs = np.nonzero(_lab == _big)
meta['pozytywka_gniazdo'] = {'x': round((_xs.mean() - _cx) / _rr, 3), 'y': round((_ys.mean() - _cy) / _rr, 3)}
meta['poz_klucz_przod'] = {'px': round(_hub[0] / _k.width, 3), 'py': round(_hub[1] / _k.height, 3)}
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta['pozytywka_gniazdo'], meta['poz_klucz_przod'])
