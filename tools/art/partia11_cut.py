"""Tnie partię 11: wspólne ramki na dwa zegary z dużymi tarczami.

tools/art/.venv/bin/python -I tools/art/partia11_cut.py [partia11|partia12] -> out/<partia>/cut/*.png, meta.json

Ramka pary jak w partii 9: cx, cy = środek między otworami, r = promień otworu (ułamek szerokości),
sep = połowa odstępu środków otworów w promieniach otworu, bbox w ułamkach. Pojedyncza ramka (Bukiet):
cx, cy, r jednego otworu.
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import demagenta, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / (sys.argv[1] if len(sys.argv) > 1 else 'partia11')
C = D / 'cut'
C.mkdir(exist_ok=True)
meta = {}


def fit_circle(al, cx, cy, r):
    """Okrąg wewnętrznej krawędzi otworu (jak w partia9_cut.py)."""
    pts = []
    for t in np.linspace(0, 2 * np.pi, 720, endpoint=False):
        for rr in np.arange(r * .6, r * 1.4):
            x, y = int(cx + np.cos(t) * rr), int(cy + np.sin(t) * rr)
            if 0 <= y < al.shape[0] and 0 <= x < al.shape[1] and al[y, x]:
                pts.append((x, y))
                break
    P = np.array(pts, float)
    keep = np.ones(len(P), bool)
    for _ in range(6):
        Q = P[keep]
        (x0, y0, c), *_ = np.linalg.lstsq(np.c_[2 * Q, np.ones(len(Q))], (Q ** 2).sum(1), rcond=None)
        r0 = np.sqrt(c + x0 * x0 + y0 * y0)
        keep = np.hypot(P[:, 0] - x0, P[:, 1] - y0) - r0 > -2.5
    return x0, y0, r0


def holes_of(name, k):
    img = Image.open(D / f'{name}.png').convert('RGB')
    a = np.asarray(img).astype(np.int16)
    mag = (np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) > 120
    lab, n = ndi.label(mag)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    sizes = ndi.sum(mag, lab, range(1, n + 1))
    inner = sorted([(s, i + 1) for i, s in enumerate(sizes) if i + 1 not in border])[-k:]
    im = demagenta(key(img, tol=70, holes=1))
    al = np.asarray(im)[..., 3] > 128
    out = []
    for _, i in inner:
        face = ndi.binary_fill_holes(lab == i)
        ys, xs = np.nonzero(face)
        out.append(fit_circle(al, xs.mean(), ys.mean(), np.sqrt(face.sum() / np.pi)))
    return im, sorted(out)


for p in sorted(D.glob('p1*.png')):
    if 'klapka' in p.stem:
        continue
    name = p.stem
    single = 'bukiet' in name or 'bomba_' in name and D.name == 'partia12'
    im, hs = holes_of(name, 1 if single else 2)
    w, h = im.size
    x0, y0, x1, y1 = im.getbbox()
    bbox = [round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)]
    if single:
        (cx, cy, r), = hs
        meta[name] = {'cx': round(cx / w, 4), 'cy': round(cy / h, 4), 'r': round(r / w, 4), 'bbox': bbox}
    else:
        (lx, ly, lr), (rx, ry, rr) = hs
        r = (lr + rr) / 2
        meta[name] = {'cx': round((lx + rx) / 2 / w, 4), 'cy': round((ly + ry) / 2 / h, 4), 'r': round(r / w, 4),
                      'sep': round((rx - lx) / 2 / r, 4), 'bbox': bbox,
                      'holes': [[round(v / w, 4) for v in hh] for hh in hs]}
    im.save(C / f'{name}.png')
    print(name, meta[name])
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
