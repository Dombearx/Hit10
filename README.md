# Hit5

Mobilna gra idle/clicker: dotknij ekranu, gdy stoper pokaże **równo 5.00 s**.
Za trafienia zbierasz Tiki, kupujesz umiejętności i coraz dokładniejsze
zegary, od dziadka z zegarkiem po maszynę czasu, które grają za ciebie.

Flutter + Flame, Android (Google Play), PL + EN, bez backendu.

## Dokumentacja

Na jej podstawie powstaje implementacja. Zmiany w grze zaczynają się od zmian
w tych plikach.

| Plik | Treść |
|---|---|
| [01-wizja.md](docs/01-wizja.md) | o czym jest gra, filary, zakres, monetyzacja, kierunek graficzny |
| [02-rozgrywka.md](docs/02-rozgrywka.md) | wszystkie zasady: runda, progi, combo, umiejętności, generatory, Złota Sekunda, tryby, osiągnięcia, prestiż, offline |
| [03-ekonomia.md](docs/03-ekonomia.md) | wzory, cele tempa rozgrywki, wyniki symulacji, zasady strojenia |
| [04-ekrany-i-oprawa.md](docs/04-ekrany-i-oprawa.md) | układ ekranów, efekty, styl, paleta, dźwięk, format liczb |
| [05-technika.md](docs/05-technika.md) | stos, architektura, pomiar czasu dotknięcia, zapis, wydajność, reklamy |
| [06-testy-i-akceptacja.md](docs/06-testy-i-akceptacja.md) | testy automatyczne i ręczne, kryteria zaliczenia |
| [07-plan.md](docs/07-plan.md) | etapy M0–M6 z listą zadań, sprawy po twojej stronie, otwarte decyzje |
| [11-po-premierze.md](docs/11-po-premierze.md) | porównanie z innymi grami idle, braki i pomysły na po premierze, co mierzyć w pierwszym tygodniu |
| [12-pozna-gra.md](docs/12-pozna-gra.md) | późna gra: jak to robią inne gry; Sprężyny (poziomy zegarów) i tarcze — zrobione; wyzwania paradoksu — propozycja |
| [13-petla-gry.md](docs/13-petla-gry.md) | gra po końcu treści: symulacje, porównanie z innymi grami, skąd wzięły się Pętla czasu i mistrzostwo zegarów (zrobione; zasady w 02 §15–§16) |
| [14-wyzwania.md](docs/14-wyzwania.md) | wyzwania dzienne i tygodniowe: pula pomysłów, wybrany zestaw, symulacja trudności (zrobione; zasady w 02 §18) |
| [16-fabula.md](docs/16-fabula.md) | fabuła: przesłanka, głosy postaci, zasady pisania, gdzie i kiedy pojawia się historia, format scen w tłumaczeniach |
| [17-tarcze.md](docs/17-tarcze.md) | tarcze zegara: kiedy i za co, porównanie z innymi grami, symulacje 7 graczy z pętlami (propozycja) |
| [18-cechy-zegarow.md](docs/18-cechy-zegarow.md) | cechy zegarów za tytuły mistrzowskie: symulacje ok. 40 cech, budżet, wybrany zestaw i jego wpływ na pętle (propozycja) |
| [19-grafika-decyzje.md](docs/19-grafika-decyzje.md) | grafika: styl, decyzje, które skiny do których tarcz |
| [20-grafika-plan.md](docs/20-grafika-plan.md) | grafika: plan partii i dziennik kosztów generowania |
| [21-grafika-przekazanie.md](docs/21-grafika-przekazanie.md) | grafika: stan prac, narzędzia przeglądu, przeniesienie do gry |
| [22-skiny-dobre-praktyki.md](docs/22-skiny-dobre-praktyki.md) | dobre praktyki tworzenia skinów i scen (z iteracji 1–2.12.2026) |
| [23-event-swiateczny.md](docs/23-event-swiateczny.md) | event świąteczny „Wigilia u Babci”: daty, 12 potraw jako zadania, nagrody, most do Sylwestra (propozycja; 5 wariantów rundy z symulacją wykonalności w `app/lib/model/event_rounds.dart`; szkice i grywalny prototyp w `docs/wizualizacje/`) |

[`design/`](design/README.md) to symulator balansu użyty do ustalenia liczb w 03.
