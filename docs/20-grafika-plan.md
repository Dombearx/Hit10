# 20 — Grafika: plan generowania

Kolejność partii, żeby nic się nie pomyliło. Decyzje (modele, styl,
rzadkość) są w [19-grafika-decyzje.md](19-grafika-decyzje.md), wybory
użytkownika w `tools/grafika/opinie.json`. Wyniki lądują w
`tools/art/out/partiaN/` (poza gitem), podgląd w przeglądzie
`tools/grafika` (zakładka „Wygenerowane”).

Zasada: każda partia kończy się akceptacją w przeglądzie. Następna
korzysta z zaakceptowanych wyników jako wzoru (referencji).

Skrypty partii: `tools/art/partia1_jobs.py` (zlecenia), `tools/art/partia1_cut.py`
(cięcie i wycinanie tła, zapisuje też środek i promień tarczy do `meta.json`).
Plansza testowa skinów: `tools/grafika/plansza.html`.

Status: ☐ do zrobienia · ◐ wygenerowane, czeka na akceptację · ☑ przyjęte

## Partia 1 — wzorce stylu interfejsu (ok. $1)

Cel: ustalić, jak wygląda rodzina „Interfejs” (Nano Banana 2.1), zanim
pójdzie reszta. Wzór stylu: szkice skinów z 23.11
(`out/skins/sketches/story_sheet.png`) i Przedwieczny v2.

| # | Co | Obrazy | Status |
|---|---|---|---|
| 1.1 | Postacie w stylu interfejsu (Dziadek, Babcia, Chronos), z arkusza Fluxa jako wzoru | 1 + 1 poprawka | ☑ |
| 1.2 | Ikony: przedmioty gry (Tiki, Sprężyny, Okruchy, Chronony, złoty zegarek, PERFEKT, mnożnik, 5.00, Tarcza) | 1 arkusz 3×3 | ☑ |
| 1.3 | Ikony: zasady pętli i umiejętności (suwmiarka, metka, zepsuty stoper, kawa, chmura, bomba, ołtarz, echo, lód) | 1 arkusz 3×3 | ◐ |
| 1.4 | Ikony: ukryte osiągnięcia (królik, telefon, „o tyle”, piąta, kalendarz, układanka, muzeum, jajko, pantofelek) | 1 arkusz 3×3 | ☑ |
| 1.5 | Skin rzadki: Porcelana babci (ramka) | 1 | ◐ |
| 1.6 | Skin epicki: Mechanizm (ramka z okienkami + arkusz kółek) | 2 | ◐ |
| 1.7 | Skin epicki: Bomba (ramka + arkusz lontów, iskry, sadzy) | 2 | ◐ |
| 1.8 | Skin legendarny: Zegar szachowy (szkic, ramka, miny figur, zbite figury) | 4 | ◐ |

## Partia 2 — postacie fabuły (ok. $0,45)

Dopiero po akceptacji 1.1, bo od postaci zależy reszta.

| # | Co | Model | Obrazy | Status |
|---|---|---|---|---|
| 2.1 | Arkusz postaci do fabuły (poprawki obecnego `flux3_cast.png`, jeśli trzeba) | Nano (edycja) | 1: Dziadek bez brody → `flux3_cast_v2.png` | ◐ |
| 2.2 | Portrety z minami: Dziadek, Babcia, Chronos (po 4 miny, arkusz 2×2 na postać) | Flux 3 + edycje Nano | 3 + 3 poprawki | ◐ |

Skrypty: `tools/art/partia2_jobs.py`, `tools/art/partia2_cut.py` (wynik: `out/partia2/cut/portret_<postać>_<mina>.png`).

## Partia 3 — reszta ikon (ok. $0,45) ◐

Wygenerowane 1.12.2026 (`partia3_jobs.py`, `partia3_cut.py`, wynik `out/partia3/cut/`). Tło magentowe, wycinane po kolorze. W wolnych miejscach: poprawione Echo i ołtarz (3.7), kłódka „zablokowane” (3.3), sam zegarek Dziadka (3.9). Poprawki po uwagach: arkusze `p3x_poprawki` i `p3x_pulsar` (karta 3.10, warianty do wyboru).

Według wzoru z 1.2–1.4. Arkusze po 9, pogrupowane tematycznie:

| # | Arkusz | Ikony |
|---|---|---|
| 3.1 | Pasek i okna | ustawienia, osiągnięcia, statystyki, pomoc, kupno, reklama, Turbo, worek, powiadomienia |
| 3.2 | Okna i różne | zarobki offline, chmura zapisu, wykres dochodu, półka zegarów, zegar kominkowy (godziny gry), prezent, małpka, stos monet, rundy (stoper) |
| 3.3 | Umiejętności | biceps, start później, tykanie, orzeł, magnes, koniczyna, złota dłoń, ninja (Śmiałek), karta ze strzałką |
| 3.4 | Perki | rakieta, mózg, pinezka, drzemka, łóżko, kilof, tarcza z piorunem, spadochron, robot z wózkiem |
| 3.5 | Perki i wyzwania | opaska akrobaty, pudełko (Kot), dwa stopery, ptaszek ŚWIETNIE, łańcuch, PERFEKT „10”, palec na monecie, gwiazda, tarcza z łańcuchem |
| 3.6 | Wyczyny i ukryte | kozioł, atom, złoty zegarek z piorunem, złoty zegarek w Szale, prezent 7, niedźwiedź, dłonie, korona, skrzyżowane ręce |
| 3.7 | Sezony | serce, pisklę, słońce, piątka, dynia, choinka, fajerwerki (+2 wolne) |
| 3.8–3.9 | Zegary (14) | z postaciami z 1.1 jako wzorem: Dziadek, Babcia, Kukułka, Metronom, Zegarmistrz, Sędzia, Dworcowy, Kwarcowy, Atomowy, GPS, Pulsar, Maszyna czasu, Kot Schrödingera, Chronos |

## Partia 4 — skiny rzadkie (ok. $0,25) ◐

Wygenerowane 1.12.2026 (`partia4_jobs.py`, `partia4_cut.py`, wynik `out/partia4/cut/` + `meta.json`). Na planszy: Mosiądz, Pozytywka, Ołtarz, Bukiet, każdy z efektem na 5.00.

Mosiądz, Pozytywka, Ołtarz (zgodny z ikoną 1.3 i sceną rozdziału 1),
Bukiet z 1974. Po 1–2 obrazy.

## Partia 5 — skiny epickie (ok. $0,75) ◐

Scyzoryk, Zegarek Dziadka (Dziadek z 1.1), Świnka-skarbonka, Stłuczony
stoper, Herbata w pochmurny dzień, Klepsydra (kształt klepsydry),
Zrywany kalendarz. Po 2 obrazy (ramka + arkusz części).

## Partia 6 — legendarne z postaciami (ok. $0,30)

Punkt piąta (Chronos z 1.1 i 2.1), poprawki Przedwiecznego, jeśli trzeba.

## Partia 7 — sceny fabuły (ok. $0,80)

8 scen (prolog + rozdziały 1–7), Flux 3, `style_b.txt`, arkusz postaci
z 2.1 (`out/postacie/flux3_cast_v2.png`, Dziadek bez brody), potem `post_grain.py`. Najpierw poprawić spoilery w
`tools/art/story_prompts.json` (scena pokazuje pierwszy moment).

## Po premierze

- Motywy sezonowe: 7 teł (ok. $0,56).
- Skiny za osiągnięcia: Kopciuszek, Królik, Jajko, Detektyw (rzadkie),
  Kot, Wańka-wstańka, Wehikuł, Samo południe, Hrabia (epickie)
  (ok. $1,28).

## Dziennik

| Data | Partia | Koszt | Uwagi |
|---|---|---|---|
| 1.12.2026 | 1 | $0,55 | 14 obrazów (13 + poprawka min skoczka). Do poprawki w partii 3: ikona Echa (wyszło EKG), ołtarz ujednolicić ze skinem (4 świece). Na koncie OpenRouter zostało ok. $2,10. |
| 1.12.2026 | 1 (poprawki) | $0,04 | Po uwagach: Babcia z jednym ołówkiem, surowszy Chronos (1 edycja). Za darmo: dziury w tle ikon, złoty król i iskra bez poświaty (blask w kodzie), nowa rysa porcelany, dym z kółek Mechanizmu, lont Bomby spala się z czasem i gaśnie przy znikaniu, PERFEKT Bomby bez konfetti, król kołysze się jak skoczek. Przyjęte: 1.2, 1.4. Zostało ok. $2,06. |
| 1.12.2026 | 2 | $0,26 | 3 arkusze min (Flux 3, $0,144) + 3 poprawki min edycją Nano ($0,116): okulary Dziadka, dwie miny Babci, obrażony i wzruszony Chronos. Arkusz postaci bez zmian. Zostało ok. $1,80. |
| 1.12.2026 | 2 (poprawki) | $0,11 | Po uwagach: Dziadek bez brody (portrety i arkusz postaci, nowy wzór `out/postacie/flux3_cast_v2.png`), wzruszony Chronos bez łzy. Zostało ok. $1,69. |
| 1.12.2026 | 3 | $0,46 | 9 arkuszy, 78 ikon ($0,38) + 2 poprawki (atom, ołtarz: poświata i pentagram). Poprawka Pulsara odrzucona: przy niskim saldzie OpenRouter rezerwuje więcej, niż jest (HTTP 402). Zostało ok. $0,95, trzeba doładować przed partią 4. |
| 1.12.2026 | 3 (poprawki) | $0,10 | Po uwagach (konto doładowane do $55): Echo (2 warianty), kukułka z jednym ptaszkiem, Atomowy (2 warianty), Pulsar (4 podejścia). Zostało ok. $10,80. |
| 1.12.2026 | 4 | $0,29 | 4 ramki + 3 arkusze części, bez poprawek. Zostało ok. $10,50. |
| 1.12.2026 | 4 (poprawki) | $0,23 | Pozytywka: 6 klatek obrotu kluczyka. Bukiet: goła ramka + bukiecik w papierze zamiast wieńca (4 próby). Zostało ok. $10,27. |
| 1.12.2026 | 4 (poprawki) | $0,04 | Bukiet obrośnięty bluszczem i kwiatami. Pozytywka: animacja kluczyka przerobiona w kodzie według pobranych skilli o zasadach animacji. Zostało ok. $10,23. |
| 1.12.2026 | 4 (poprawki) | $0,05 | Pozytywka: kluczyk od przodu (jak gniazdo), obrót wokół osi otworu. Zostało ok. $10,18. |
| 1.12.2026 | 4 (poprawki) | $0,04 | Pozytywka: kluczyk z góry rysowany kodem (próba modelu nieudana). Bukiet: promień tarczy liczony z brzegu, bez dziur. Zostało ok. $10,14. |
| 1.12.2026 | 3 i 1 (poprawki) | $0,12 | Atomowy: 6 propozycji retro-futurystycznych (`p3y_atomowy`, karta 3.11). Zegar szachowy: ramka z podstawą i półką (`p18b_szachy_podstawa`) i z tacką (`p18b_szachy_tacka`), na planszy przełącznik wersji (obecna, A figury na ramce, B, C). Za darmo: Pulsar A bez strzałek (wycięte), lont Bomby wchodzi do otworu w czapce. Cięcie: `partia3b_cut.py`. Zostało ok. $10,08. |
| 1.12.2026 | 1 (poprawki) | $0 | Zegar szachowy: wybrana wersja C (tacka), wszystkie figury w tacce za przednią krawędzią, skoczek i król kołyszą się na boki. Atomowy: wybrany Reaktor 2. Bomba: lont spala się wzdłuż sznurka, także po pętlach (mapa drogi z `tools/art/lont_droga.py`, pliki `bomba_lontN_droga.png`). |
| 1.12.2026 | 1 (poprawki) | $0 | Bomba: lont rysowany kodem wzdłuż linii środka (dolne nitki pętli widać po spaleniu górnych, iskra nie przeskakuje). Malowany zostaje pod `lont=obraz`. |
| 2.12.2026 | 5 | $0,70 | 7 ramek + 7 arkuszy części + wnętrze wieczka z portretem młodej Babci ($0,62), poprawki ($0,08): Świnka bez kluczyka do nakręcania, młoda Babcia bez korony na wieczku. Cięcie: `tools/art/partia5_cut.py` → `out/partia5/cut` (50 części). Na planszy wszystkie 7 skinów z animacjami według skilli (`tools/grafika/skiny5.js`). Zostało $9,38. |
| 2.12.2026 | 5 (poprawki) | $0,21 | Po uwagach z planszy (okienko ✎ Uwagi, klucze `plansza:<skin>` w opinie.json): Kalendarz od nowa w dwóch wersjach, A kartka zrywana (`kala_*`) i B klapki (`kalb_*`), oraz narzędzia Scyzoryka narysowane wygięte (`scyzl_*`; model wyraźnie wygiął tylko ostrze). Za darmo: Herbata bez ciasta (zamalowane w `partia5b_cut.py`), Klepsydra z fizyką piasku (`klepsydra_banki.py` → `kle_banki.json`) i bez podmiany ramki po obrocie, Zegarek z wieczkiem z okienkiem przy 5.00 i szarpnięciem przy pudle (bez dłoni), Stoper: szybka unosi się przed wymianą, Scyzoryk: narzędzia schowane pod ramką, wygięte po łuku. Zostało $9,17. |
| 2.12.2026 | 5 (poprawki) | $0 | Druga runda uwag z planszy: Klepsydra drobniejszy piasek (620 ziarenek, szersza szyjka) i po obrocie tylko przekręcenie o ok. 1,6° i powrót; Herbata przy 5.00 chmurka znika całkiem i nowa pojawia się z przezroczystości; Stoper przy 5.00 nowa szybka wkładana jak przy PERFEKCIE; Zegarek: PERFEKT tylko gwiazdki, wieczko zawsze z okienkiem i szybką, zamknięte okienko pokrywa się z szybką tarczy; Scyzoryk: wersja „Większe narzędzia”; Kalendarz B: cieniowanie klapek i cień spadającej klapki. Zostało $9,17. |
| 2.12.2026 | 5 (poprawki) | $0,09 | Kalendarz z klapkami, dwie nowe ramki do wyboru: dworcowa na wsporniku (`kalc_ramka`) i biurkowa z dzwonkiem (`kald_ramka`, dzwonek osobno `kald_dzwonek`). Cięcie i pomiar okienek klapek: `tools/art/partia5c_cut.py` (meta: `okna`, `klapki`, `dzwonek`). Na planszy wersje: Dworcowy, Biurkowy z dzwonkiem, Klapki (pierwsze), Kartka. Zostało ok. $9,08. |
| 2.12.2026 | 5 (poprawki) | $0 | Zegarek: łańcuszek zaczepiony o kółko koronki, bez uciętej końcówki. Klepsydra: drobniejszy piasek (460 ziarenek), mieści się w jednej bańce, bańki z lejkiem przy szyjce (`klepsydra_banki.py`, SKOS), więc przesypuje się do końca (test: ok. 17 s), bez zamrażania ziarenek. |
| 2.12.2026 | wszystkie (poprawki) | $0 | Reakcje na ŚWIETNIE i DOBRZE dla wszystkich 16 skinów na planszy (wcześniej miały je tylko Mechanizm i Zegar szachowy), opisy w panelu skina. |
| 2.12.2026 | partia 6 | $0,17 | Skiny legendarne: Przedwieczny (arkusz macek, ramka i głowy z 23.11) i Punkt piąta (ramka, części, 6 min Chronosa). Klepsydra z koronki wycięta jako osobny element, uchwyt za nią dorysowany. Wybrane wersje z partii 5: Kalendarz Dworcowy, Scyzoryk z większymi narzędziami. Saldo ok. $8,91. |
| 2.12.2026 | partia 6 (poprawka) | $0,04 | Plansza 4 różnych kawałków sernika + te same nadgryzione (`p62b_serniki`): licznik Punktu piątej. Przedwieczny: głowa przed ramką, tło między mackami wycięte. Saldo ok. $8,87. |
| 2.12.2026 | partia 7 | $0,53 | 8 scen fabuły, Flux 3 (`partia7_jobs.py`, $0,048 za obraz): opisy dopasowane do pierwszych kwestii dialogów, rozdział 7 z Chronosem. Poprawki: prolog 2× (dwie Babcie; potem trzy filiżanki i cyfry na zegarze), rozdział 5 (sernik jak tarta). Płaski talerz Punktu piątej rysowany kodem. Saldo ok. $8,34. |
| 2.12.2026 | partia 7b | $0,48 | Stałe wnętrza (kuchnia, garaż; `partia7_tla.py`) i 8 scen od nowa z wnętrzem jako drugim wzorem, żeby pokoje były spójne. Wersje końcowe z lekkim przybliżeniem (`partia7_final.py`). Pierwsza wersja w `out/partia7/bez_tla`. Saldo ok. $7,86. |
| 2.12.2026 | partia 7c | $0,67 | Poprawki po przeglądzie: kuchnia z czytelnymi drzwiami do garażu (`tlo_kuchnia2`, edycja tła), 6 scen od nowa (krzesła, dłonie, Dziadek w szafce, kalendarz, ziewanie, dzbanek, godzina). Jedna tura $0,29 poszła na marne (błąd w skrypcie, stare prompty). Saldo ok. $7,19. |
| 2.12.2026 | partia 8 | $0,08 | Super Drewniak (`partia8_jobs.py`): rzeźbiona dębowa ramka z koronką i żołędziami oraz arkusz części (dzięcioł w dwóch pozach, wiór, żołądź, liść dębu, trociny). Dzięcioł stuka w koronkę co sekundę rundy. Saldo ok. $7,11. |
| 2.12.2026 | partia 9 | $0,12 | Wersje na dwa zegary (`partia9_jobs.py`): jedna gruba świnia z dwoma bulajami, jedna długa płyta ołtarza z 6 podstawkami na świece, arkusz lontów Y bomby (5 użytych, 6. miał trzy odnogi). Ramka tarcz Klepsydry wycięta z istniejącej grafiki. Saldo ok. $6,99. |
| 5.12.2026 | partia 11 | $1,09 | Wspólne ramki na dwa zegary z dużymi tarczami (`partia11_jobs.py`, cięcie i pomiar otworów `partia11_cut.py`): Punkt piąta ×3, Świnka ×2, Herbata ×3, Mechanizm ×3, Scyzoryk ×3, Pozytywka ×3, Zegarek Dziadka ×3, Kalendarz dworcowy ×3, Przedwieczny ×2, Bomba ×2 i drugi wieniec Bukietu z innymi kwiatami (już w grze, `bukiet_ramka_inne`). Herbata „spodek” odpadła (za małe otwory). Do wyboru na makietach. Saldo ok. $5,54. |
| 5.12.2026 | partia 12 | ok. $0,35 | Poprawki wybranych par (`partia12_jobs.py`, klapki `partia12_klapka.py`): Scyzoryk bez krzyża i tarczy herbowej (prawa do znaku), Przedwieczny z rafą bez macek na górze, trzy różne bomby na prawą stronę (obręcze, brąz, łatana), skórzane etui Zegarka Dziadka z klapką (arkusz: przód, środek, bok; prawy brzeg klapek odtworzony lustrem, bo cięcie go ucięło). Wybrane z partii 11/12 są w grze (`partia11_eksport.py`). Saldo ok. $5,2. |
