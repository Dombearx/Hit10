# Premiera Hit5 1.2.0 w Google Play

Stan na 31.12.2026. Google dał dostęp do produkcji. Kod jest gotowy:
nie trzeba budować nowej wersji. Na produkcję idzie **kompilacja 501
(1.2.0)**, wysłana 30.12.2026 na tor „Testerzy”.

**Do premiery nie scalaj nic do `main`.** Każde scalenie wysyła na tor
„Testerzy” nową kompilację, która zastąpi 501.

## 1. Przed wydaniem

- [ ] **Regulamin na stronie:** przeczytaj i scal
      <https://github.com/Dombearx/Dombearx.github.io/pull/2>. Po kilku
      minutach ma się otwierać <https://dombearx.github.io/hit5/terms.html>.
- [ ] **Status sprzedawcy** (Play Console → Treść aplikacji albo profil
      dewelopera): regulamin mówi, że adres i telefon są na stronie gry
      w Google Play. Play pokazuje je w UE tylko przy statusie sprzedawcy.
      Jeśli go nie masz, popraw najpierw to zdanie w regulaminie.
- [ ] **Kompilacja 501 na telefonie**, z toru „Testerzy”: gra startuje na
      starym zapisie, a 7 stuknięć w „Hit5” na dole ustawień nic nie robi.
      Nie klikaj reklam: ta wersja ma prawdziwe (`docs/05` T-28).
- [ ] **Główna strona w sklepie** (PL i EN): teksty z `store/listing.md`,
      grafiki według `store/PLAY_CONSOLE.md` §5.2. Zmieniły się 29.12.2026.
- [ ] **Treść aplikacji:** żadna deklaracja nie czeka na uzupełnienie,
      a „Przegląd publikowania” nie pokazuje niewysłanych zmian.

## 2. Wydanie

1. Play Console → **Testuj i publikuj → Produkcja → Kraje/regiony** →
   dodaj kraje. Bez tego gra nie będzie nigdzie widoczna.
2. **Testy zamknięte → Testerzy** → wersja 501 (1.2.0) → **Promuj wersję →
   Produkcja**. Jeśli 501 jest jeszcze sprawdzana, poczekaj.
3. „Co nowego”: wklej PL i EN z `store/whatsnew.md`.
4. **Dalej → Zapisz → Przegląd publikowania → Prześlij do sprawdzenia.**

Dwie rzeczy do wiedzenia:

- Pierwsze wydanie idzie od razu do wszystkich. Wdrażanie etapami (np. 20%)
  działa dopiero przy aktualizacjach.
- Żeby wybrać dzień premiery, włącz w „Przeglądzie publikowania”
  **publikowanie zarządzane**: po akceptacji Google gra czeka na Twoje
  kliknięcie. Bez niego pojawi się sama.

## 3. Zaraz po premierze

- [ ] Strona gry otwiera się bez logowania:
      <https://play.google.com/store/apps/details?id=io.github.dombearx.hit10>
- [ ] **AdMob → Aplikacje → Hit5 → połącz ze sklepem Google Play.** To
      uruchamia sprawdzanie aplikacji (zwykle 2–3 dni). Do akceptacji
      reklamy wyświetlają się w ograniczonym zakresie, więc przyciski
      reklam mogą być szare. To nie błąd gry.
- [ ] **AdMob → app-ads.txt:** status „zweryfikowano”. Witryna dewelopera
      w Play musi być w domenie `dombearx.github.io`.
- [ ] Przez pierwszy tydzień: Play Console → **Android Vitals**, Firebase →
      **Crashlytics** i wskaźniki z `docs/11` §5.
- [ ] Odhacz „wydanie” w `docs/07-plan.md` (M6).
