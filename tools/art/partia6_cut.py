"""Tnie partię 6 (skiny legendarne). tools/art/.venv/bin/python -I tools/art/partia6_cut.py
-> out/partia6/cut/*.png + meta.json. Przedwieczny: ramka i głowy z out/skins/przedwieczny_v2 (23.11).
Punkt piąta: w meta też środki baniek klepsydry na koronce (piasek rysuje kod).
"""
import json
import pathlib
import shutil
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

A = pathlib.Path(__file__).parent
D = A / 'out' / 'partia6'
C = D / 'cut'
C.mkdir(exist_ok=True)
PRZ = A / 'out' / 'skins' / 'przedwieczny_v2'
meta = {}


def fit(im, cx, cy, r):
    """Dokładny okrąg otworu: promienie do pierwszego kryjącego piksela, koło metodą najmniejszych kwadratów."""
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
    return x0, y0, r0


def save_meta(out, im, cx, cy, r, **extra):
    w, h = im.size
    x0, y0, x1, y1 = im.getbbox()
    meta[out] = {'cx': round(float(cx) / w, 4), 'cy': round(float(cy) / h, 4), 'r': round(float(r) / w, 4),
                 'bbox': [round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)], **extra}


def sheet(name, cols, rows, outs, src=D):
    img = Image.open(src / f'{name}.png').convert('RGB')
    w, h = img.size
    for i, o in enumerate(outs):
        x, y = i % cols, i // cols
        cell = img.crop((x * w // cols, y * h // rows, (x + 1) * w // cols, (y + 1) * h // rows))
        bbox_crop(demagenta(drop_strays(key(cell, tol=70, holes=1))), pad=6).save(C / f'{o}.png')


def unhole(im, min_px=25, lo=150, spread=14, std=14):
    """Usuwa resztki szarego tła w zamkniętych dziurach (między mackami): plamy jasnoszare, bez
    nasycenia, prawie jednolite. Pąkle (kremowe) i krople (niebieskie) mają nasycenie, więc zostają."""
    a = np.asarray(im).copy()
    g = a[..., :3].astype(int)
    grey = (g.min(-1) > lo) & (g.max(-1) - g.min(-1) < spread) & (a[..., 3] > 0)
    lab, n = ndi.label(grey)
    kill = np.zeros(grey.shape, bool)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() >= min_px and g[m].std(0).max() < std:
            kill |= m
    edge = ndi.binary_dilation(kill, iterations=2) & ~kill   # brzeg: półprzezroczysty, bez szarej obwódki
    eg = edge & (g.min(-1) > 120) & (g.max(-1) - g.min(-1) < 30)
    a[kill, 3] = 0
    a[eg, 3] = (a[eg, 3] * .35).astype(np.uint8)
    print('unhole', int(kill.sum()), 'px')
    return Image.fromarray(a)


def defringe(im, lo=70, steps=4):
    """Zdejmuje szarą/białą obwódkę tła za ciemnym konturem głowy (14.12.2026: w spoczynku było
    ją widać) i jasne drzazgi tła zamknięte między mackami. Tylko piksele neutralne: ciało (morskie,
    b > r), pąkle i koralowiec (kremowe, g > b) i oczy zostają."""
    a = np.asarray(im).copy()
    g = a[..., :3].astype(int)
    r_, g_, b_ = g[..., 0], g[..., 1], g[..., 2]
    neutral = (g.max(-1) - g.min(-1) < 40) & (b_ - r_ < 8) & (g_ - b_ < 8)
    light = neutral & (g.min(-1) > lo) & (a[..., 3] > 0)
    out = a[..., 3] == 0
    kill = np.zeros(out.shape, bool)
    for _ in range(steps):   # od przezroczystego tła do konturu
        ring = ndi.binary_dilation(out | kill) & ~(out | kill) & light
        if not ring.any():
            break
        kill |= ring
    pale = neutral & (g.min(-1) > 150) & (a[..., 3] > 0) & ~kill
    lab, n = ndi.label(pale)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() >= 4:
            kill |= ndi.binary_dilation(m) & light
    a[kill, 3] = 0
    edge = ndi.binary_dilation(out | kill) & ~(out | kill) & neutral & (g.min(-1) > 55)
    a[edge, 3] = (a[edge, 3] * .5).astype(np.uint8)
    print('defringe', int(kill.sum()), 'px')
    return Image.fromarray(a)


# --- 6.1 Przedwieczny
im = unhole(Image.open(PRZ / 'bezel2_full.png').convert('RGBA'))
a = np.asarray(im)
face = ndi.binary_fill_holes(a[..., 3] > 0) & (a[..., 3] == 0)
lab, n = ndi.label(face)
face = lab == (np.argmax(ndi.sum(face, lab, range(1, n + 1))) + 1)
ys, xs = np.nonzero(face)
im.save(C / 'prz_ramka.png')
save_meta('prz_ramka', im, *fit(im, xs.mean(), ys.mean(), np.sqrt(face.sum() / np.pi)))
for k in ['sleep', 'watch', 'alert', 'pleased', 'wrath', 'gold']:
    # głowy: szare tło między mackami bywa cieniowane (gradient), więc luźniejszy próg
    defringe(unhole(Image.open(PRZ / f'head_{k}.png').convert('RGBA'), 8, lo=120, spread=22, std=30)).save(C / f'prz_glowa_{k}.png')
sheet('p61_przedwieczny_macki', 3, 2, ['prz_macka1', 'prz_macka2', 'prz_macka_cios', 'prz_atrament', 'prz_babel', 'prz_babel_zloty'])

# --- 6.2 Punkt piąta
img = Image.open(D / 'p62_punkt_ramka.png').convert('RGB')
g = np.asarray(img).astype(np.int16)
mag = (np.minimum(g[..., 0], g[..., 2]) - g[..., 1]) > 120
lab, n = ndi.label(mag)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
blobs = sorted([(ndi.sum(mag, lab, i), i) for i in range(1, n + 1) if i not in border], reverse=True)
face = ndi.binary_fill_holes(lab == blobs[0][1])
im = demagenta(key(img, tol=70, holes=1))
w, h = im.size
ys, xs = np.nonzero(face)
cx, cy, r = fit(im, xs.mean(), ys.mean(), np.sqrt(face.sum() / np.pi))
# bańki klepsydry: dwie następne plamy nad tarczą, w promieniach tarczy od środka
banki = []
for s, i in blobs[1:6]:
    by, bx = np.nonzero(lab == i)
    if s > 150 and by.mean() < cy - r:
        banki.append([round((bx.mean() - cx) / r, 3), round((by.mean() - cy) / r, 3), round((bx.max() - bx.min()) / 2 / r, 3), round((by.max() - by.min()) / 2 / r, 3)])
im.save(C / 'pun_ramka.png')
save_meta('pun_ramka', im, cx, cy, r, banki=sorted(banki, key=lambda b: b[1]))
sheet('p62_punkt_czesci', 3, 2, ['pun_skrzydlo', 'pun_skrzydlo_zlozone', 'pun_talerzyk', 'pun_sernik_kawalek', 'pun_sernik', 'pun_okruszki'])
sheet('p62b_serniki', 4, 2, ['pun_kawalek1', 'pun_kawalek2', 'pun_kawalek3', 'pun_kawalek4', 'pun_kawalek1_ugryziony', 'pun_kawalek2_ugryziony', 'pun_kawalek3_ugryziony', 'pun_kawalek4_ugryziony'])
sheet('p62_chronos_miny', 3, 2, ['pun_chronos_spokojny', 'pun_chronos_zadowolony', 'pun_chronos_brew', 'pun_chronos_zachwyt', 'pun_chronos_oczy', 'pun_chronos_spiacy'])

json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(json.dumps(meta, indent=1))

# Klepsydra na koronce jako osobny element (PERFEKT: pełny obrót). W ramce w jej miejscu dorysowany
# kawałek uchwytu: elipsy dopasowane do krawędzi uchwytu po obu stronach klepsydry, cieniowanie
# przeniesione z widocznych kolumn tuż obok (ten sam przekrój wzdłuż szerokości pasa).
from scipy.optimize import least_squares  # noqa: E402
full = Image.open(C / 'pun_ramka.png').convert('RGBA')
RX = (450, 34, 575, 190)
a = np.asarray(full).copy()
al = a[..., 3] > 128
xs_ref = list(range(415, 452, 3)) + list(range(574, 605, 3))
outer, inner = [], []
for x in xs_ref:
    ys = np.nonzero(al[40:200, x])[0] + 40
    top = ys[0]
    inn = next(y for y in range(top, 200) if not al[y, x])
    outer.append((x, top)); inner.append((x, inn))


def fit_e(P):
    P = np.array(P, float)
    f = lambda q: P[:, 1] - (q[1] - q[3] * np.sqrt(np.clip(1 - ((P[:, 0] - q[0]) / q[2]) ** 2, 0, 1)))
    return least_squares(f, [512, 167, 130, 75]).x


eo = fit_e(outer)
Pi = np.array(inner, float)   # wewnętrzna: ten sam środek co zewnętrzna, tylko półosie
ei = np.r_[eo[:2], least_squares(lambda q: Pi[:, 1] - (eo[1] - q[1] * np.sqrt(np.clip(1 - ((Pi[:, 0] - eo[0]) / q[0]) ** 2, 0, 1))), [95, 45]).x]
yo = lambda x: eo[1] - eo[3] * np.sqrt(max(0, 1 - ((x - eo[0]) / eo[2]) ** 2))
yi = lambda x: ei[1] - ei[3] * np.sqrt(max(0, 1 - ((x - ei[0]) / ei[2]) ** 2))
src = np.asarray(full).astype(float)
x0, y0, x1, y1 = RX
for x in range(x0, x1):
    wr = (x - x0) / (x1 - x0)
    for y in range(y0, y1):
        a[y, x] = 0
        so, si = yo(x) - .5, yi(x) + .5
        sv = (y - so) / (si - so)
        if sv < 0 or sv > 1:
            continue
        px = []
        for xr in (451, 574):
            yr = yo(xr) - .5 + sv * (yi(xr) + .5 - (yo(xr) - .5))
            j = int(np.floor(yr)); f = yr - j
            px.append(src[j, xr] * (1 - f) + src[j + 1, xr] * f)
        a[y, x] = (px[0] * (1 - wr) + px[1] * wr).astype(np.uint8)
# klepsydra: bez kawałków uchwytu widocznych między słupkami a szkłem (złote i ciemne piksele w pasie
# uchwytu, poza słupkami i poza obrysem szkła), żeby przy obrocie nie kręciły się razem z nią
spr = np.asarray(full.crop(RX)).copy()
g = spr[..., :3].astype(int)
pale = (g.min(-1) > 150) & (g[..., 2] > 120) & (spr[..., 3] > 0)
glass = ndi.binary_dilation(pale, iterations=3)
for yy in range(spr.shape[0]):
    for xx in range(spr.shape[1]):
        X, Y = xx + x0, yy + y0
        if 474 <= X <= 547 and yo(X) - 1 <= Y <= yi(X) + 1 and not glass[yy, xx]:
            spr[yy, xx, 3] = 0
Image.fromarray(spr).save(C / 'pun_klepsydra.png')
holed = Image.fromarray(a)
# Otwór koperty jest owalny (w pionie ok. 0,89 promienia, na boki 1,0), więc pasek postępu chował
# się u góry i u dołu. Promieniowe rozciągnięcie: brzeg otworu trafia na okrąg r = 1,0, a od
# r = 1,5 obraz zostaje bez zmian (wieniec i koronka nietknięte).
w, h = holed.size
m = meta['pun_ramka']
cxp, cyp, rp = m['cx'] * w, m['cy'] * h, m['r'] * w
al = np.asarray(holed)[..., 3] > 128
angs = np.linspace(0, 2 * np.pi, 360, endpoint=False)
hole = []
for t in angs:
    for rr in np.arange(rp * .5, rp * 1.3, .5):
        if al[int(cyp + np.sin(t) * rr), int(cxp + np.cos(t) * rr)]:
            hole.append(rr / rp); break
hole = ndi.uniform_filter1d(np.array(hole), 9, mode='wrap')
yy, xx = np.mgrid[0:h, 0:w]
dx, dy = xx - cxp, yy - cyp
rho = np.hypot(dx, dy) / rp
th = np.mod(np.arctan2(dy, dx), 2 * np.pi)
hk = np.interp(th, np.r_[angs, 2 * np.pi], np.r_[hole, hole[0]])
OUTR = 1.5
# odwzorowanie wyjście -> źródło: [0..1] -> [0..hk], [1..OUTR] -> [hk..OUTR], dalej bez zmian
src = np.where(rho <= 1, rho * hk, np.where(rho < OUTR, hk + (rho - 1) * (OUTR - hk) / (OUTR - 1), rho))
sc = np.where(rho > 1e-6, src / np.maximum(rho, 1e-6), 1)
sx, sy = cxp + dx * sc, cyp + dy * sc
arr = np.asarray(holed).astype(float)
holed = Image.fromarray(np.stack([ndi.map_coordinates(arr[..., k], [sy, sx], order=1) for k in range(4)], -1).clip(0, 255).astype(np.uint8))
print('otwór przed', hole.min().round(3), hole.max().round(3))
holed.save(C / 'pun_ramka.png')
w, h = full.size
m = meta['pun_ramka']
cxp, cyp, rp = m['cx'] * w, m['cy'] * h, m['r'] * w
meta['pun_ramka']['klepsydra'] = [round(((x0 + x1) / 2 - cxp) / rp, 3), round(((y0 + y1) / 2 - cyp) / rp, 3), round((y1 - y0) / rp, 3)]
meta['pun_ramka'].pop('banki', None)
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print('klepsydra', meta['pun_ramka']['klepsydra'], 'elipsy', eo.round(1), ei.round(1))
