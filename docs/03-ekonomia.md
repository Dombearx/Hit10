# 03 — Ekonomia i balans

Tu są wzory, cele tempa rozgrywki i to, co już wiemy z symulacji. Lista
przedmiotów i ich liczby są w [02-rozgrywka.md](02-rozgrywka.md).

## 1. Waluty

| Waluta | PL / EN | Skąd | Na co |
|---|---|---|---|
| **Tiki** | Tiki / Ticks | trafienia, generatory, Fart, offline | umiejętności, generatory (bonusy za liczbę sztuk i synergie są darmowe) |
| **Chronony** | Chronony / Chronons | prestiż | nie wydaje się ich: +2% każdy, do końca pętli czasu (02 §16) |
| **Okruchy czasu** | Okruchy / Shards | prestiż (tyle, ile nowych Chrononów) | perki; zerują się z nową pętlą |
| **Sprężyny** | Sprężyny / Mainsprings | czas rzeczywisty (1 na dobę), „równo 5.00” z zapasu dokręcania (02 §15), bonusy Chronosa (R-PETLA-2a), 7. dzień dziennej premii (R-DZIEN-2) | mistrzostwo zegarów; nie przepadają nigdy |

Wszystkie kwoty to liczby zmiennoprzecinkowe (`double`), co wystarcza do ok.
1e308. **E-1:** Ceny i stan konta nigdy nie są zaokrąglane w logice, tylko
przy wyświetlaniu.

## 2. Wzory

**Okna** (z umiejętnościami):

```
okno_PERFEKT  = 0.005 + 0.001 · L_magnes
okno_ŚWIETNIE = 0.020 · (1 + 0.08 · L_sokoleOko)
okno_DOBRZE   = 0.050 · (1 + 0.08 · L_sokoleOko)
```

**Szansa trafienia przy rozrzucie σ** (błąd ma rozkład normalny, średnia 0):

```
p(w, σ) = erf(w / (σ·√2))            # P(|e| < w); dla σ = 0 → 1
pP = p(okno_P, σ)
pS = p(okno_S, σ) − pP
pD = p(okno_D, σ) − pP − pS
# Szczęście (s = 0.02 · L_szczęście):
pP' = pP + s·pS ;  pS' = (1−s)·pS + s·pD ;  pD' = (1−s)·pD
EV(σ) = 10·pP' + 3·pS' + 1·pD'       # wartość oczekiwana jednej próby
```

**Dochód generatora i:**

```
zysk_okien_i = EV(σ_i, okna obecne) / EV(σ_i, okna bazowe, bez Szczęścia)   # 1 dla σ = 0
synergia_i   = Π (1 + procent · liczba_partnera)  po aktywnych synergiach z i (obie strony ≥ 25 szt.)
dochód_i     = n_i · Tiki_bazowo_i · m_i^(progi_i) · synergia_i · zysk_okien_i · 1.5^stopień_i
stopień_i    = mistrzostwo zegara za Sprężyny, 0–5 (02 R-SPR-5)
progi_i      = ile z 8 progów zegara i osiągnięto (n_i ≥ próg), m_i = 2 / 1.7 / 1.4 (02 R-ULEP-1)
```

**Globalny mnożnik:**

```
G = (1 + 0.02 · Chronony) · (1 + 0.01 · osiągnięcia) · (Szał aktywny ? 7 : 1) · (Turbo aktywne ? 2 : 1) · (pieczęć „Łaska Chronosa” ? 5 : 1)
P = Σ dochód_i · G                   # dochód pasywny na sekundę
```

**Wypłata za trafienie gracza:** wzór `R-WYPLATA-1` w 02.

**Długość rundy (czas rzeczywisty, przy trafieniu w 5.00):**

```
t_rundy = 5.0 − S(L_start) + 0.7          (S z R-RUNDA-10; Zimna krew
                                            nie zmienia długości rundy)
```

**Ceny:**

```
generator:    koszt_bazowy · 1.15^n
kupno k sztuk: koszt_bazowy · 1.15^n · (1.15^k − 1) / 0.15
umiejętność:  koszt_bazowy · wzrost^L
MAX:          największe k, na które stać gracza (wzór odwrotny z logarytmem)
```

**Prestiż:** `Chronony_łącznie = floor((zarobione_łącznie / 1e8)^(1/3))`.

**Offline:** `P_bez_Szału · min(Δt, limit) · wydajność` (R-OFF-1).

## 3. Cele tempa (wymagania balansu)

Sprawdzane symulatorem (patrz 05 i 06) dla bota, który zawsze kupuje to, co
najszybciej się zwraca. Scenariusze:
- gracz wprawny (σ = 30 ms) przez 8 h,
- gracz przeciętny (σ = 60 ms),
- gracz pasywny (klika 10 min, potem tylko kupuje),
- drugi run z 20 Chrononami.

**E-5:** Złota Sekunda wprowadza dużą losowość, więc każdy cel jest
sprawdzany na **medianie z 5 ziaren losowania**, a nie na jednym przebiegu.
Testy balansu w CI pilnują tych przedziałów:

| id | Cel | Przedział |
|---|---|---|
| **B-1** | Pierwszy Dziadek | ≤ 2 min |
| **B-2** | Pierwszy Zegarmistrz (5.) | 13–40 min (było 15; Fart bez limitu stanu konta, playtest 25, przyspiesza start o ~2 min) |
| **B-3** | Pierwszy Zegar atomowy (9.) | 1.5–4 h |
| **B-4** | Pierwsza Maszyna czasu (12.) | > 6 h w pierwszym runie (cel na kolejne runy) |
| **B-5** | Chronony możliwe po 6 h pierwszego runu | 15–30 |
| **B-6a** | 1. godzina: dochód z klikania / dochód pasywny | ≥ 1× |
| **B-6b** | Godziny 2–8: dochód z klikania / dochód pasywny | 1.5–5× |
| **B-7** | Gracz przeciętny po 8 h ma ≥ 40% Tików gracza wprawnego | ≥ 40% (mediana z 15 ziaren, reszta z 5: wynik skacze 0.35–0.54) |
| **B-8** | Gracz pasywny po 8 h ma ≥ 1% Tików gracza wprawnego… | ≥ 1% |
| **B-8b** | …i w każdej godzinie coś kupuje | ≥ 1 zakup / h |
| **B-9** | Drugi run z 20 Chrononami (bez perków) dochodzi do Tików z 6 h pierwszego runu | ≤ 4.5 h (po playteście 08: 4.49 — na granicy) |
| **B-10** | Każda umiejętność (oprócz Tykania) ma ≥1 poziom po 8 h | wszystkie |

## 4. Wyniki symulacji projektowej

Liczby w 02 przeszły symulację w Pythonie (wzory z §2, bot jak w §3).
Wszystkie cele są spełnione na medianie z 4 ziaren.

**Gracz wprawny (σ = 30 ms), ziarno 10:**

| Generator | Pierwszy po | | Generator | Pierwszy po |
|---|---|---|---|---|
| Dziadek | 1.4 min | | Sędzia sprintu | 42 min |
| Babcia | 5.5 min | | Zegar dworcowy | 61 min |
| Kukułka | 14 min | | Zegar kwarcowy | 1.9 h |
| Metronom | 23 min | | Zegar atomowy | 3.5 h |
| Zegarmistrz | 30 min | | GPS | 6.4 h |

Pulsar i Maszyna czasu nie pojawiają się w pierwszych 8 h. To treść na
kolejne runy, co spełnia życzenie, żeby gracz miał do czego dążyć.

| Godzina | Pasywny/s | Klikanie/s | Klikanie : pasywny | Zarobione | Chronony |
|---|---|---|---|---|---|
| 1 | 840K | 1.04M | 1.2× | 134M | 1 |
| 2 | 17.3M | 39.1M | 2.3× | 8.2B | 4 |
| 3 | 50.1M | 152M | 3.0× | 53B | 8 |
| 4 | 107M | 398M | 3.7× | 216B | 12 |
| 6 | 281M | 1.09B | 3.9× | 1.02T | 21 |
| 8 | 436M | 2.06B | 4.7× | 2.71T | 30 |

Umiejętności: każdą ktoś kupuje. Pierwsze poziomy pojawiają się między 9.
a 45. minutą. Start później osiąga max po ok. 4.5 h, a Sokole oko po ok. 3.5 h.
Magnes, Combo i Echo dochodzą do max dopiero pod koniec 8 h, więc są
dobrym celem na długo.

**Cele na 4 ziarnach (10, 1, 2, 3):**

| Cel | Wyniki | Mediana |
|---|---|---|
| B-5 Chronony po 6 h | 21, 20, 24, 20 | 20.5 ✓ |
| B-6b klikanie : pasywny, h2–8 | 2.2–4.7 we wszystkich | ✓ |
| B-7 przeciętny / wprawny | 0.48, 0.44, 0.30, 0.48 | 0.46 ✓ |
| B-8 pasywny / wprawny | 0.046, 0.044, 0.038, 0.053 | 0.045 ✓ |
| B-9 drugi run (h) | 4.45, 3.69, 4.89, 3.91 | 4.2 ✓ |

**Co zmieniło się po drodze i dlaczego** (już wpisane do 02):

| Zmiana | Było → jest | Powód |
|---|---|---|
| Combo mnoży też Echo (R-COMBO-3) | – | combo bez tego przestawało się liczyć po ~30 min (kupione 2 poziomy w 8 h) |
| Krok combo | 0.10 → 0.05 | z Echem i limitem 55 klikanie dawało 12–50× więcej niż generatory |
| Limit combo | 5 + 5·L (55) → 5 + 2·L (25) | jw. |
| Echo na poziom | 2 s → 0.5 s | jw. |
| Start później, max | 0.8 s → 2.0 s (krok 0.0533 → 0.1333) | dawał tylko ~16% więcej rund; teraz ~54% (playtest) |
| Progi bonusów zegarów | 10…250 ×2 dla wszystkich → 3 grupy: do 150 ×2, do 80 ×1.7, do 50 ×1.4 (02 R-ULEP-1) | 200 i 250 sztuk nie padały nawet po 400 h; same niższe progi przy ×2 dawały spiralę w pełnej grze (playtest 27) |
| Echo na poziom | 0.5 s → ⅓ s | po dłuższym Starcie później klikanie dawało 6.7× pasywnego (B-6c ≤ 5); teraz 4.7× |
| Złota Sekunda co | 3–7 min → 5–15 min | Szał zbyt często podwajał klikanie; teraz jak w Cookie Clickerze |
| Złoty dotyk na poziom | 10% → 5% | jw. |
| Tarcza | 100K ×100 → 2K ×50 | przy starej cenie nikt jej nie kupował (B-10) |
| Dzielnik prestiżu | 1e12 → 1e8 | 2 Chronony po 8 h; teraz ~20 po 6 h |
| Premia za Chronon | 1% → 2% | prestiż ma dawać odczuwalnie szybszy drugi run (B-9) |

Rezultat dla gracza pasywnego (B-8): przed zmianami miał ~150× mniej niż
gracz aktywny, teraz ok. 22× mniej (4.5%). Wystarczyło osłabić przewagę
klikania. Żadna osobna „dźwignia” dla pasywnych nie była potrzebna.

**Czego symulacja nie modeluje** (gra będzie przez to nieco szybsza;
sprawdzi to symulator w Dart w M2–M4):
- premii z osiągnięć,
- perków prestiżu,
- Gorącej ręki,
- trybów ryzyka,
- drugiego zegara,
- generatorów 13–14,
- dochodu offline,
- realnych przerw gracza.

Symulacja zakłada też, że gracz klika bez przerwy przez 8 h.

**Do obserwacji przy testach z ludźmi (M-8):** najszybszy wzrost jest
w godzinach 1–2 (×60), potem tempo spada do ×1.5–2 na godzinę. To celowa
„ściana” przed prestiżem. Trzeba sprawdzić, czy nie nudzi.

### 4.1 Port do Darta (M2)

Symulator w Darcie (`app/tool/simulate.dart --check`) liczy na kodzie gry.
Wyszedł przy tym błąd w projektowym symulatorze w Pythonie: wywołany bez
czasu liczył Szał (×7) jako trwały po pierwszej Złotej Sekundzie. Zawyżało
to raportowany dochód pasywny i decyzje bota, ale nie faktyczne zarobki
(poprawione w `design/sim.py`). Na poprawionym modelu dwa cele wypadły tuż
pod progiem: B-6a (0,95) i B-7 (0,399). Korekta:

| Zmiana | Było → jest | Efekt (mediana z 5 ziaren) |
|---|---|---|
| Siła trafienia na poziom | +100% → **+150%** | B-6a 0,95 → 1,13 |
| Wzrost ceny Sokolego oka | ×6 → **×5** | B-7 0,40 → 0,49; B-8 0,043 → 0,049 |

Wszystkie cele B-1…B-10, A-1 i A-2 przechodzą. Aktualne wyniki zawsze
pokazuje `dart run tool/simulate.dart --check`.

### 4.2 Gracz idle (playtest 27)

`app/tool/idle_sim.dart`: 3 sesje dziennie po 3 min co 8 h, między nimi
dochód offline według reguł gry (limit 8 h, 50% wydajności, więcej
z perkami), dzienna premia, paradoks na początku sesji, gdy co najmniej
podwaja Chronony, perki kupowane od razu. σ = 50 ms, bez reklam.

| Dzień | Dochód pasywny/s | Chronony | Perki | Bonusy zegarów | Osiągnięcia |
|---|---|---|---|---|---|
| 7 | (po paradoksie) | 26 | 2 | 25/112 | 45/149 |
| 14 | 782M | 52 | 4 | 34/112 | 57/149 |
| 30 | 3.46T | 1129 | 17 | 67/112 | 79/149 |
| 42 | 1.65aa | 10.7K | 18 | **112/112** | 109/149 |
| 120 | 10.3aa | 43.5K | 18 | 112/112 | 115/149 |

- Ok. 96–98% Tików przychodzi offline; klikanie w 9 min dziennie to
  dodatek.
- Pierwszy paradoks 2. dnia, potem co 3–5 dni. Wszystkie perki ok.
  31. dnia, wszystkie teksty bonusów 42. dnia, od ok. 75. dnia Chronony
  przestają rosnąć (paradoks nie podwaja już Chrononów).
- Brakujące osiągnięcia wymagają gry, nie czekania (100 h gry to przy
  9 min dziennie ponad 600 dni, 100K rund, tryb na ślepo, wydarzenia
  sezonowe, godziny zegarowe).

### 4.3 Sprężyny i tarcze (docs/12)

`idle_sim.dart` liczy też Sprężyny: nakręcanie czasem rzeczywistym,
„równo 5.00” jako liczba rund × P(|błąd| < 0.010 s), bot wydaje je na
poziom z najlepszym zyskiem na Sprężynę (odkłada na niego).
`--no-springs` to porównanie bez poziomów. Gracz jak w §4.2 (3 × 3 min,
σ = 50 ms), rok gry:

| Dzień | Dochód/s z poziomami | bez poziomów | Poziomy (z 140) | Tytuły (z 28) | Tarcze (z 12) |
|---|---|---|---|---|---|
| 30 | 29.5T | 2.53T | 23 | 0 | 7 |
| 90 | 30.6aa | 9.35aa | 35 | 3 | 9 |
| 180 | 72.4aa | 21.0aa | 51 | 7 | 11 |
| 365 | 85.7aa | 41.7aa | 88 | 16 | 12 |

- ok. 1.24 Sprężyny dziennie (452 w rok), z czego ok. 6 h dziennie
  z trafień: przy 3 krótkich sesjach limit z R-SPR-3 jest prawie zawsze
  wybrany. Przy limicie 10 przepada 25 h w rok.
- 7. dzień dziennej premii (R-DZIEN-2) dokłada 1 Sprężynę na tydzień
  (ok. 0.14 dziennie, ok. 52 w rok) graczowi, który wraca codziennie.
  Tabela powyżej jest sprzed tej zmiany.
- Wszystkie poziomy to ok. 1.6 roku, tytuły co 2–5 tygodni przez cały rok.
- Pod koniec roku dochód ok. 2× większy niż bez poziomów. W połowie gry
  różnica bywa większa (dzień 30: 1926 zamiast 1114 Chrononów), bo
  wcześniejsze paradoksy się składają. Pierwsze przejście (B-1…B-10) się
  nie zmienia: Sprężyny są dopiero po paradoksie.
- Tarcze: dni 1, 1, 2, 7, 14, 22, 30, 36, 50, 86, 157, 259 (dawne
  progi i 12 tarcz za zarobki, gracz bez pętli; dziś inaczej, 17 §5).

**Tarcze (24.11.2026).** Progi za zarobki z 17.11 (0, 1M, 10B, 1T,
100aa, 100ac) liczono bez Pętli czasu. Z pętlami Dworcowa wypadała
w D15, a Szwajcarka nigdy (bez nowych pętli w D25). Tarcze są teraz na
pięciu ścieżkach (02 R-TARCZA-1). Symulacje siedmiu graczy na 365 dni
(`tool/dial_report.dart`) i dni każdej tarczy są w
[17-tarcze.md](17-tarcze.md) §3 i §5.
- Gracz przypadkowy (1 sesja × 2 min, σ = 80 ms, 180 dni): 178 Sprężyn
  (5 z trafień), 6 tytułów, 10 tarcz, 29 h przepadło.

Tabela wyżej jest z dziennego limitu 6 h (pierwsza wersja R-SPR-3).
Od wersji z zapasem dokręcania (R-SPR-3, 3b; 30 min za trafienie, bez
premii za pierwsze trafienie; `late_game_report.dart --part 3`, na kodzie
gry) Sprężyn dziennie jest:

| Gracz | Limit 6 h na dobę | Zapas 2 h | Zapas i 2 reklamy |
|---|---|---|---|
| 1 × 2 min, σ = 80 ms | 1.03 | 1.07 | 1.07 |
| 3 × 3 min, σ = 50 ms | 1.24 | 1.25 | 1.40 |
| 6 × 2 min, σ = 50 ms | 1.25 | 1.42 | 1.50 |
| 1 × 30 min, σ = 40 ms | 1.25 | 1.09 | 1.26 |
| 3 × 11 min, σ = 40 ms | 1.25 | 1.26 | 1.43 |
| 5 × 5 min, σ = 40 ms | 1.25 | 1.42 | 1.58 |

Bez reklam to te same liczby co w wersji z premią 1 h za pierwsze
trafienie po przerwie (15 min za kolejne): gracz „3 sesje” ma tyle samo
co przy limicie dziennym, częste krótkie wejścia dają do 1.42, jedna
długa sesja mniej (1.09). Reklama przy 30 min za trafienie daje więcej
w krótkich sesjach (3 × 3 min: 1.40 zamiast 1.30), bo zapas opróżnia się
po 4 trafieniach i oferta w ogóle się pojawia.

### 4.4 Pętle czasu (docs/13)

`late_game_report.dart --part 5`: nowa gra na zasadach z 02 §16. Gracz
jak w 13 (3 × 11 min dziennie, σ = 40 ms, reklama ×2 offline), kupuje
perki w kolejności prowadzącej do Chronosa, po celu zostaje po bonusy
Chronosa (najwyżej 2 dni), Sprężyny wydaje na stopień z najlepszym
zyskiem.

| Pętla | Zasada | Dni do Chronosa | Godzin gry | Dni do wyjścia | Paradoksy | Stopnie mistrzostwa na starcie |
|---|---|---|---|---|---|---|
| 1 | – | 13.2 | 7.3 | 15.2 | 9 | 0 |
| 2 | Zepsuty stoper | 8.0 | 4.4 | 10.0 | 8 | 15 |
| 3 | Drożyzna | 8.3 | 4.6 | 10.3 | 9 | 22 |
| 4 | Pochmurny dzień | 5.3 | 2.9 | 6.7 | 7 | 28 |
| 5 | Krótki lont (stara zasada, do przeliczenia) | 4.0 | 2.2 | 5.3 | 7 | 31 |
| 6 | Szwajcarska precyzja | 3.7 | 2.0 | 4.7 | 7 | 34 |
| 7 | Bezsenność | 4.0 | 2.2 | 5.0 | 6 | 40 |
| 8 | (dowolna, tu bez zasady) | 3.0 | 1.6 | 3.7 | 5 | 43 |

- Cała historia (7 pętli) to ok. 57 dni. Druga pętla trwa 61% pierwszej,
  kolejne 4–5 dni, żadna poniżej 3 (R-PETLA-6).
- W każdej pętli gracz zdobywa wszystkie 8 bonusów Chronosa w 1–2 dni po
  celu. To 8 Sprężyn na pętlę obok ok. 1.25 dziennie z nakręcania:
  w 61 dni 139 Sprężyn i 46 z 70 stopni mistrzostwa.
- Pierwsza pętla jest tu krótsza niż w 13 §2.1 (13.2 zamiast 16.7 dnia),
  bo gracz idzie prosto po perk Chronosa, a nie kupuje wszystkich.
- Zmiana Bezsenności (¼ dochodu offline z bonusami) i Pochmurnego dnia
  (premia ze złotego zegarka podzielona przez 6) z 23.12.2026 nie zmienia tempa: dni do
  Chronosa 3.3 → 3.0 i 2.7 → 2.7, dziewiąta pętla w 51. zamiast 50. dnia
  (liczone w dzisiejszej kolejności pętli, innej niż w tabeli).
- Pieczęć „Pewna ręka” z +0.01 zamiast +0.001 s (23.12.2026) nie zmienia
  tempa: dziewiąta pętla w 51. dniu jak przedtem (σ = 20 ms: 46. zamiast
  47.). Zysk jest w trafieniach: PERFEKT w 47% rund zamiast 31%
  (σ = 40 ms, bez Magnesu).
- Pętla ze wszystkimi zasadami (R-PETLA-9; `--part 6`, tu tryb na ślepo
  jest liczony: rozrzut ×1.5): 2.0 dnia do Chronosa zamiast 1.7 bez zasad
  (σ = 20 ms: 1.7 i 1.7). Pieczęć ×5 skraca potem pętle z 1.7 do ok. 1.0
  dnia (σ = 20 ms: z ok. 1.5 do 0.8), ×2 z 1.7 do 1.0 u σ = 40 ms.
- Symulacja nie liczy Turbo ani mnożnika trybu na ślepo, a „Na ślepo”
  w pętli 2 nie pogarsza w niej celności bota.
- B-1…B-10, A-1, A-2 bez zmian: pierwsze przejście nie ma ani pętli, ani
  mistrzostwa.

## 5. Reklamy a balans

Cele tempa B-1…B-10 są liczone **bez reklam**. Reklamy mają osobne cele:

| id | Cel | Przedział |
|---|---|---|
| **A-1** | Gracz biorący każdą ofertę dochodzi do Tików gracza bez reklam z 8 h po… | 3–4 h (2–2.7× szybciej) |
| **A-2** | Liczba reklam przy ciągłej grze i braniu wszystkiego | ≤ 6 na godzinę |
| **A-3** | Typowy dzień (3 sesje po ~15 min), gracz biorący wszystko | ≤ 10 reklam; przeciętny gracz 2–6 |

**Wyniki symulacji** (8 h gry, gracz σ = 30 ms, mediana z 5 ziaren;
`adOffline` i `adRescue` nie są tu liczone: offline nie jest modelowany,
a Ratunek prawie się nie włączał, bo przy pełnych umiejętnościach pudła są
rzadkie i łapie je Tarcza):

| Wariant | Turbo | Worek | Złota na żądanie | Stan z 8 h osiągnięty po | Reklam / h |
|---|---|---|---|---|---|
| pierwsza propozycja | ×2 / 15 min, zapas 2 h | 20 min dochodu co 10 min | co 15 min | **1.3 h** (6× szybciej) | 14 |
| tylko Turbo | ×2 / 15 min | – | – | 4.0 h | 4 |
| **A — przyjęty** | **×2 / 30 min, zapas 4 h** | **5 min co 30 min** | **co 30 min** | **3.3 h** (2.4×) | **6** |
| B | ×2 / 30 min, zapas 4 h | 10 min co 30 min | co 30 min | 2.8 h | 6 |
| C | ×2 / 30 min, zapas 4 h | 5 min co 30 min | co 60 min | 3.4 h | 5 |

Wnioski:
- Pierwsza propozycja była za hojna. Worek „20 min dochodu co 10 min”
  potraja dochód, a efekt się kumuluje. Ktoś z reklamami przeszedłby grę
  6× szybciej, co odbiera sens grania bez reklam.
- W wariancie A prawie całą przewagę (×2) daje Turbo. Pozostałe oferty
  dokładają ok. 20%: są miłym bonusem, a nie przymusem.

**Na tle rynku:**
- W AdVenture Capitalist reklama daje ×2 dochodu na 4 h, do 5 razy dziennie,
  więc ×2 jest prawie zawsze aktywne. Nasze Turbo daje ten sam mnożnik, ale
  za mniej „gry na reklamę”: 30 min czasu w grze zamiast 4 h zegarowych.
  Przy krótkich sesjach mobilnych w praktyce wychodzi podobnie, 1–3 reklamy
  dziennie, żeby mieć Turbo cały czas.
- Wskaźniki branżowe dla reklam nagradzanych to ok. 2–6 wyświetleń na
  aktywnego gracza dziennie, przy 15–25% graczy oglądających. Nasz typowy
  dzień daje 8–10 reklam dla kogoś, kto bierze wszystko (2 Turbo, 3× offline,
  1–3 Worki, 1–2 Złote), więc średnia wśród wszystkich graczy powinna
  wpaść w 2–6.
- Przychód na aktywnego gracza dziennie w grach idle to ok. 0.05–0.30 USD,
  zależnie od kraju (PL jest w dolnej części) i od tego, ilu graczy wraca.
  To dane z blogów firm reklamowych, więc tylko orientacyjnie.

Źródła: [AdVenture Capitalist Wiki — Opt-In Boosts](https://adventure-capitalist.fandom.com/wiki/Opt-In_Boosts),
[AdReact — Rewarded Video Ads](https://adreact.com/blog/rewarded-video-ads-mobile-game-monetization/),
[Game Ace — Idle game development](https://game-ace.com/blog/idle-game-development/),
[Coinis — Rewarded Video](https://coinis.com/glossary/rewarded-video),
[Playio — Rewarded Ad Benchmarks 2026](https://blog.playio.co/rewarded-ad-benchmarks-2026).

## 6. Zasady strojenia

- **E-2:** Wszystkie liczby z 02 i 03 leżą w jednym pliku balansu (05).
  Zmiana balansu nie wymaga zmian w kodzie.
- **E-3:** Każda zmiana pliku balansu musi przejść testy B-1…B-10. Wynik
  symulatora (tabele jak w sekcji 4) jest wklejany do opisu commita albo PR.
- **E-4:** Najpierw stroimy progi bonusów (R-ULEP-1). Progi 10, 20, 40, 75…
  wybrane symulatorem spośród kilku wariantów: 5, 10, 25… był za szybki
  (B-2, B-5), 10, 25, 50… za wolny (B-9, A-1). Bazowe wartości
  generatorów zmieniamy na końcu, bo pociągają za sobą wszystko inne.
