"""Partia 1 (docs/20-grafika-plan.md): wzorce stylu interfejsu.

python3 tools/art/partia1_jobs.py      -> out/partia1/jobs_a.json, jobs_b.json
python3 tools/art/or_batch.py out/partia1/jobs_a.json out/partia1
(jobs_b potrzebuje szkicu szachów z jobs_a)
"""
import json
import pathlib

OUT = pathlib.Path(__file__).parent / 'out' / 'partia1'
REF = str(OUT / 'ref') + '/'
NB = 'google/gemini-nano-banana-2.1'

# Rodzina „Interfejs”: ten sam opis co szkice skinów i Przedwieczny v2.
STY = ('Hand-painted 2D game art, bold dark-brown linework with varied line weight, '
       'painterly cel shading with visible soft brush strokes, chunky proportions, '
       'warm palette, polished premium mobile game look. ')

ICONS = ('Icon sheet for a cosy mobile game about stopwatches, in exactly the same hand-painted '
         'style as the reference image. Nine separate icons in a strict 3x3 grid, each centred in '
         'its own cell with wide empty space around it, all the same size and the same slightly '
         'top-down front view, chunky simple silhouettes that read at 64 pixels. No frames, no '
         'circles or badges behind the icons, no text, no letters, no numbers unless stated. '
         'Plain flat light-grey background. The nine icons, left to right, top to bottom: ')

BEZEL = ('Front view, perfectly circular stopwatch dial skin for a mobile game, centred, filling '
         'about 80% of a square image, same art style and scale as the reference dial. The whole '
         'large inner face area is one flat solid pure magenta colour (#FF00FF), no texture, no '
         'numbers, no hands, no text. Plain flat light-grey background. ')

PARTS = ('Sprite sheet of separate game animation parts in exactly the same hand-painted style as '
         'the reference image, strict 3x2 grid, each part centred in its own cell with wide empty '
         'space around it, nothing touching, front view, no text. Plain flat light-grey background. '
         'The six parts: ')

a = [
    {'id': 'p11_postacie', 'model': NB, 'aspect': '16:9', 'refs': [REF + 'cast.png', REF + 'przedwieczny.png'],
     'prompt': STY + 'Redraw the three characters from the first reference image as game icons in the '
     'art style of the second reference image: three head-and-shoulders busts side by side, same '
     'scale, front three-quarter view, friendly expressions, each on plain flat light-grey background '
     'with wide space between them. Keep every design detail recognisable: Grandpa is bald with a '
     'big bushy white moustache, round glasses, brown cardigan over a cream shirt and a gold pocket '
     'watch chain; Grandma has a grey bun with a pencil stuck in it, round glasses, lavender cardigan '
     'and a cream apron collar; Chronos is a huge ancient god with a long white beard, golden laurel '
     'wreath and a white toga with gold trim, shown slightly larger. No text.'},
    {'id': 'p12_ikony_gra', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'mechanizm.png', REF + 'przedwieczny.png'],
     'prompt': STY + ICONS +
     '1) a thick gold coin with a tiny stopwatch face embossed on it (no numbers); '
     '2) a flat coiled brass watch mainspring, a tight spiral; '
     '3) a small sharp shard of watch glass with a bright little sparkle; '
     '4) a swirling teal spiral vortex of time; '
     '5) a gold pocket watch with two small white feathered wings; '
     '6) a red and white archery target with an arrow in the bullseye; '
     '7) a lively orange flame; '
     '8) a rounded cream tile with the text "5.00" in bold dark brown; '
     '9) a teal heater shield with a gold rim.'},
    {'id': 'p13_ikony_petle', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'mechanizm.png', REF + 'przedwieczny.png'],
     'prompt': STY + ICONS +
     '1) a brass vernier caliper measuring a small stopwatch; '
     '2) a paper price tag on a string with a red arrow pointing up; '
     '3) a stopwatch with a cracked glass and question marks instead of numbers; '
     '4) a steaming coffee mug with tired droopy eyes painted on it; '
     '5) a grey cloud covering a gold pocket watch, only a bit of the watch peeking out; '
     '6) a round black cartoon bomb with a very short burning fuse; '
     '7) a tiny altar table with two lit candles, chalk circle and a small hourglass on it; '
     '8) a teal sound wave bouncing back from the slope of a small mountain; '
     '9) an ice cube with a small red heart frozen inside.'},
    {'id': 'p14_ikony_ukryte', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'mechanizm.png', REF + 'przedwieczny.png'],
     'prompt': STY + ICONS +
     '1) a white rabbit leaping forward too early, ears flying; '
     '2) a smartphone lying on a soft pillow, with a small "z z" sleep mark; '
     '3) a hand showing "this much" with thumb and index finger almost touching; '
     '4) a round kitchen wall clock with both hands pointing at five, and a teacup next to it; '
     '5) a tear-off calendar page with a big number 5; '
     '6) four jigsaw puzzle pieces fitted together; '
     '7) a small classical museum building with columns and a triangular roof; '
     '8) a soft-boiled egg in a cream egg cup; '
     '9) a single sparkling glass slipper.'},
    {'id': 'p15_porcelana', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'przedwieczny.png'],
     'prompt': STY + BEZEL + 'The bezel is fine white porcelain like grandma\'s best tea set: a wide '
     'smooth ring with a hand-painted cobalt-blue floral and leaf pattern, a thin gilded edge on the '
     'inside and outside, two small porcelain crown buttons with gold caps at the top. Soft clean '
     'highlight on the glaze. Nothing else.'},
    {'id': 'p16_mechanizm_ramka', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'mechanizm.png'],
     'prompt': STY + BEZEL + 'Redraw the reference dial: a polished steel stopwatch bezel with three '
     'crown buttons at the top and a wide open-worked inner ring. The ring has six large cut-out '
     'windows evenly spaced around it, separated by steel spokes with small red jewel bearings. The '
     'cut-out windows are ALSO filled with the same flat solid pure magenta (#FF00FF), empty, no gears '
     'drawn (the game animates gears behind them).'},
    {'id': 'p16_mechanizm_czesci', 'model': NB, 'aspect': '3:2', 'refs': [REF + 'mechanizm.png'],
     'prompt': STY + PARTS + '1) a large brass gear wheel with many fine teeth and four spokes; '
     '2) a small brass gear wheel; 3) a steel gear wheel with six round holes; '
     '4) a golden balance wheel with a thin hairspring; 5) a steel escapement wheel with hooked teeth; '
     '6) a single glossy red ruby jewel bearing in a gold setting. All gears perfectly flat, seen exactly front-on.'},
    {'id': 'p17_bomba_ramka', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'bomba.png'],
     'prompt': STY + BEZEL + 'Redraw the reference dial: the body is a round black cartoon bomb, the '
     'black iron forms a wide ring around the magenta face, a short metal neck cap on top. The cap '
     'has an empty hole where the fuse goes: NO fuse, NO spark. A few small rivets, a soft cartoon '
     'highlight on the iron.'},
    {'id': 'p17_bomba_czesci', 'model': NB, 'aspect': '3:2', 'refs': [REF + 'bomba.png'],
     'prompt': STY + PARTS + '1) a short braided rope fuse, curving up and to the right; '
     '2) the same fuse twice as long with one curl; 3) the same fuse three times as long with two curls; '
     '4) a bright yellow-orange cartoon spark star; 5) a black soot smudge splat; '
     '6) a round grey cartoon puff of smoke.'},
    {'id': 'p18_szachy_szkic', 'model': NB, 'aspect': '1:1', 'refs': [REF + 'przedwieczny.png'],
     'prompt': STY + 'Concept art of a legendary stopwatch dial skin for a mobile game, front view, '
     'centred, same style and scale as the reference dial. The bezel is inspired by a classic wooden '
     'tournament chess clock: a wide polished walnut ring with a thin checkerboard inlay of light '
     'maple and dark wood squares, brass trim, and two brass plunger buttons on top (the left one '
     'pressed down). Two chess pieces stand on the rim as living characters with simple painted '
     'eyes and eyebrows: a carved dark-wood knight on the upper left rim, proud and alert, and a '
     'cream-wood king with a small cross-less crown on the upper right rim, calm and wise. The large '
     'inner face is plain flat cream, empty, no numbers, no hands, no text. Plain flat light-grey background.'},
]

b = [
    {'id': 'p18_szachy_ramka', 'model': NB, 'aspect': '1:1', 'refs': [str(OUT / 'p18_szachy_szkic.png')],
     'prompt': 'Edit this image. Remove the knight and the king completely and repaint the walnut ring '
     'and checkerboard inlay where they stood, so the ring is complete. Keep the two brass plunger '
     'buttons on top. Fill the whole inner face area with one flat solid pure magenta colour '
     '(#FF00FF), no texture. Same style, same scale and position, plain flat light-grey background, no text.'},
    {'id': 'p18_szachy_miny', 'model': NB, 'aspect': '3:2', 'refs': [str(OUT / 'p18_szachy_szkic.png')],
     'prompt': STY + 'Expression sheet of the two chess piece characters from the reference image, '
     'exactly the same designs and colours, full piece visible standing on a tiny base, strict 3x2 grid, '
     'same size, wide empty space around each, no dial. Top row the dark-wood knight: 1) calm, watching '
     'with interest; 2) leaping proudly mid-air with a big grin; 3) covering its eyes with a little '
     'mane tuft, embarrassed. Bottom row the cream king: 4) calm and wise; 5) nodding with approval, '
     'eyes closed contentedly; 6) wobbling off balance, alarmed. No text. Plain flat light-grey background.'},
    {'id': 'p18_szachy_figury', 'model': NB, 'aspect': '3:2', 'refs': [str(OUT / 'p18_szachy_szkic.png')],
     'prompt': STY + PARTS + 'small plain chess pieces in matching dark wood without faces: '
     '1) a pawn; 2) a bishop; 3) a rook; 4) a queen; then with faces like the reference characters: '
     '5) the king glowing golden from head to toe, triumphant; 6) a dark-wood enemy king lying '
     'toppled on its side, dizzy (checkmate).'},
]

OUT.mkdir(parents=True, exist_ok=True)
json.dump(a, open(OUT / 'jobs_a.json', 'w'), indent=1, ensure_ascii=False)
json.dump(b, open(OUT / 'jobs_b.json', 'w'), indent=1, ensure_ascii=False)
print(len(a), len(b))
