# Edytor tekstów PL

Strona w przeglądarce z makietą każdego ekranu i okienka gry oraz
wszystkimi polskimi tekstami (`app/lib/l10n/app_pl.arb`) do edycji.
Kliknięcie tekstu na makiecie otwiera jego pole po prawej; makieta zmienia
się na bieżąco. „Zapisz poprawki” (Ctrl+S) zapisuje zmienione teksty i notatki do
`tools/teksty/poprawki.json` (kod gry zostaje bez zmian, poprawki wpisuje
potem Claude).

Potrzebny jest tylko Python 3 (bez dodatkowych paczek).

## Uruchomienie

Lokalnie (Windows): dwuklik `start.cmd` albo

```
py -3 tools/teksty/serwer.py
```

Strona otwiera się sama pod <http://localhost:8765>.

Na serwerze (słucha w sieci, więc hasło jest wymagane; nazwa użytkownika
dowolna):

```
TEKSTY_HOST=0.0.0.0 TEKSTY_PORT=8765 TEKSTY_PASSWORD='…' python3 tools/teksty/serwer.py
```

Hasło idzie zwykłym HTTP Basic, więc wystawiony na zewnątrz serwer najlepiej
schować za reverse proxy z HTTPS (proxy musi przekazać nagłówek `Host`).

## Co i gdzie się zapisuje

Edytor **nie zmienia kodu gry**. „Zapisz poprawki” (Ctrl+S) zapisuje do
`tools/teksty/poprawki.json`:

```json
"klucz": {"text": "poprawiony tekst", "note": "notatka dla Claude", "orig": "tekst w grze w chwili zapisu", "when": "2026-11-29 20:53"}
```

`text` jest tylko wtedy, gdy różni się od `app_pl.arb`; `note` jest
opcjonalna („+ notatka dla Claude” pod tekstem). Claude czyta ten plik
i wpisuje poprawki do `app_pl.arb` (i `app_en.arb`, jeśli trzeba).
Na makietach poprawki widać od razu (fioletowe podkreślenie), a pod polem
tekstu jest „W grze teraz: …” i przycisk „⟲ oryginał”. „Poprawki” w górnym
pasku pokazuje wszystkie zapisane poprawki i notatki.

- `tools/teksty/propozycje.json`: propozycje Claude'a (pisze je Claude, strona tylko
  czyta): `report` (HTML ekranu „Przegląd”) i `keys` → `{cat, comment, options[],
  vars?, code?, remove?}`. Widać je w grupie „Claude” i przy tekście po prawej;
  kliknięcie wersji wstawia ją jako poprawkę. `vars` to zmienne, które Claude
  doda w kodzie — edytor i serwer je przyjmują.
- `tools/teksty/rozpatrzone.json`: które propozycje Claude'a już rozpatrzono. Zapis
  tekstu albo notatki z propozycją oznacza ją sam; pole „rozpatrzone” przy odpowiedzi — ręcznie.
  Na ekranach „Claude” postęp i filtr „Ukryj zrobione” liczą rozpatrzone; licznik „Odpowiedzi Claude” u góry.
- `tools/teksty/sprawdzone.json`: które teksty oznaczono jako sprawdzone
  (poza gitem); przed zaznaczeniem albo odznaczeniem całego ekranu kopia idzie
  do `tools/teksty/kopie/sprawdzone_<data>.json`. „Ukryj zrobione” ukrywa sprawdzone teksty, rozpatrzone odpowiedzi Claude i całe
  sprawdzone ekrany.

Serwer odrzuca tekst, w którym brakuje zmiennej (`{count}`, `{name}`…)
albo pojawiła się nieznana, oraz tekst zmieniony w pliku przez kogoś innego
od otwarcia strony.

Fabuła (`prologue`, `chapter_N`, `story_*`, `welcomeLine_N`) to skrypt: jedna
linia = jedna kwestia, `kto (didaskalia): tekst`, gdzie kto to `grandpa`,
`grandma`, `chronos` albo `*` (opis sceny). Makiety pokazują ją dymkami jak
w grze; linia z nieznaną postacią ma czerwoną ramkę.

Serwer odrzuca tekst, w którym brakuje zmiennej (`{count}`, `{name}`…)
albo pojawiła się nieznana, oraz tekst zmieniony w pliku przez kogoś innego
od otwarcia strony.

## Pliki

- `serwer.py`: serwer HTTP, czyta `app_pl.arb`, zapisuje `poprawki.json`.
- `core.js`: renderowanie tekstów (ICU, liczba mnoga), panel edycji,
  wyszukiwarka, „sprawdzone”.
- `ekrany.js`: definicje makiet. Nowy klucz w `app_pl.arb` bez makiety
  trafia sam do „Pozostałe teksty”; żeby miał własne miejsce, dopisz go
  w odpowiednim `screen(...)`.
- `style.css`, `index.html`.
