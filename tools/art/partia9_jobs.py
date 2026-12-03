"""Partia 9 (2.12.2026): dedykowane skiny na dwa zegary (świnka, ołtarz) i lonty w kształcie Y do bomby. Nano Banana 2.1.

python3 tools/art/partia9_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia9/jobs.json tools/art/out/partia9
"""
import json
import pathlib

from partia4_jobs import STY, PARTS, P1, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia9'
OUT.mkdir(parents=True, exist_ok=True)
P4 = str(A / 'out' / 'partia4') + '/'
P5 = str(A / 'out' / 'partia5') + '/'

TWO = ('Front view game skin for a mobile game with TWO stopwatch dials side by side, same art style, scale and '
       'line weight as the reference. The object is wide and low and fills about 90% of the image width. It has '
       'exactly two identical perfectly circular openings of the same size, side by side at the same height, with '
       'a gap between them about one third of their diameter. Both openings are flat solid pure magenta (#FF00FF), '
       'no texture, no numbers, no hands, no text. The background around the object is also flat solid pure '
       'magenta (#FF00FF). Never use magenta or hot pink in the object itself. No glow, no halo. ')

jobs = [
    {'id': 'p91_swinka_dwa', 'aspect': '16:9', 'refs': [P5 + 'p53_swinka_ramka_v2.png'], 'prompt': STY + TWO +
     'The object is one big fat glossy pink ceramic piggy bank lying on its side, seen from the side: snout and '
     'a smiling eye on the far left, a curly tail on the far right, four short stubby legs underneath, a round '
     'chubby belly. The two round openings are like portholes in its long body, each with a thick ceramic rim. '
     'Above each opening, on the pig\'s back, there is its own gold-edged coin slot. Same pig character, colours '
     'and shading as the reference piggy bank, just much longer and fatter.'},
    {'id': 'p92_oltarz_dwa', 'aspect': '16:9', 'refs': [P4 + 'p43_oltarz_ramka.png'], 'prompt': STY + TWO +
     'The object is Grandpa\'s homemade altar from his garage, the same as the reference but made for two dials: '
     'one long low workbench slab of dark weathered wooden planks with faint white chalk marks; the two round '
     'openings are set into the slab, each surrounded by one simple chalk circle (no stars, no pentagrams, no '
     'symbols). Six small empty brass candle saucers sit on the slab: one at the outer left, one at the outer '
     'right, two in the middle between the openings (one above the other), one above each opening (the candles '
     'themselves are NOT drawn). A tiny slice of cheesecake on a little plate sits on the slab in the middle at '
     'the bottom, between the two openings.'},
    {'id': 'p93_bomba_lonty', 'aspect': '3:2', 'refs': [P1 + 'p17_bomba_czesci.png', P1 + 'p17_bomba_ramka.png'],
     'prompt': STY + PARTS.replace('front view', 'flat view') +
     'six different cartoon bomb fuses, each one forked like a letter Y lying sideways: a single short rope stem in '
     'the middle top that splits into two longer branches, one curving down to the lower left and one curving '
     'down to the lower right, branch ends cut clean and unlit; all made of the same twisted hemp rope as the '
     'reference fuses. '
     '1) smooth gentle curves; '
     '2) wiggly snake-like branches; '
     '3) branches with one small loop each; '
     '4) a fat knot where the branches split; '
     '5) a small dark iron ring clamp where the branches split; '
     '6) a thinner braided cord, long, almost straight branches.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
