"""Partia 8 (2.12.2026): super Drewniak, nadal zwykła tarcza, ale malowana jak reszta. Nano Banana 2.1.

python3 tools/art/partia8_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia8/jobs.json tools/art/out/partia8
"""
import json
import pathlib

from partia4_jobs import STY, BEZEL, PARTS, P1, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia8'
OUT.mkdir(parents=True, exist_ok=True)
P4 = str(A / 'out' / 'partia4') + '/'
REFS = [P1 + 'p15_porcelana.png', P4 + 'p41_mosiadz.png']

jobs = [
    {'id': 'p81_drewniak_ramka', 'refs': REFS, 'prompt': STY + BEZEL +
     'The bezel is a cosy hand-carved wooden stopwatch: a thick rounded ring of warm honey-coloured oak with clearly '
     'visible wood grain and a couple of knots, a shallow carved groove running around it, small carved oak leaves '
     'and two acorns carved in relief at the bottom of the ring; a chunky wooden crown with a small brass cap and two '
     'short wooden pushers on top like a stopwatch. Simple, friendly, a little rustic, like a toy made by grandpa.'},
    {'id': 'p82_drewniak_czesci', 'refs': [P1 + 'p17_bomba_czesci.png', P4 + 'p41_mosiadz.png'], 'prompt': STY + PARTS +
     '1) a small cute red-capped woodpecker perched, side view facing left, calm; '
     '2) the same woodpecker leaning forward pecking, beak straight out to the left; '
     '3) a single curled light wood shaving; '
     '4) a small brown acorn with its cap; '
     '5) a single green oak leaf; '
     '6) a small puff of light sawdust.'},
]
for j in jobs:
    j.update(model=NB, aspect='1:1' if 'ramka' in j['id'] else '3:2')
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
