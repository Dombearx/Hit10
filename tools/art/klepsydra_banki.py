"""Mapa wnętrza baniek Klepsydry do fizyki piasku na planszy (tools/grafika/skiny5.js).

tools/art/.venv/bin/python -I tools/art/klepsydra_banki.py -> out/partia5/cut/kle_banki.json
Siatka w układzie ramki (promienie tarczy od jej środka): d = odległość od ściany w komórkach
(0 = ściana albo poza bańką), wylot = środek szyjki każdej bańki (tędy piasek przechodzi do drugiej).
"""
import json
import pathlib

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

C = pathlib.Path(__file__).parent / 'out' / 'partia5' / 'cut'
m = json.load(open(C / 'meta.json'))['kle_ramka']
im = np.asarray(Image.open(C / 'kle_ramka.png').convert('RGBA'))
H, W, _ = im.shape
cx, cy, r = m['cx'] * W, m['cy'] * H, m['r'] * W
CELL = .025                                   # komórka siatki w promieniach tarczy
X0, X1, Y0, Y1 = -1.6, 1.6, -3.2, 3.2
nx, ny = int((X1 - X0) / CELL), int((Y1 - Y0) / CELL)
gx = cx + (X0 + (np.arange(nx) + .5) * CELL) * r
gy = cy + (Y0 + (np.arange(ny) + .5) * CELL) * r
GX, GY = np.meshgrid(gx, gy)
inside = (GX >= 0) & (GX < W) & (GY >= 0) & (GY < H)
a = np.zeros((ny, nx))
a[inside] = im[GY[inside].astype(int), GX[inside].astype(int), 3]
# wnętrze bańki wiersz po wierszu: od osi na boki aż do ciemnego konturu szkła (białe odblaski
# szkła są półprzezroczyste i ich nie liczymy jako ściany); pionowo od osi aż do metalu
rgb = np.zeros((ny, nx, 3))
rgb[inside] = im[GY[inside].astype(int), GX[inside].astype(int), :3]
wall = a > 120   # szkło przy brzegu ma alfę ok. 150, odblaski w środku do ok. 100
banka = np.zeros((ny, nx), bool)
x_mid = int((0 - X0) / CELL)
# Prawy brzeg szkła ma miejscami słabszą alfę i skan uciekał do słupka, więc bierzemy lewą połowę
# górnej bańki i odbijamy ją w poziomie i w pionie (ramka jest symetryczna).
row = int((-2.2 - Y0) / CELL)
rows = []
for step in (-1, 1):
    k = row if step < 0 else row + 1
    while 0 <= k < ny and not wall[k, x_mid]:
        L = x_mid
        while L > 0 and not wall[k, L - 1]:
            L -= 1
        rows.append((k, x_mid - L))
        k += step
for k, half in rows:
    banka[k, x_mid - half:x_mid + half] = True
    banka[ny - 1 - k, x_mid - half:x_mid + half] = True
# lejek przy szyjce: płaskie dno bańki trzymało piasek (tarcie), więc ścinamy je skosem SKOS
# (dno bańki i tak jest częściowo za skrzydełkami ramki)
SKOS, SZYJKA = .72, .07
ys_c = Y0 + (np.arange(ny) + .5) * CELL
xs_c = X0 + (np.arange(nx) + .5) * CELL
YY, XX = np.meshgrid(ys_c, xs_c, indexing='ij')
neck = YY[banka & (YY < 0)].max()
banka &= ~((YY < 0) & (YY > neck - SKOS * np.maximum(0, np.abs(XX) - SZYJKA)))
banka &= ~((YY > 0) & (YY < -neck + SKOS * np.maximum(0, np.abs(XX) - SZYJKA)))
d = ndi.distance_transform_edt(banka)
out = {'cell': CELL, 'x0': X0, 'y0': Y0, 'nx': nx, 'ny': ny,
       'd': ''.join(chr(48 + min(70, int(v * 2))) for v in d.ravel())}   # pół komórki, znak od '0'
# wylot: najniższy punkt górnej bańki i najwyższy dolnej, w osi
ys, xs = np.nonzero(banka)
yy = Y0 + (ys + .5) * CELL
xx = X0 + (xs + .5) * CELL
top = yy < 0
out['wylotA'] = [0, round(float(yy[top & (abs(xx) < .1)].max()), 3)]
out['wylotB'] = [0, round(float(yy[~top & (abs(xx) < .1)].min()), 3)]
out['poleA'] = round(float(top.sum() * CELL * CELL), 3)
json.dump(out, open(C / 'kle_banki.json', 'w'))
print(nx, ny, out['wylotA'], out['wylotB'], 'pole bańki', out['poleA'], 'max d', d.max())
