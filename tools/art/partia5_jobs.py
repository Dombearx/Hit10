"""Partia 5 (docs/20): skiny epickie, Nano Banana 2.1. Szkice zaakceptowane: tools/grafika/dane_partia5.js.

python3 tools/art/partia5_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia5/jobs.json tools/art/out/partia5
Twarz tarczy i tło są magentowe (wycinanie po kolorze). Ruch, poświata i błyski robi kod.
Części ruchome są w kluczowych pozach (pose to pose, zasady z tools/art/skille_animacja/), a ruch
pomiędzy, wygładzanie i dobicie liczy kod.
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia5'
OUT.mkdir(parents=True, exist_ok=True)
P1 = str(A / 'out' / 'partia1') + '/'
P3 = str(A / 'out' / 'partia3') + '/'
P4 = str(A / 'out' / 'partia4') + '/'
NB = 'google/gemini-nano-banana-2.1'
REFS = [P1 + 'p15_porcelana.png', P4 + 'p41_mosiadz.png']   # przyjęte ramki
PREF = [P4 + 'p42_pozytywka_czesci.png']                     # przyjęty arkusz części

STY = ('Hand-painted 2D game art, bold dark-brown linework with varied line weight, '
       'painterly cel shading with visible soft brush strokes, chunky proportions, '
       'warm palette, polished premium mobile game look. ')
BEZEL = ('Front view stopwatch dial skin for a mobile game, centred, same art style, scale and line weight as the '
         'reference dials. The dial has a perfectly circular inner face; the whole large inner face area is one flat '
         'solid pure magenta colour (#FF00FF), no texture, no numbers, no hands, no text. The background around the '
         'skin is also flat solid pure magenta (#FF00FF). Never use magenta or hot pink in the skin itself. Flat even '
         'daylight, no glow, no halo, no light rays. ')
PARTS = ('Sprite sheet of separate game animation parts in exactly the same hand-painted style as the reference '
         'images, strict 3x2 grid, each part centred in its own cell with wide empty space around it, nothing '
         'touching, front view, no text, no numbers. Flat solid pure magenta (#FF00FF) background everywhere; never '
         'use magenta or hot pink inside the parts. No glow, no halo, no light aura. The six parts, left to right, '
         'top to bottom: ')

jobs = [
    # 5.1 Scyzoryk: narzędzia obraca kod wokół nitów, więc na ramce są tylko szczeliny i nity
    {'id': 'p51_scyzoryk_ramka', 'aspect': '1:1', 'refs': REFS, 'prompt': STY + BEZEL +
     'The dial fills about 70% of the image. The bezel is the body of a red pocket knife bent into a ring: glossy red '
     'enamel scales with a thin polished steel liner along both edges and steel rivets. Around the ring there are six '
     'empty dark slots (narrow grooves cut into the ring along its length), each with one round steel pivot rivet at '
     'one end: at the top, upper right, lower right, bottom, lower left and upper left. The tools themselves are NOT '
     'drawn, only the empty slots and rivets. A small plain oval steel plate on the ring at the top, with nothing on it: '
     'no cross, no logo, no shield, no emblem.'},
    {'id': 'p51_scyzoryk_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     'pocket knife tools, each drawn straight and horizontal, polished steel, with a round pivot hole at its LEFT end, '
     'all about the same length: 1) a knife blade; 2) a corkscrew; 3) a small pair of scissors, closed; 4) a bottle '
     'opener with a flat screwdriver tip; 5) a small saw blade with teeth on the top edge; 6) a nail file with a cross-'
     'hatched surface.'},
    # 5.2 Zegarek Dziadka (wzór: ikona z partii 3)
    {'id': 'p52_zegarek_ramka', 'aspect': '1:1', 'refs': [P3 + 'cut/zloty_zegarek_dziadka.png'] + REFS, 'prompt': STY + BEZEL +
     'The dial fills about 65% of the image. The bezel is the gold case of Grandpa\'s old pocket watch, exactly like the '
     'first reference image: a thick rounded polished gold case with a finely engraved floral rim, a ribbed gold crown '
     'with a round bow ring on top. On the left side of the case a small gold hinge, but the lid is NOT drawn and the '
     'chain is NOT drawn.'},
    {'id': 'p52_zegarek_czesci', 'aspect': '3:2', 'refs': [P3 + 'cut/zloty_zegarek_dziadka.png', P1 + 'p11_postacie_v2.png'] + PREF, 'prompt': STY + PARTS +
     '1) the round gold lid of the pocket watch seen from outside, finely engraved floral pattern, with the hinge on '
     'its right edge; 2) the same gold lid seen exactly edge-on from the side, a narrow vertical gold sliver; 3) a gold '
     'pocket watch chain hanging down in a gentle curve, with a small gold T-bar fob at its lower end and an open link '
     'at its top end; 4) Grandpa\'s hand from the character reference (sleeve of his brown cardigan) pointing upward, '
     'index finger raised, about to tap; 5) the same hand in the tapping pose, index finger bent forward; 6) a small '
     'gold four-point sparkle star, solid painted, no glow.'},
    {'id': 'p52_zegarek_portret', 'aspect': '1:1', 'refs': [P3 + 'cut/zloty_zegarek_dziadka.png', P1 + 'p11_postacie_v2.png'], 'prompt': STY +
     'The inside of the round gold lid of a pocket watch, seen straight on, filling about 70% of the image: a smooth '
     'polished gold inner surface with a thin engraved border, and set into it a small round painted portrait of '
     'Grandma when she was young in the 1970s (same face as Grandma in the character reference, but about 25 years '
     'old, dark hair in a bun, lavender blouse, gentle smile), head and shoulders only. The hinge is on the left edge. '
     'Flat solid pure magenta (#FF00FF) background around the lid. No text, no numbers, no glow.'},
    # 5.3 Świnka-skarbonka: tarcza w brzuszku, ramka wystaje poza koło
    {'id': 'p53_swinka_ramka', 'aspect': '4:3', 'refs': REFS + [P1 + 'p12_ikony_gra.png'], 'prompt': STY + BEZEL +
     'The skin is a glossy pink porcelain piggy bank seen from the side, facing left, filling about 85% of the image '
     'width: the round dial is set into the pig\'s round belly, the pink body forms a thick ring around it. A friendly '
     'snout with two nostrils on the left, a closed smiling mouth, one open eye, two pointed ears on top, four short '
     'stubby legs at the bottom, and a coin slot on top of its back near the right ear. The curly tail is NOT drawn '
     '(it is a separate part). Cute but not babyish.'},
    {'id': 'p53_swinka_czesci', 'aspect': '3:2', 'refs': [P1 + 'p12_ikony_gra.png'] + PREF, 'prompt': STY + PARTS +
     '1) a gold coin like the coin icon in the first reference, seen from the front; 2) a closed pig eye: one curved '
     'dark eyelid line on a small patch of pink porcelain skin; 3) a happy pig eye: a little upside-down U arc on a '
     'small patch of pink porcelain skin; 4) a curly pink piggy tail, tightly curled; 5) the same pink tail less '
     'curled, flicked upward; 6) a small white puff cloud of a sneeze with three tiny droplets.'},
    # 5.4 Stłuczony stoper
    {'id': 'p54_stoper_ramka', 'aspect': '1:1', 'refs': REFS, 'prompt': STY + BEZEL +
     'The dial fills about 70% of the image. The bezel is a classic chunky steel stopwatch case: brushed steel ring '
     'with a thick rounded edge, a large steel crown button with a loop on top and a second smaller pusher on the '
     'upper right. The case is whole and clean, no cracks.'},
    {'id': 'p54_stoper_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     '1) a small crack in watch glass: a few thin white-grey jagged crack lines starting from one point, short, like a '
     'chip at the edge; 2) a medium crack: longer jagged white-grey lines branching from one point; 3) a large spider-web '
     'crack: white-grey lines radiating from one point with a few cross lines, wide but only on one side; 4) a small '
     'pale blue-white glass shard, triangular, with a dark outline; 5) another small glass shard, a different shape; '
     '6) the reflection on a round watch glass: two curved white glare streaks arranged along a circle.'},
    # 5.5 Herbata w pochmurny dzień: twarz to herbata (kolor z kodu)
    {'id': 'p55_herbata_ramka', 'aspect': '1:1', 'refs': REFS, 'prompt': STY + BEZEL +
     'The dial fills about 60% of the image. The skin is a teacup seen from directly above on a saucer: the round face '
     'is where the tea is; around it the rim of a cream porcelain teacup with a thin gold band, a cup handle on the '
     'right, and a larger cream saucer around the cup. On the saucer at the lower left a small teaspoon and at the '
     'lower right a small slice of cheesecake. Calm, cosy.'},
    {'id': 'p55_herbata_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     '1) a small fluffy white-grey cloud; 2) the same cloud darker grey, heavier, a rain cloud; 3) a warm yellow sun '
     'peeking out, half a sun disc with short solid triangular rays, no glow; 4) a single blue water drop; 5) a thin '
     'curly wisp of white tea steam, rising; 6) another thin wisp of white tea steam, curled the other way.'},
    # 5.6 Klepsydra Chronosa: kształt klepsydry, piasek w kodzie
    {'id': 'p56_klepsydra_ramka', 'aspect': '2:3', 'refs': REFS, 'prompt': STY + BEZEL +
     'The skin is an hourglass of Chronos, tall, filling about 85% of the image height: the round dial sits in the '
     'narrow waist of the hourglass. Above the dial and below the dial are two glass bulbs, each clearly smaller than '
     'the dial; the inside of each bulb is flat solid pure magenta (#FF00FF), with just a thin glass outline and a '
     'dark outline, no sand. Polished brass end caps on the very top and bottom with a simple Greek key border, and '
     'three slim turned wooden posts joining the caps on the left and right sides. The design is exactly symmetrical '
     'top to bottom, so it looks the same upside down.'},
    {'id': 'p56_klepsydra_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     '1) a pile of fine golden-beige sand that sits in the bottom of an upper hourglass bulb, shaped like a shallow '
     'bowl with a small dip in the middle; 2) a mound of the same sand, shaped like a little hill, for the bottom of a '
     'lower bulb; 3) the glare on a round glass bulb: two curved white streaks; 4) the same glare streaks mirrored; '
     '5) a thin vertical falling stream of sand grains; 6) a mound of shiny gold sand, a little hill.'},
    # 5.7 Zrywany kalendarz: liczba dnia z kodu
    {'id': 'p57_kalendarz_ramka', 'aspect': '3:4', 'refs': REFS, 'prompt': STY + BEZEL +
     'The skin fills about 85% of the image height. A round dial in a simple warm wooden frame ring; above the dial, '
     'attached to it, a small tear-off wall calendar pad hanging on a nail: a thick stack of cream paper pages with a '
     'brick-red top binding strip, the top page blank (no numbers, no letters), with a few torn paper stubs along the '
     'binding.'},
    {'id': 'p57_kalendarz_czesci', 'aspect': '3:2', 'refs': PREF, 'prompt': STY + PARTS +
     '1) a cream calendar page being torn off: lifted and bent, still curved from the pad, blank; 2) the same page '
     'flying away, curled and twisted in the air, blank; 3) a calendar page crumpled into a small paper ball; 4) the '
     'folded-down corner of a cream page, a dog-ear triangle showing the slightly darker back side; 5) a golden '
     'calendar page with one simple painted star in the middle, blank otherwise; 6) a small torn paper stub.'},
]
for j in jobs:
    j['model'] = NB
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
