# 23 — Event świąteczny „Wigilia u Babci” (propozycja)

Stan: **propozycja** (9.12.2026, warianty rund 10.12.2026), do akceptacji. Wizualizacje (szkice
rysowane kodem, bez płatnego generowania, zgodnie z 22 §1):
[`docs/wizualizacje/23-wigilia.html`](wizualizacje/23-wigilia.html) (ten sam plik jest opublikowany jako
artefakt).

Dziś sezon `christmas` (02 §14) ma jeden cel dla wszystkich wydarzeń:
złap 5 prezentów i trafiaj 50 razy. To ok. 10 minut gry i koniec.
Propozycja zamienia go w **10-dniowy event z historią**, który wraca co
roku, i od razu przygotowuje grunt pod Sylwestra, który startuje dzień po
nim.

## 1. Jednym zdaniem

Babcia nakrywa do Wigilii. Na stole jest 12 pustych talerzy. Każda
potrawa to jedno zadanie celowania w 5.00. Gdy na stole staną wszystkie,
Dziadek pierwszy raz w życiu zdąży na kolację, a pod choinką pojawi się
prezent od kogoś, kto znowu nie przyszedł.

Dlaczego to pasuje do gry:
- **Pusty talerz dla wędrowca** to polski zwyczaj, a w naszej fabule
  Babcia od 1974 roku nakrywa czwartą filiżankę dla Chronosa (16 §1).
  Event dokłada scenę bez zdradzania finału: talerz zostaje pusty, ale
  rano pod choinką leży prezent z klepsydrą na bileciku.
- **„Pierwsza gwiazdka”** to w Polsce sygnał do kolacji. Gra o trafianiu
  w jeden moment ma tu gotowy żart.
- Żart „ogromny wysiłek, drobny cel” (16) zostaje: satelity i pulsary,
  żeby zdążyć na barszcz.

## 2. Kiedy

| Co | Daty (czas lokalny telefonu) |
|---|---|
| **Wigilia u Babci** (`christmas`) | **pt 18.12 – nd 27.12** (bez zmian w `balance.json`) |
| Nowy wariant rundy (2 potrawy) | codziennie 18–22.12; Karp od 18.12, Sernik 23.12 (w 23.12 komplet 12) |
| Pierwsza gwiazdka | czw 24.12 od 16:00 |
| Nadrabianie | 25–27.12: nic nowego, wszystkie potrawy dalej otwarte |
| **Sylwester** (`newYear`, osobna propozycja) | pon 28.12 – sob 2.01 |

Dlaczego te daty: są już w grze i w opisach sklepu, a 10 dni to dość, by
gracz grający co drugi dzień zrobił wszystko. Potrawy wychodzą po dwie,
żeby był powód zajrzeć codziennie, ale **nic nie przepada**: kto zacznie
26.12, ma otwarte wszystkie 12 i zdąży (ok. 45–60 min gry łącznie, §3.2).

Termin dla nas (10.12, po zmianie na warianty rund): wydanie ok.
**20–21.12**. Do tego czasu event działa starym prostym celem (daty są
już w grze), a stół wskakuje z aktualizacją.

## 3. Zadania: 12 potraw = 5 wariantów rundy

Zmiana z 10.12.2026: zamiast przebranych wyzwań dziennych każdy dzień
otwiera **nowy wariant rundy**. Dobre eventy (Cookie Clicker, eventy
w grach idle) zmieniają na chwilę, *jak* się gra, a nie tylko co się
liczy. Gracz stuka w talerz, „Zagraj”, i kolejne rundy idą w wariancie,
aż wyjdzie albo zaliczy potrawę.

Testowa implementacja: `app/lib/model/event_rounds.dart` (czysty Dart,
gra jeszcze z niej nie korzysta), testy `app/test/event_rounds_test.dart`,
raport `dart run tool/event_report.dart`. Grywalny prototyp:
[`wizualizacje/23-warianty.html`](wizualizacje/23-warianty.html).

### 3.1 Co trzeba zrobić, żeby wygrać

Okna jak w zwykłej grze: PERFEKT ±0.015, ŚWIETNIE ±0.030, DOBRZE ±0.050.

| Od | Wariant | Jak wygląda runda | Łatwiejsza potrawa | Trudniejsza potrawa |
|---|---|---|---|---|
| 18.12 | **Opłatek** | dwa stuknięcia: 2.50 i 5.00 | Barszcz: oba DOBRZE+ | Uszka: oba ŚWIETNIE+ |
| 19.12 | **Zamieć** | cel 5.00, między 3.2 a 3.6 s śnieg zasłania tarczę i pasek | Pierogi: DOBRZE+ | Kapusta: ŚWIETNIE+ |
| 20.12 | **Kulig** | stoper ×1.5, cel 5.00 na tarczy (po 3.33 s); liczy się czas na tarczy | Grzybowa: DOBRZE+ | Śledzie: ŚWIETNIE+ |
| 21.12 | **Przestawiony zegar** | cel losowy 3.00–8.00 co 0.25, widać go przed rundą | Kompot: DOBRZE+ | Kutia: ŚWIETNIE+ |
| 22.12 | **Dwanaście potraw** | 12 rund, czasy się sumują i mają dać 60.00; widać tylko sumę | Pierniki: suma ±0.050 | Makowiec: suma ±0.030 |
| 18.12 | Karp | zwykła gra: łap prezenty (w evencie co ok. 5 min zamiast 5–15) | 2 prezenty | — |
| 23.12 | Sernik Babci | zwykła runda | N× równe 5.00 | — |

Liczbę wygranych N gra dobiera do gracza tak jak w wyzwaniach (R-WYZ-2):
tyle, ile osiąga w 60% symulowanych 4-minutowych sesji, co najmniej 1,
najwyżej 30. Minuta to zawsze jedna udana minuta, Karp zawsze 2 prezenty.

„Dwanaście potraw” **to nie jest 12× 5.00 z rzędu.** Liczy się tylko
suma: kto w 3. rundzie stuknie 5.06, w 4. celuje w 4.94. Ostatnia runda
wszystko naprawia, więc wynik zależy głównie od jednego, ostatniego
stuknięcia i od rachunku w głowie.

### 3.2 Symulacja: czy to wykonalne

Szansa na wygraną jednej rundy (minuta: jednej próby 12 rund) dla
graczy o typowym błędzie 20–150 ms (nowy gracz w grze: 75 ms):

| Potrawa | 20 ms | 40 ms | 60 ms | 80 ms | 100 ms | 150 ms |
|---|---|---|---|---|---|---|
| Barszcz | 96% | 54% | 30% | 17% | 13% | 6% |
| Uszka | 68% | 25% | 13% | 7% | 4% | 2% |
| Pierogi | 38% | 36% | 34% | 30% | 29% | 20% |
| Kapusta | 24% | 23% | 22% | 19% | 18% | 13% |
| Grzybowa | 91% | 57% | 43% | 32% | 27% | 18% |
| Śledzie | 69% | 39% | 26% | 20% | 16% | 10% |
| Kompot | 98% | 74% | 55% | 42% | 36% | 23% |
| Kutia | 83% | 50% | 35% | 26% | 21% | 14% |
| Pierniki | 99% | 78% | 59% | 43% | 37% | 25% |
| Makowiec | 85% | 52% | 39% | 28% | 22% | 17% |
| Sernik | 37% | 20% | 13% | 9% | 8% | 5% |

Ile wygranych gra każe zdobyć (N) i ile minut gry to zajmuje (mediana /
90% graczy):

| Potrawa | 20 ms | 40 ms | 60 ms | 80 ms | 100 ms | 150 ms |
|---|---|---|---|---|---|---|
| Barszcz | 30 · 2.9/3 | 22 · 3.8/5 | 12 · 3.7/5 | 6 · 3.0/5 | 4 · 2.9/5 | 2 · 2.8/6 |
| Uszka | 28 · 3.9/4 | 10 · 3.7/5 | 4 · 3.0/5 | 2 · 2.7/5 | 1 · 1.6/5 | 1 · 3.3/11 |
| Karp | 2 · 9.5/24 | 2 · 10/26 | 2 · 10/24 | 2 · 11/26 | 2 · 11/26 | 2 · 11/26 |
| Pierogi | 16 · 3.9/5 | 14 · 3.6/5 | 14 · 3.8/5 | 12 · 3.6/5 | 11 · 3.6/5 | 8 · 3.4/5 |
| Kapusta | 9 · 3.4/5 | 8 · 3.2/5 | 8 · 3.7/5 | 7 · 3.3/5 | 6 · 3.3/5 | 5 · 3.1/5 |
| Grzybowa | 30 · 2.2/2 | 30 · 3.4/4 | 24 · 3.8/5 | 17 · 3.6/4 | 15 · 3.8/5 | 10 · 3.6/5 |
| Śledzie | 30 · 3.0/3 | 22 · 3.8/5 | 13 · 3.4/4 | 10 · 3.4/5 | 8 · 3.3/5 | 6 · 3.7/6 |
| Kompot | 30 · 3.2/3 | 28 · 3.9/4 | 21 · 3.8/5 | 15 · 3.7/5 | 13 · 3.8/5 | 8 · 3.3/5 |
| Kutia | 30 · 3.7/4 | 18 · 3.7/5 | 13 · 3.9/5 | 8 · 3.1/5 | 7 · 3.4/5 | 5 · 3.4/6 |
| Pierniki | 1 · 1.1/1 | 1 · 1.1/2 | 1 · 1.1/3 | 1 · 2.3/6 | 1 · 2.3/6 | 1 · 3.4/10 |
| Makowiec | 1 · 1.1/2 | 1 · 1.1/5 | 1 · 2.3/7 | 1 · 3.4/8 | 1 · 3.4/10 | 1 · 5.7/16 |
| Sernik | 10 · 2.5/3 | 7 · 3.3/5 | 5 · 3.5/6 | 3 · 2.7/5 | 3 · 3.4/6 | 2 · 2.8/7 |

Wnioski:
- **Wszystko jest wykonalne dla każdego** od 20 do 150 ms: mediana
  2–4 min na potrawę, cały stół ok. 45–60 min gry (test pilnuje 25–75).
- Najtrudniejsze dla słabych graczy: **Uszka** (2% na rundę przy 150 ms,
  ale N = 1, 90% graczy w 11 min) i **Makowiec** (90% w 16 min). Jeśli
  playtest pokaże frustrację: Uszka „jedno ŚWIETNIE+, drugie DOBRZE+”.
- **Zamieć wyrównuje szanse:** dobremu graczowi zabiera najwięcej (z 96%
  na 38%), słabemu najmniej. To jedyny wariant, w którym gracz 150 ms
  wygrywa co piątą rundę.
- **Minuta działa tylko dzięki poprawianiu:** gracz 60 ms, który
  odrabia 80% spóźnienia, ma 39% na Makowiec; ten sam gracz bez
  poprawiania ma poniżej 15% (test to sprawdza). Dlatego na ekranie
  musi być widać bieżącą sumę.
- Karp przy zwykłej częstotliwości złotego zegarka (5–15 min) zajmował
  ok. 33 min dla 3 prezentów. Stąd 2 prezenty i prezenty co ok. 5 min,
  dopóki Karp nie jest złapany.

### 3.3 Wątpliwość: czy minuta nie jest za trudna (10.12)

Uwaga z przeglądu: nikt nie liczy tak szybko w głowie, celowanie
w 4.94 zamiast 5.00 jest nienaturalne, a ostatnia runda musi być prawie
idealna. Symulacja, szansa na Makowiec (±0.030) w jednej minucie:

| Gracz | odrabia 80% różnicy | odrabia 50%, celuje gorzej (×1.2) | nie liczy, zawsze 5.00 |
|---|---|---|---|
| 20 ms | 83% | 75% | 33% |
| 40 ms | 51% | 43% | 17% |
| 60 ms | 35% | 29% | 11% |
| 80 ms | 26% | 22% | 9% |
| 150 ms | 15% | 11% | 4% |

Wnioski: liczenie daje ok. 3× większą szansę, nawet niedokładne. Ostatnia
runda rzeczywiście decyduje: wynik to w praktyce jedno ŚWIETNIE w celu
innym niż 5.00. Okno ±0.030 sprawia, że da się to zrobić, ale nieudana
ostatnia runda marnuje ok. 70 s gry.

Dwie poprawki do sprawdzenia w prototypie:
1. **Pokazywać różnicę zamiast sumy** („różnica +0.06”): bez liczenia
   w głowie, celowanie w 4.94 zostaje.
2. **„Cierpliwość Babci” zamiast sumy:** 12 rund z celem 5.00, każdy błąd
   (w obie strony) zjada cierpliwość. Bez liczenia, bez decydującej
   ostatniej rundy, a porażkę widać od razu, więc gracz zaczyna od nowa
   bez straty minuty. Cierpliwość musi zależeć od gracza (ok. 10× jego
   typowy błąd), bo stała wartość jest albo darmowa, albo niemożliwa:

   | Gracz | 0.25 s | 0.40 s | 0.60 s | 0.90 s | 1.20 s |
   |---|---|---|---|---|---|
   | 20 ms | 92% | 100% | 100% | 100% | 100% |
   | 40 ms | 5% | 60% | 99% | 100% | 100% |
   | 60 ms | 0% | 7% | 60% | 99% | 100% |
   | 80 ms | 0% | 1% | 16% | 79% | 99% |
   | 100 ms | 0% | 0% | 4% | 41% | 87% |
   | 150 ms | 0% | 0% | 0% | 3% | 23% |

Decyzja po zagraniu w prototyp. Dart (`event_rounds.dart`) ma na razie
tylko wersję z sumą.

**Założenia modelu, do sprawdzenia w prototypie** (`TapModel`): dwa cele
w rundzie i nowy cel to błąd ×1.1; bez widoku tarczy dochodzi 6% ukrytego
czasu (prawo Webera); w Kulig gracz myli się o tyle samo milisekund co
zwykle, a tarcza mnoży to ×1.5; w minucie gracz poprawia 80% różnicy.
Prototyp pokazuje twój błąd w każdym wariancie obok tego, co zakłada
model. Jeśli wyjdzie wyraźnie gorzej, trzeba poluzować warunki.

Pierwsza gwiazdka (24.12 od 16:00) bez zmian: pierwszy przedmiot
sezonowy to gwiazdka, która daje dwa razy dłuższy Szał.

Zasady wspólne:
- rundy wariantu nie ruszają combo, dziennych wyzwań ani osiągnięć
  (to osobna gra przy stole), ale płacą Tiki jak zwykłe trafienia;
- wariant gra się z arkusza „Stół”, gracz w każdej chwili wraca do
  zwykłej gry;
- po 27.12 nieukończone znikają, ukończone, a nieodebrane wypłacają się
  same (R-WYZ-5).

Koszt: więcej pracy niż przebrane wyzwania (cel rundy, prędkość stopera,
drugie stuknięcie, śnieg, suma minuty). Realne wydanie ok. 20–21.12.
Event i tak startuje 18.12 starym prostym celem, a stół przychodzi
z aktualizacją; potrawy otwierają się po kolei, więc nic nie przepada.

## 4. Nagrody

| Próg | Nagroda | Uwagi |
|---|---|---|
| każda potrawa | 10 min dochodu pasywnego (co najmniej 200 Tików) | jak wyzwanie dzienne |
| **4 / 12** | **motyw „Zimowy wieczór”** na zawsze | obecna nagroda sezonu (R-SEZ-3), teraz wcześniej, żeby dostał ją każdy, kto zagra choć 2 dni |
| **8 / 12** | 1 Sprężyna (przed pierwszym paradoksem: 60 min dochodu) + osiągnięcie „Opłatek” (+1%) | |
| **12 / 12** | **tarcza „Piernikowa”** + scena „Wigilia” w Kronice + **prezent od nieznajomego** | główna nagroda, wizualizacja w pliku |

**Tarcza „Piernikowa” (rzadka: kod + ramka PNG, 22 §1.4).** Ramka
z piernika z lukrem w zygzak, przyciski korony jako laski cukrowe, na dole
lukrowany napis „5.00”. Reakcje: DOBRZE — okruszek; ŚWIETNIE — lukrowa
gwiazdka; PERFEKT — z ramki odskakuje piernikowa gwiazdka; 5.00 — cała
ramka błyska lukrem i spada kilka pierniczków; pudło — z ramki znika
kęs (wraca po PERFEKCIE). Pasek postępu jako biały lukier na całym
obwodzie.

**Decyzja do podjęcia:** 24.11 ustaliliśmy, że sezony dają motywy, nie
tarcze (17 §6). Proponuję wyjątek tylko dla pełnego stołu: motyw nadal
dostaje każdy (już przy 4/12), a tarcza jest nagrodą za cały event.
Kto przegapi, dostanie ją za rok (bez FOMO). Jeśli wolimy trzymać się
zasady, zamiast tarczy: **ozdoba na dowolną tarczę** (czapka z pomponem
na koronie, girlanda na ramce), włączana w Ustawieniach.

**Koszt grafiki** (każde generowanie po zgodzie, 22 §1.2): ramka tarczy
i pierniczki, arkusz 3×2 Nano Bananą ~$0.04; ikony 12 potraw, arkusz
3×3 + 3×3 ~$0.01; scena „Wigilia” Fluxem 3 ~$0.05. Razem ok. $0.15
z poprawkami poniżej $0.50.

## 5. Most do Sylwestra

Event świąteczny ma od razu przygotować sylwestrowy:

- **Prezent od nieznajomego** leży pod choinką w nagłówku od 12/12 i **nie
  da się go otworzyć przed Nowym Rokiem** („Na bileciku: »Nie otwierać
  przed północą«”). Otwiera się w czasie eventu `newYear` o północy
  31.12/1.01 albo przy pierwszym uruchomieniu po niej. W środku: pierwszy
  etap sylwestrowego odliczania zaliczony z góry i krótka kwestia
  Chronosa. Kto nie skończył Wigilii, nic nie traci w Sylwestrze, tylko
  zaczyna od zera.
- **Wspólny mechanizm wariantów rund** (`event_rounds.dart`): Sylwester
  dokłada swoje warianty, np. **„Odliczanie do północy”**: stoper liczy
  w dół od 10 i trzeba trafić 0.00. Tor 10 zadań = sekundy 10…1,
  ostatnie otwiera się 31.12.
- **Rozdział wyglądu, żeby eventy się nie zlewały:** Wigilia to ciepło
  i dom (krem, ceglasty, choinkowa zieleń, śnieg, świeczki, piernik).
  Fajerwerki, konfetti, złoto na granacie i szampan **zostawiamy dla
  Sylwestra** — w Wigilii ich nie używamy.
- 27→28.12 przejście jest płynne: motyw zmienia się sam (motyw
  „Sezonowy”, R-SEZ-5), plakietka stołu zmienia się w plakietkę
  odliczania, a okno sylwestrowe dostaje linijkę „Prezent spod choinki
  czeka na północ”.

## 6. Co trzeba zrobić

1. `balance.json`: liczby z `Variants` i `eventDishes` (dziś stałe
   w `event_rounds.dart`), progi nagród; sprawdzanie pliku.
2. Silnik rundy: cel inny niż 5.00, prędkość stopera, kilka stuknięć
   w rundzie, zasłona śniegu, suma minuty; `Economy`: postęp potraw,
   odbiór, autowypłata, próg gwiazdki, prezent z blokadą daty. Model
   i dobór N już są (`event_rounds.dart`).
3. UI: arkusz „Stół” (12 talerzy, puste z datą, pełne z potrawą, talerz
   wędrowca, pasek progów 4/8/12), plakietka „7/12” w nagłówku zamiast
   „2/5 · 31/50”, toast z „Odbierz” jak przy wyzwaniach.
4. Tarcza „Piernikowa” (kod + ramka) albo ozdoba (decyzja w §4).
5. Teksty PL/EN: 12 potraw z jednozdaniowym żartem, kwestie Babci
   i Dziadka, bilecik prezentu, scena „Wigilia” (format scen z 16).
6. Analytics: `season_task_done` (`season`, `task`), `season_tier`
   (`season`, `tier`), `season_gift_open`.
7. Panel diagnostyczny: podgląd stołu na każdy dzień 18–27.12 (R-SEZ-6).
8. Testy: daty graniczne (18.12 00:00, 27.12 23:59, zmiana strefy),
   wejście pierwszy raz 26.12, prezent przed i po północy. Wykonalność
   wariantów: `event_rounds_test.dart` (już jest).
9. Playtest prototypu (`wizualizacje/23-warianty.html`) na 3–5 osobach:
   czy ich błąd w wariantach zgadza się z modelem.

Pozostałe wydarzenia (Walentynki, Halloween itd.) zostają przy prostym
celu z R-SEZ-2, dopóki nie dostaną własnego toru.
