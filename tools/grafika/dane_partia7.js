// Partia 7 (docs/20): sceny fabuły, Flux 3, styl B, wzór postaci out/postacie/flux3_cast_v2.png (2.12.2026).
// Każda scena to pierwszy kadr rozmowy (bez puenty); rozdział 7 z Chronosem przy stole (decyzja 2.12).
// final/ = po post_grain.py (wspólna paleta, ziarno papieru, 1280×720).
window.PARTIA7 = {
  nr: 7, katalog: 'partia7', koszt: 1.68,
  opis: 'Osiem scen fabuły: prolog i rozdziały 1–7, opisy dopasowane do pierwszych kwestii dialogów. Druga wersja (2.12): najpierw dwa stałe wnętrza (kuchnia Babci i garaż Dziadka, pierwsze dwie karty), potem każda scena generowana z wnętrzem jako wzorem, więc pokoje wyglądają zawsze tak samo. W wersji końcowej lekkie przybliżenie na miejsce akcji, wspólna paleta i ziarno. Poprawki po przeglądzie: drzwi do garażu w kuchni z okienkiem pełnym zegarów, przy stole zawsze cztery krzesła, Dziadek nie wchodzi już w szafkę, Chronos trzyma filiżankę na spodku, kalendarz wisi na ścianie, Dziadek ziewa z rękami w górze, Babcia nalewa z dzbanka, zegar pokazuje piątą. Starsze wersje: out/partia7/bez_tla, v2, v2b.',
  pozycje: [...[
    ['prolog', 'Prolog: Siedem minut', 'Kuchnia o piątej, cztery filiżanki, puste krzesło. Babcia podaje graczowi stoper („Zmierz mu czas, dziecko”).'],
    ['rozdzial1', 'Rozdział 1: Wezwany', 'Garaż, ołtarz, sernik jako ofiara. Chronos właśnie się pojawił („Kto mnie wzywa?”), Dziadek pokazuje zegarek i tłumaczy, że codziennie się spóźnia.'],
    ['rozdzial2', 'Rozdział 2: Oszczędności', 'Chronos ogląda filiżankę („Dla kogo ta czwarta filiżanka?”), Dziadek przy otwartej skarbonce zmienia temat.'],
    ['rozdzial3', 'Rozdział 3: Czternasty maja', 'Dziadek z długim rachunkiem za zegary, Chronos patrzy na kalendarz z serduszkiem.'],
    ['rozdzial4', 'Rozdział 4: Do świtu', 'Świt w garażu, Dziadek ziewa po nocy ćwiczeń, Chronos z uniesioną brwią („Na wyczucie. Nieźle.”).'],
    ['rozdzial5', 'Rozdział 5: Za drzwiami', 'Babcia mówi do drzwi garażu („Wiem, że tam jesteś”), spod drzwi złote światło, sernik pokrojony na cztery, Dziadek zagląda zdziwiony.'],
    ['rozdzial6', 'Rozdział 6: Pięć sekund', 'Chronos opowiada, nad nimi wspomnienie: chłopak z kwiatami biegnie, czas stoi. Twarzy nie widać.'],
    ['rozdzial7', 'Rozdział 7: Punkt piąta', 'Kuchnia o piątej, Chronos niezręcznie przy stole, Babcia nalewa do czwartej filiżanki, Dziadek dumny, na czas.'],
  ].map(([k, tytul, opis], i) => ({id: 'p7' + i, nr: '7.' + i, tytul, org: 'final/' + k, org2: 'p7_' + k, koszt: .048, cut: [], dobre: opis})),
  ...[['tlo_kuchnia2', 'Wnętrze: kuchnia Babci', 'Puste, stałe tło do prologu i rozdziałów 5 i 7: okrągły stół, cztery krzesła, zegar bez cyfr, po prawej drzwi do garażu z okienkiem pełnym zegarów i zębatką.'], ['tlo_garaz', 'Wnętrze: garaż Dziadka', 'Puste, stałe tło do rozdziałów 1–4 i 6: warsztat, półki z zegarami, okno, stolik po prawej (ołtarz w rozdziale 1), drzwi do domu.']]
    .map(([k, tytul, opis], i) => ({id: 'p7t' + i, nr: 'tło', tytul, org: k, koszt: .048, cut: [], dobre: opis}))].sort((a, b) => (a.nr === 'tło' ? -1 : 0) - (b.nr === 'tło' ? -1 : 0)),
};
