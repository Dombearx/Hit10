"""Partia 11 (5.12.2026): wspólne skiny na dwa zegary z DUŻYMI tarczami (właściciel: tarcza
co najmniej jak Porcelana babci na dwóch zegarach, czyli cała grafika najwyżej ok. 5,5 promienia
tarczy szerokości). Otwory duże i blisko siebie, ozdoby nad i pod nimi, nie na boki.
Po 2-3 propozycje na skin do wyboru na makietach. Nano Banana 2.1.

python3 tools/art/partia11_jobs.py REFDIR && tools/art/.venv/bin/python tools/art/or_batch.py tools/art/out/partia11/jobs.json tools/art/out/partia11
REFDIR: obecne ramki z app/assets/skins na tle magenty (PNG, te same nazwy).
"""
import json
import pathlib
import sys

from partia4_jobs import STY, NB  # noqa: E402

A = pathlib.Path(__file__).parent
OUT = A / 'out' / 'partia11'
OUT.mkdir(parents=True, exist_ok=True)
R = sys.argv[1].rstrip('/') + '/'

TWO = ('Front view game skin for a mobile game with TWO stopwatch dials side by side, same art style, colours, '
       'materials, scale of details and line weight as the reference. COMPOSITION, very important: the two '
       'perfectly circular openings are LARGE, each opening is about 36% of the whole image width across; they '
       'sit side by side at exactly the same height, close together (the gap between them is about one fifth of '
       'an opening\'s diameter), centred horizontally, in the lower half of the image. On the far left and far '
       'right the object is only a slim rim around the openings, nothing big sticks out sideways. All bigger '
       'decoration goes ABOVE the openings, in the small space between them, and a little below them. The two '
       'openings are flat solid pure magenta (#FF00FF), no texture, no numbers, no hands, no text. The background '
       'around the object is also flat solid pure magenta (#FF00FF). Never use magenta or hot pink in the object '
       'itself. No glow, no halo, no cast shadow on the background. ')

CHRONOS_GAP = ('Leave the area right above the gap between the openings, at the top centre, EMPTY (magenta): a '
               'character will be drawn there later. ')

jobs = [
    # Punkt piąta: skrzydła nie na boki, jeden wspólny złoty przedmiot, miejsce na Chronosa.
    {'id': 'p111a_punkt_osemka', 'refs': [R + 'pun_ramka.png'], 'prompt': STY + TWO + CHRONOS_GAP +
     'The object is one shared golden laurel wreath that winds around BOTH openings like a figure eight, its '
     'leaves crossing in the middle between them; each opening has a polished gold watch-case rim inside the '
     'wreath and a small gold crown with a ring on top. One pair of golden feathered wings rises UPWARD from '
     'behind the top of the wreath, one wing above each opening, tips pointing up and slightly outward, never '
     'wider than the wreath.'},
    {'id': 'p111b_punkt_most', 'refs': [R + 'pun_ramka.png'], 'prompt': STY + TWO + CHRONOS_GAP +
     'The object is two gold pocket watch cases with laurel engraving joined into one piece by a short ornate '
     'gold bridge between them; a small golden hourglass sits upright on the bridge at the bottom centre. Behind '
     'each watch, a small folded golden wing rises straight up from the top of its case (wings folded upward like '
     'a crest, not spread sideways).'},
    {'id': 'p111c_punkt_tarcza', 'refs': [R + 'pun_ramka.png'], 'prompt': STY + TWO + CHRONOS_GAP +
     'The object is one wide golden cartouche (an ornate rounded gold plaque) holding both openings, each opening '
     'with its own polished gold rim; a laurel garland runs along its lower edge. One large pair of golden '
     'feathered wings spreads UP and outward from behind the top of the plaque like a heraldic crest, the wing '
     'tips above the outer edge of each opening, not beyond the plaque\'s width.'},
    # Świnka: krótsza i grubsza, duże bulaje blisko siebie.
    {'id': 'p112a_swinka_krotka', 'refs': [R + 'swi_para_ramka.png'], 'prompt': STY + TWO +
     'The object is one short, very fat, round glossy pink ceramic piggy bank seen from the side, the same pig '
     'character as the reference but much more compact: its body is only a little wider than the two openings '
     'together, the two big portholes fill almost the whole body, each with a thin ceramic rim. The head is small '
     'and tucked high on the upper left above the left porthole (snout, smiling eye, ear), the curly tail sits '
     'high on the upper right; four short stubby legs below; a gold-edged coin slot on the back above each '
     'porthole.'},
    {'id': 'p112b_swinka_przod', 'refs': [R + 'swi_para_ramka.png'], 'prompt': STY + TWO +
     'The object is one round, very fat glossy pink ceramic piggy bank seen from the front: its wide round belly '
     'holds the two big portholes side by side, each with a thin ceramic rim. The pig\'s friendly face (two small '
     'eyes, big snout, ears) peeks over the top in the middle above the gap between the portholes, a gold-edged '
     'coin slot on top of the head; four short stubby feet at the bottom; a little curly tail peeks out at the '
     'upper right. Same pink, shading and character as the reference pig.'},
    # Herbata: dwie RÓŻNE filiżanki razem, chmurka będzie jedna (kod).
    {'id': 'p113a_herbata_spodek', 'refs': [R + 'her_ramka.png'], 'prompt': STY + TWO +
     'The object is two DIFFERENT porcelain teacups seen from above, standing close together on one shared long '
     'oval saucer: the left cup is cream with a pink rose band and gold rim, the right cup is white with a blue '
     'onion pattern and blue rim. Each opening is the tea surface inside a cup (the cup rim around it is slim). '
     'The left cup\'s handle points up and to the left at the top left, the right cup\'s handle points up and to '
     'the right at the top right (short handles, they stay above the cups, not beside them). One silver teaspoon '
     'lies on the saucer below the gap between the cups, a sugar cube next to it.'},
    {'id': 'p113b_herbata_taca', 'refs': [R + 'her_ramka.png'], 'prompt': STY + TWO +
     'The object is a small round-cornered wooden serving tray with two DIFFERENT teacups seen from above side by '
     'side (left: cream cup with tiny pink flowers; right: pale mint cup with white polka dots). Each opening is '
     'the tea surface inside a cup with a slim rim. Above the cups at the top centre sits a small porcelain '
     'teapot with its spout pointing down towards the gap between the cups; cup handles point upward. A lace '
     'doily edge peeks out under the cups.'},
    {'id': 'p113c_herbata_spodki', 'refs': [R + 'her_ramka.png'], 'prompt': STY + TWO +
     'The object is two DIFFERENT teacups seen from above, each on its own saucer, the two saucers overlapping '
     'slightly in the middle: left cup cream with a gold rim and a pink rose, right cup sky blue with white '
     'daisies. Each opening is the tea surface inside a cup with a slim rim. Both handles point straight up at '
     'the top of each cup. A small jar of honey with a dipper stands above the overlap at the top centre.'},
    # Mechanizm: dużo zębatek widać, tarcze się nie zasłaniają.
    {'id': 'p114a_mech_plyta', 'refs': [R + 'mechanizm_ramka.png'], 'prompt': STY + TWO +
     'The object is one wide open watch movement: a brass and steel plate in which both openings sit, each '
     'opening framed by a slim polished silver bezel with tiny red ruby jewels. Around and between the openings '
     'the movement is exposed: many interlocking brass and steel gears, a balance wheel at the top centre, '
     'bridges with blued screws and ruby jewels, most of the gears ABOVE the openings and in the gap between '
     'them. Two silver stopwatch push buttons on top.'},
    {'id': 'p114b_mech_przekladnia', 'refs': [R + 'mechanizm_ramka.png'], 'prompt': STY + TWO +
     'The object is two slim polished silver stopwatch cases (each with one push button on top), their rims '
     'almost touching, linked by a visible gear train: a chain of three meshing brass gears sits in the gap and '
     'climbs above the two cases, with a larger steel gear and a small balance wheel at the top centre. Thin '
     'gold rings with tiny ruby jewels just inside each silver rim.'},
    {'id': 'p114c_mech_szkielet', 'refs': [R + 'mechanizm_ramka.png'], 'prompt': STY + TWO +
     'The object is a skeleton double chronograph: two openings with slim silver rims inside one shared openwork '
     'silver frame shaped like a wide rounded arch; through the openwork you see brass gears, springs and ruby '
     'jewels, mostly in the arch above the openings and below them. Three silver push buttons on top: one above '
     'each opening and one in the middle.'},
    # Scyzoryk: jeden wspólny kawałek, narzędzia nie mogą się ciąć o drugi zegar.
    {'id': 'p115a_scyz_trzonek', 'refs': [R + 'scyz_ramka.png'], 'prompt': STY + TWO +
     'The object is one long red Swiss army pocket knife handle (a wide rounded rectangle with round ends) lying '
     'horizontally, glossy red with steel rivets and a steel liner edge; the two openings are cut into it, each '
     'with a slim steel rim. A small white cross on a red shield sits in the middle between the openings. Folded '
     'tools rest along the top edge of the handle: a blade, scissors and a corkscrew, just peeking out.'},
    {'id': 'p115b_scyz_dwa', 'refs': [R + 'scyz_ramka.png'], 'prompt': STY + TWO +
     'The object is two glossy red rings with steel rivets (like the reference) joined by a short steel plate in '
     'the middle carrying a small white cross shield; a steel keyring loop hangs from the top centre. The rings '
     'are slim on the outer sides.'},
    {'id': 'p115c_scyz_otwarty', 'refs': [R + 'scyz_ramka.png'], 'prompt': STY + TWO +
     'The object is one wide red Swiss army knife body holding both openings, with its tools fanned out UPWARD '
     'from the top edge like a crown: blade, saw, scissors, bottle opener, corkscrew, all pointing up above the '
     'openings, none to the sides. Steel rivets, a small white cross shield in the middle below the gap.'},
    # Pozytywka: jedna wspólna.
    {'id': 'p116a_pozyt_skrzynka', 'refs': [R + 'pozytywka_ramka.png'], 'prompt': STY + TWO +
     'The object is one wide red-lacquered wooden music box seen from the front, with small gold flower '
     'decorations; both openings are set in its front, each with a slim gold rim. Between and below the openings '
     'a small glass window shows the brass comb and pinned cylinder. On top in the middle there is one empty '
     'round brass socket for a winding key (the key itself is NOT drawn). Two little brass feet at the bottom.'},
    {'id': 'p116b_pozyt_wieko', 'refs': [R + 'pozytywka_ramka.png'], 'prompt': STY + TWO +
     'The object is one music box with its lid open upward behind it: the open lid rises above the openings, '
     'its inside lined with red velvet and a small oval mirror at the top centre. The box front holds both '
     'openings with slim gold rims; a brass comb and cylinder are visible in the gap between them. Red lacquer '
     'with gold flowers like the reference.'},
    {'id': 'p116c_pozyt_walek', 'refs': [R + 'pozytywka_ramka.png'], 'prompt': STY + TWO +
     'The object is two slim red-lacquered rings (like the reference, gold flowers, a brass push button on top '
     'of each) joined by a brass music box mechanism lying across the gap between them: a pinned brass cylinder '
     'and a steel comb, with a small brass fly-wheel above it at the top centre.'},
    # Zegarek Dziadka: nowy pomysł na parę (stara klapka pośrodku nie miała sensu).
    {'id': 'p117a_zegarek_medalion', 'refs': [R + 'zdz_ramka.png'], 'prompt': STY + TWO +
     'The object is one opened double gold locket pocket watch, open like a book: two round engraved gold cases '
     'side by side joined in the middle by one small vertical gold hinge, each case holding one opening with a '
     'slim rim. One gold crown with a bow ring sits on top of the left case; a short gold chain runs from the '
     'bow ring over the top and hangs down a little at the top right.'},
    {'id': 'p117b_zegarek_lancuch', 'refs': [R + 'zdz_ramka.png'], 'prompt': STY + TWO +
     'The object is two engraved gold pocket watches hanging side by side from one shared gold chain: the chain '
     'comes down from a single gold T-bar at the top centre and splits into two short strands, each hooked to '
     'the bow ring on its watch\'s crown. Each watch holds one opening with a slim rim.'},
    {'id': 'p117c_zegarek_stojak', 'refs': [R + 'zdz_ramka.png'], 'prompt': STY + TWO +
     'The object is a small dark wooden watch display stand: a low curved wooden arch with a little brass hook '
     'on each side from which two engraved gold pocket watches hang by their bow rings, side by side, almost '
     'touching. Each watch holds one opening with a slim rim. The arch is above the watches, its base runs '
     'below them.'},
    # Kalendarz dworcowy: jedna większa tablica.
    {'id': 'p118a_kal_tablica', 'refs': [R + 'kalc_ramka.png'], 'prompt': STY + TWO +
     'The object is one wide railway station clock board: a black painted steel panel with rivets and rounded '
     'corners holding both openings, each with a slim chrome rim. Above the gap, at the top centre, is a wide '
     'split-flap date display with three empty cream flap windows (no letters, no numbers) in a dark frame. '
     'The board hangs from a wrought iron wall bracket at the top.'},
    {'id': 'p118b_kal_dwustronny', 'refs': [R + 'kalc_ramka.png'], 'prompt': STY + TWO +
     'The object is a station platform clock housing: two round black steel clock cases with chrome rims, '
     'joined by a black steel box in the middle; the box rises above them and carries a split-flap date display '
     'with three empty cream flap windows (no letters, no numbers); the whole thing hangs from one wrought iron '
     'bracket at the top centre.'},
    {'id': 'p118c_kal_odjazdy', 'refs': [R + 'kalc_ramka.png'], 'prompt': STY + TWO +
     'The object is a wide dark green railway departures board with a thin brass edge, holding both openings '
     'with slim black-and-chrome rims; across the top runs a row of three empty cream split-flap windows (no '
     'letters, no numbers); two small round station lamps on the top corners.'},
    # Przedwieczny: połączenie między pierścieniami (głowa rysowana w kodzie pośrodku).
    {'id': 'p119a_przed_macka', 'refs': [R + 'prz_ramka.png'], 'prompt': STY + TWO + CHRONOS_GAP +
     'The object is two teal barnacled porthole rings like the reference, joined: one thick purple tentacle '
     'winds under and around both rings in a figure eight, passing through the gap between them; smaller '
     'tentacle tips curl around the rings\' tops. Brass bolts on top of each ring.'},
    {'id': 'p119b_przed_rafa', 'refs': [R + 'prz_ramka.png'], 'prompt': STY + TWO + CHRONOS_GAP +
     'The object is two teal barnacled porthole rings like the reference, fused into one piece by a crusty '
     'bridge of coral, barnacles and seaweed in the gap between them and along the bottom; two purple tentacles '
     'wrap around the bridge. Brass bolts on top of each ring.'},
    # Bomba: dwie bomby naprawdę połączone.
    {'id': 'p1110a_bomba_blizniak', 'refs': [R + 'bomba_ramka.png'], 'prompt': STY + TWO +
     'The object is one black cast-iron twin bomb shaped like a fat peanut: one body with two round bulges, a '
     'porthole opening in each with a slim rim of rivets; one single iron fuse cap on top in the middle above the '
     'waist (no fuse rope drawn), small rivets along a seam.'},
    {'id': 'p1110b_bomba_opaska', 'refs': [R + 'bomba_ramka.png'], 'prompt': STY + TWO +
     'The object is two round black cast-iron bombs touching side by side, strapped together by one riveted '
     'iron band around their middles; each has one opening with a slim rim. A single iron fuse cap sits on the '
     'band at the top centre between them (no fuse rope drawn).'},
    # Bukiet: inne kwiaty po drugiej stronie.
    {'id': 'p1111_bukiet_inne', 'aspect': '1:1', 'refs': [R + 'bukiet_ramka.png'], 'prompt': STY +
     'Redraw the reference stopwatch dial frame overgrown with ivy EXACTLY the same shape, size, position, frame '
     'and ivy, but replace the red roses and white daisies with different flowers: blue cornflowers, yellow '
     'buttercups and small lilac sprigs, in the same places and sizes. The round opening and the background stay '
     'flat solid pure magenta (#FF00FF). No glow.'},
]
for j in jobs:
    j['model'] = NB
    j.setdefault('aspect', '5:4')
json.dump(jobs, open(OUT / 'jobs.json', 'w'), indent=1, ensure_ascii=False)
print(len(jobs), 'jobs')
