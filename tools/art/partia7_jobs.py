"""Partia 7 (docs/20): 8 scen fabuły, Flux 3 (OpenRouter /images), styl B (style_b.txt), wzór postaci
out/postacie/flux3_cast_v2.png. Opisy przyjęte 2.12.2026: każda scena pokazuje pierwszy kadr (bez puenty),
wyjątek rozdział 7 (Chronos już przy stole, decyzja 2.12). W prompcie tylko postacie obecne w scenie,
zegary bez cyfr. Po wygenerowaniu: post_grain.py (wspólna paleta, ziarno, 1280×720).

python3 tools/art/partia7_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia7/jobs.json tools/art/out/partia7
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia7'
OUT.mkdir(parents=True, exist_ok=True)
STY = open(A / 'style_b.txt').read().strip() + ' '
CAST = str(A / 'out' / 'postacie' / 'flux3_cast_v2.png')
REF = 'Use the first attached image, the character sheet, for the exact look of the characters. '
GP = ('Grandpa exactly as in the character sheet: short chubby bald old man with a white fringe of hair, a big white '
      'walrus moustache and NO beard, round glasses, brown cardigan over a cream shirt, dark trousers. ')
GM = ('Grandma exactly as in the character sheet: small old woman, grey hair in a bun with one pencil stuck in it, '
      'round glasses, lavender cardigan, cream apron. ')
CH = ('Chronos exactly as in the character sheet: tall muscular old Greek titan, long flowing white hair, gold laurel '
      'wreath, very long full white beard, white toga with a gold border over one shoulder, sandals. ')
CLK = 'Any clocks have plain faces with hands only, no numerals. '

KUCHNIA = str(OUT / 'tlo_kuchnia2.png')  # (2.12) wersja z czytelnymi drzwiami do garażu (okienko z zegarami)
GARAZ = str(OUT / 'tlo_garaz.png')
ROOM = ('The second attached image is the room: keep exactly this room, the same furniture in the same places, the same '
        'colours and the same camera angle, and paint the characters into it. All furniture stays, including all four chairs '
        'around the table. Characters stand or sit naturally in front of the furniture with their whole body visible, never '
        'inside, merged with or cut off by a cupboard or the stove. Hands hold objects naturally. ')
FIVE = 'The wall clock shows exactly five o\'clock: short hour hand pointing at five, long minute hand pointing straight up. '
# (2.12) sceny w stałych wnętrzach z partia7_tla.py; poprawki po przeglądzie: krzesła, dłonie, drzwi do garażu, godzina
SCENES = {
    'prolog': (KUCHNIA, GM, FIVE + 'On the round table EXACTLY FOUR teacups on saucers, clearly four, and a whole baked '
               'cheesecake (golden top, pale creamy filling) in the middle. Only ONE person in the picture: Grandma, alone, '
               'sitting on the back chair facing the viewer, her arm stretched towards the viewer holding a small stopwatch '
               'out to us, with a knowing little smile. The other three chairs are empty. No second Grandma.'),
    'rozdzial1': (GARAZ, GP + CH, 'The small table on the right is now a homemade altar: candles, chalk marks, a thin curl of smoke '
                  'and a slice of cheesecake on a small plate as an offering. Chronos has just appeared from the smoke beside the '
                  'altar, towering and haughty, arms crossed, frowning down. Grandpa stands in front of him, eagerly holding up his '
                  'gold pocket watch on its chain to show him, explaining.'),
    'rozdzial2': (GARAZ, GP + CH, 'Grandpa at the workbench beside an opened pink piggy bank and a pile of coins and banknotes, '
                  'waving his hand dismissively, eager to change the subject. Chronos stands nearby holding one small delicate '
                  'teacup on its saucer: the saucer on his big open left palm, the tiny cup handle pinched between thumb and '
                  'finger of his right hand, little finger raised, looking down at the cup curiously. The cup is tiny in his '
                  'huge hands.'),
    'rozdzial3': (GARAZ, GP + CH, 'Warm evening light. Grandpa holds up a very long paper receipt that curls down to the floor, '
                  'scratching his head. A tear-off calendar hangs on a nail on the wall next to the door, its top page shows only '
                  'a small red heart. Chronos stands in front of it with his hands clasped behind his back, his head turned '
                  'towards the hanging calendar, quiet and thoughtful, his back half turned to Grandpa. He does not hold it.'),
    'rozdzial4': (GARAZ, GP + CH, 'Dawn, pale early light through the window. Grandpa, just woken up, sits on a stool at the '
                  'workbench and yawns hugely: mouth wide open, eyes squeezed shut, both arms stretched straight up above his '
                  'head, his face fully visible and NOT covered by his hands, glasses slightly crooked. Chronos stands beside him '
                  'with one eyebrow raised, half impressed.'),
    'rozdzial5': (KUCHNIA, GP + GM, 'Grandma stands calmly in front of the closed garage door on the right (the door with the small '
                  'window full of clocks), speaking to the door, her palm resting flat on the door, not on the handle. A thin line '
                  'of warm golden light leaks from under that door. On the round table a whole baked cheesecake with a golden top '
                  'and pale creamy filling, no fruit, cut with a cross into exactly four big equal quarters (two cuts only), all four pieces still there. All four chairs '
                  'around the table stay clearly visible and empty, including the right one. Grandpa stands fully visible on '
                  'the LEFT side of the kitchen, on the floor between the stove and the left chair, leaning towards the viewer '
                  'and whispering behind his hand, puzzled, glancing across at Grandma.'),
    'rozdzial6': (GARAZ, GP + CH, 'Evening. Chronos sits on a stool telling a story, Grandpa sits on a box listening. Above them, '
                  'like a memory cloud painted in soft sepia, a scene from the 1970s: a young man in a 1970s jacket seen from behind, '
                  'his face not visible, running down a street with a bouquet of flowers, petals and pigeons frozen still in the air.'),
    'rozdzial7': (KUCHNIA, GP + GM + CH, FIVE + 'Warm cosy afternoon. At the round table with all four chairs: Grandpa sits '
                  'proudly on the left chair, on time; Chronos sits a little awkwardly on the right chair in his toga, too big '
                  'for it; Grandma STANDS behind her empty back chair, holding the teal teapot by its handle and pouring tea from '
                  'the teapot spout into the fourth cup in front of Chronos. The front chair is empty. EXACTLY FOUR teacups and a '
                  'baked cheesecake (golden top, pale creamy filling, no fruit) on the table.'),
}
jobs = [{'id': 'p7_' + k, 'model': 'black-forest-labs/flux-3-image', 'endpoint': 'images', 'aspect': '16:9', 'refs': [CAST, room],
         'prompt': STY + REF + ROOM + who + CLK + 'Scene: ' + what} for k, (room, who, what) in SCENES.items()]
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
