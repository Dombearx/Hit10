"""Partia 2 (docs/20): portrety z minami do fabuły, Flux 3, arkusz postaci jako referencja.

python3 tools/art/partia2_jobs.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia2/jobs.json tools/art/out/partia2
Miny wybrane z didaskaliów w fabule (app_pl.arb: prologue, chapter_N, story_*, welcomeLine_N).
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia2'
OUT.mkdir(parents=True, exist_ok=True)
STYLE = (A / 'style_b.txt').read_text().strip()
REF = str(A / 'out' / 'postacie' / 'flux3_cast.png')

SHEET = ('Character expression sheet: a 2x2 grid of four head-and-shoulders portraits of the SAME character, '
         'exactly as drawn in the reference model sheet (same face, same clothes, same colours, same proportions). '
         'Each portrait is the same size and framing, face centred and looking slightly towards the viewer, '
         'on plain warm off-white paper with wide empty margins between the four, no frames, no borders, no text. ')

CHARS = {
    'dziadek': ('Grandpa from the reference: short bald round old man, big bushy white moustache, round glasses, '
                'brown cardigan over cream shirt, golden pocket watch chain.',
                ['top left: calm and content, gentle smile under the moustache',
                 'top right: sleepy, yawning wide, eyes squeezed shut',
                 'bottom left: conspiratorial, whispering behind his hand, one eyebrow raised, eyes to the side',
                 'bottom right: astonished, eyebrows shot up, glasses slipping down his nose, mouth open in an O']),
    'babcia': ('Grandma from the reference: small sweet old woman, grey hair bun with ONE pencil stuck in it, round glasses, '
               'lavender cardigan, cream apron.',
               ['top left: warm and kind, soft smile, rosy cheeks',
                'top right: firm and knowing, chin up, lips pressed in a small confident smile, one eyebrow raised',
                'bottom left: wistful, looking down to the side, quiet sad little smile',
                'bottom right: laughing heartily, eyes crinkled shut, hand near her mouth']),
    'chronos': ('Chronos from the reference: very tall ancient titan god of time, long white beard and hair, golden laurel wreath, '
                'white toga with gold trim, bare muscular shoulders. Eyes open in all four.',
                ['top left: stern and aloof, heavy brows, level unsmiling gaze, mouth a firm line',
                 'top right: offended, nose up, looking away to the side, arms crossed',
                 'bottom left: frozen in surprise, eyes wide, brows raised, mouth slightly open under the beard',
                 'bottom right: moved despite himself, softened eyes glistening, looking aside, the smallest reluctant smile']),
}

jobs = []
for cid, (who, moods) in CHARS.items():
    jobs.append({'id': f'p22_miny_{cid}', 'model': 'black-forest-labs/flux-3-image', 'endpoint': 'images', 'aspect': '1:1',
                 'refs': [REF], 'prompt': f'{STYLE} {SHEET}{who} The four expressions: ' + '; '.join(moods) + '.'})
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs ->', OUT / 'jobs.json')
