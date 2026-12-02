"""Mapa „drogi” lontów Bomby: dla każdego piksela sznurka, jak daleko od podstawy leży (0..1).

Plansza spala lont wzdłuż sznurka (także po zawijasach), a nie kolumnami od prawej.
tools/art/.venv/bin/python -I tools/art/lont_droga.py
-> out/partia1/cut/bomba_lontN_droga.png: kanał R = 1 + 254·droga, alfa jak w lontcie
-> out/partia1/cut/bomba_lont_drogi.json: linia środka i promień sznurka (lont rysowany kodem)

Środek sznurka: szkielet maski, droga od końca przy podstawie (lewy dół) do końca
z iskrą, przy pętlach przez punkty kontrolne (PUNKTY). Piksel na skrzyżowaniu dostaje
mniejszą z dróg obu nitek, więc po spaleniu górnej nitki dolna nadal jest cała.
"""
import pathlib

import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from skimage.morphology import skeletonize

C = pathlib.Path(__file__).parent / 'out' / 'partia1' / 'cut'
NB = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]


# Lont 3 ma dwie pętle, które krzyżują się same ze sobą. Automatyczne przejście myliło się na
# skrzyżowaniach (sklejone węzły szkieletu), więc kolejność wyznaczają punkty kontrolne (y, x)
# wzdłuż sznurka, a między nimi idzie najkrótsza droga po szkielecie.
PUNKTY = {'bomba_lont3': [(110, 27), (108, 75), (115, 106), (135, 138), (185, 122), (140, 95), (115, 106),
                          (93, 150), (82, 195), (88, 235), (120, 247), (147, 215), (110, 190), (82, 195),
                          (57, 207), (70, 280)]}


def snap(sk, p):
    pts = np.argwhere(sk)
    return tuple(pts[np.argmin(np.hypot(pts[:, 0] - p[0], pts[:, 1] - p[1]))])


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


def trace(sk, start, end, punkty):
    way = [start] + [snap(sk, p) for p in punkty] + [end]
    path = [start]
    for a, b in zip(way, way[1:]):
        path += shortest(sk, a, b)[1:]
    return path


DROGI = {}
for n in ['bomba_lont1', 'bomba_lont2', 'bomba_lont3']:
    im = Image.open(C / f'{n}.png').convert('RGBA')
    a = np.asarray(im)
    m = ndi.binary_opening(a[..., 3] > 100, iterations=1)
    lab, k = ndi.label(m)
    m = lab == (np.argmax(ndi.sum(m, lab, range(1, k + 1))) + 1)
    sk = skeletonize(ndi.binary_fill_holes(m) & m)
    # końce szkieletu: piksele z jednym sąsiadem; start = najbliżej lewego dolnego rogu
    nbc = ndi.convolve(sk.astype(int), np.ones((3, 3), int), mode='constant') - 1
    ends = np.argwhere(sk & (nbc == 1))
    h, w = sk.shape
    start = tuple(min(ends, key=lambda e: np.hypot(h - e[0], e[1])))
    end = tuple(max(ends, key=lambda e: np.hypot(h - e[0], e[1])))
    path = np.array(trace(sk, start, end, PUNKTY.get(n, [])), float)
    seg = np.r_[0, np.cumsum(np.hypot(*np.diff(path, axis=0).T))]
    t = seg / seg[-1]
    # promień sznurka: typowa odległość od szkieletu do brzegu
    dist = ndi.distance_transform_edt(m)
    rad = np.median(dist[sk]) * 1.25 + 1
    ys, xs = np.nonzero(a[..., 3] > 0)
    out = np.zeros((h, w), float) + 9
    best = np.full(len(ys), np.inf)
    near = np.full(len(ys), 1.0)
    for (py, px), tv in zip(path, t):
        d = np.hypot(ys - py, xs - px)
        close = d <= rad
        near[close] = np.minimum(near[close], tv)
        upd = d < best
        best[upd] = d[upd]
        out[ys[upd], xs[upd]] = tv   # najbliższa nitka, gdy żadna nie jest w promieniu
    tv = np.where(near < 1.0, near, out[ys, xs])
    rgba = np.zeros((h, w, 4), np.uint8)
    rgba[ys, xs, 0] = (1 + 254 * np.clip(tv, 0, 1)).astype(np.uint8)
    rgba[ys, xs, 3] = a[ys, xs, 3]
    Image.fromarray(rgba).save(C / f'{n}_droga.png')
    # linia środka do rysowania lontu kodem: wygładzona, co ok. 3 px, w ułamkach szer./wys. obrazka
    k = 7
    sm = np.array([path[max(0, i - k):i + k + 1].mean(0) for i in range(len(path))])
    sm[0], sm[-1] = path[0], path[-1]
    L = np.r_[0, np.cumsum(np.hypot(*np.diff(sm, axis=0).T))]
    at = np.arange(0, L[-1], 3.0)
    ys_ = np.interp(at, L, sm[:, 0])
    xs_ = np.interp(at, L, sm[:, 1])
    DROGI[n] = {'pts': [[round(x / w, 4), round(y / h, 4)] for x, y in zip(xs_, ys_)], 'r': round(float(np.median(dist[sk])) / w, 4),
                'len': round(float(L[-1]) / w, 4)}   # długość w szerokościach obrazka
    print(n, 'start', start, 'koniec', tuple(path[-1].astype(int)), 'długość', round(seg[-1]), 'promień', round(rad, 1))

import json  # noqa: E402
json.dump(DROGI, open(C / 'bomba_lont_drogi.json', 'w'))
