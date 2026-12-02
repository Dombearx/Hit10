"""Tnie portrety z partii 2 (arkusze 2x2) na pojedyncze PNG z przezroczystością.

tools/art/.venv/bin/python -I tools/art/partia2_cut.py -> out/partia2/cut/portret_<postać>_<mina>.png
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402
from scipy import ndimage as ndi  # noqa: E402
from key_bg import bbox_crop, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia2'
C = D / 'cut'
C.mkdir(exist_ok=True)


def close_bottom(im):
    # popiersie jest ucięte prostą linią u dołu, a fartuch Babci ma kolor papieru i nie ma tam
    # konturu: domykamy dół między skrajnymi pikselami postaci i wypełniamy środek
    a = np.asarray(im).copy()
    m = a[..., 3] > 20
    rows = np.nonzero(m.any(1))[0]
    yb = rows[-1]
    band = m[yb - 12:yb + 1]
    xs = np.nonzero(band.any(0))[0]
    mm = m.copy()
    mm[yb - 2:yb + 1, xs[0]:xs[-1] + 1] = True
    fill = ndi.binary_fill_holes(mm) & ~mm   # sam pasek domknięcia zostaje przezroczysty (bez jasnej kreski u dołu)
    a[fill, 3] = 255
    return Image.fromarray(a, 'RGBA')


# z której wersji arkusza brać każdą minę (edycje czasem psują sąsiednie miny)
ZRODLO = {('dziadek', m): 'v3' for m in ['spokojny', 'ziewa', 'szept', 'zdumiony']}   # v3: bez brody, jak w interfejsie
ZRODLO[('chronos', 'wzruszony')] = 'v3'   # v3 zepsuła obrażonego, więc tylko ta jedna mina
MINY = {
    'dziadek': ['spokojny', 'ziewa', 'szept', 'zdumiony'],
    'babcia': ['ciepla', 'wie_swoje', 'tesknota', 'smiech'],
    'chronos': ['surowy', 'obrazony', 'zaskoczony', 'wzruszony'],
}
for kto, miny in MINY.items():
    for i, m in enumerate(miny):
        img = Image.open(D / f'p22_miny_{kto}_{ZRODLO.get((kto, m), "v2")}.png').convert('RGB')
        w, h = img.size
        x, y = i % 2, i // 2
        cell = img.crop((x * w // 2, y * h // 2, (x + 1) * w // 2, (y + 1) * h // 2))
        # papier z fakturą, nie płaskie tło: większa tolerancja; bez wycinania dziur, bo fartuch Babci ma kolor papieru
        bbox_crop(close_bottom(drop_strays(key(cell, tol=30))), pad=6).save(C / f'portret_{kto}_{m}.png')
print('ok')
