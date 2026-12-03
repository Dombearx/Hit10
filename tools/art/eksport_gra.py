"""Grafiki do gry (2.12.2026): wybrane wycięcia z tools/art/out → app/assets.

- skiny: app/assets/skins/*.webp (WebP z przezroczystością, jakość 90) + skins/meta.json
  (meta ramek i części ze wszystkich partii, mapa baniek Klepsydry, drogi lontów Bomby);
- sceny fabuły: app/assets/story/<id>.jpg (wersje końcowe partii 7);
- portrety z minami: app/assets/portraits/*.webp;
- ikony: app/assets/icons/*.webp.

python3 tools/art/eksport_gra.py   (tools/art/.venv/bin/python, potrzebny Pillow)
"""
import json
import pathlib

from PIL import Image

A = pathlib.Path(__file__).parent
OUT = A / 'out'
APP = A.parent.parent / 'app' / 'assets'
SK = APP / 'skins'
SK.mkdir(parents=True, exist_ok=True)

# Skiny w grze (wybrane wersje z docs/21): części bez wersji odrzuconych w porównaniach.
SKIN_PARTS = {
    'partia1': '''porcelana_ramka mechanizm_ramka mech_kolo_duze mech_kolo_male mech_kolo_stal mech_balans mech_wychwyt
        bomba_ramka bomba_iskra bomba_sadza bomba_dym bomba_lont1 bomba_lont2 bomba_lont3
        szachy_ramka_tacka skoczek_patrzy skoczek_skacze skoczek_wstyd krol_spokoj krol_zadowolony krol_chwieje krol_zloty krol_mat
        fig_pionek fig_goniec fig_wieza fig_hetman''',
    'partia4': '''mosiadz_ramka pozytywka_ramka poz_nuta1 poz_nuta2 poz_nuta3 poz_falsz oltarz_ramka olt_swieca olt_swieca_zgaszona
        olt_plomien olt_plomien_duzy olt_dym olt_kreda bukiet_ramka buk_roza buk_stokrotka buk_platek_rozy buk_platek_stokrotki''',
    'partia5': '''scyz_ramka scyz_ostrze scyz_korkociag scyz_nozyczki scyz_otwieracz scyz_pila scyz_pilnik
        zdz_ramka zdz_wieczko zdz_wieczko_bok zdz_lancuszek zdz_blysk
        swi_ramka swi_moneta swi_oko_zamkniete swi_oko_wesole swi_ogonek1 swi_ogonek2 swi_kichniecie
        sto_ramka sto_rysa1 sto_rysa2 sto_rysa3 sto_okruch1 sto_okruch2 sto_szybka
        her_ramka her_chmurka her_chmura_deszcz her_slonce her_kropla her_para1 her_para2
        kle_ramka kalc_ramka kalb_gora kalb_dol kalb_gora_szeroka kalb_dol_szeroka kalb_gora_zlota kalb_dol_zlota''',
    'partia6': '''prz_ramka prz_glowa_sleep prz_glowa_watch prz_glowa_alert prz_glowa_pleased prz_glowa_wrath prz_glowa_gold
        prz_macka1 prz_macka2 prz_macka_cios prz_atrament prz_babel prz_babel_zloty
        pun_ramka pun_klepsydra pun_skrzydlo pun_skrzydlo_zlozone pun_okruszki
        pun_kawalek1 pun_kawalek2 pun_kawalek3 pun_kawalek4 pun_kawalek1_ugryziony pun_kawalek2_ugryziony
        pun_kawalek3_ugryziony pun_kawalek4_ugryziony
        pun_chronos_spokojny pun_chronos_zadowolony pun_chronos_brew pun_chronos_zachwyt pun_chronos_oczy''',
    'partia8': '''drewniak_ramka drw_dzieciol drw_dzieciol_stuk drw_wior drw_zoladz drw_lisc drw_trociny''',
    # skiny na dwa zegary (świnka, ołtarz) i ozdoby lontów Y
    'partia9': '''swi_para_ramka olt_para_ramka kle_medalion_ramka bomba_y4_ozdoba bomba_y5_ozdoba''',
    # łańcuszek Zegarka Dziadka w częściach (3.12.2026)
    'partia10': '''zdz_lan_ogniwo zdz_lan_klamra zdz_lan_belka''',
}
MAX_BEZEL, MAX_PART = 1024, 512


def webp(src, dst, limit):
    im = Image.open(src).convert('RGBA')
    k = limit / max(im.size)
    if k < 1:
        im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    im.save(dst, 'WEBP', quality=90, method=6)
    return im.size


meta, sizes = {}, {}
for p, names in SKIN_PARTS.items():
    m = json.load(open(OUT / p / 'cut' / 'meta.json'))
    for n in names.split():
        sizes[n] = webp(OUT / p / 'cut' / f'{n}.png', SK / f'{n}.webp', MAX_BEZEL if n.endswith('ramka') or 'ramka_' in n else MAX_PART)
    for k, v in m.items():
        if k in names.split() or k in ('pozytywka_gniazdo',):
            meta[k] = v
meta['_sizes'] = {k: list(v) for k, v in sizes.items()}
json.dump(meta, open(SK / 'meta.json', 'w'), separators=(',', ':'))
# mapa baniek Klepsydry i linie środka lontów Bomby (dane, nie obrazki)
(SK / 'kle_banki.json').write_text((OUT / 'partia5' / 'cut' / 'kle_banki.json').read_text())
fuses = json.load(open(OUT / 'partia1' / 'cut' / 'bomba_lont_drogi.json'))
fuses.update(json.load(open(OUT / 'partia9' / 'cut' / 'bomba_y_drogi.json')))   # lonty Y dwóch bomb
(SK / 'bomba_lont_drogi.json').write_text(json.dumps(fuses, separators=(',', ':')))

# sceny fabuły (partia 7, wersje końcowe 1280×720) pod nazwami z StoryArt
ST = APP / 'story'
ST.mkdir(exist_ok=True)
SCENES = {'prologue': 'prolog', **{f'chapter_{i}': f'rozdzial{i}' for i in range(1, 8)}}
for gid, src in SCENES.items():
    Image.open(OUT / 'partia7' / 'final' / f'{src}.png').convert('RGB').save(ST / f'{gid}.jpg', quality=86, optimize=True, progressive=True)

# portrety z minami (partia 2)
PO = APP / 'portraits'
PO.mkdir(exist_ok=True)
for f in sorted((OUT / 'partia2' / 'cut').glob('portret_*.png')):
    webp(f, PO / (f.stem.replace('portret_', '') + '.webp'), 384)

# ikony (partie 1 i 3): wszystkie ico_*, nazwy bez przedrostka
IC = APP / 'icons'
IC.mkdir(exist_ok=True)
for p in ('partia1', 'partia3'):
    for f in sorted((OUT / p / 'cut').glob('ico_*.png')):
        webp(f, IC / (f.stem[4:] + '.webp'), 256)

# ikony zegarów (partia 3, wybrane warianty z 3.10 i 3.11) pod identyfikatorami gry
ZEGARY = {
    'grandpa': 'zeg_grandpa', 'grandma': 'zeg_grandma', 'cuckoo': 'zeg_cuckoo',
    'metronome': 'zeg_metronome', 'watchmaker': 'zeg_watchmaker', 'sprintJudge': 'zeg_sprintJudge',
    'stationClock': 'zeg_stationClock', 'quartz': 'zeg_quartz', 'atomic': 'zeg_atomic_reaktor2',
    'gps': 'zeg_gps', 'pulsar': 'zeg_pulsar_obrecz', 'timeMachine': 'zeg_timeMachine',
    'schrodinger': 'zeg_schrodinger', 'chronos': 'zeg_chronos',
}
for gid, src in ZEGARY.items():
    webp(OUT / 'partia3' / 'cut' / f'{src}.png', IC / f'gen_{gid}.webp', 256)
# Echo: wybrany wariant A z 3.10 (moneta i jej odbicia), nie wersja z partii 1
webp(OUT / 'partia3' / 'cut' / 'ico_echo_monety.png', IC / 'echo.webp', 256)

tot = sum(f.stat().st_size for d in (SK, ST, PO, IC) for f in d.iterdir())
print(f'{len(sizes)} części skinów, {len(SCENES)} scen, ikony i portrety: {tot / 1e6:.1f} MB')
