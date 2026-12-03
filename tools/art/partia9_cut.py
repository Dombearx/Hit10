"""Tnie partię 9: skiny na dwa zegary (świnka, ołtarz) i lonty Y bomby.

tools/art/.venv/bin/python -I tools/art/partia9_cut.py -> out/partia9/cut/*.png, meta.json, bomba_y_drogi.json

Ramka pary: cx, cy = środek między otworami, r = promień otworu (ułamki szerokości / wysokości jak w innych
ramkach), sep = połowa odstępu środków otworów w promieniach otworu.
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from skimage.morphology import skeletonize

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia9'
C = D / 'cut'
C.mkdir(exist_ok=True)
meta = {}


def fit_circle(al, cx, cy, r):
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


def pair(name, out):
    img = Image.open(D / f'{name}.png').convert('RGB')
    a = np.asarray(img).astype(np.int16)
    mag = (np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) > 120
    lab, n = ndi.label(mag)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    sizes = ndi.sum(mag, lab, range(1, n + 1))
    inner = sorted([(s, i + 1) for i, s in enumerate(sizes) if i + 1 not in border])[-2:]
    im = demagenta(key(img, tol=70, holes=1))
    al = np.asarray(im)[..., 3] > 128
    w, h = im.size
    holes = []
    for _, i in inner:
        face = ndi.binary_fill_holes(lab == i)
        ys, xs = np.nonzero(face)
        holes.append(fit_circle(al, xs.mean(), ys.mean(), np.sqrt(face.sum() / np.pi)))
    holes.sort()
    (lx, ly, lr), (rx, ry, rr) = holes
    r = (lr + rr) / 2
    im.save(C / f'{out}.png')
    x0, y0, x1, y1 = im.getbbox()
    meta[out] = {'cx': round((lx + rx) / 2 / w, 4), 'cy': round((ly + ry) / 2 / h, 4), 'r': round(r / w, 4),
                 'sep': round((rx - lx) / 2 / r, 4),
                 'bbox': [round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)]}
    print(out, meta[out], 'otwory', [tuple(round(v) for v in hh) for hh in holes])


NB = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]


def shortest(sk, a, b):
    from collections import deque
    h, w = sk.shape
    prev = {a: None}
    q = deque([a])
    while q:
        c = q.popleft()
        if c == b:
            break
        for dy, dx in NB:
            n = (c[0] + dy, c[1] + dx)
            if 0 <= n[0] < h and 0 <= n[1] < w and sk[n] and n not in prev:
                prev[n] = c
                q.append(n)
    out = [b]
    while prev[out[-1]] is not None:
        out.append(prev[out[-1]])
    return out[::-1]


def via(sk, pts):
    snap = lambda p: tuple(np.argwhere(sk)[np.argmin(np.hypot(*(np.argwhere(sk) - p).T))])
    pts = [snap(np.array(p)) for p in pts]
    path = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        path += shortest(sk, a, b)[1:]
    return np.array(path, float)


def smooth(path, w, h, k=6):
    sm = np.array([path[max(0, i - k):i + k + 1].mean(0) for i in range(len(path))])
    sm[0], sm[-1] = path[0], path[-1]
    L = np.r_[0, np.cumsum(np.hypot(*np.diff(sm, axis=0).T))]
    at = np.r_[np.arange(0, L[-1], 3.0), L[-1]]
    return [[round(float(x) / w, 4), round(float(y) / w, 4)] for y, x in zip(np.interp(at, L, sm[:, 0]), np.interp(at, L, sm[:, 1]))]


# Lonty Y: dla każdego linia środka trzech odcinków od rozwidlenia (rozwidlenie -> góra, -> lewy koniec,
# -> prawy koniec), w szerokościach obrazka (x i y), i promień sznurka. Pętle wariantu 3 przez punkty (y, x).
LOOPS = {3: {'left': [(175, 97), (185, 118), (210, 120), (230, 100), (220, 75), (203, 68), (186, 80), (175, 97),
                      (203, 68), (215, 45), (250, 30)],
             'right': [(178, 228), (155, 232), (143, 255), (160, 282), (190, 275), (198, 240), (225, 242)]}}


DECO = {4: (112, 66, 212, 160), 5: (108, 140, 216, 182)}   # x0, y0, x1, y1


def fuses():
    img = Image.open(D / 'p93_bomba_lonty.png').convert('RGB')
    W, H = img.size
    drogi = {}
    for i in range(5):
        x, y = i % 3, i // 3
        cell = img.crop((x * W // 3, y * H // 2, (x + 1) * W // 3, (y + 1) * H // 2))
        im = bbox_crop(demagenta(drop_strays(key(cell, tol=70, holes=1))), pad=6)
        n = f'bomba_y{i + 1}'
        im.save(C / f'{n}.png')
        a = np.asarray(im)
        m = ndi.binary_opening(a[..., 3] > 100, iterations=1)
        lab, k = ndi.label(m)
        m = lab == (np.argmax(ndi.sum(m, lab, range(1, k + 1))) + 1)
        sk = skeletonize(ndi.binary_fill_holes(m) & m)
        nbc = ndi.convolve(sk.astype(int), np.ones((3, 3), int), mode='constant') - 1
        ends = np.argwhere(sk & (nbc == 1))
        h, w = sk.shape
        top = tuple(min(ends, key=lambda e: e[0]))
        left = tuple(min(ends, key=lambda e: e[1] - e[0]))
        right = tuple(max(ends, key=lambda e: e[1] + e[0]))
        # rozwidlenie: punkt szkieletu, gdzie drogi od góry do lewego i prawego końca się rozchodzą
        pl, pr = shortest(sk, top, left), shortest(sk, top, right)
        j = 0
        while j < min(len(pl), len(pr)) and pl[j] == pr[j]:
            j += 1
        fork = pl[max(0, j - 1)]
        dist = ndi.distance_transform_edt(m)
        r = float(np.median(dist[sk]))
        lp = LOOPS.get(i + 1, {})
        if 'left' in lp:
            pl = pl[:j - 1] + [tuple(p) for p in via(sk, [fork] + lp['left'] + [left]).astype(int)]
        if 'right' in lp:
            pr = pr[:j - 1] + [tuple(p) for p in via(sk, [fork] + lp['right'] + [right]).astype(int)]
        drogi[n] = {
            'stem': smooth(np.array(shortest(sk, fork, top), float), w, h),
            'left': smooth(np.array(pl[j - 1:], float), w, h),
            'right': smooth(np.array(pr[j - 1:], float), w, h),
            'r': round(r / w, 4), 'aspect': round(h / w, 4),
        }
        if i + 1 in DECO:
            # węzeł / obejma: wycinek obrazka kładziony na rozwidleniu (środek wycinka względem rozwidlenia)
            x0, y0, x1, y1 = DECO[i + 1]
            im.crop((x0, y0, x1, y1)).save(C / f'{n}_ozdoba.png')
            drogi[n]['deco'] = [round(((x0 + x1) / 2 - fork[1]) / w, 4), round(((y0 + y1) / 2 - fork[0]) / w, 4),
                                round((y1 - y0) / w, 4)]
        print(n, 'rozwidlenie', fork, 'góra', top, 'lewy', left, 'prawy', right, 'r', round(r, 1), (w, h))
    json.dump(drogi, open(C / 'bomba_y_drogi.json', 'w'))


pair('p91_swinka_dwa', 'swi_para_ramka')
pair('p92_oltarz_dwa', 'olt_para_ramka')
fuses()
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)


def medalion():
    """Ramka tarczy na dwa zegary z Klepsydry: pierścień ze skrzydełkami, bez szkła baniek."""
    src = pathlib.Path(__file__).parent / 'out' / 'partia5' / 'cut' / 'kle_ramka.png'
    im = Image.open(src).convert('RGBA')
    m0 = json.load(open(src.parent / 'meta.json'))['kle_ramka']
    W, H = im.size
    cx, cy, R = m0['cx'] * W, m0['cy'] * H, m0['r'] * W
    a = np.asarray(im).astype(np.int16).copy()
    yy, xx = np.mgrid[0:H, 0:W]
    dx, dy = (xx - cx) / R, (yy - cy) / R
    keep = (np.hypot(dx, dy) < 1.37) | ((np.abs(dx) < 1.2) & (np.abs(dy) < 1.98))
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    glass = (b > r - 25) & ((r + g + b) > 330)   # jasne, niebieskawe: szkło i jego odblaski
    ring = np.hypot(dx, dy) < 1.37
    a[..., 3] = np.where(keep & (ring | ~glass), a[..., 3], 0)
    # luźne okruchy szkła i obrysu baniek przy końcach skrzydeł: tylko największa spójna plama
    solid = ndi.binary_opening(a[..., 3] > 40, iterations=4)
    lab, n = ndi.label(solid)
    sizes = ndi.sum(solid, lab, range(1, n + 1))
    body = ndi.binary_dilation(lab == np.argmax(sizes) + 1, iterations=5)
    a[..., 3] = np.where(body, a[..., 3], 0)
    out = Image.fromarray(a.astype(np.uint8), 'RGBA')
    x0, y0, x1, y1 = out.getbbox()
    out = out.crop((x0, y0, x1, y1))
    w, h = out.size
    out.save(C / 'kle_medalion_ramka.png')
    meta['kle_medalion_ramka'] = {'cx': round((cx - x0) / w, 4), 'cy': round((cy - y0) / h, 4), 'r': round(R / w, 4),
                                  'bbox': [0, 0, 1, 1]}
    print('kle_medalion_ramka', meta['kle_medalion_ramka'], (w, h))


medalion()
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
