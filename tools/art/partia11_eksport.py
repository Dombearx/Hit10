"""Przenosi wybrane ramki par z partii 11/12 do gry: app/assets/skins/<nazwa>.webp + meta.json.

tools/art/.venv/bin/python -I tools/art/partia11_eksport.py

Meta jak swi_para_ramka: cx, cy = środek między otworami (ułamki szerokości / wysokości), r = promień
otworu (ułamek szerokości), sep = połowa odstępu środków w promieniach, bbox. Kalendarz dostaje też
okna / klapki (jak partia5c_cut.py, ale względem środka między tarczami).
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

A = pathlib.Path(__file__).parent
APP = A.parent.parent / 'app' / 'assets' / 'skins'
sys.path.insert(0, str(A))

WYBOR = {   # cięcie -> nazwa w grze
    ('partia11', 'p111b_punkt_most'): 'pun_para_ramka',
    ('partia11', 'p112a_swinka_krotka'): 'swi_para_ramka',
    ('partia11', 'p113b_herbata_taca'): 'her_para_ramka',
    ('partia11', 'p114a_mech_plyta'): 'mech_para_ramka',
    ('partia11', 'p116a_pozyt_skrzynka'): 'poz_para_ramka',
    ('partia11', 'p118a_kal_tablica'): 'kalc_para_ramka',
}
WYBOR.update({tuple(k.split('/')): v for k, v in json.loads(sys.argv[1]).items()} if len(sys.argv) > 1 else {})


def okna(im, v):
    """Kremowe okienka klapek nad tarczami (partia5c_cut.okna), względem środka pary."""
    a = np.asarray(im.convert('RGBA')).astype(int)
    H, W, _ = a.shape
    cx, cy, r = v['cx'] * W, v['cy'] * H, v['r'] * W
    cream = (a[..., 3] > 200) & (a[..., 0] > 200) & (a[..., 1] > 185) & (a[..., 2] > 140) & (a[..., 0] - a[..., 2] > 22)
    cream[int(cy - r * 1.05):, :] = False
    lab, _ = ndi.label(cream)
    boxes = [s for s in ndi.find_objects(lab) if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) > W * H * .002]
    xs = sorted({(round((s[1].start - cx) / r, 3), round((s[1].stop - cx) / r, 3)) for s in boxes})
    cols = []
    for x0, x1 in xs:
        if cols and abs(cols[-1][0] - x0) < .05:
            cols[-1] = [min(cols[-1][0], x0), max(cols[-1][1], x1)]
        else:
            cols.append([x0, x1])
    top = min(s[0].start for s in boxes)
    bot = max(s[0].stop for s in boxes)
    v['okna'] = cols
    v['klapki'] = [round((top - cy) / r, 3), round(((top + bot) / 2 - cy) / r, 3), round((bot - cy) / r, 3)]


meta = json.load(open(APP / 'meta.json'))
for (partia, src), dst in WYBOR.items():
    cut = A / 'out' / partia / 'cut'
    m = json.load(open(cut / 'meta.json'))[src]
    im = Image.open(cut / f'{src}.png').convert('RGBA')
    im.save(APP / f'{dst}.webp', quality=86, method=6)
    v = {k: m[k] for k in ('cx', 'cy', 'r', 'sep', 'bbox') if k in m}
    if dst.startswith('kalc'):
        okna(im, v)
    meta[dst] = v
    meta['_sizes'][dst] = list(im.size)
    print(dst, v)
json.dump(meta, open(APP / 'meta.json', 'w'), ensure_ascii=False, separators=(',', ':'))
