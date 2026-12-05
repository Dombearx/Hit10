"""Tnie arkusz skórzanej klapki Zegarka (partia 12): przód, środek, bok -> app/assets/skins/zdz_klapka_*.webp.

tools/art/.venv/bin/python -I tools/art/partia12_klapka.py
Okienko w klapce (magenta) staje się przezroczyste, więc przez zamkniętą klapkę widać tarczę.
"""
import json
import pathlib
import sys

from PIL import Image

A = pathlib.Path(__file__).parent
sys.path.insert(0, str(A))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

APP = A.parent.parent / 'app' / 'assets' / 'skins'
src = Image.open(A / 'out' / 'partia12' / 'p124b_zegarek_klapka.png').convert('RGB')
w, h = src.size
meta = json.load(open(APP / 'meta.json'))
for i, n in enumerate(['zdz_klapka_przod', 'zdz_klapka_srodek', 'zdz_klapka_bok']):
    cell = src.crop((i * w // 3, 0, (i + 1) * w // 3, h))
    im = bbox_crop(drop_strays(demagenta(key(cell, tol=70, holes=1))))
    im.save(APP / f'{n}.webp', quality=86, method=6)
    meta['_sizes'][n] = list(im.size)
    print(n, im.size)
json.dump(meta, open(APP / 'meta.json', 'w'), ensure_ascii=False, separators=(',', ':'))
