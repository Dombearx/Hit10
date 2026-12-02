"""Tnie partię 5b (uwagi z planszy 2.12): Kalendarz A (kartka) i B (klapki), wygięte narzędzia Scyzoryka,
Herbata bez ciasta (zamalowane kawałkiem czystego spodka, obróconym wokół środka).

tools/art/.venv/bin/python -I tools/art/partia5b_cut.py -> out/partia5/cut, dopisuje do meta.json
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia5'
C = D / 'cut'
C.mkdir(exist_ok=True)
meta = json.load(open(C / 'meta.json'))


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




bezel('p57a_kalendarz_kartka_ramka', 'kala_ramka')
sheet('p57a_kalendarz_kartka_czesci', 3, 2, ['kala_rog', 'kala_lot1', 'kala_lot2', 'kala_strzepy', 'kala_kulka', 'kala_blysk'])
bezel('p57b_kalendarz_klapki_ramka', 'kalb_ramka')
sheet('p57b_kalendarz_klapki_czesci', 3, 2, ['kalb_gora', 'kalb_dol', 'kalb_gora_szeroka', 'kalb_dol_szeroka', 'kalb_gora_zlota', 'kalb_dol_zlota'])
sheet('p51b_scyzoryk_czesci_luk', 3, 2, ['scyzl_ostrze', 'scyzl_korkociag', 'scyzl_nozyczki', 'scyzl_otwieracz', 'scyzl_pila', 'scyzl_pilnik'])


def herbata_bez_ciasta():
    """Ciasto na spodku (prawy dół, ok. 20°–90°) zamalowane: każdy promień w tym wycinku to mieszanka
    czystych promieni z obu brzegów wycinka (A0, A1), z dopasowaniem trzech znaczników (początek
    filiżanki, kontur filiżanki, brzeg spodka), bo filiżanka nie jest idealnie współśrodkowa.
    Oryginał zostaje jako her_ramka_ciasto.png."""
    src = C / 'her_ramka_ciasto.png'
    if not src.exists():
        (C / 'her_ramka.png').rename(src)
    img = Image.open(src).convert('RGBA')
    a = np.asarray(img).astype(float)
    m = meta['her_ramka']
    H, W, _ = a.shape
    cx, cy, r = m['cx'] * W, m['cy'] * H, m['r'] * W
    A0, A1 = 14, 96
    rs = np.arange(.9, 2.0, .002)

    def ray(deg):
        t = np.radians(deg)
        xs = np.clip((cx + rs * r * np.cos(t)).round().astype(int), 0, W - 1)
        ys = np.clip((cy + rs * r * np.sin(t)).round().astype(int), 0, H - 1)
        return a[ys, xs]

    def marks(pr):
        on = pr[:, 3] > 128
        k0 = np.argmax(on)
        k2 = len(on) - 1 - np.argmax(on[::-1])
        dark = (pr[:, :3].mean(1) < 90) & on
        k = k0 + int(.15 / .002)   # pomijamy kontur przy tarczy
        k1 = k + np.argmax(dark[k:])
        return rs[[k0, k1, k2]]

    P0, P1 = ray(A0), ray(A1)
    M0, M1 = marks(P0), marks(P1)
    ys, xs = np.mgrid[0:H, 0:W]
    ang = (np.degrees(np.arctan2(ys - cy, xs - cx)) + 360) % 360
    rad = np.hypot(xs - cx, ys - cy) / r
    sel = (ang > A0) & (ang < A1) & (rad > .9) & (rad < 2.0)
    t = (ang[sel] - A0) / (A1 - A0)
    rr = rad[sel]
    Mt = (1 - t)[:, None] * M0 + t[:, None] * M1   # znaczniki dla tego kąta

    def sample(P, M):
        # promień docelowy -> promień w profilu źródłowym (odcinkami liniowo między znacznikami)
        src_r = np.where(rr < Mt[:, 1],
                         M[0] + (rr - Mt[:, 0]) * (M[1] - M[0]) / (Mt[:, 1] - Mt[:, 0]),
                         M[1] + (rr - Mt[:, 1]) * (M[2] - M[1]) / (Mt[:, 2] - Mt[:, 1]))
        k = np.clip(((src_r - .9) / .002).round().astype(int), 0, len(rs) - 1)
        return P[k]

    out = a.copy()
    out[sel] = (1 - t)[:, None] * sample(P0, M0) + t[:, None] * sample(P1, M1)
    # wygładzenie schodków po próbkowaniu promieni (tylko w zamalowanym wycinku)
    from PIL import ImageFilter
    o = Image.fromarray(out.clip(0, 255).astype(np.uint8))
    sm = np.asarray(o.filter(ImageFilter.GaussianBlur(.9))).astype(float)
    out[sel] = sm[sel]
    Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(C / 'her_ramka.png')


herbata_bez_ciasta()
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
for k in ['kala_ramka', 'kalb_ramka']:
    print(k, meta[k])
