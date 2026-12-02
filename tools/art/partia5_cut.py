"""Tnie partię 5 (skiny epickie, tło i twarz magentowe).

tools/art/.venv/bin/python -I tools/art/partia5_cut.py -> out/partia5/cut/*.png + meta.json (środek i promień twarzy)
Funkcje bezel/sheet jak w partia4_cut.py.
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



bezel('p51_scyzoryk_ramka', 'scyz_ramka')
sheet('p51_scyzoryk_czesci', 3, 2, ['scyz_ostrze', 'scyz_korkociag', 'scyz_nozyczki', 'scyz_otwieracz', 'scyz_pila', 'scyz_pilnik'])
bezel('p52_zegarek_ramka', 'zdz_ramka')
sheet('p52_zegarek_czesci', 3, 2, ['zdz_wieczko', 'zdz_wieczko_bok', 'zdz_lancuszek', 'zdz_dlon1', 'zdz_dlon2', 'zdz_blysk'])
sheet('p52_zegarek_portret_v2', 1, 1, ['zdz_portret'])
bezel('p53_swinka_ramka_v2', 'swi_ramka')
sheet('p53_swinka_czesci', 3, 2, ['swi_moneta', 'swi_oko_zamkniete', 'swi_oko_wesole', 'swi_ogonek1', 'swi_ogonek2', 'swi_kichniecie'])
bezel('p54_stoper_ramka', 'sto_ramka')
sheet('p54_stoper_czesci', 3, 2, ['sto_rysa1', 'sto_rysa2', 'sto_rysa3', 'sto_okruch1', 'sto_okruch2', 'sto_szybka'])
bezel('p55_herbata_ramka', 'her_ramka')
sheet('p55_herbata_czesci', 3, 2, ['her_chmurka', 'her_chmura_deszcz', 'her_slonce', 'her_kropla', 'her_para1', 'her_para2'])
bezel('p56_klepsydra_ramka', 'kle_ramka')
sheet('p56_klepsydra_czesci', 3, 2, ['kle_piasek_gora', 'kle_piasek_dol', 'kle_odblask1', 'kle_odblask2', 'kle_struzka', 'kle_piasek_zloty'])
bezel('p57_kalendarz_ramka', 'kal_ramka')
sheet('p57_kalendarz_czesci', 3, 2, ['kal_kartka_zrywana', 'kal_kartka_lot', 'kal_kulka', 'kal_rog', 'kal_zlota', 'kal_strzep'])
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(json.dumps(meta, indent=0))
