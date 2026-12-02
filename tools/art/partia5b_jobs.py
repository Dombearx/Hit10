"""Partia 5b (docs/20): uwagi z planszy 2.12. Kalendarz od nowa w dwóch wersjach (A kartka, B klapki)
i scyzoryk z narzędziami wygiętymi po łuku ramki. Nano Banana 2.1, styl i zasady jak partia5_jobs.py.

python3 tools/art/partia5b_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia5/jobs_5b.json tools/art/out/partia5
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from partia5_jobs import STY, BEZEL, PARTS, REFS, PREF, NB, OUT  # noqa: E402

P5 = str(OUT) + '/'
jobs = [
    # Kalendarz A: cała skórka to kartka zrywanego kalendarza, tarcza na środku kartki
    {'id': 'p57a_kalendarz_kartka_ramka', 'aspect': '3:4', 'refs': REFS, 'prompt': STY + BEZEL +
     'The skin fills about 85% of the image height. The skin is a big tear-off wall calendar: a thick block of cream '
     'paper pages, slightly taller than wide, hanging from a small brass nail at the top. Across the top a wide brick-red '
     'header band with a slim paper binding and a few tiny torn paper stubs along it; the header band is empty, NO text, '
     'NO numbers, NO letters. The round dial is set into the middle of the top page, in the lower two thirds of the page, '
     'with a thin printed red circle around it. At the bottom and right edges the stacked page edges are visible. '
     'The top page is blank apart from the dial: no grid, no text, no numbers.'},
    {'id': 'p57a_kalendarz_kartka_czesci', 'aspect': '3:2', 'refs': [P5 + 'p57_kalendarz_czesci.png'] + PREF, 'prompt': STY + PARTS +
     '1) a large folded-down bottom-right corner of a cream calendar page, a big dog-ear triangle showing the slightly '
     'darker back side with a soft shadow; 2) a whole cream calendar page torn off and flying, gently curved like a sail, '
     'with a big round hole in its lower middle (the hole is magenta), blank; 3) the same torn page more curled and '
     'twisted in the air, blank; 4) a narrow horizontal strip of small torn paper stubs, as left along a calendar binding; '
     '5) a calendar page crumpled into a small ball; 6) a small gold four-point sparkle star, solid painted.'},
    # Kalendarz B: klapki jak w starym zegarze z klapkami, liczby rysuje kod
    {'id': 'p57b_kalendarz_klapki_ramka', 'aspect': '3:4', 'refs': REFS, 'prompt': STY + BEZEL +
     'The skin fills about 85% of the image height. A round dial in a chunky retro 1960s desk clock body of cream '
     'enamel with polished brass trim. On top of the round body, attached to it, a wide rectangular brass-framed split-flap '
     'display housing with three dark charcoal windows side by side: two narrow windows on the left for the day number and '
     'one wider window on the right for the month. Inside every window one blank cream flap card split horizontally by a '
     'thin dark hinge line in the middle; the cards are completely blank, NO numbers, NO letters. Two short brass feet at '
     'the bottom of the clock body.'},
    {'id': 'p57b_kalendarz_klapki_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     '1) the upper half of a blank cream split-flap card: a rectangle with rounded top corners, a thin dark hinge edge at '
     'the bottom, front view, no numbers; 2) the lower half of the same blank card: rounded bottom corners, the hinge edge '
     'at the top, no numbers; 3) a wider upper half of a blank cream split-flap card; 4) a wider lower half of a blank '
     'cream split-flap card; 5) the upper half of a golden split-flap card with the upper half of a simple painted star; '
     '6) the lower half of the same golden card with the lower half of the star.'},
    # Scyzoryk: narzędzia wygięte po łuku, chowają się w szczelinach ramki
    {'id': 'p51b_scyzoryk_czesci_luk', 'aspect': '3:2', 'refs': [P5 + 'p51_scyzoryk_czesci.png', P5 + 'p51_scyzoryk_ramka.png'], 'prompt': STY + PARTS +
     'the same pocket knife tools as in the first reference, polished steel, but each tool is bent into a gentle arc, '
     'curving downward like part of the rim of a large circle (as if made to fold into the curved slots of the ring in '
     'the second reference), all bent the same way, with a round pivot hole at the LEFT end, all about the same length: '
     '1) a knife blade, the cutting edge on the inner (lower) side of the arc; 2) a corkscrew; 3) a small pair of '
     'scissors, closed; 4) a bottle opener with a flat screwdriver tip; 5) a small saw blade with teeth on the outer '
     '(upper) side of the arc; 6) a nail file with a cross-hatched surface.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs_5b.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
