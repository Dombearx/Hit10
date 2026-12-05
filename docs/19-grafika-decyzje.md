# 19 — Grafika: decyzje i modele

Spis decyzji o nowej szacie graficznej (22.11–1.12.2026). Szczegóły
pipeline'u i historia: [10-grafika-runpod.md](10-grafika-runpod.md).
Tarcze, ścieżki i progi: [17-tarcze.md](17-tarcze.md). Fabuła:
[16-fabula.md](16-fabula.md).

## 1. Styl

- **Styl B, ręcznie malowany 2D.** Grube, lekko falujące ciemnobrązowe
  kontury o zmiennej grubości, płaskie plamy koloru z prostym
  cieniowaniem, widoczna faktura gwaszu i papieru. Wybrany przez
  użytkownika 22.11.2026 spośród 5 stylów (A cukierkowe 3D, B malowany,
  C bajkowa książka, D płaski wektor, E plastelina).
- Obecne ikony (Qwen, cukierkowe 3D) zostają do czasu wymiany całej
  grupy naraz. Nie mieszamy stylów w jednym ekranie.
- Opis stylu do promptów scen jest w `tools/art/style_b.txt`.
- Paleta scen: kremowy, musztardowy, ceglasty, morski (teal), lawendowy,
  ciemny brąz. Do skinów i ikon paleta może być pełniejsza, ale kontur
  i faktura zostają te same.

Postacie w obu rodzinach (1.12.2026): Dziadek bez brody, z samym dużym wąsem; długa broda jest tylko u Chronosa. Babcia ma jeden ołówek w koku. Wzór: `tools/art/out/postacie/flux3_cast_v2.png` (fabuła) i `out/partia1/p11_postacie_v2.png` (interfejs).

## 2. Który model do czego

| Do czego | Model (OpenRouter) | Cena | Jak |
|---|---|---|---|
| **Sceny fabuły** (prolog, rozdziały 1–7, 16:9) | **Flux 3** `black-forest-labs/flux-3-image` | ~$0.048 | endpoint `/api/v1/images`, prompt ze `style_b.txt`, referencja: arkusz postaci (cast sheet), potem `post_grain.py` (paleta + ziarno). Użytkownik zaakceptował wygląd z ziarnem 23.11 („wygląda mniej ejajowo”). BFL potwierdza pełne prawa komercyjne do wyników z API. |
| **Skiny tarcz** (ramki, macki, postacie, arkusze min) | **Nano Banana 2.1** `google/gemini-nano-banana-2.1` | ~$0.037–0.040 | chat completions z obrazem referencyjnym (edycja). Środek tarczy prosić jako jednolite magenta `#FF00FF` i wycinać `key_bg.py`. Arkusze 3×2 dla min i wariantów. |
| **Ikony** (umiejętności, perki, osiągnięcia, UI) | **Nano Banana 2.1**, arkusz 3×3 | ~$0.004 za ikonę | jeden arkusz = 9 ikon w jednym stylu, cięcie na komórki. **Ustalone 1.12.2026: ikony nie Fluxem, Flux 3 tylko do scen.** |
| Portrety z minami (3 postacie × 4 miny) | **Flux 3** (należą do fabuły) | ~$0.05 | stoją obok sceny w dialogu, więc muszą wyglądać jak sceny; arkusz postaci jako referencja |
| Tanie szkice | Meta Muse `meta/muse-image` ($0.01), Flux 3 Klein ($0.009) | | tylko do szkiców, Muse dopóki nie sprawdzimy warunków komercyjnych |

**Spójność (ustalone 1.12.2026).** Dwie rodziny wyglądu, każda spójna
w sobie:
- **Fabuła:** sceny i portrety z minami, Flux 3, ten sam prompt stylu
  i ziarno.
- **Interfejs:** ikony, skiny, ikony zegarów (w tym Dziadek, Babcia,
  Chronos), Nano Banana.

Rodziny mogą się trochę różnić, ale postacie muszą być rozpoznawalne
jako te same. Dlatego wspólny jest **arkusz postaci** (Dziadek, Babcia,
Chronos; dziś `tools/art/out/postacie/flux3_cast.png`, wygenerowany
Fluxem 3): idzie jako referencja do każdej sceny i do każdej ikony
z postacią. Wspólne są też kontur (ciemnobrązowy, falujący), paleta
i nazwy kolorów strojów (np. lawendowy sweter Babci, brązowy kardigan
i złoty zegarek Dziadka). Arkusz trzeba zatwierdzić przed produkcją,
bo od niego zależy reszta.

Odrzucone po teście: GPT-5.4 image ($0.227) i Gemini 3 Pro ($0.138)
(za drogie przy podobnej jakości), Qwen na RunPod ($0.02, ignoruje
opis stylu). Testowane bez przewagi: Qwen Image 3, MAI 2.7 Flash,
Krea 2, Recraft 4.1, Seedream 5.5, Grok, Hunyuan, Flux 2 Pro.

**Licencje (sprawdzone 1.12.2026):**
- **Nano Banana (Google): komercyjne użycie dozwolone.** Gemini API
  Additional Terms (obowiązują od 23.03.2026), „Use of Generated
  Content”: „Google won't claim ownership over that content”. Nie ma
  zakazu użycia komercyjnego. Zastrzeżenia: Google może wygenerować komuś
  to samo albo podobne; odpowiadamy za to, jak używamy wyników (np. nie
  kopiujemy cudzych postaci). Każdy obraz ma niewidoczny znak wodny
  SynthID. Nie wolno trenować na wynikach modelu konkurencyjnego.
- „Professional or business purposes, not for consumer use” dotyczy
  tego, kto korzysta z API (my jako twórcy gry), a nie produktu
  końcowego. Wymóg „tylko Paid Services w EOG” dotyczy aplikacji, które
  dają graczom dostęp do API. My generujemy grafiki raz i wkładamy pliki
  do gry, a gra nie łączy się z Gemini.
- OpenRouter (Terms, 31.08.2026, §6.1): prawa do wyniku określają
  warunki modelu (Google), OpenRouter ich nie zmienia (§5.8).
- Brak ochrony prawnej (indemnity) od Google: ta z Google Cloud (§20)
  obejmuje klientów Google Cloud, nie zakupy przez OpenRouter. Przy
  naszej skali i własnych projektach to akceptowalne ryzyko.
- To nie jest porada prawna. Dawna decyzja z docs/10 („nie używamy
  modeli zamkniętych”) jest nieaktualna dla Nano Banana i Flux 3.
- Każdy użyty model wpisać do `CREDITS.md`.

## 3. Budżet

- Cała aplikacja: **ok. $10**, im taniej, tym lepiej.
- Wydane do 1.12.2026: ok. **$4,71** (partia 1: $0,59 z poprawkami; partia 2: $0,37 z poprawkami; partia 3: $0,56 z poprawkami; partia 4: $0,29; testy stylów i modeli ok. $2,50,
  skiny Przedwieczny i szkice ok. $0,41).
- Szacunek całości (1.12, z poprawkami ok. ×1,5): ikony ok. $0,72
  (102 ikony, 12 arkuszy 3×3 + poprawki), skiny na premierę ok. $2,52
  (5 rzadkich, 9 epickich, 2 nowe legendarne), sceny ok. $0,77
  (8 × Flux 3), portrety ok. $0,29, arkusz postaci ok. $0,15. Na premierę
  razem ok. **$4,45**. Po premierze: motywy ok. $0,56, skiny za
  osiągnięcia ok. $1,28. Wszystko z wydanym: ok. $9,20.
- Zasada od 1.12: **najpierw szkic pomysłów bez generowania**
  (przegląd w `tools/grafika`), generujemy dopiero zaakceptowane pozycje.

## 4. Jak pisać prompty, żeby nie wyglądało na AI

- Mało rekwizytów, dużo spokojnych, pustych płaszczyzn.
- Płaskie dzienne światło: bez złotej poświaty, bloomu, rozmycia
  i promieni.
- W prompcie tylko postacie obecne w kadrze (model dorysowuje każdego
  opisanego). Zegary bez cyfr (modele psują cyfry).
- Scena pokazuje **pierwszy moment** sceny, nigdy puentę (obrazek wisi
  nad dialogiem od pierwszego dymka).
- Spójność postaci: arkusz postaci jako referencja do każdej sceny.
- Po generacji: lista kontrolna (dodatkowe postacie, liczba filiżanek,
  cyfry, dłonie), poprawki trybem edycji, potem `post_grain.py`.

## 5. Skiny tarcz

- Drabina rzadkości: **zwykła** (kolory i dekoracja z kodu), **rzadka**
  (+ malowana ramka PNG), **epicka** (+ animacja w spoczynku, własny
  efekt PERFEKTU, reakcja na pudło), **legendarna** (+ postać z minami,
  pokazuje mnożnik, własna Złota Sekunda i Szał, własne dźwięki).
- Skiny tylko zmieniają wygląd, nie dają przewagi w grze.
- Warstwy: macki/ozdoby z tyłu → twarz (kod) → pierścień postępu (kod)
  → ramka PNG → postać → efekty (kod). Cyfry zawsze na samej górze.
- Zasady: efekty nie zasłaniają cyfr i nie opóźniają wyniku; w trybie
  Na ślepo nic nie może zależeć od czasu rundy; ograniczony ruch
  wyłącza animacje.
- Skiny z fabuły nawiązują do utrudnienia pętli i do rozdziału, który je
  zapowiada, ale **nie są projektowane pod grę w tej pętli** (1.12): gracz
  może założyć każdy skin wszędzie, więc reakcje działają tak samo
  w każdej pętli.
- Stare tarcze (Kwarcówka, Atomowa, Neonówka, Kosmiczna, Złota, Pęknięta
  czasoprzestrzeń, Dworcowa itd.) idą do kosza. Gra nie miała premiery,
  więc nikt ich nie ma (1.12).
- Ramka PNG może mieć inny kształt niż koło i wystawać poza tarczę (głowa
  Przedwiecznego, Klepsydra w kształcie klepsydry). Okrągła tarcza
  z cyframi i pierścień postępu zostają.

**Rzadkość (ustalone 1.12.2026).** Rzadkość mówi, ile skin robi (patrz
drabina wyżej), a gracz odczytuje ją jako „ile to było warte”.
- Na jednej ścieżce rzadkość nie spada. Świadomy wyjątek: legendarny
  Przedwieczny w pętli 5, po nim Herbata i Bomba (epickie), potem
  legendarny finał.
- Start może być zwykły. Legendarne na końcu dużych ścieżek: fabuła
  (Punkt piąta), mistrzostwo (Zegar szachowy).
- Łatwe albo przypadkowe osiągnięcia (Prawie, Kopciuszek, Niecierpliwy,
  Jajko) dają rzadkie, nie epickie. W pierwszym dniu i tygodniu gracz
  ma dostać najwyżej kilka skinów.
- Etykiet „Legendarna” nie eksponujemy jak w grach ze skrzynkami.
  W galerii wystarczy kolor ramki.

| Ścieżka | Kolejność (wybrane warianty) |
|---|---|
| Start | Klasyczna (zw.) → Drewniak (zw., dzień 1) → Porcelana (rz., dzień 2) → Mosiądz (rz., dzień 5) |
| Mistrzostwo | Pozytywka (rz., ok. 7. dnia) → Scyzoryk (ep.) → Zegarek Dziadka (ep.) → Zegar szachowy (**leg.**) |
| Fabuła | Ołtarz (rz.) → Mechanizm (ep.) → Świnka (ep.) → Stłuczony stoper (ep.) → Przedwieczny (**leg.**) → Herbata (ep.) → Bomba (ep.) → Punkt piąta (**leg.**) |
| Wyczyn | Klepsydra Chronosa (ep., w kształcie klepsydry) |
| Wierność | Bukiet z 1974 (rz., 30 dni, nowy próg) → Kalendarz dworcowy (ep., 100 dni; dawniej Zrywany kalendarz) |
| Osiągnięcia (po premierze) | rzadkie: Jajko, Detektyw, Kopciuszek (bez dyni), Królik; epickie: Kot w pudełku, Wańka-wstańka, Wehikuł czasu, Samo południe (12 równych 5.00 pod rząd), Hrabia (nowe ukryte: równe 5.00 między 1:00 a 5:00) |

**Skiny na dwa zegary (ustalone 5.12.2026).** Każda tarcza co najmniej tak
duża jak Porcelana na dwóch zegarach (promień 67,8 px przy 390 px). Gdzie się
da, jedna wspólna grafika na oba zegary (partia 11/12): Herbata (taca z
dzbankiem, jedna chmurka), Mechanizm (otwarta płyta), Scyzoryk (trzonek bez
krzyża i tarczy herbowej: nie mamy praw do tego znaku), Pozytywka (skrzynka z
kluczykiem pośrodku), Punkt piąta (most z klepsydrą, duży Chronos w tle),
Kalendarz dworcowy (tablica na wysięgniku), Przedwieczny (rafa, góra
pierścieni zawsze czysta, godzina 12 czytelna), Świnka (krótka), Zegarek
Dziadka (skórzane etui, klapka pośrodku opada na zegar z 5.00). Bomba to dwie
osobne bomby z osobnymi lontami (zegary chodzą niezależnie), prawa łatana.
Właścicielowi pokazujemy tylko prawdziwe zrzuty z gry, nie makiety.

**Ikony (ustalone 1.12.2026).**
- Poziomy jednego osiągnięcia mają tę samą ikonę i różnią się tylko
  ramką.
- Mniej stoperów: stoper zostaje tam, gdzie chodzi o rundę albo o stoper
  wprost (Runda, Drugi zegar, Zepsuty stoper). Gdzie indziej szukamy
  innego obrazka. Złoty zegarek ze skrzydełkami to osobny przedmiot
  z gry, ten zostaje.
- Klepsydra jest znakiem Chronosa i nie służy do niczego innego.
- Ołtarz Chronosa: ikona, skin i scena z rozdziału 1 mają ten sam ołtarz
  (świece, kredowe znaki, garaż). Ikona jest mocno uproszczona.
- Wzór gotowy: **Przedwieczny** (wersja 2, mroczna, głowa wyrasta zza
  ramki). Pliki: `tools/art/out/skins/przedwieczny_v2/` (poza gitem).
  Wersja 1 (słodki stworek na ramce) odrzucona 23.11: „za słodki,
  miało być trochę mroczne” i „nie jest częścią skina”.

### Równe 5.00 ma własny efekt (1.12.2026)

Równe 5.00 jest rzadkie i daje premię (mnożnik od razu na maksimum), więc
nie może wyglądać jak PERFEKT. Wszystko z kodu, bez nowych obrazów:

- wspólne: złote cyfry z konturem i przelatującym błyskiem, akord; napis
  zostaje „PERFEKT” (bez osobnego „RÓWNO 5.00!”), bez złotej fali;
- każdy skin ma swój podpis: Porcelana złote żyłki kintsugi na ramce,
  Mechanizm kółka wirują jak po nakręceniu i rubiny zapalają się dookoła,
  Bomba fajerwerki zamiast rozbrojenia, Szachy wielki skok skoczka i zbite
  figury wjeżdżające aż do hetmana;
- tak jak przy innych efektach: nic nie zasłania cyfr, przy ograniczonym
  ruchu zostają złote cyfry.

Podgląd: `tools/grafika/plansza.html`, przycisk „Równe 5.00”.

Pasek postępu musi być widoczny na całym obwodzie, zwłaszcza w okolicy 3–4 s, zanim zniknie przy Na ślepo. Gdy ozdoby ramki wchodzą na tarczę (bluszcz Bukietu), pasek zostaje pod nimi, ale prześwituje przez nie (drugi raz nad ramką, ok. 40% krycia). Przycinanie ozdób i pasek z podkładem nad liśćmi wyglądały gorzej (1.12.2026).

## 6. Popkultura

Motyw tak, konkretna cudza postać, nazwa albo wygląd nie.

- **Bezpieczne:** domena publiczna (Cthulhu i Przedwieczni bez nazwy
  „Call of Cthulhu”, Alicja i Biały Królik w stylu Tenniela, Kopciuszek,
  Drakula, Sherlock Holmes, Wehikuł czasu Wellsa) i ogólne motywy (bomba
  z lontem, szalony naukowiec, pojedynek w samo południe).
- **Ostrożnie:** krótkie mrugnięcia cytatem, rzeczy o wyglądzie z
  konkretnych filmów (Disney, Universal).
- **Nie:** TARDIS, DeLorean, Myszka Miki, memy, wizerunki aktorów,
  topniejące zegary Dalego (chronione do 2059), zielony deszcz cyfr
  z Matrixa. Krzyż szwajcarski na towarach jest chroniony w Szwajcarii,
  więc przy Szwajcarce lepiej go nie używać.

## 7. Narzędzia

| Plik | Do czego |
|---|---|
| `tools/art/or_batch.py JOBS.json OUTDIR` | równoległe generowanie przez OpenRouter (chat i `/images`, referencje, koszt w `.json`) |
| `tools/art/key_bg.py` | wycinanie jednolitego tła i magentowego środka (bez rembg) |
| `tools/art/cut_one.py IN OUT` | rembg `birefnet-general-lite`, jeden plik na proces (7 GB RAM) |
| `tools/art/post_grain.py IN OUT` | 16:9, paleta, ziarno papieru dla scen |
| `tools/art/style_b.txt` | opis stylu B do promptów |
| `tools/grafika/` | przegląd pomysłów (ikony, skiny) z zapisem opinii w sieci lokalnej |

Python z numpy i rembg: `tools/art/.venv/bin/python -I`.

Kruczki OpenRoutera:
- Wiele modeli (Flux, Recraft, Krea, Muse, Qwen 3…) działa tylko przez
  `POST /api/v1/images`. Referencje idą w `input_references`, a wynik
  wraca w `data[0].b64_json`. Nieznane pola są po cichu ignorowane.
- Pełna lista modeli obrazkowych jest pod
  `/api/v1/models?output_modalities=image`. Zwykła lista ich nie pokazuje.
