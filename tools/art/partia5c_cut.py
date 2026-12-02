"""Tnie partię 5c: ramki Kalendarza z klapkami (dworcowa kalc_ramka, biurkowa kald_ramka z osobnym
dzwonkiem kald_dzwonek) i mierzy okienka klapek wszystkich wersji z klapkami (też kalb_ramka).

tools/art/.venv/bin/python -I tools/art/partia5c_cut.py -> out/partia5/cut, dopisuje do meta.json:
okna = [[x od, x do] w promieniach tarczy, ...], klapki = [góra, zawias, dół] (y w promieniach),
dzwonek = [x, y] środek podstawy dzwonka w promieniach.
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import partia5b_cut as P  # noqa: E402  (bezel, meta; przy imporcie odtwarza też cięcie partii 5b)

C = P.C
meta = P.meta
P.bezel('p57c_kalendarz_dworzec_ramka', 'kalc_ramka')
P.bezel('p57c_kalendarz_biurko_ramka', 'kald_ramka')


def okna(n):
    """Kremowe karty klapek nad tarczą: trzy okienka, górne i dolne połówki."""
    v = meta[n]
    im = np.asarray(Image.open(C / f'{n}.png').convert('RGBA')).astype(int)
    H, W, _ = im.shape
    cx, cy, r = v['cx'] * W, v['cy'] * H, v['r'] * W
    cream = (im[..., 3] > 200) & (im[..., 0] > 200) & (im[..., 1] > 185) & (im[..., 2] > 140) & (im[..., 0] - im[..., 2] > 22)   # bez chromu
    cream[int(cy - r * 1.05):, :] = False
    lab, _ = ndi.label(cream)
    boxes = [s for s in ndi.find_objects(lab) if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) > W * H * .002]
    xs = sorted({(round((s[1].start - cx) / r, 3), round((s[1].stop - cx) / r, 3)) for s in boxes})
    cols = []
    for x0, x1 in xs:   # połówki tego samego okienka mają prawie te same x
        if cols and abs(cols[-1][0] - x0) < .05:
            cols[-1] = [min(cols[-1][0], x0), max(cols[-1][1], x1)]
        else:
            cols.append([x0, x1])
    top = min(s[0].start for s in boxes)
    bot = max(s[0].stop for s in boxes)
    v['okna'] = cols
    v['klapki'] = [round((top - cy) / r, 3), round(((top + bot) / 2 - cy) / r, 3), round((bot - cy) / r, 3)]
    print(n, v['okna'], v['klapki'])


def dzwonek(n, out):
    """Dzwonek nad drewnem jako osobny obrazek (kołysze się w kodzie); z ramki wymazany."""
    v = meta[n]
    img = Image.open(C / f'{n}.png').convert('RGBA')
    a = np.asarray(img).copy()
    H, W, _ = a.shape
    rows = (a[..., 3] > 128).sum(1)
    y_box = int(np.argmax(rows > W * .5))          # pierwszy wiersz skrzynki z klapkami
    # tylko największy kawałek nad skrzynką (sam dzwonek); cienkie resztki konturu zostają w ramce
    lab, k = ndi.label(a[:y_box, :, 3] > 40)
    big = lab == (np.argmax(ndi.sum(np.ones_like(lab), lab, range(1, k + 1))) + 1)
    big = ndi.binary_dilation(big, iterations=2) & (a[:y_box, :, 3] > 0)
    big[:, big.sum(0) < 8] = False   # kolumny z samą cienką linią (górny kontur drewna) odpadają
    bell = np.zeros_like(a[:y_box])
    bell[big] = a[:y_box][big]
    Image.fromarray(bell).crop(Image.fromarray(bell).getbbox()).save(C / f'{out}.png')
    ys, xs = np.nonzero(bell[..., 3] > 128)
    cx, cy, r = v['cx'] * W, v['cy'] * H, v['r'] * W
    v['dzwonek'] = [round(float(xs.mean() - cx) / r, 3), round(float(ys.max() - cy) / r, 3), round(float(ys.max() - ys.min()) / r, 3)]   # x, dół, wysokość
    a[:y_box][big] = 0
    Image.fromarray(a).save(C / f'{n}.png')
    print(out, v['dzwonek'])


dzwonek('kald_ramka', 'kald_dzwonek')
for n in ['kalb_ramka', 'kalc_ramka', 'kald_ramka']:
    okna(n)
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
