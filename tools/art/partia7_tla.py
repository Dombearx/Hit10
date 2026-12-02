"""Partia 7b: stałe wnętrza do scen fabuły (kuchnia Babci, garaż Dziadka), Flux 3, styl B. Puste, bez postaci.
Sceny generuje potem partia7_jobs.py z tłem jako drugim wzorem, żeby pokoje wyglądały zawsze tak samo.
python3 tools/art/partia7_tla.py && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia7/jobs_tla.json tools/art/out/partia7
"""
import json
import pathlib

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia7'
OUT.mkdir(parents=True, exist_ok=True)
STY = open(A / 'style_b.txt').read().strip() + ' '
EMPTY = 'An empty room with NO people and no animals, a background for later scenes, wide shot, eye-level camera, front view of the back wall. '
CLK = 'Every clock has a completely blank face with only two hands, no numbers and no marks. '
TLA = {
    'tlo_kuchnia': 'A cosy old grandmother\'s kitchen. Centre: a round wooden table with a cream tablecloth and four wooden chairs '
                   'around it, nothing on the table. On the back wall: a round wall clock above the table, a window with a small '
                   'potted plant on the sill on the left, simple shelves with jars and teapots. On the right wall a plain closed '
                   'brown wooden door to the garage. On the far left a small old stove and a kitchen cupboard in muted teal. '
                   'Warm cream walls, wooden floor. Calm, uncluttered, plenty of plain wall.',
    'tlo_garaz': 'An old grandfather\'s garage workshop. Centre-left: a long sturdy wooden workbench with a few tools, a vice and '
                 'a small lamp. Back wall: wooden shelves full of many different old clocks (alarm clocks, mantel clocks, a cuckoo '
                 'clock), a window in the middle. On the right a small separate wooden table, empty (later used as an altar). On '
                 'the far right a plain closed door to the house. Grey concrete floor, cream plaster walls, a few boxes under the '
                 'bench. Tidy enough to read clearly, plenty of plain wall.',
}
# (2.12, poprawka) drzwi do garażu muszą być czytelne: edycja gotowej kuchni, reszta bez zmian
EDIT = {'tlo_kuchnia2': ('tlo_kuchnia', 'Keep this exact kitchen unchanged: same furniture, same places, same colours, same camera, '
         'the round table with all four chairs. Change ONLY the door on the right so it is clearly the door to the garage '
         'workshop: a sturdier dark wooden door with a small square glass window at eye level through which shelves full of '
         'old clocks are visible, a small brass gear-shaped sign on the door, a doormat in front of it. Every clock has a '
         'blank face with only two hands, no numbers. No people.')}
jobs_e = [{'id': k, 'model': 'black-forest-labs/flux-3-image', 'endpoint': 'images', 'aspect': '16:9',
           'refs': [str(OUT / (src + '.png'))], 'prompt': STY + v} for k, (src, v) in EDIT.items()]
json.dump(jobs_e, open(OUT / 'jobs_tla2.json', 'w'), indent=1, ensure_ascii=False)
jobs = [{'id': k, 'model': 'black-forest-labs/flux-3-image', 'endpoint': 'images', 'aspect': '16:9',
         'prompt': STY + EMPTY + CLK + v} for k, v in TLA.items()]
json.dump(jobs, open(OUT / 'jobs_tla.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
