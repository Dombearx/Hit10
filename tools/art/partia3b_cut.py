"""Tnie poprawki 1.12 wieczorem: Atomowy (6 propozycji) i ramki Zegara szachowego z podstawą.

tools/art/.venv/bin/python -I tools/art/partia3b_cut.py
-> out/partia3/cut/zeg_atomic_*.png, out/partia1/cut/szachy_ramka_{podstawa,tacka}.png (+ meta.json partii 1)
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

OUT = pathlib.Path(__file__).parent / 'out'
D = OUT / 'partia3b'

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



C = OUT / 'partia3' / 'cut'
meta = {}
sheet('p3y_atomowy', 3, 2, ['zeg_atomic_reaktor1', 'zeg_atomic_reaktor2', 'zeg_atomic_radio1',
                            'zeg_atomic_radio2', 'zeg_atomic_kieszonkowy1', 'zeg_atomic_kieszonkowy2'])
C = OUT / 'partia1' / 'cut'
bezel('p18b_szachy_podstawa', 'szachy_ramka_podstawa')
bezel('p18b_szachy_tacka', 'szachy_ramka_tacka')
mf = C / 'meta.json'
m = json.load(open(mf))
m.update(meta)
json.dump(m, open(mf, 'w'), indent=1)
print(meta)
