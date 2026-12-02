"""Wersje końcowe scen: lekkie przybliżenie na miejsce akcji (pokój ten sam, postacie większe na telefonie),
potem post_grain.py (wspólna paleta, ziarno, 1280×720). tools/art/.venv/bin/python -I tools/art/partia7_final.py
KADR: (x0, y0, szerokość) w ułamkach obrazka, wysokość wynika z 16:9.
"""
import pathlib
import subprocess
import sys

from PIL import Image

A = pathlib.Path(__file__).parent
D = A / 'out' / 'partia7'
(D / 'final').mkdir(exist_ok=True)
KADR = {'prolog': (.15, .1, .85), 'rozdzial1': (.2, .1, .8), 'rozdzial2': (0, .12, .8), 'rozdzial3': (.2, .1, .8),
        'rozdzial4': (.05, .1, .8), 'rozdzial5': (0, 0, 1), 'rozdzial6': (.1, .1, .8), 'rozdzial7': (.15, .1, .85)}
for k, (x0, y0, w) in KADR.items():
    im = Image.open(D / f'p7_{k}.png').convert('RGB')
    W, H = im.size
    cw, ch = W * w, W * w * 9 / 16
    y0 = min(y0 * H, H - ch)
    tmp = D / 'final' / f'_{k}.png'
    im.crop((round(x0 * W), round(y0), round(x0 * W + cw), round(y0 + ch))).save(tmp)
    subprocess.run([sys.executable, '-I', str(A / 'post_grain.py'), str(tmp), str(D / 'final' / f'{k}.png')], check=True)
    tmp.unlink()
    print(k)
