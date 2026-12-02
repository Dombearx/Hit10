"""Partia 5c (docs/20): Kalendarz z klapkami, dwie nowe ramki do wyboru (uwagi z planszy 2.12).
1: dworcowy zegar z klapkami, 3: biurkowy kalendarz z klapkami i dzwonkiem. Karty klapek z kalb_*.

python3 tools/art/partia5c_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia5/jobs_5c.json tools/art/out/partia5
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from partia5_jobs import STY, BEZEL, REFS, NB, OUT  # noqa: E402

P5 = str(OUT) + '/'
FLAPS = ('A rectangular split-flap display with three windows side by side: two narrow windows on the left for the day '
         'number and one wider window on the right for the month. Inside every window one blank cream flap card split '
         'horizontally by a thin dark hinge line in the middle; the cards are completely blank, NO numbers, NO letters. ')
jobs = [
    {'id': 'p57c_kalendarz_dworzec_ramka', 'aspect': '3:4', 'refs': REFS + [P5 + 'p57b_kalendarz_klapki_ramka.png'], 'prompt': STY + BEZEL +
     'The skin fills about 85% of the image height. A vintage railway station clock: the round dial sits in a heavy '
     'round charcoal-black enamel case with a polished chrome bezel ring and chrome rivets. Above the dial, joined to the '
     'case, a charcoal-black station split-flap display box with chrome edges. ' + FLAPS +
     'The whole clock hangs from a short ornate wrought-iron wall bracket on top, painted dark green with a little curl. '
     'Industrial, sturdy, 1950s European railway station look.'},
    {'id': 'p57c_kalendarz_biurko_ramka', 'aspect': '3:4', 'refs': REFS + [P5 + 'p57b_kalendarz_klapki_ramka.png'], 'prompt': STY + BEZEL +
     'The skin fills about 85% of the image height. An old desk calendar clock made of warm polished walnut wood with '
     'brass details: the round dial sits in a round walnut frame with a thin brass ring, standing on a small wooden base '
     'with brass feet. Above the dial, built into the wood, a brass-framed flip calendar. ' + FLAPS +
     'On the very top a small shiny brass desk bell (a round dome bell on a short post), drawn separately with a little '
     'gap above the wood so it can wobble. Cosy grandparents\' study look.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs_5c.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
