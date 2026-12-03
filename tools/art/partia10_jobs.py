"""Partia 10 (3.12.2026): łańcuszek Zegarka Dziadka na nowo, jedna nitka z karabińczykiem
i poprzeczką, trzy warianty na jednym arkuszu. Nano Banana 2.1.

python3 tools/art/partia10_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia10/jobs.json tools/art/out/partia10
"""
import json
import pathlib

from partia4_jobs import STY, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia10'
OUT.mkdir(parents=True, exist_ok=True)
P5 = str(A / 'out' / 'partia5') + '/'

CHAIN = ('Sprite sheet of three separate game parts in exactly the same hand-painted style, gold colour, line weight '
         'and scale as the pocket watch and the chain in the reference images, strict 3x1 grid, each part centred '
         'in its own tall cell with wide empty space around it, nothing touching, flat front view, no text. Flat '
         'solid pure magenta (#FF00FF) background everywhere; never use magenta or hot pink inside the parts. No '
         'glow, no halo, no light aura, no shadow on the background. '
         'Each part is ONE single strand of a gold pocket watch chain (not forked, not V-shaped), shaped like an '
         'upside-down letter J or a shepherd\'s crook: it starts at the lower left of its cell with an open round '
         'spring-ring clasp (a small thick gold ring with a tiny lever knob, big enough to hook over a watch bow), '
         'rises up and to the right in a smooth arc, curves over at the top, then hangs straight down on the right '
         'side, about 14 links in total, and ends at the bottom with one horizontal gold T-bar hanging from the last '
         'link. Every link is clearly separate and interlocked with its neighbours, alternating face-on and '
         'edge-on, with bold dark-brown outlines. '
         '1) classic oval cable links like the reference chain; '
         '2) slightly flatter, wider curb links; '
         '3) small round belcher links, a little finer.')

jobs = [
    {'id': 'p101_lancuszek', 'aspect': '16:9', 'model': NB,
     'refs': [P5 + 'p52_zegarek_ramka.png', P5 + 'p52_zegarek_czesci.png'], 'prompt': STY + CHAIN},
]
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
