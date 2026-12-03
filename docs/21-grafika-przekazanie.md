# 21 — Grafika: stan prac i przekazanie (1.12.2026)

Do wczytania na początku nowej rozmowy. Plan partii i dziennik kosztów:
[20-grafika-plan.md](20-grafika-plan.md). Decyzje i zasady:
[19-grafika-decyzje.md](19-grafika-decyzje.md).

## Jak uruchomić podgląd

- Serwer: `GRAFIKA_HOST=0.0.0.0 python3 tools/grafika/serwer.py`, adres
  http://192.168.50.30:8770 (po restarcie komputera trzeba go włączyć).
- Zakładka **Wygenerowane**: wszystkie partie, oryginały, wycięcia, opisy.
  Oceny i uwagi użytkownika zapisują się w `tools/grafika/opinie.json`
  (klucze `gen:<id>`, `ico:<id>`, `skin:<id>`). Czytać przed każdą partią.
- **Plansza skinów**: `tools/grafika/plansza.html`. Adres z parametrami:
  `#<skin>?mult=3&stan=golden,blind&wynik=perfect|exact|miss&czas=3.2&znika=4`.
- Zrzuty w czasie rzeczywistym (headless Chrome przez CDP): skrypty
  `shot.mjs`, `burst.mjs`, `evalshot.mjs` w scratchpadzie (do odtworzenia,
  jeśli zniknie). Zwykłe `--screenshot` z wirtualnym czasem psuje animacje.

## Co jest zrobione

| Partia | Co | Koszt | Stan |
|---|---|---|---|
| 1 | Wzorce interfejsu: postacie (1.1), 27 ikon, skiny Porcelana, Mechanizm, Bomba, Zegar szachowy | $0,59 | przyjęte |
| 2 | Portrety z minami (3 × 4) do fabuły + arkusz postaci v2 (Dziadek bez brody) | $0,37 | przyjęte |
| 3 | 78 ikon (pasek, okna, umiejętności, perki, wyzwania, wyczyny, sezony, 14 zegarów) + karta 3.10 z wariantami | $0,56 | **czeka na wybór wariantów 3.10** |
| 4 | Skiny rzadkie: Mosiądz, Pozytywka, Ołtarz, Bukiet z 1974 | ok. $0,65 z poprawkami | Pozytywka i Bukiet zaakceptowane w rozmowie; reszta do oceny w przeglądzie |
| 5–7 | Skiny epickie i legendarne, sceny fabuły | zob. docs/20 | w grze (gałąź `grafika-w-grze`) |

Konto OpenRouter: ok. **$10,1** (doładowane do $55 łącznie). Wydane na
grafikę razem ok. $4,9.

## Otwarte sprawy

1. **Karta 3.10 i 3.11**: wybrane Echo A, Pulsar A (strzałki usunięte, oryginał
   `zeg_pulsar_obrecz_strzalki.png`), Kukułka OK. Atomowy: wybrany **Reaktor 2**
   z karty 3.11 (`zeg_atomic_reaktor2.png`).
   **Zegar szachowy**: na planszy przełącznik wersji zbitych figur (obecna /
   A / B / C). **Wybrana C: wszystko w tacce** (`szachy_ramka_tacka.png`).
   Skoczek, król i zbite figury stoją w tacce, przednia krawędź tacki jest
   rysowana drugi raz nad nimi (od 1,555 R pod środkiem). W spoczynku skoczek
   i król kołyszą się na boki wokół podstawy, nie podskakują. Skok przy 5.00
   jest niski, po tacce (łuk na górę przeleciałby przez cyfry).
2. **Partia 5: skiny epickie**: wygenerowana i wycięta (`tools/art/partia5_jobs.py`,
   `partia5_cut.py`, części w `out/partia5/cut` z `meta.json`). Na planszy
   testowej wszystkie 7 (`plansza.html#scyzoryk`, `#zegarek`, `#swinka`,
   `#stoper`, `#herbata`, `#klepsydra`, `#kalendarz`). Zachowanie jest w
   `tools/grafika/skiny5.js`: haki back / overFace / bezel / front / result /
   xf (ruch całego skina po wyniku) / box. Położenia w promieniach tarczy.
   Do oceny w przeglądzie: `gen:p51`–`p57`. Uwagi: ramka Herbaty ma koronkę i
   przyciski stopera na filiżance, Kalendarz przyciski po bokach (zostawione,
   do decyzji). Rysy Stopera tylko przy brzegu szybki (r 0,84), żeby nie
   wchodziły na cyfry.
   Po uwagach z 2.12: Świnka przyjęta. Wersje do porównania przełącza się
   na planszy (hak `wersje`, `bezelFor`, adres `#kalendarz?wersja=b`):
   Kalendarz A / B, Scyzoryk „kod” / „rys”. Uwagi pisze się na planszy w
   okienku ✎ Uwagi (klucz `plansza:<skin>` w `opinie.json`). Cięcie poprawek:
   `tools/art/partia5b_jobs.py`, `partia5b_cut.py`; mapa baniek Klepsydry:
   `tools/art/klepsydra_banki.py`. Portret młodej Babci (`zdz_portret`) na razie
   nieużywany (5.00 Zegarka to teraz zamknięcie wieczka z okienkiem).
3. **Partia 6: skiny legendarne** (wygenerowane 2.12, $0,17): `tools/art/partia6_jobs.py`,
   `partia6_cut.py` (cięcie, klepsydra z koronki jako `pun_klepsydra`, uchwyt za nią
   dorysowany z elips dopasowanych do krawędzi), zachowanie w `tools/grafika/skiny6.js`
   (te same haki co skiny5.js), plansza `#przedwieczny`, `#punkt`. Oceny `gen:p61`, `gen:p62`.
   Po uwagach (2.12): `unhole()` w cięciu usuwa szare tło z dziur między mackami; otwór
   koperty Punktu był owalny (pasek chował się u góry i u dołu), więc cięcie rozciąga go
   promieniowo do okręgu (od r = 1,5 obraz bez zmian); sernik krojony na ćwiartki w kodzie
   (`drawCake`, przekroje dorysowane).
   Wybrane po porównaniu (2.12): Przedwieczny `przed` (cała głowa przed ramką, poza tarczą),
   Punkt piąta `kaw`: 4 osobne, różne kawałki (`pun_kawalek1–4`, `_ugryziony`, z
   `p62b_serniki`), lekko przekrzywione; przy pudle zjadane od ostatniego: ugryzienie,
   okruszki nad kawałkiem, znika. Inne wersje zostały w kodzie (`?wersja=`).
   Perspektywa (po próbach): kawałki spłaszczone w pionie do 0,66, dwa rzędy po skosie,
   talerz poszerzony 1,3× (`SLICES2` w skiny6.js). Cień każdego kawałka to jego rozmyta
   sylwetka spłaszczona na talerz, zawsze w prawo w dół (światło z lewej góry, `SH`).
   Wybrane z partii 5 (2.12): Kalendarz Dworcowy (`c`), Scyzoryk z większymi narzędziami
   (`duze`); pozostałe wersje zostały w kodzie bez przełącznika (`?wersja=`).
4. **Partia 7: sceny fabuły** (2.12, $0,53): `tools/art/partia7_jobs.py` (Flux 3 przez
   /images, wzór postaci `out/postacie/flux3_cast_v2.png`), wyniki `out/partia7/p7_*.png`,
   po `post_grain.py` w `out/partia7/final/*.png` (1280×720). Przegląd: `dane_partia7.js`.
   Każda scena = pierwszy kadr rozmowy z `app_pl.arb`; rozdział 7 z Chronosem przy stole.
   Wskazówki do promptów: „Only ONE person” przy jednej postaci, „EXACTLY FOUR teacups”,
   zegar „completely blank face, no numbers”, sernik „golden top, pale creamy filling, no fruit”.
   Stałe wnętrza (2.12): `partia7_tla.py` → `out/partia7/tlo_kuchnia.png`, `tlo_garaz.png`;
   każda scena ma je jako drugi wzór („keep exactly this room…”), więc pokoje są zawsze
   takie same (kuchnia: `tlo_kuchnia2`, drzwi do garażu z okienkiem zegarów). W ROOM stoi reguła o
   czterech krzesłach i całych postaciach przed meblami; FIVE ustawia zegar na piątą. Wersje końcowe: `partia7_final.py` (przybliżenie na akcję + post_grain).
   `story_prompts.json` jest nieaktualny (stary styl i kolejność rozdziałów). Po premierze:
   motywy i skiny za osiągnięcia.
5. **W grze (2.12, gałąź `grafika-w-grze`)**: `tools/art/eksport_gra.py` przenosi
   wybrane wersje do `app/assets/skins/` (WebP, `meta.json`, dane Klepsydry i lontu),
   `app/assets/story/`, `app/assets/portraits/`, `app/assets/icons/`. Skiny w
   `app/lib/skins/` (przeniesione z planszy: `skins_rare`, `skins_classic`, `skins_epic`,
   `skins_legend`; wspólne rysowanie i cząstki w `art_skin.dart`, dźwięki z kodu w
   `skin_sound.dart`, warstwy i układ w `art_dial.dart`). Mapowanie identyfikatorów gry
   na skiny: `createArtSkin`. Nowe tarcze: `bouquet` (30 dni z premią), `finale`
   (7 pętli). Portrety wybiera `storyPortrait` (didaskalia, potem interpunkcja).
   Ikony: `EmojiArt('icons/<id>')`. Kropki sprężyny poprawione (4,6 px, kontur).
6. **Rozmiar tarczy ze skinem (decyzja 2.12.2026)**: skin zawsze widać w całości, tarcza
   maleje tak, żeby skin zawsze zmieścił się cały (`Stage.radiusOf`); za to arena ze skinem dostaje 63% wysokości, więc na telefonie tarcza ma co najmniej ok. 56% zwykłej (Punkt piąta, Mechanizm, Kalendarz), większość 65–80%. Tarcza stoi na środku
   areny w poziomie, a cały skin na środku w pionie (równe odstępy nad i pod). Miejsce
   skina w spoczynku i w trakcie rundy jest zmierzone z pikseli (`artLayoutBoxes`
   w `art_dial.dart`, pilnuje tego `test/art_layout_test.dart`). Reakcje mogą na chwilę
   wyjść dalej i są cięte na brzegu areny. Pauza, Turbo i Złota Sekunda przeszły do
   nagłówka (Turbo i Złota Sekunda obok licznika Tiki, pauza między K/s a ceną 5.00), a
   arena przy skinie dostaje 60% wysokości. Klepsydra (7,5 R) rysuje się cała jako
   półprzezroczyste tło ekranu (`ArtSkin.backdrop`, `SkinBackdrop`); arena rysuje
   w pełnym kolorze tylko jej tarczę. Dymki zegarów są pod tarczą.
7. **Ikony**: wszystkie wybrane w przeglądzie są w grze, także 14 zegarów (`gen_*`,
   warianty z kart 3.10 i 3.11). Stare nazwy emoji, które mają malowany odpowiednik,
   kierują do niego w `EmojiArt.file` (`_painted` w `catalog.dart`); pilnuje tego
   `test/icons_test.dart`.

8. **Drewniak, Klasyczna i kreski (2.12.2026)**: Drewniak jest teraz malowany (partia 8,
   `skins_wood.dart`, dzięcioł stuka w koronkę co sekundę rundy, w trybie Na ślepo nie).
   Klasyczna ma koronkę i przyciski rysowane kodem (`paintCrown`, `DialSkin.crown`) i ciepły
   gradient. Wszystkie malowane tarcze mają 10 bladych kresek w kolorze cyfr
   (`ArtSkin.tickColor`). Nowa góra ekranu to wariant A (makiety w
   `tools/art/out/uklad/makiety.jpg`): osiągnięcia i tarcze z lewej, saldo i K/s pośrodku,
   paradoks i menu ☰ (statystyki, pomoc, ustawienia) z prawej, sprężyny tuż pod
   osiągnięciami i tarczami, tej samej szerokości, kropki obok liczby; wyzwania i sezon z lewej (3.12);
   na arenie przycisk „Bonusy” (Turbo i Złota Sekunda w okienku) i pauza w rogach, cena 5.00
   w linii COMBO.
9. **Dwa zegary (2–3.12.2026)**: zwykłe skiny to dwie kopie; zaawansowane dostają wersje
   na parę (`skins_pair.dart`, `HourglassPair` w `skins_epic.dart`): jeden obraz na obie
   tarcze, każda tarcza ma swój obiekt skina (`side`), widzą się przez `SkinPair`
   (`ArtSkin.mate`). Układ: `artPairLayouts` w `art_dial.dart` (tarcze ±sep R od środka
   areny, pudełko całości), `Stage.pairFor`; wspólny zegar sceny `Stage.clock`.
   Zrobione: Świnka (jedna świnia, `swi_para_ramka`), Ołtarz (jedna płyta, ∞ z kredy
   przy dwóch 5.00 w 10 s, `olt_para_ramka`), Bomba (lont Y rysowany kodem, linie z
   `bomba_y1–5`, węzeł i obejma jako `bomba_y4/5_ozdoba`), Zegarek Dziadka (wspólna
   klapka z szybką pośrodku), Klepsydra (jedna w tle z otwartą szyjką, tarcze w ramkach
   `kle_medalion_ramka`, trafienia ją rozkręcają, `ArtSkin.underlay`). Grafiki: partia 9
   (`partia9_jobs.py`, `partia9_cut.py`, $0,12). Podgląd: `tools/art/out/uklad/dwa_v1.jpg`.
   3.12: także Szachy (dwie ramki na jednej tacy z trzech kawałków, skoczek z lewej, król
   z prawej, zbite figury pośrodku), Kalendarz (jedna tablica pośrodku, pierścienie z
   odbitej dolnej połowy), Punkt piąta (skrzydło na zewnątrz każdego wieńca, jeden Chronos
   i jeden talerz pośrodku), Przedwieczny (jedna głowa pośrodku, prawy pierścień odbity),
   Bukiet (lewy wieniec odbity, girlanda pośrodku). Podgląd: `tools/art/out/uklad/dwa_v2.jpg`.

## Zasady wypracowane w tej rozmowie

- **Każdy skin reaguje na wszystkie wyniki**, stopniowo: 5.00 > PERFEKT > ŚWIETNIE >
  DOBRZE > pudło. ŚWIETNIE to mała wersja PERFEKTU (podnosi mnożnik o 0,25, więc ma
  być widać), DOBRZE to ledwie widoczne „przyjąłem”, ale zawsze coś (gwiazdka, drgnięcie, dźwięk). Wyjątek:
  Mechanizm (pieczęć „Szwajcarska precyzja”), gdzie DOBRZE się nie liczy, więc
  zgrzyt. W szkicach nowych skinów pola ŚWIETNIE i DOBRZE są obowiązkowe. Opisy na
  planszy: `MID` w `plansza.html`.

**Generowanie i wycinanie**
- Generować z tłem **magentowym** (#FF00FF), również twarz tarczy.
  Wycinanie po kolorze: `key_bg.key(..., holes=1)` + `demagenta` +
  `drop_strays`. Szare tło myliło się z chmurą, szkłem i stalą.
- Okrąg tarczy z ramki: dopasowanie koła do wewnętrznej krawędzi
  z odrzucaniem ozdób (`partia4_cut.py`, funkcja `bezel`). Wynik zapisywany
  w `meta.json`.
- Przy niskim saldzie OpenRouter zwraca HTTP 402. Wtedy puszczać zlecenia
  po jednym, najwyżej około 4 równolegle.
- Edycje Nano Banana potrafią zepsuć sąsiednie elementy arkusza. Brać
  każdy element z najlepszej wersji (np. `ZRODLO` w `partia2_cut.py`).
- Gdy model nie umie narysować czegoś geometrycznie (kluczyk z góry),
  rysować to kodem w tym samym stylu: kontur `#3B2410`, połysk, stałe
  światło.

**Wygląd i efekty**
- Poświata i blask zawsze w kodzie, nigdy w PNG.
- Cyfry zawsze na wierzchu. Efekty, dym i figury nie zasłaniają cyfr.
- Pasek postępu musi być widoczny na całym obwodzie, zwłaszcza około 3–4 s
  (przed znikaniem przy Na ślepo). Jeśli ozdoby wchodzą na tarczę, pasek
  idzie pod nimi i prześwituje przez nie (około 40% krycia). Użytkownik
  odrzucił przycinanie ozdób i pasek z podkładem nad liśćmi.
- Na ślepo: zegar znika w chwili losowanej z 3,6–4,2 s. Wtedy stają
  wszystkie animacje zależne od czasu (lont Bomby gaśnie, kółka stają).
- Równe 5.00: każdy skin ma własny efekt specjalny. Wspólne są tylko złote
  cyfry z błyskiem i akord. Bez napisu „RÓWNO 5.00” i bez złotych kół
  (użytkownik odrzucił).
- Animacja: mało klatek tylko przy szybkim ruchu z zatrzymaniem na
  czytelnej pozie. Części muszą siedzieć w gniazdach. Oś obrotu musi się
  zgadzać z perspektywą (kluczyk Pozytywki widziany z góry, obrót wokół
  osi gniazda). Zasady z pobranych skilli: dylantarre/animation-principles,
  Owl-Listener/designer-skills.
- Postacie: Dziadek bez brody, z samym wąsem. Babcia ma jeden ołówek.
  Broda tylko u Chronosa.
- Bukiet: ramka obrośnięta bluszczem i kwiatami, nie wieniec (z kokardą
  wyglądał jak pogrzebowy). Przy PERFEKCIE wyrasta dodatkowy kwiat i znika
  (żaden kwiat nie zamienia się w inny).
- Ołtarz: przy 5.00 linia kredy biegnie pod świecami, talerzykami
  i ciastem. Pudło gasi świecę (najwyżej 3). PERFEKT od razu zapala jedną,
  reszta zapala się na starcie rundy, z animacją.
- Bomba: lont jest **rysowany kodem** wzdłuż linii środka wyciętej z malowanych
  lontów (`bomba_lont_drogi.json` z `tools/art/lont_droga.py`; przy nowym lontcie
  z pętlami dopisać punkty kontrolne w `PUNKTY`). Dalsza część sznurka leży na
  wierzchu, więc po jej spaleniu dolna nitka jest cała (malowany PNG tego nie miał
  i iskra przeskakiwała). Styl: kontur #3B2410, cień, połysk, ukośny splot.
  Malowany lont do porównania: `plansza.html#bomba?lont=obraz`. Koniec lontu
  siedzi w czarnym otworze czapki.
- Bomba: lont pali się tylko, gdy stoper chodzi. Przy Na ślepo **nie gaśnie**, tylko
  pali się w losowym tempie (zrywy i zwolnienia, `st.fuseProfile`) i do 5.00 spala
  się losowo od 35% do 90%, więc nic nie podpowiada (2.12.2026).
  PERFEKT to rozbrojenie (bez konfetti), 5.00 to fajerwerki. Po wyniku od
  razu pojawia się nowy lont (bez odrastania).
- Szachy: bez cienia pod skaczącym skoczkiem. Król kołysze się jak
  skoczek. 5.00: fale szachownicy na ramce, skok łukiem, złoty król,
  figury wjeżdżają z boku.
