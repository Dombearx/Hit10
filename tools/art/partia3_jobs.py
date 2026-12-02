"""Partia 3 (docs/20): reszta ikon interfejsu, Nano Banana 2.1.

python3 tools/art/partia3_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia3/jobs.json tools/art/out/partia3
Wybory użytkownika: tools/grafika/opinie.json (klucze ico:<id>), opisy: tools/grafika/dane_ikony.js.
Tło magentowe: szare tło z partii 1 myliło się z chmurą, szkłem i stalą przy wycinaniu.
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia3'
OUT.mkdir(parents=True, exist_ok=True)
P1 = str(A / 'out' / 'partia1') + '/'
NB = 'google/gemini-nano-banana-2.1'
STYLE_REFS = [P1 + 'p12_ikony_gra.png', P1 + 'p14_ikony_ukryte.png']   # przyjęte w partii 1
CAST = P1 + 'p11_postacie_v2.png'   # przyjęte postacie w stylu interfejsu (Dziadek bez brody)

STY = ('Hand-painted 2D game art, bold dark-brown linework with varied line weight, '
       'painterly cel shading with visible soft brush strokes, chunky proportions, '
       'warm palette, polished premium mobile game look. ')


def icons(cols, rows):
    n = cols * rows
    return (f'Icon sheet for a cosy mobile game about stopwatches, in exactly the same hand-painted style as the '
            f'reference icon sheets. {n} separate icons in a strict {cols}x{rows} grid, each centred in its own cell '
            'with wide empty space around it, nothing touching, all the same size and the same slightly top-down '
            'front view, chunky simple silhouettes that read at 64 pixels. No frames, no circles or badges behind '
            'the icons, no text, no letters, no numbers unless stated; clock and watch dials have only simple tick '
            'marks, never numbers. The background is one flat solid pure magenta colour (#FF00FF) everywhere '
            'behind and between the icons; never use magenta or hot pink inside the icons, and no shadows on the '
            f'background. The {n} icons, left to right, top to bottom: ')


SHEETS = {
    'p31_pasek': (3, 3, [
        'a brass cog gear',
        'a gold trophy cup with two handles',
        'a small bar chart with three rising bars in teal, mustard and brick red',
        'a round brick-red button with a bold white question mark on it',
        'a small metal shopping cart',
        'an old wooden television set with two antennae and a blank screen',
        'a chunky yellow lightning bolt',
        'a tied brown money sack with one gold coin in front of it',
        'a brass hand bell',
    ]),
    'p32_okna': (3, 3, [
        'a sleeping crescent moon wearing a nightcap, resting on a small pile of gold coins',
        'a white cloud with a teal arrow pointing up into it',
        'a rising line chart going up to the right with a gold coin at its peak',
        'a wooden wall shelf full of five small different clocks',
        'an old wooden mantel clock with a visible swinging brass pendulum behind a little glass door',
        'a wrapped gift box with a red ribbon and bow',
        'a little monkey covering its eyes with both hands',
        'a stack of thick gold coins, each embossed with a tiny stopwatch face',
        'a classic silver stopwatch with a button on top',
    ]),
    'p33_umiejetnosci': (3, 3, [
        'a strong flexed arm showing its biceps',
        'a silver stopwatch whose hand has jumped ahead, with a small curved teal arrow showing the jump',
        'a silver stopwatch with three curved sound arcs coming out of its side, ticking loudly',
        'the head of an eagle with sharp, wide-open eyes',
        'a red horseshoe magnet with silver tips',
        'a green four-leaf clover',
        'a golden hand gently touching a gold pocket watch, the hand shining like metal',
        'a closed brass padlock',
        'a small skill card with a big teal arrow pointing up on it',
    ]),
    'p34_perki': (3, 3, [
        'a small red and cream cartoon rocket taking off',
        'a pink cartoon brain',
        'a red pushpin pinning a small cream card',
        'a round sleepy face with closed eyes, wearing a striped nightcap, with a small "z z"',
        'a cosy wooden bed with a puffy blanket and pillow',
        'a pickaxe with a shiny gold nugget beside it',
        'a teal heater shield with a gold rim and a small yellow lightning bolt in its corner',
        'an open parachute in teal and cream stripes',
        'a small friendly robot pushing a shopping cart',
    ]),
    'p35_perki_wyzwania': (3, 3, [
        'a red acrobat blindfold tied in a knot with two flowing ribbon ends',
        'a half-open cardboard box with a grey cat tail sticking out',
        'two silver stopwatches side by side, slightly overlapping',
        'a big bold teal checkmark',
        'a short chain of three thick brass links',
        'a red and white archery target with a small cream tag on it showing the number "10"',
        'an index finger tapping a thick gold coin',
        'a plump golden star',
        'a red and white archery target with a brass chain wrapped around it',
    ]),
    'p36_wyczyny': (3, 3, [
        'a stubborn white goat with curved horns, head lowered',
        'an atom symbol: three teal orbits around a glowing nucleus',
        'a gold pocket watch with two small white feathered wings and a yellow lightning bolt across it',
        'a gold pocket watch with two small white feathered wings surrounded by bright cyan and lime speed streaks',
        'a wrapped gift box with a big bold number "7" on its side',
        'a brown bear sleeping curled up',
        'two hands giving each other a high five',
        'a gold crown with a tiny hourglass set in its front',
        'two arms crossed firmly over a chest',
    ]),
    'p37_sezony': (3, 3, [
        'a red heart tied with a cream ribbon bow',
        'a yellow chick hatching from a cracked egg',
        'a smiling cartoon sun',
        'an open hand with five fingers spread, showing "five"',
        'a carved jack-o-lantern pumpkin with a friendly grin',
        'a small decorated christmas tree with a gold star',
        'bursting fireworks in teal, mustard and red',
        'an echo: a teal sound wave drawn as three widening curved ripple arcs travelling to the right and bouncing '
        'back from the steep side of a small green mountain, the returning arcs paler; NOT a heartbeat or pulse line',
        'a tiny homemade altar on a wooden workbench: four lit candles at its corners, a chalk circle drawn on top, '
        'a small golden hourglass in the middle and a slice of cheesecake on a little plate',
    ]),
    'p38_zegary': (3, 3, [
        'Grandpa from the character reference, head and shoulders: bald, big bushy white moustache and NO beard, '
        'round glasses, brown cardigan, proudly holding up his gold pocket watch on a chain',
        'Grandma from the character reference, head and shoulders: grey bun with ONE pencil stuck in it, round '
        'glasses, lavender cardigan, holding an egg-shaped kitchen egg timer',
        'a carved wooden cuckoo clock shaped like a little house, a small yellow bird popping out, pine cone weights',
        'a wooden pyramid metronome with its arm swinging, a small music note beside it',
        'a friendly middle-aged watchmaker with a jeweller\'s loupe in one eye and a leather apron, holding an open '
        'pocket watch and a tiny screwdriver',
        'a sprint referee in a black and white striped shirt, whistle in his mouth, holding up a stopwatch',
        'a round railway station clock hanging from an ornate black wrought-iron wall bracket',
        'a modern silver quartz wristwatch with a softly glowing teal crystal and little vibration lines',
        'a sleek laboratory atomic clock: a white box with a round dial and a small teal atom symbol orbiting above it',
    ]),
    'p39_zegary': (3, 2, [
        'a small white GPS satellite with two blue solar panels and a round clock dial on its body',
        'a pulsar: a small spinning golden star shooting two thin beams of light in opposite directions',
        'a time machine: an antique red velvet armchair on brass wheels with a big clock on its back and a small '
        'teal swirl behind it',
        'a grey cat peeking out of a half-open cardboard box, curious',
        'Chronos from the character reference, head and shoulders: ancient god with long white beard, golden laurel '
        'wreath, white toga with gold trim, stern but not angry, holding a golden hourglass',
        'a gold pocket watch on its gold chain, lid open, alone',
    ]),
}

jobs = []
for sid, (c, r, items) in SHEETS.items():
    refs = list(STYLE_REFS) + ([CAST] if sid in ('p38_zegary', 'p39_zegary') else [])
    prompt = STY + icons(c, r) + '; '.join(f'{i + 1}) {t}' for i, t in enumerate(items)) + '.'
    if sid in ('p38_zegary', 'p39_zegary'):
        prompt += ' The last reference image shows how Grandpa, Grandma and Chronos must look.'
    jobs.append({'id': sid, 'model': NB, 'aspect': '1:1' if r == 3 else '3:2', 'refs': refs, 'prompt': prompt})
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
