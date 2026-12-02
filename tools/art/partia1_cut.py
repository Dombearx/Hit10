"""Tnie wyniki partii 1 na pojedyncze PNG z przezroczystością.

tools/art/.venv/bin/python -I tools/art/partia1_cut.py
-> out/partia1/cut/*.png + meta.json (środek i promień magentowej tarczy)
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia1'
C = D / 'cut'
C.mkdir(exist_ok=True)
meta = {}


def magenta_mask(img):
    a = np.asarray(img.convert('RGB')).astype(np.int16)
    return (a[..., 0] > 170) & (a[..., 2] > 170) & (a[..., 1] < 120)


def bezel(name, out, all_windows=False):
    img = Image.open(D / f'{name}.png').convert('RGB')
    im = key(img, tol=28, magenta=True)
    m = magenta_mask(img)
    lab, n = ndi.label(m)
    sizes = ndi.sum(m, lab, range(1, n + 1))
    face = lab == (np.argmax(sizes) + 1)
    face = ndi.binary_fill_holes(face)
    a = np.asarray(im).copy()
    if all_windows:
        # okienka mechanizmu: każda większa magentowa plama staje się przezroczysta
        for i, s in enumerate(sizes, 1):
            if s > 150:
                a[ndi.binary_dilation(lab == i, iterations=2), 3] = 0
    im = Image.fromarray(a, 'RGBA')
    ys, xs = np.nonzero(face)
    cx, cy = xs.mean(), ys.mean()
    r = np.sqrt(face.sum() / np.pi)
    w, h = im.size
    im.save(C / f'{out}.png')
    x0, y0, x1, y1 = im.getbbox()
    meta[out] = {'cx': round(float(cx) / w, 4), 'cy': round(float(cy) / h, 4), 'r': round(float(r) / w, 4),
                 'bbox': [round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)]}


# dziury w środku tylko tam, gdzie szare tło jest naprawdę dziurą (chmura i szkło też są szare)
HOLES = {'ico_precision': 4, 'ico_inflation': 4, 'ico_insomnia': 2, 'ico_zloty_zegarek': 2, 'ico_sprezyny': 1,
         'bomba_lont1': 2, 'bomba_lont2': 2, 'bomba_lont3': 2,
         'mech_kolo_duze': 4, 'mech_kolo_male': 4, 'mech_kolo_stal': 4, 'mech_balans': 4, 'mech_wychwyt': 4}   # wartość = otwarcie (usuwa cienkie smugi połysku)
HALO = {'krol_zloty': 5, 'bomba_iskra': 5}   # poświata ma być w kodzie, nie w obrazku


def sheet(name, cols, rows, outs):
    img = Image.open(D / f'{name}.png').convert('RGB')
    w, h = img.size
    for i, o in enumerate(outs):
        if not o:
            continue
        x, y = i % cols, i // cols
        cell = img.crop((x * w // cols, y * h // rows, (x + 1) * w // cols, (y + 1) * h // rows))
        im = key(cell, tol=24, holes=HOLES.get(o, 0), halo=HALO.get(o, 0))
        im = drop_strays(im)
        if o in MAIN_ONLY:
            im = main_only(im)
        im = bbox_crop(im, pad=6)
        im.save(C / f'{o}.png')


MAIN_ONLY = {'skoczek_skacze'}   # cień pod skaczącym skoczkiem skakał razem z nim


def main_only(im):
    a = np.asarray(im).copy()
    m = a[..., 3] > 20
    lab, n = ndi.label(ndi.binary_dilation(m, iterations=2))
    if n > 1:
        sizes = ndi.sum(m, lab, range(1, n + 1))
        a[lab != np.argmax(sizes) + 1, 3] = 0
    return Image.fromarray(a, 'RGBA')


bezel('p15_porcelana', 'porcelana_ramka')
bezel('p16_mechanizm_ramka', 'mechanizm_ramka', all_windows=True)
bezel('p17_bomba_ramka', 'bomba_ramka')
bezel('p18_szachy_ramka', 'szachy_ramka')
sheet('p16_mechanizm_czesci', 3, 2, ['mech_kolo_duze', 'mech_kolo_male', 'mech_kolo_stal', 'mech_balans', 'mech_wychwyt', 'mech_rubin'])
sheet('p17_bomba_czesci', 3, 2, ['bomba_lont1', 'bomba_lont2', 'bomba_lont3', 'bomba_iskra', 'bomba_sadza', 'bomba_dym'])
sheet('p18_szachy_miny_v2', 3, 2, ['skoczek_patrzy', 'skoczek_skacze', 'skoczek_wstyd', 'krol_spokoj', 'krol_zadowolony', 'krol_chwieje'])
sheet('p18_szachy_figury', 3, 2, ['fig_pionek', 'fig_goniec', 'fig_wieza', 'fig_hetman', 'krol_zloty', 'krol_mat'])
sheet('p11_postacie', 3, 1, ['post_dziadek_v1', 'post_babcia_v1', 'post_chronos_v1'])
sheet('p11_postacie_v2', 3, 1, ['post_dziadek', 'post_babcia', 'post_chronos'])   # jeden ołówek, surowszy Chronos
ikony = {
    'p12_ikony_gra': ['tiki', 'sprezyny', 'okruchy', 'chronony', 'zloty_zegarek', 'perfekt', 'mnoznik', 'rowne_500', 'tarcza'],
    'p13_ikony_petle': ['precision', 'inflation', 'blindfold', 'insomnia', 'noGold', 'shortFuse', 'unlockChronos', 'echo', 'bulletTime'],
    'p14_ikony_ukryte': ['h_impatient', 'h_nap', 'h_almost', 'h_punctual', 'h_tenth', 'h_fullCollection', 'h_museum', 'h_boiledEgg', 'h_midnight'],
}
for n, outs in ikony.items():
    sheet(n, 3, 3, ['ico_' + o for o in outs])
json.dump(meta, open(C / 'meta.json', 'w'), indent=1)
print(meta)
