"""Partia 10: łańcuszek Zegarka Dziadka pocięty na części (3.12.2026), z wariantu 1 arkusza.

- zdz_lan_ogniwo: jeden okres łańcucha (ogniwo z przodu i połówki dwóch ogniw bokiem),
  cięty w połowie ogniw bokiem, więc kafelki układane jeden za drugim wzdłuż krzywej
  łączą się bez szwu; gra kładzie je wzdłuż drogi łańcuszka;
- zdz_lan_klamra: karabińczyk (kółko z dwoma bolcami), bez początku łańcucha;
- zdz_lan_belka: poprzeczka z ostatnim okrągłym ogniwem, u góry połówka ogniwa bokiem.

python3 tools/art/partia10_cut.py   (tools/art/.venv/bin/python)
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import demagenta, key  # noqa: E402

A = pathlib.Path(__file__).parent
SRC = A / 'out' / 'partia10' / 'p101_lancuszek.png'
CUT = A / 'out' / 'partia10' / 'cut'
CUT.mkdir(parents=True, exist_ok=True)
im = Image.open(SRC).convert('RGB')

# Prosty pionowy odcinek po prawej: środek x = 353, połowy ogniw bokiem co 68,57 px.
X0, PERIOD, Y0 = 353, 68.57, 235
TW = 56
SC = 4  # powiększenie przed kluczowaniem: gładsze krawędzie po obrocie w grze


def keyed(box):
    big = im.crop(box).resize(((box[2] - box[0]) * SC, (box[3] - box[1]) * SC), Image.LANCZOS)
    return demagenta(key(big, tol=70, holes=1))


meta = {}
# kafelek: trochę zapasu w pionie, potem dokładnie jeden okres
t = keyed((X0 - TW // 2, Y0 - 4, X0 + TW // 2, Y0 + 74))
top = 4 * SC
t = t.crop((0, top, t.width, top + round(PERIOD * SC)))
t.save(CUT / 'zdz_lan_ogniwo.png')
meta['zdz_lan_ogniwo'] = {'period_px': PERIOD, 'width_px': TW}

# karabińczyk: kółko i dwa bolce, bez wychodzącego w prawo w dół ogniwa
k = keyed((10, 430, 140, 560))
a = np.asarray(k).copy()
h, w = a.shape[:2]
yy, xx = np.mgrid[0:h, 0:w] / SC
cx, cy = 73.75 - 10, 505 - 430
keep = ((xx - cx) ** 2 + (yy - cy) ** 2 <= 46.5 ** 2)
for bx, by in [(60 - 10, 454 - 430), (34 - 10, 542 - 430)]:
    keep |= (xx - bx) ** 2 + (yy - by) ** 2 <= 13 ** 2
a[..., 3] = np.where(keep, a[..., 3], 0)
k = Image.fromarray(a)
bb = k.getbbox()
k = k.crop(bb)
k.save(CUT / 'zdz_lan_klamra.png')
# środek kółka w ułamkach wycinka (do zaczepienia o ucho zegarka)
meta['zdz_lan_klamra'] = {'c': [round((cx * SC - bb[0]) / k.width, 4), round((cy * SC - bb[1]) / k.height, 4)],
                          'r_out': round(45 * SC / k.width, 4)}

# poprzeczka: od połowy ogniwa bokiem (ten sam szew co kafelki) w dół
y_seam = Y0 + 6 * PERIOD
b = keyed((X0 - 95, int(y_seam), X0 + 95, 745))
bb = b.getbbox()
b = b.crop((bb[0], 0, bb[2], bb[3]))
b.save(CUT / 'zdz_lan_belka.png')
meta['zdz_lan_belka'] = {'top_x': round((95 * SC - bb[0]) / b.width, 4)}

json.dump(meta, open(CUT / 'meta.json', 'w'), indent=1)
for n in meta:
    print(n, Image.open(CUT / f'{n}.png').size, meta[n])
