# 23 — Event świąteczny „Wigilia u Babci” (propozycja)

Stan: **propozycja** (9.12.2026), do akceptacji. Wizualizacje (szkice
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
| Nowe potrawy na stole | 2 dziennie, 18–23.12 (w 23.12 komplet 12) |
| Pierwsza gwiazdka | czw 24.12 od 16:00 |
| Nadrabianie | 25–27.12: nic nowego, wszystkie potrawy dalej otwarte |
| **Sylwester** (`newYear`, osobna propozycja) | pon 28.12 – sob 2.01 |

Dlaczego te daty: są już w grze i w opisach sklepu, a 10 dni to dość, by
gracz grający co drugi dzień zrobił wszystko. Potrawy wychodzą po dwie,
żeby był powód zajrzeć codziennie, ale **nic nie przepada**: kto zacznie
26.12, ma otwarte wszystkie 12 i zdąży (ok. 50 min gry łącznie).

Termin dla nas: kod gotowy do **sob 12.12**, test zamknięty 13–14.12,
przegląd Google Play 1–3 dni, wydanie najpóźniej **czw 17.12**. Jeśli nie
zdążymy, w grze działa obecny prosty cel, a mechanizm „stołu” wchodzi
dopiero z Sylwestrem.

## 3. Zadania: 12 potraw

Każda potrawa to zadanie z silnika wyzwań (02 §18): te same rodzaje i ta
sama trudność dopasowana do celności gracza (R-WYZ-2), cel na ok. 4 min
gry. Postęp liczy się od otwarcia talerza. Po trzy z każdej grupy plus
trzy „świąteczne”.

| Dzień | Potrawa | Zadanie | Grupa |
|---|---|---|---|
| 18.12 | Barszcz | N× ŚWIETNIE lub lepiej | celność |
| 18.12 | Uszka | N trafień z rzędu („lepi się jedno po drugim”) | celność |
| 19.12 | Pierogi | kup N zegarów | rozwój |
| 19.12 | Karp | złap N prezentów (karp ucieka z wanny) | świąteczne |
| 20.12 | Kapusta z grochem | N× PERFEKT | wyczyn |
| 20.12 | Grzybowa | zarób trafieniami N Tików | wyczyn |
| 21.12 | Śledzie | N× równe 5.00 („bez ości”) | celność |
| 21.12 | Kompot z suszu | N PERFEKTÓW w 10 kolejnych rundach | wyczyn |
| 22.12 | Kutia | kup N poziomów umiejętności albo bonusów zegarów | rozwój |
| 22.12 | Pierniki | N× ŚWIETNIE+ w czasie Szału (po złapaniu prezentu) | świąteczne |
| 23.12 | Makowiec | N× ŚWIETNIE+ na ślepo (bez trybu: przy mnożniku ×1.50+) | wyczyn |
| 23.12 | Sernik Babci | N× równe 5.00, większe N niż Śledzie | świąteczne |

Sernik: „Babcia mówi, że sernik nie jest wigilijny. Babcia piecze go co
roku”. To ten sam sernik, który wlatuje przy 5.00 na skinie Punkt piąta.

**Pierwsza gwiazdka (24.12 od 16:00):** pierwszy przedmiot sezonowy tego
popołudnia to gwiazdka zamiast prezentu. Złapana daje Szał dwa razy
dłuższy i krótką kwestię Babci. Nie jest potrzebna do żadnej nagrody.

Zasady (jak R-WYZ i R-SEZ):
- liczą się dotknięcia na obu zegarach, także w pętlach; zakupy
  automatycznego kupca też;
- potrawa niedostępna dla gracza (np. bez trybu Na ślepo) dostaje
  zamiennik z tej samej grupy, nigdy zadanie nie do zrobienia;
- raz dziennie ↻ wymiana jednej nieukończonej potrawy na inne zadanie;
- po 27.12 nieukończone znikają, ukończone, a nieodebrane wypłacają się
  same (R-WYZ-5).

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
- **Wspólny mechanizm „toru zadań”:** `seasons.list[].track` w
  `balance.json` (lista zadań, dzień otwarcia, progi nagród). Sylwester
  użyje tego samego kodu z innym wyglądem: **„Odliczanie do północy”**,
  10 zadań = sekundy 10…1, ostatnie zadanie otwiera się 31.12. Pasuje do
  gry o stoperze.
- **Rozdział wyglądu, żeby eventy się nie zlewały:** Wigilia to ciepło
  i dom (krem, ceglasty, choinkowa zieleń, śnieg, świeczki, piernik).
  Fajerwerki, konfetti, złoto na granacie i szampan **zostawiamy dla
  Sylwestra** — w Wigilii ich nie używamy.
- 27→28.12 przejście jest płynne: motyw zmienia się sam (motyw
  „Sezonowy”, R-SEZ-5), plakietka stołu zmienia się w plakietkę
  odliczania, a okno sylwestrowe dostaje linijkę „Prezent spod choinki
  czeka na północ”.

## 6. Co trzeba zrobić

1. `balance.json`: `seasons.list[christmas].track` (12 zadań: rodzaj,
   grupa, dzień otwarcia), progi nagród; sprawdzanie pliku.
2. `Economy`: tor zadań na silniku wyzwań (cele z R-WYZ-2, postęp,
   odbiór, wymiana, autowypłata), próg gwiazdki, prezent z blokadą daty.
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
   gracz bez trybu Na ślepo, wejście pierwszy raz 26.12, prezent przed
   i po północy.

Pozostałe wydarzenia (Walentynki, Halloween itd.) zostają przy prostym
celu z R-SEZ-2, dopóki nie dostaną własnego toru.
