"""Partia 6 (docs/20): skiny legendarne z postaciami. Szkice przyjęte 2.12: tools/grafika/dane_partia6.js.

python3 tools/art/partia6_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia6/jobs.json tools/art/out/partia6
Przedwieczny: ramka i 6 min głowy są z 23.11 (out/skins/przedwieczny_v2), tu tylko arkusz macek.
Punkt piąta: ramka (bez skrzydeł, Chronosa i talerzyka), arkusz części i arkusz min Chronosa.
Dodatkowe elementy mają wyglądać na część zegara (jak figury w tacce Zegara szachowego): macki
obejmują brzeg ramki, Chronos wychyla się zza ramki i jest nią zasłonięty od dołu, skrzydła
wyrastają zza koperty, talerzyk stoi przy ramce.
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from partia5_jobs import STY, BEZEL, PARTS, REFS, PREF, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia6'
OUT.mkdir(parents=True, exist_ok=True)
PRZ = str(A / 'out' / 'skins' / 'przedwieczny_v2') + '/'
P1 = str(A / 'out' / 'partia1') + '/'
P3 = str(A / 'out' / 'partia3') + '/'
CHRONOS = 'Chronos exactly like the third character in the reference sheet: an old Greek titan with long flowing white hair, a gold laurel wreath, a very long full white beard, bushy white eyebrows, a white toga with a gold border over one shoulder. '

jobs = [
    {'id': 'p61_przedwieczny_macki', 'aspect': '3:2', 'refs': [PRZ + 'concept.png', PRZ + 'bezel2.png'], 'prompt': STY + PARTS +
     'thick octopus tentacles exactly like the dark violet-purple tentacles gripping the ring in the reference images, '
     'same colour, suckers, barnacles and line weight: 1) one tentacle shaped like a hook: the thick base at the bottom '
     'of the cell rising straight up, then bending over to the left at the top, the thinner curled tip hanging down on '
     'the left, as if gripping over the edge of a ring; 2) the same hook-shaped tentacle with the tip curled tighter '
     '(second pose for a slow wave); 3) the same tentacle stretched out straight and slamming down, the tip flattened; '
     '4) a small dark blue-black ink splash, organic blob with a few drops; 5) a single sea bubble, translucent pale '
     'teal with a white highlight, drawn as a solid painted circle with a dark outline; 6) the same bubble in shiny gold.'},
    {'id': 'p62_punkt_ramka', 'aspect': '1:1', 'refs': [P3 + 'cut/zloty_zegarek_dziadka.png'] + REFS, 'prompt': STY + BEZEL +
     'The dial fills about 62% of the image. The bezel is the pocket watch of Chronos himself, grander than Grandpa\'s: '
     'a thick polished gold case, around it a ring-shaped wreath of gold laurel leaves lying on the case, and on top a '
     'ribbed gold crown carrying a small hourglass with two tiny glass bulbs whose insides are flat pure magenta '
     '(#FF00FF, no sand drawn). NO wings, NO characters, NO plate, nothing else around the watch.'},
    {'id': 'p62_punkt_czesci', 'aspect': '3:2', 'refs': [P3 + 'cut/zloty_zegarek_dziadka.png'] + PREF, 'prompt': STY + PARTS +
     '1) one golden feathered angel-like wing for the left side of a pocket watch, spread upward and outward, the narrow '
     'root at the lower right of the wing; 2) the same golden wing folded down, resting, root at the upper right; 3) a '
     'small white porcelain dessert plate with a thin gold rim, seen from slightly above, empty; 4) one slice of '
     'baked cheesecake with a golden crust, a triangle, seen from slightly above; 5) a whole round baked cheesecake '
     'with a golden crust; 6) a few cheesecake crumbs.'},
    {'id': 'p62_chronos_miny', 'aspect': '3:2', 'refs': [P1 + 'p11_postacie_v2.png', P3 + 'cut/zloty_zegarek_dziadka.png'], 'prompt': STY +
     'Character expression sheet, strict 3x2 grid, six cells, each centred with empty space around it, nothing touching. '
     'Flat solid pure magenta (#FF00FF) background everywhere, never magenta inside the character, no glow, no text. ' + CHRONOS +
     'In every cell exactly the same pose and framing: head, shoulders and upper chest only, turned slightly to the left, '
     'his right hand raised near his chin holding a small white porcelain teacup with a gold rim. Only the face changes '
     '(except cell 5): 1) calm and attentive; 2) pleased, eyes closed in a content smile; 3) one eyebrow raised high, '
     'sceptical, mouth flat; 4) delighted, eyes wide and a big open smile; 5) the same pose but his free left hand covers '
     'his eyes, playfully not looking, the teacup still in the right hand; 6) sleepy, heavy half-closed eyelids.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')

# 6.2b (2.12, po uwagach): licznik w Punkcie piątej = 4 osobne, różne kawałki sernika, przy pudle
# nadgryzane i zjadane. Górny rząd: 4 różne kawałki; dolny: te same kawałki nadgryzione.
SER = [{'id': 'p62b_serniki', 'aspect': '16:9', 'model': NB, 'refs': [str(OUT / 'p62_punkt_czesci.png')], 'prompt': STY +
        'Sprite sheet in exactly the same hand-painted style as the cheesecake in the reference image, strict grid of 4 '
        'columns and 2 rows, eight cells, each item centred in its own cell with wide empty space around it, nothing '
        'touching, no text. Flat solid pure magenta (#FF00FF) background everywhere; never magenta inside the items. No '
        'glow. Every item is a single triangular slice of baked cheesecake (pale creamy filling, golden-brown baked top, '
        'crumbly biscuit base), seen from slightly above like the whole cheesecake in the reference, all at the same scale. '
        'TOP ROW: four different, hand-cut, slightly uneven slices: 1) tip pointing left, 2) tip pointing right and a bit '
        'wider, 3) tip pointing left, slightly narrower with a small crack in the top, 4) tip pointing right with a few '
        'crumbs at the base. BOTTOM ROW: exactly the same four slices in the same order, but each with one bite taken out '
        'of the tip (rounded bite mark), a couple of crumbs beside it.'}]
json.dump(SER, open(OUT / 'jobs_b.json', 'w'), indent=1, ensure_ascii=False)
