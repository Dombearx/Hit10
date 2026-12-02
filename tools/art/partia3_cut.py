"""Tnie arkusze partii 3 (tło magentowe) na pojedyncze ikony PNG.

tools/art/.venv/bin/python -I tools/art/partia3_cut.py -> out/partia3/cut/ico_<id>.png (id jak w tools/grafika/dane_ikony.js)
Magenta nie występuje w rysunkach, więc dziury w środku (pętle, szpary) wycinamy wszędzie.
"""
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from key_bg import bbox_crop, demagenta, drop_strays, key  # noqa: E402

D = pathlib.Path(__file__).parent / 'out' / 'partia3'
C = D / 'cut'
C.mkdir(exist_ok=True)

SHEETS = {
    'p31_pasek': (3, 3, ['ustawienia', 'osiagniecia', 'statystyki', 'pomoc', 'kupno', 'ad_tv', 'ad_turbo', 'ad_bag', 'notify']),
    'p32_okna': (3, 3, ['welcome', 'cloud', 'a_income', 'a_clocks', 'a_playTime', 'a_daily', 'a_blindPerfects', 'a_earned', 'a_rounds']),
    'p33_umiejetnosci': (3, 3, ['power', 'fastForward', 'ticking', 'wideEye', 'magnet', 'luck', 'goldenTouch', 'zablokowane', 'ch_skillLevels']),
    'p34_perki': (3, 3, ['headStart', 'muscleMemory', 'habit', 'longNap', 'deepSleep', 'goldRush', 'shieldRecharge', 'comboFloor', 'autoBuyer']),
    'p35_perki_wyzwania': (3, 3, ['daredevil', 'unlockSchrodinger', 'secondClock', 'ch_great', 'ch_streak', 'ch_perfectWindow', 'ch_hitEarnings', 'ch_milestones', 'a_perfectStreak']),
    'p36_wyczyny_v2': (3, 3, ['h_stubborn', 'h_atomic', 'f_goldenFast', 'f_goldenFrenzy', 'f_dailyWeek', 'f_offlineFull', 'f_bothClocks', 'f_allPerks', 'f_noHands']),
    'p37_sezony_v2': (3, 3, ['s_valentine', 's_easter', 's_summer', 's_fiveDay', 's_halloween', 's_christmas', 's_newYear', 'echo_v1', 'unlockChronos']),
    'p38_zegary': (3, 3, ['zeg_grandpa', 'zeg_grandma', 'zeg_cuckoo_v1', 'zeg_metronome', 'zeg_watchmaker', 'zeg_sprintJudge', 'zeg_stationClock', 'zeg_quartz', 'zeg_atomic_v1']),
    'p39_zegary': (3, 2, ['zeg_gps', 'zeg_pulsar_v1', 'zeg_timeMachine', 'zeg_schrodinger', 'zeg_chronos', 'zloty_zegarek_dziadka']),
    # poprawki po uwagach (warianty do wyboru)
    'p3x_poprawki': (3, 2, ['echo_monety', 'echo_gora', 'zeg_cuckoo', 'zeg_atomic_tarcza', 'zeg_atomic_lab', 'zeg_pulsar_smiglo']),
    'p3x_pulsar': (3, 2, ['zeg_pulsar_niebo', 'zeg_pulsar_pierscienie', 'zeg_pulsar_obrecz', None, None, None]),   # model narysował dwa rzędy
}
HALO = {'zeg_pulsar_v1': 6}   # różowa poświata pulsara (edycja nie przeszła, zabrakło kredytu)


for name, (cols, rows, outs) in SHEETS.items():
    img = Image.open(D / f'{name}.png').convert('RGB')
    w, h = img.size
    for i, o in enumerate(outs):
        if not o:
            continue
        x, y = i % cols, i // cols
        cell = img.crop((x * w // cols, y * h // rows, (x + 1) * w // cols, (y + 1) * h // rows))
        im = key(cell, tol=70, holes=1, halo=HALO.get(o, 0))
        prefix = '' if o.startswith(('zeg_', 'zloty_')) else 'ico_'   # stare nazwy bez _v1 usunięte niżej
        bbox_crop(demagenta(drop_strays(im)), pad=6).save(C / f'{prefix}{o}.png')
print('ok')
