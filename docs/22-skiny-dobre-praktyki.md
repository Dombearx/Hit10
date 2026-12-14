# 22 — Skiny i grafika: dobre praktyki

Spisane 2.12.2026 po pracy nad partiami 1–7 (szczegóły w
[19-grafika-decyzje.md](19-grafika-decyzje.md), [20-grafika-plan.md](20-grafika-plan.md),
[21-grafika-przekazanie.md](21-grafika-przekazanie.md)). Każda zasada wzięła się
z konkretnej poprawki. W nawiasie: skąd.

## 1. Zanim cokolwiek wygenerujesz

1. **Najpierw szkic bez generowania.** Opis spoczynku, wszystkich pięciu wyników,
   mnożnika, Złotej Sekundy i Szału, trybu Na ślepo i dźwięków. Użytkownik
   akceptuje opis, dopiero potem płacimy (od 1.12).
2. **Każde płatne generowanie wymaga zgody.** Podaj liczbę obrazów i koszt.
   Po zmianie opisu zgoda nie przechodzi automatycznie (partia 7).
3. **Skin nie jest projektowany pod jedną pętlę.** Gracz założy go wszędzie,
   więc reakcje działają tak samo w każdej pętli (Mechanizm, 1.12).
4. Rzadkość mówi, ile skin robi: zwykła (kod), rzadka (+ ramka PNG), epicka
   (+ spoczynek, własny PERFEKT i pudło), legendarna (+ postać z minami,
   mnożnik, własna Złota Sekunda i Szał, własne dźwięki).
5. **Mnożnik na skinie to poziom combo, nie liczba z gry.** `SkinView.mult`
   idzie od 1 (bez combo) do 5 (seria równa najwyższemu limitowi, jaki da
   się kupić: bazowy + pełne ulepszenie combo, dziś 35), krok co ćwierć
   tego limitu: figura, macka, kawałek sernika, dłuższy lont. Kupując
   wyższy limit, gracz odblokowuje też kolejne ozdoby; zasady pętli
   (Krótki lont) mogą przekroczyć limit, skin zostaje wtedy na 5.
   Prawdziwy mnożnik (×1,25 bez ulepszeń, najwyżej ok. ×3,45) nie
   dochodził do kroków skinów i przy pełnym combo tacka Szachów miała
   jeden pionek (13.12.2026).

## 2. Reakcje na wyniki

- **Każdy skin reaguje na każdy wynik, stopniowo:** 5.00 > PERFEKT > ŚWIETNIE >
  DOBRZE > pudło. ŚWIETNIE to mała wersja PERFEKTU (podnosi mnożnik, więc ma
  być widać). DOBRZE to zawsze coś małego: gwiazdka, drgnięcie, dźwięk. Nigdy
  nic. Wyjątek: Mechanizm, gdzie DOBRZE to zgrzyt (pieczęć „Szwajcarska precyzja”).
- **5.00 ma własny efekt każdego skina.** Wspólne są tylko złote cyfry z błyskiem
  i akord. Bez napisu „RÓWNO 5.00” i bez złotych kół (odrzucone).
- **Pudło nigdy nie karze wizualnie za mocno**: rysa, sadza, zgaszona świeca,
  zjedzony kawałek. Znika w następnej rundzie albo po PERFEKCIE.
- **Po wyniku może ruszyć się cały skin** (kołysanie, podskok, drżenie, hak `xf`),
  ale cyfry zostają czytelne.
- Mrugnięcie postaci w spoczynku wygląda dziwnie, jeśli nie ma powodu. Lepiej
  czynność z charakterem (Chronos popija herbatę zamiast mrugać, Punkt piąta).

## 3. Czytelność gry ponad ozdoby

- **Cyfry zawsze na samej górze.** Efekty, dym, figury i macki nigdy ich nie
  zasłaniają. Sernik przy 5.00 wlatuje z boku, nie przez środek.
- **Pasek postępu widoczny na całym obwodzie**, zwłaszcza ok. 3–4 s. Gdy ozdoba
  wchodzi na tarczę, pasek idzie pod nią i prześwituje (ok. 40%). Otwór ramki
  musi być okrągły: owalny otwór Punktu piątej chował pasek, więc cięcie
  rozciąga go promieniowo do koła.
- **Na ślepo:** po zniknięciu zegara nic nie może zdradzać czasu. Animacje
  zależne od czasu stają (kółka Mechanizmu) albo idą w losowym tempie (lont
  Bomby pali się zrywami i do 5.00 spala się od 35% do 90%).
- **Ograniczony ruch:** bez wstrząsów i błysków, mniej cząstek, ozdoby stoją.
- Efekty nie opóźniają wyniku.

## 4. Elementy dodatkowe mają wyglądać na przytwierdzone

- Figury, kawałki ciasta, macki stoją **w czymś albo na czymś**: tacka z
  przednią krawędzią rysowaną drugi raz nad figurami (szachy), talerz pod
  sernikiem, macki wychodzące zza ramki.
- **Perspektywa musi się zgadzać z podłożem.** Kawałki na talerzu spłaszczone
  w pionie (0,66), w dwóch rzędach po skosie. Na wypukłym talerzu wyglądały
  dziwnie, więc talerz jest płaski, z rantem dalej.
- **Cienie z jednego źródła światła** (lewa góra): rozmyta sylwetka obiektu
  przesunięta w prawo w dół, niezależnie od obrotu obiektu. Nie okrągłe plamy.
- **Macki i ozdoby wychodzą zza ramki, nie leżą na niej jak pająk.** Zgięcie
  na zewnątrz, czubek przy pierścieniu. Ostre poziome cięcie wygląda źle.
  Lepiej cały element przed ramką, ale poza tarczą (Przedwieczny `przed`).
  Wyjątek: postać, która w ruchu wchodzi na tarczę, jest cała na wierzchu,
  bez wycięcia okręgu tarczy (głowa Przedwiecznego na jednym i dwóch zegarach,
  13-14.12.2026).
- Skok figury jest niski, po tacce. Łuk nad tarczą przeleciałby przez cyfry.
- Ruch w spoczynku: kołysanie wokół podstawy, nie podskakiwanie.
- Gdy model nie umie czegoś narysować geometrycznie (kluczyk z góry, lont,
  płaski talerz), rysuj to kodem w tym samym stylu: kontur `#3B2410`, połysk,
  stałe światło.

## 5. Wiele sztuk jednej rzeczy

- **Nie powtarzaj identycznego obrazka.** Cztery kawałki sernika są różne
  i lekko przekrzywione. Użytkownik od razu widzi kopię.
- Gdy elementów ubywa, niech coś je „zjada”, a nie znikają: ugryzienie,
  okruszki nad tym kawałkiem, potem zanik.
- Całość, z której znikają kawałki, jest niespójna (cały sernik, któremu
  ubywa ćwiartek). Albo całość, albo osobne sztuki.
- Taniej wygenerować jeden duży arkusz wariantów (8 kawałków za $0,04) niż
  poprawiać pojedynczo.

## 6. Generowanie (skiny i ikony: Nano Banana 2.1)

- Tło **magentowe #FF00FF**, również środek tarczy. Szare tło myliło się z
  chmurą, szkłem i stalą.
- Arkusze 3×2 albo 4×2 dla min i wariantów. Ikony w arkuszach 3×3.
- Edycje potrafią zepsuć sąsiednie elementy arkusza: bierz każdy element z
  najlepszej wersji (`ZRODLO`).
- Poświata, blask i iskry zawsze w kodzie, nigdy w PNG.
- Postacie: Dziadek bez brody (sam wąs), Babcia z jednym ołówkiem, broda tylko
  u Chronosa. Arkusz postaci jako referencja do wszystkiego z postacią.
- Przy niskim saldzie HTTP 402: zlecenia po jednym albo do 4 równolegle.

## 7. Wycinanie

- `key_bg.key(..., holes=1)` + `demagenta` + `drop_strays`, potem `bbox_crop`.
- **Sprawdzaj dziury zamknięte konturem** (pętle macek, przestrzenie między
  mackami głowy). Zostaje w nich szare tło. `unhole()` usuwa je po kolorze
  i rozrzucie; dla głów luźniej (gradient przy minie gniewu).
- Okrąg tarczy: dopasowanie koła do wewnętrznej krawędzi z odrzucaniem ozdób,
  wynik do `meta.json` (`[cx, cy, r]` w ułamkach obrazka).
- Element zasłonięty przez inny (uchwyt klepsydry za koroną) dorysuj z
  dopasowanej elipsy i profilu sąsiednich kolumn.
- Arkusz kontrolny na szachownicy po każdym cięciu. Patrz na powiększenie.

## 8. Animacja

- Mało klatek tylko przy szybkim ruchu, z zatrzymaniem na czytelnej pozie.
- Części siedzą w gniazdach. Oś obrotu zgodna z perspektywą (kluczyk Pozytywki
  widziany z góry kręci się wokół osi gniazda).
- Zmiana miny: przenikanie z lekkim „pop” (skala 1,04), nie twarde cięcie.
- Nowy element po wyniku pojawia się od razu (nowy lont, nowa klapka), z tym
  samym efektem wkładania co przy PERFEKCIE, także po 5.00.
- Kwiat nie zamienia się w inny kwiat. Wyrasta nowy i znika.

## 9. Przegląd i poprawki

- Wszystko na planszy testowej (`tools/grafika/plansza.html`) z wymuszaniem
  wyników, mnożnika, Złotej Sekundy, Szału, Na ślepo i ograniczonego ruchu.
- **Przy wątpliwościach daj 2–4 wersje do porównania** (`?wersja=`). Po wyborze
  usuń przełącznik, wersje zostają w kodzie.
- Przed oddaniem sam obejrzyj każdy stan na zrzucie (tarcza, ramka, cień,
  dziury). Kadry zrzutów muszą obejmować wszystkie dodatki (talerz był poza kadrem).
- Uwagi użytkownika trafiają do `opinie.json`; czytaj je przed każdą partią.

## 10. Sceny fabuły (Flux 3)

- Styl ze `style_b.txt`, arkusz postaci jako pierwszy wzór, potem `post_grain.py`.
- **Stałe wnętrza.** Najpierw puste pomieszczenie (kuchnia, garaż), potem każda
  scena z tym wnętrzem jako drugim wzorem. Bez tego każdy kadr ma inny pokój
  i od razu widać AI.
- Element ważny dla fabuły musi być czytelny w samym tle (drzwi do garażu z
  okienkiem pełnym zegarów, nie zwykłe drzwi).
- Scena = pierwsza kwestia dialogu, nigdy puenta.
- W prompcie tylko obecne postacie („Only ONE person”), liczby wprost
  („EXACTLY FOUR teacups”, „all four chairs”), zegar „blank face”, godzina
  wprost („hour hand at five, minute hand straight up”).
- Ręce i przedmioty opisuj dokładnie (filiżanka na spodku, dzbanek za uchwyt,
  kalendarz wisi na gwoździu, „does not hold it”). Postacie całe, przed meblami,
  nie w szafce.
- **Lista kontrolna po każdej scenie:** dodatkowe postacie, liczba filiżanek
  i krzeseł, cyfry na zegarach, godzina, dłonie, czy ktoś wchodzi w mebel, czy
  rekwizyt trzyma się tak, jak w opisie. Poprawiaj tylko błędne sceny.
- Po edycji skryptu promptów sprawdź, że zmiana się zapisała, zanim zapłacisz
  (jedna tura poszła na stare prompty).
- Wersja końcowa: lekkie przybliżenie na miejsce akcji, żeby postacie były duże
  na telefonie. Kadr nie może ucinać ważnych rzeczy (drzwi, postaci).
