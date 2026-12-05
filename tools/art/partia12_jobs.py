"""Partia 12 (5.12.2026): poprawki wybranych ramek na dwa zegary po uwagach właściciela.

- Scyzoryk (trzonek): bez tarczy z krzyżem (prawa do znaku), gładki czerwony.
- Przedwieczny: macka w ósemkę + zgniła rafa dookoła, bez macek na górze pierścieni (godzina 12
  zawsze czytelna).
- Bomba: dwie OSOBNE, różne bomby, każda ze swoim lontem (prawa tarcza dostaje inną bombę).
- Zegarek Dziadka: skórzane etui na dwa zegarki z klapką, która przy 5.00 opada na jeden z nich.

python3 tools/art/partia12_jobs.py REFDIR && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia12/jobs.json tools/art/out/partia12
REFDIR: ramki z app/assets/skins na magencie (PNG) jak w partii 11.
"""
import json
import pathlib
import sys

from partia4_jobs import STY, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia12'
OUT.mkdir(parents=True, exist_ok=True)
R = sys.argv[1].rstrip('/') + '/'
P11 = str(A / 'out' / 'partia11') + '/'

KEEP = ('Keep everything else exactly the same: the same object, shape, size, position, colours, line weight and '
        'the two round openings in exactly the same places and sizes. The openings and the background stay flat '
        'solid pure magenta (#FF00FF). No glow, no text. ')

ONE = ('Front view, perfectly circular dial frame for a mobile game, centred, the same size, scale and position as '
       'the reference bomb frame, filling about 75% of a square image. The round opening is the same size and '
       'position as in the reference and is flat solid pure magenta (#FF00FF), no texture, no numbers. The '
       'background is also flat solid pure magenta (#FF00FF). Never use magenta inside the object. No glow, no '
       'halo. The frame around the opening is fairly slim, nothing big sticks out to the sides. A dark iron fuse '
       'cap with a black hole sits on top in the middle, at the same place as in the reference (no fuse rope '
       'drawn). ')

jobs = [
    {'id': 'p121_scyz_bez_znaku', 'aspect': '5:4', 'refs': [P11 + 'p115a_scyz_trzonek.png'], 'prompt': STY +
     'Edit this image: remove the white cross and the small shield emblem in the middle of the red handle '
     'completely and paint that spot as the same plain glossy red as the rest of the handle (a tiny steel rivet '
     'may stay). No emblem, no logo, no cross, no symbol anywhere. ' + KEEP},
    {'id': 'p122a_przed_rafa', 'aspect': '5:4', 'refs': [P11 + 'p119a_przed_macka.png', P11 + 'p119b_przed_rafa.png'],
     'prompt': STY + 'Edit the first image: keep the two teal porthole rings and the thick purple tentacle winding '
     'through the middle and under them, but REMOVE every tentacle tip that curls over the TOP of a ring: the top '
     'half of both rings must be clear, only the rings, their barnacles and brass bolts. Add a rotten, crusty '
     'sunken reef like in the second image along the bottom and the lower outer sides of the rings and in the gap '
     'between them: dull grey-green dead coral, barnacles, limp seaweed, small shells, a little slimy. ' + KEEP},
    {'id': 'p122b_przed_rafa', 'aspect': '5:4', 'refs': [P11 + 'p119a_przed_macka.png', P11 + 'p119b_przed_rafa.png'],
     'prompt': STY + 'Edit the first image: the top half of both teal porthole rings must be completely clear of '
     'tentacles (remove the tentacle tips on top). The purple tentacle stays only in the lower half: it winds '
     'under both rings and through the gap between their lower halves. Grow a thick rotten sunken reef over the '
     'whole lower half of the object like in the second image: dead coral, barnacle clusters, rotting seaweed '
     'hanging down, a few dull shells. ' + KEEP},
    {'id': 'p123a_bomba_obrecze', 'aspect': '1:1', 'refs': [R + 'bomba_ramka.png'], 'prompt': STY + ONE +
     'A DIFFERENT cartoon bomb from the reference: a slightly squat black cast-iron bomb held by two riveted '
     'dark iron bands crossing it, a little rust on the bands.'},
    {'id': 'p123b_bomba_miedz', 'aspect': '1:1', 'refs': [R + 'bomba_ramka.png'], 'prompt': STY + ONE +
     'A DIFFERENT cartoon bomb from the reference: an old dark bronze-green bomb with a raised ring of round '
     'rivets around the opening and two small side handles close to the body.'},
    {'id': 'p123c_bomba_latana', 'aspect': '1:1', 'refs': [R + 'bomba_ramka.png'], 'prompt': STY + ONE +
     'A DIFFERENT cartoon bomb from the reference: a dented, much-repaired black bomb with two riveted patches '
     'and a few scratches, a slightly lumpy outline.'},
    {'id': 'p124a_zegarek_etui', 'aspect': '5:4', 'refs': [R + 'zdz_ramka.png'], 'prompt': STY +
     'Front view game skin for a mobile game with TWO dials side by side: an open brown leather double pocket '
     'watch case lying flat, with saddle stitching along its edges and a small brass press stud; two engraved '
     'gold pocket watch cases like the reference sit in it side by side, close together, each with its crown and '
     'bow ring on top. Each watch\'s dial opening is a perfect circle, about 36% of the image width across, flat '
     'solid pure magenta (#FF00FF), no numbers. In the middle above the gap between the watches a long leather '
     'flap is folded upward and stands open (its inside lighter suede). Background flat solid pure magenta '
     '(#FF00FF), never magenta in the object. No glow.'},
    {'id': 'p124b_zegarek_klapka', 'aspect': '3:2', 'refs': [R + 'zdz_ramka.png'], 'prompt': STY +
     'Sprite sheet of separate game parts in the same hand-painted style, strict 3x1 grid, each part centred in '
     'its own cell with wide empty space around it, nothing touching, front view, no text. Flat solid pure '
     'magenta (#FF00FF) background; never magenta inside the parts. No glow. '
     '1) a round brown leather watch-case flap, front view, the size of a pocket watch, saddle-stitched edge, a '
     'round glass window cut in its middle with a thin gold rim (the window is flat magenta), a small brass '
     'press stud at its edge; '
     '2) the same flap seen from its inside: lighter tan suede with stitching, the round window with gold rim '
     '(flat magenta inside); '
     '3) the same flap seen edge-on standing upright: a thin tall leather strip with a stitched edge.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
