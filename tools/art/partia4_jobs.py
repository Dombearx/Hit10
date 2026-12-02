"""Partia 4 (docs/20): skiny rzadkie, Nano Banana 2.1. Opisy i wybory: tools/grafika/dane_skiny.js, opinie.json (skin:*).

python3 tools/art/partia4_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia4/jobs.json tools/art/out/partia4
Twarz tarczy i tło są magentowe (wycinanie po kolorze); efekty (błysk, migotanie, kołysanie) robi kod.
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia4'
OUT.mkdir(parents=True, exist_ok=True)
P1 = str(A / 'out' / 'partia1') + '/'
P3 = str(A / 'out' / 'partia3') + '/'
NB = 'google/gemini-nano-banana-2.1'
REFS = [P1 + 'p15_porcelana.png', P1 + 'p18_szachy_ramka.png']   # przyjęte ramki z partii 1

STY = ('Hand-painted 2D game art, bold dark-brown linework with varied line weight, '
       'painterly cel shading with visible soft brush strokes, chunky proportions, '
       'warm palette, polished premium mobile game look. ')
BEZEL = ('Front view, perfectly circular stopwatch dial skin for a mobile game, centred, filling about 75% of a '
         'square image, same art style, scale and line weight as the reference dials. The whole large inner face '
         'area is one flat solid pure magenta colour (#FF00FF), no texture, no numbers, no hands, no text. The '
         'background around the dial is also flat solid pure magenta (#FF00FF). Never use magenta or hot pink in '
         'the bezel itself. No glow, no halo. ')
PARTS = ('Sprite sheet of separate game animation parts in exactly the same hand-painted style as the reference '
         'image, strict 3x2 grid, each part centred in its own cell with wide empty space around it, nothing '
         'touching, front view, no text. Flat solid pure magenta (#FF00FF) background everywhere; never use '
         'magenta or hot pink inside the parts. No glow, no halo, no light aura. The six parts: ')

jobs = [
    {'id': 'p41_mosiadz', 'refs': REFS, 'prompt': STY + BEZEL +
     'The bezel is polished antique brass like an old town-hall door handle and old clock fittings: a thick rounded '
     'brass ring with a row of small round rivets, delicate engraved scrollwork, warm highlights and darker worn '
     'patina in the recesses; a brass crown and two pushers on top like a stopwatch.'},
    {'id': 'p42_pozytywka_ramka', 'refs': REFS, 'prompt': STY + BEZEL +
     'The bezel is a wind-up music box: a ring of rose-lacquered wood with thin gold inlay lines and tiny painted '
     'gold flowers; at the bottom of the ring a small window shows a brass music comb and a pinned brass cylinder; '
     'on the right side of the ring a small round brass socket for a winding key (do not draw the key).'},
    {'id': 'p42_pozytywka_czesci', 'refs': [P1 + 'p17_bomba_czesci.png'], 'prompt': STY + PARTS +
     '1) a brass butterfly-shaped music box winding key seen from the side; '
     '2) a single gold music note; '
     '3) a gold double eighth note; '
     '4) a gold quarter note tilted the other way; '
     '5) a sour wrong note: a crooked bent music note, dull grey-green, with a small crack; '
     '6) three small gold four-point sparkles.'},
    {'id': 'p43_oltarz_ramka', 'refs': REFS + [P3 + 'p37_sezony_v2.png'], 'prompt': STY + BEZEL +
     'The bezel is Grandpa\'s homemade altar from his garage, matching the small altar icon in the last reference '
     'image: a ring of dark weathered wooden planks like a workbench, faint white chalk marks and one simple chalk '
     'line running around the ring (no stars, no pentagrams, no symbols), four small brass candle saucers sitting on '
     'the ring at the top, right, bottom and left (the candles themselves are NOT drawn), and a tiny slice of '
     'cheesecake on a little plate painted on the ring at the bottom right.'},
    {'id': 'p43_oltarz_czesci', 'refs': [P3 + 'p37_sezony_v2.png', P1 + 'p17_bomba_czesci.png'], 'prompt': STY + PARTS +
     '1) a short white wax candle with a small calm flame, standing upright; '
     '2) the same candle blown out, a thin grey smoke curl rising from the black wick; '
     '3) a small candle flame alone, orange and yellow; '
     '4) a tall flared candle flame alone, shooting upward; '
     '5) a small soft wisp of grey smoke; '
     '6) a small white chalk sparkle mark, like a chalk-drawn star burst.'},
    {'id': 'p44_bukiet_ramka', 'refs': REFS, 'prompt': STY + BEZEL +
     'The bezel is a round garland bouquet from 1974: woven leaves and small painted flowers in retro 1970s colours '
     '(mustard yellow, brick red, cream, teal-green leaves) all around the ring, tied with a cream ribbon bow at the '
     'bottom; three empty leafy spots at the upper left, upper right and left side where bigger flowers will sit '
     '(leave those spots as plain leaves).'},
    {'id': 'p44_bukiet_czesci', 'refs': [P1 + 'p17_bomba_czesci.png'], 'prompt': STY + PARTS +
     '1) a brick-red tulip on a short stem with one leaf; '
     '2) a closed red rose bud on a short stem; '
     '3) a cream-white daisy with a mustard centre on a short stem; '
     '4) a big fully opened red rose head, bloomed; '
     '5) a single falling red rose petal, curled; '
     '6) a single falling cream daisy petal.'},
]
for j in jobs:
    j.update(model=NB, aspect='1:1' if 'ramka' in j['id'] or j['id'] == 'p41_mosiadz' else '3:2')
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
json.dump(jobs[:4], open(OUT / 'jobs_1.json', 'w'), indent=1, ensure_ascii=False)
json.dump(jobs[4:], open(OUT / 'jobs_2.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
