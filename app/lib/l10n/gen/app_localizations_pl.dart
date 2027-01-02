// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Hit5';

  @override
  String get tagline => 'Dotknij dokładnie w 5.00';

  @override
  String get tikiLabel => 'Tiki';

  @override
  String get tierPerfect => 'PERFEKT!';

  @override
  String get tierGreat => 'ŚWIETNIE!';

  @override
  String get tierGood => 'DOBRZE';

  @override
  String get missEarly => 'ZA WCZEŚNIE';

  @override
  String get missLate => 'ZA PÓŹNO';

  @override
  String get missClose => 'BLISKO!';

  @override
  String get arenaLabel => 'Stoper. Zatrzymaj go dokładnie na 5.00.';

  @override
  String get tapToStart => 'Dotknij, aby zacząć';

  @override
  String get pause => 'Pauza';

  @override
  String get resume => 'Graj';

  @override
  String get decimalSeparator => ',';

  @override
  String get gen_grandpa => 'Dziadek z zegarkiem';

  @override
  String get gen_grandpa_desc =>
      'Dziadek: „Zegarek po ojcu. Też się spóźniał.”\nBabcia: „To rodzinne.”';

  @override
  String get gen_grandma => 'Babcia z minutnikiem';

  @override
  String get gen_grandma_desc =>
      'Babcia: „Gdy dzwoni, ciasto jest gotowe.”\nDziadek: „A gdy ja przychodzę — już zjedzone.”';

  @override
  String get gen_cuckoo => 'Kukułka';

  @override
  String get gen_cuckoo_desc =>
      'Dziadek: „Kuka równo co pięć sekund.”\nBabcia: „Kukała. Zanim ją naprawiłeś.”';

  @override
  String get gen_metronome => 'Metronom';

  @override
  String get gen_metronome_desc =>
      'Dziadek: „Tańczyliśmy przy nim na weselu.”\nBabcia: „Ja tańczyłam. Ty liczyłeś.”';

  @override
  String get gen_watchmaker => 'Zegarmistrz';

  @override
  String get gen_watchmaker_desc =>
      'Dziadek: „Pan Henio. Naprawi każdy zegarek.”\nBabcia: „Twój oddaje bez słowa.”';

  @override
  String get gen_sprintJudge => 'Sędzia sprintu';

  @override
  String get gen_sprintJudge_desc =>
      'Dziadek: „Wie, co to setna sekundy.”\nBabcia: „A ty wiesz, co to piąta po południu?”';

  @override
  String get gen_stationClock => 'Zegar dworcowy';

  @override
  String get gen_stationClock_desc =>
      'Dziadek: „Spóźnia się, ale zawsze przyjeżdża.”\nBabcia: „Ty też. Dlatego go lubisz.”';

  @override
  String get gen_quartz => 'Zegar kwarcowy';

  @override
  String get gen_quartz_desc =>
      'Dziadek: „32 768 drgań na sekundę.”\nBabcia: „A ty drgniesz, dopiero jak zawołam na obiad.”';

  @override
  String get gen_atomic => 'Zegar atomowy';

  @override
  String get gen_atomic_desc =>
      'Dziadek: „Myli się o sekundę na sto milionów lat. Teraz zdążę.”\nBabcia: „Mówiłeś to przy kukułce.”';

  @override
  String get gen_gps => 'Satelita GPS';

  @override
  String get gen_gps_desc =>
      'Dziadek: „Wie, gdzie jestem, co do metra.”\nBabcia: „Ja też. W garażu.”';

  @override
  String get gen_pulsar => 'Pulsar';

  @override
  String get gen_pulsar_desc =>
      'Dziadek: „Kupiłem gwiazdę.”\nBabcia: „A na kwiaty cię nie stać.”';

  @override
  String get gen_timeMachine => 'Maszyna czasu';

  @override
  String get gen_timeMachine_desc =>
      'Dziadek: „Spóźnię się, to cofnę czas i zdążę.”\nBabcia: „Czyli spóźnisz się dwa razy.”';

  @override
  String get gen_schrodinger => 'Kot Schrödingera';

  @override
  String get gen_schrodinger_desc =>
      'Dziadek: „Dopóki nie otworzysz pudełka, jestem i spóźniony, i na czas.”\nBabcia: „Otwieram. Spóźniony.”';

  @override
  String get gen_chronos => 'Chronos';

  @override
  String get gen_chronos_desc =>
      'Dziadek: „Sam Czas. Teraz na pewno zdążę.”\nBabcia: „Mówiłeś to przy każdym zegarze.”';

  @override
  String get syn_grandparents => 'Dziadkowie na randce';

  @override
  String get syn_birdRhythm => 'Ptasi rytm';

  @override
  String get syn_craftsmanship => 'Rzemiosło i kwarc';

  @override
  String get syn_photoFinish => 'Fotokomórka';

  @override
  String get syn_cosmicBeat => 'Kosmiczny rytm';

  @override
  String get syn_delayedTrain => 'Pociąg z przyszłości';

  @override
  String perSecond(String value) {
    return '$value/s';
  }

  @override
  String get tabClocks => 'Zegary';

  @override
  String get tabSkills => 'Umiejętności';

  @override
  String get buyAmountMax => 'MAX';

  @override
  String ownedCount(int count) {
    return '×$count';
  }

  @override
  String unitRate(String value) {
    return '$value/s każdy';
  }

  @override
  String get lockedName => '???';

  @override
  String get lockedHint => 'Kup poprzedni zegar, aby odkryć';

  @override
  String get lockedKeyHint =>
      'Zamknięty — klucz znajdziesz wśród perków paradoksu';

  @override
  String get upgradesTitle => 'Ulepszenia';

  @override
  String upgradeRequires(int count) {
    return 'Wymaga $count sztuk';
  }

  @override
  String get buy => 'Kup';

  @override
  String cost(String value) {
    return 'Cena: $value';
  }

  @override
  String get offlineTitle => 'Gdy cię nie było…';

  @override
  String offlineBody(String duration) {
    return 'Twoje zegary tykały przez $duration.';
  }

  @override
  String offlineCapped(String duration) {
    return '(limit pracy zegarów: $duration)';
  }

  @override
  String get collect => 'Odbierz';

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationH(int hours) {
    return '$hours h';
  }

  @override
  String durationM(int minutes) {
    return '$minutes min';
  }

  @override
  String get saveCorrupt =>
      'Nie udało się odczytać zapisu, więc gra zaczęła się od nowa.';

  @override
  String get comingSoon => 'Wkrótce';

  @override
  String get skill_power => 'Siła trafienia';

  @override
  String get skill_power_desc => 'Więcej Tików za każde trafienie.';

  @override
  String get skill_power_label => 'Tiki za PERFEKT';

  @override
  String get skill_fastForward => 'Start później';

  @override
  String get skill_fastForward_desc =>
      'Stoper rusza od wyższej wartości, więc runda jest krótsza.';

  @override
  String get skill_fastForward_label => 'Stoper startuje od';

  @override
  String get skill_ticking => 'Tykanie';

  @override
  String get skill_ticking_desc => 'Tykanie w ostatniej sekundzie przed celem.';

  @override
  String get skill_ticking_label => 'Tykanie';

  @override
  String get skill_wideEye => 'Sokole oko';

  @override
  String get skill_wideEye_desc =>
      'Szersze okna ŚWIETNIE i DOBRZE. Twoje i zegarów.';

  @override
  String get skill_wideEye_label => 'ŚWIETNIE / DOBRZE';

  @override
  String get skill_combo => 'Combo';

  @override
  String get skill_combo_desc => 'Wyższy limit mnożnika.';

  @override
  String get skill_combo_label => 'Mnożnik do';

  @override
  String get skill_magnet => 'Magnes';

  @override
  String get skill_magnet_desc => 'Szersze okno PERFEKT. Twoje i zegarów.';

  @override
  String get skill_magnet_label => 'Okno PERFEKT';

  @override
  String get skill_echo => 'Echo';

  @override
  String get skill_echo_desc =>
      'Trafienia dają dodatkowe Tiki zależne od mocy zegarów.';

  @override
  String get skill_echo_label => 'PERFEKT dokłada pracy zegarów';

  @override
  String get skill_bulletTime => 'Zimna krew';

  @override
  String get skill_bulletTime_desc =>
      'Szersze wszystkie twoje okna. Nie działa na zegary.';

  @override
  String get skill_bulletTime_label => 'Twoje okno DOBRZE';

  @override
  String get skill_luck => 'Szczęście';

  @override
  String get skill_luck_desc => 'Część trafień wpada o próg wyżej.';

  @override
  String get skill_luck_label => 'Trafienia o próg w górę';

  @override
  String get skill_shield => 'Tarcza';

  @override
  String get skill_shield_desc =>
      'Pudło zużywa ładunek zamiast zerować mnożnik.';

  @override
  String get skill_shield_label => 'Ładunki';

  @override
  String get skill_goldenTouch => 'Złoty dotyk';

  @override
  String get skill_goldenTouch_desc =>
      'Złoty zegarek przylatuje częściej, a Złota Sekunda daje większe nagrody.';

  @override
  String get skill_goldenTouch_label => 'Złoty zegarek co';

  @override
  String skillLevel(int level, int max) {
    return 'Poziom $level/$max';
  }

  @override
  String skillEffect(String label, String now, String next) {
    return '$label: $now → $next';
  }

  @override
  String skillEffectMax(String label, String now) {
    return '$label: $now';
  }

  @override
  String get skillMaxed => 'MAX';

  @override
  String skillKeptInfo(String kept, String share) {
    return 'Po paradoksie zostaje $kept poz. (Pamięć mięśniowa: $share% poziomów).';
  }

  @override
  String get skillKeptNone => 'Po paradoksie umiejętności wracają do zera.';

  @override
  String prestigeHabitTitle(String used, String slots) {
    return 'Nawyk $used/$slots';
  }

  @override
  String get skillKeptHabit =>
      'W slocie Nawyku: po paradoksie zostają wszystkie poziomy.';

  @override
  String get skillHabitRemove => 'Wyjmij z Nawyku';

  @override
  String skillHabitAdd(String used, String slots) {
    return 'Zachowaj w całości (Nawyk $used/$slots)';
  }

  @override
  String skillHabitMove(String skill) {
    return 'Zachowaj w całości zamiast: $skill';
  }

  @override
  String inHundred(String n) {
    return '$n%';
  }

  @override
  String skillLockedHint(String price) {
    return 'Odkryjesz przy $price Tikach';
  }

  @override
  String get on => 'wł.';

  @override
  String get off => 'wył.';

  @override
  String get goldenRound => 'ZŁOTA RUNDA!';

  @override
  String get goldenEscaped => 'Uciekła!';

  @override
  String goldenFrenzy(String mult) {
    return 'SZAŁ ×$mult!';
  }

  @override
  String goldenLucky(String amount) {
    return 'FART! +$amount';
  }

  @override
  String goldenHotHand(String mult) {
    return 'GORĄCA RĘKA ×$mult!';
  }

  @override
  String chipFrenzy(String mult) {
    return 'Szał ×$mult';
  }

  @override
  String chipHotHand(String mult) {
    return 'Gorąca ręka ×$mult';
  }

  @override
  String get chipLastRound => 'ostatnia runda';

  @override
  String get justInTime => 'NA STYK!';

  @override
  String get comboLabel => 'COMBO';

  @override
  String get streakTitle => 'SERIA';

  @override
  String streakLabel(int count, int target) {
    return 'seria $count/$target';
  }

  @override
  String get luckyBump => 'FART!';

  @override
  String get shieldSaved => 'TARCZA!';

  @override
  String ach_earned(String amount) {
    return 'Zarobione: $amount';
  }

  @override
  String ach_earned_desc(String amount) {
    return 'Zarób łącznie $amount Tików';
  }

  @override
  String ach_owned(String generator, String count) {
    return '$generator ×$count';
  }

  @override
  String ach_owned_desc(String generator, String count) {
    return 'Zbierz $count × $generator';
  }

  @override
  String ach_perfects(String count) {
    return 'Perfekcjonista $count';
  }

  @override
  String ach_perfects_desc(String count) {
    return 'Traf PERFEKT $count razy';
  }

  @override
  String ach_perfectStreak(String count) {
    return 'Bez skazy $count';
  }

  @override
  String ach_perfectStreak_desc(String count) {
    return '$count PERFEKTY z rzędu';
  }

  @override
  String ach_combo(String count) {
    return 'Combo $count';
  }

  @override
  String ach_combo_desc(String count) {
    return 'Dojdź do mnożnika $count';
  }

  @override
  String ach_golden(String count) {
    return 'Łowca złota $count';
  }

  @override
  String ach_golden_desc(String count) {
    return 'Złap $count złotych zegarków';
  }

  @override
  String ach_prestige(String count) {
    return 'Podróżnik w czasie $count';
  }

  @override
  String ach_prestige_desc(String count) {
    return 'Cofnij czas $count razy';
  }

  @override
  String get ach_mode_blind => 'Na ślepo';

  @override
  String get ach_mode_blind_desc => 'PERFEKT w trybie na ślepo';

  @override
  String get ach_mode_fast => 'Czuję rytm';

  @override
  String get ach_mode_fast_desc =>
      'PERFEKT na ślepo przy mnożniku ×1,5 lub wyższym';

  @override
  String get ach_mode_both => 'Metronom w głowie';

  @override
  String get ach_mode_both_desc => 'PERFEKT na ślepo przy pełnym mnożniku';

  @override
  String get ach_hidden_impatient => 'Niecierpliwy';

  @override
  String get ach_hidden_impatient_desc => '100 razy ZA WCZEŚNIE';

  @override
  String get ach_hidden_nap => 'Drzemka';

  @override
  String get ach_hidden_nap_desc => 'Odłóż telefon, aż stoper sam się zatrzyma';

  @override
  String get ach_hidden_almost => 'Prawie';

  @override
  String get ach_hidden_almost_desc => '4.99, a potem 5.01';

  @override
  String get ach_hidden_punctual => 'Punktualny';

  @override
  String get ach_hidden_punctual_desc => 'PERFEKT o 5:00 albo 17:00';

  @override
  String get ach_hidden_tenth => 'Piątka';

  @override
  String get ach_hidden_tenth_desc => '10 PERFEKTÓW 5. dnia miesiąca';

  @override
  String get ach_hidden_fullCollection => 'Pełna kolekcja';

  @override
  String get ach_hidden_fullCollection_desc =>
      'Wykup wszystkie umiejętności na max';

  @override
  String get ach_hidden_museum => 'Muzeum';

  @override
  String get ach_hidden_museum_desc => 'Choć jeden z każdego zegara naraz';

  @override
  String get ach_hidden_boiledEgg => 'Jajko na miękko';

  @override
  String get ach_hidden_boiledEgg_desc => '74 babcie';

  @override
  String ach_exact(String count) {
    return 'Co do setnej $count';
  }

  @override
  String ach_exact_desc(String count) {
    return 'Zatrzymaj stoper równo na 5.00 $count razy';
  }

  @override
  String ach_rounds(String count) {
    return 'Wytrwały $count';
  }

  @override
  String ach_rounds_desc(String count) {
    return 'Zagraj $count rund';
  }

  @override
  String ach_income(String count) {
    return 'Fabryka czasu $count/s';
  }

  @override
  String ach_income_desc(String count) {
    return 'Zegary zarabiają $count Tików na sekundę (bez Szału i Turbo)';
  }

  @override
  String ach_clocks(String count) {
    return 'Zegarmistrz $count';
  }

  @override
  String ach_clocks_desc(String count) {
    return 'Zbierz łącznie $count zegarów';
  }

  @override
  String ach_skillLevels(String count) {
    return 'Wprawa $count';
  }

  @override
  String ach_skillLevels_desc(String count) {
    return 'Zbierz łącznie $count poziomów umiejętności';
  }

  @override
  String ach_blindPerfects(String count) {
    return 'Nietoperz $count';
  }

  @override
  String ach_blindPerfects_desc(String count) {
    return 'Traf $count PERFEKTÓW na ślepo';
  }

  @override
  String ach_playHours(String count) {
    return 'Stały bywalec $count h';
  }

  @override
  String ach_playHours_desc(String count) {
    return 'Graj łącznie $count h';
  }

  @override
  String ach_achievements(String count) {
    return 'Kolekcjoner $count';
  }

  @override
  String ach_achievements_desc(String count) {
    return 'Zdobądź $count osiągnięć';
  }

  @override
  String ach_daily(String count) {
    return 'Codzienny rytuał $count';
  }

  @override
  String ach_daily_desc(String count) {
    return 'Odbierz dzienną premię $count razy';
  }

  @override
  String ach_shield(String count) {
    return 'Pancerny $count';
  }

  @override
  String ach_shield_desc(String count) {
    return 'Tarcza obroniła mnożnik $count razy';
  }

  @override
  String get ach_feat_goldenFast => 'Refleks';

  @override
  String get ach_feat_goldenFast_desc =>
      'Złap złoty zegarek w ciągu sekundy od jego pojawienia się';

  @override
  String get ach_feat_goldenFrenzy => 'Złoto do złota';

  @override
  String get ach_feat_goldenFrenzy_desc => 'Złap złoty zegarek w trakcie Szału';

  @override
  String get ach_feat_dailyWeek => 'Pełny tydzień';

  @override
  String get ach_feat_dailyWeek_desc => 'Odbierz 7. dzień dziennej premii';

  @override
  String get ach_feat_offlineFull => 'Sen zimowy';

  @override
  String get ach_feat_offlineFull_desc =>
      'Wróć po przerwie dłuższej niż limit offline';

  @override
  String get ach_feat_bothClocks => 'Obie ręce';

  @override
  String get ach_feat_bothClocks_desc =>
      'PERFEKT na jednym zegarze zaraz po PERFEKCIE na drugim';

  @override
  String get ach_feat_allPerks => 'Władca czasu';

  @override
  String get ach_feat_allPerks_desc => 'Kup wszystkie perki';

  @override
  String get ach_feat_story => 'Punkt piąta';

  @override
  String get ach_feat_story_desc => 'Ukończ 7 pętli czasu';

  @override
  String get ach_feat_allRules => 'Wszystko naraz';

  @override
  String get ach_feat_allRules_desc =>
      'Ukończ pętlę czasu ze wszystkimi zasadami naraz';

  @override
  String get ach_feat_noHands => 'Bez rąk';

  @override
  String get ach_feat_noHands_desc =>
      'Zarób 1M Tików w jednym przejściu, trafiając najwyżej 15 razy';

  @override
  String get ach_hidden_midnight => 'Kopciuszek';

  @override
  String get ach_hidden_midnight_desc => 'PERFEKT o północy';

  @override
  String get ach_hidden_stubborn => 'Uparty';

  @override
  String get ach_hidden_stubborn_desc => '1000 pudeł';

  @override
  String get ach_hidden_atomic => 'Zegar atomowy';

  @override
  String get ach_hidden_atomic_desc =>
      'Połowa z ostatnich 100 trafień w granicach 15 ms od 5.00';

  @override
  String get perk_headStart => 'Szybki start';

  @override
  String get perk_headStart_desc =>
      'Po każdym paradoksie zaczynasz z 10 Dziadkami i 1K Tików';

  @override
  String get perk_muscleMemory1 => 'Pamięć mięśniowa I';

  @override
  String get perk_muscleMemory1_desc =>
      'Po paradoksie każda umiejętność zachowuje 50% poziomów';

  @override
  String get perk_muscleMemory2 => 'Pamięć mięśniowa II';

  @override
  String get perk_muscleMemory2_desc =>
      'Każda umiejętność zachowuje 65% poziomów';

  @override
  String get perk_muscleMemory3 => 'Pamięć mięśniowa III';

  @override
  String get perk_muscleMemory3_desc =>
      'Każda umiejętność zachowuje 80% poziomów';

  @override
  String get perk_habit1 => 'Nawyk I';

  @override
  String get perk_habit1_desc =>
      'Wybrana umiejętność zachowuje po paradoksie wszystkie poziomy';

  @override
  String get perk_habit2 => 'Nawyk II';

  @override
  String get perk_habit2_desc =>
      'Druga wybrana umiejętność też zachowuje wszystkie poziomy';

  @override
  String get perk_longNap1 => 'Długa drzemka I';

  @override
  String get perk_longNap1_desc => 'Limit offline 12 h';

  @override
  String get perk_longNap2 => 'Długa drzemka II';

  @override
  String get perk_longNap2_desc => 'Limit offline 24 h';

  @override
  String get perk_deepSleep1 => 'Głęboki sen I';

  @override
  String get perk_deepSleep1_desc => 'Offline 75% wydajności';

  @override
  String get perk_deepSleep2 => 'Głęboki sen II';

  @override
  String get perk_deepSleep2_desc => 'Offline 100% wydajności';

  @override
  String get perk_goldRush => 'Gorączka złota';

  @override
  String get perk_goldRush_desc => 'Złoty zegarek przylatuje o 15% częściej';

  @override
  String get perk_shieldRecharge => 'Szybka Tarcza';

  @override
  String get perk_shieldRecharge_desc =>
      'Ładunek Tarczy co 7 trafień zamiast co 10';

  @override
  String get perk_comboFloor => 'Twarde lądowanie';

  @override
  String get perk_comboFloor_desc => 'Pudło zrzuca mnożnik do ×1,25, nie do ×1';

  @override
  String get perk_autoBuyer => 'Automatyczny kupiec';

  @override
  String get perk_autoBuyer_desc =>
      'Przełącznik: kupuje wskazany zegar do najbliższego progu';

  @override
  String get perk_daredevil => 'Śmiałek';

  @override
  String get perk_daredevil_desc => 'Tryb Na ślepo daje ×4 zamiast ×3';

  @override
  String get perk_unlockSchrodinger => 'Pudełko z kotem';

  @override
  String get perk_unlockSchrodinger_desc => 'Odblokowuje Kota Schrödingera';

  @override
  String get perk_secondClock => 'Drugi zegar';

  @override
  String get perk_secondClock_desc => 'Graj na dwóch stoperach naraz';

  @override
  String get perk_unlockChronos => 'Ołtarz Chronosa';

  @override
  String get perk_unlockChronos_desc => 'Odblokowuje Chronosa';

  @override
  String get achievementsTitle => 'Osiągnięcia';

  @override
  String achievementsSummary(int count, int total, String percent) {
    return '$count/$total · +$percent% dochodu';
  }

  @override
  String achievementsUnlocked(int count) {
    return '$count nowych osiągnięć!';
  }

  @override
  String get achievementUnlocked => 'Zdobyte';

  @override
  String get hiddenAchievement => 'Ukryte osiągnięcie';

  @override
  String get undiscoveredAchievement =>
      'Odkryj kolejne zegary, a zobaczysz to osiągnięcie';

  @override
  String get statsTitle => 'Statystyki';

  @override
  String get statEarnedRun => 'Zarobione od ostatniego paradoksu';

  @override
  String get statEarnedTotal => 'Zarobione łącznie';

  @override
  String get statRounds => 'Rundy';

  @override
  String get statAccidental => 'Pominięte przypadkowe dotknięcia';

  @override
  String get statTiers => 'Trafienia';

  @override
  String get statBestStreak => 'Najlepsza seria PERFEKT';

  @override
  String get statBestCombo => 'Najwyższy mnożnik';

  @override
  String get statGolden => 'Złapane złote zegarki';

  @override
  String get statPlayTime => 'Czas gry';

  @override
  String get statPrestiges => 'Paradoksy';

  @override
  String get statChronons => 'Chronony';

  @override
  String get prestigeTitle => 'Paradoks czasowy';

  @override
  String prestigeGainMult(String from, String to) {
    return 'Dochód $from → $to';
  }

  @override
  String prestigeGain(int count) {
    return 'Cofnij czas teraz: +$count Chrononów';
  }

  @override
  String prestigeNext(String amount) {
    return 'Jeszcze $amount Tików do następnego Chrononu';
  }

  @override
  String get prestigeButton => 'Cofnij czas';

  @override
  String prestigePendingTitle(int count) {
    return 'Czas cofnięty: +$count ✦';
  }

  @override
  String get prestigePendingBody => 'Wydaj teraz Okruchy na perki.';

  @override
  String get chrononsLabel => 'Chronony';

  @override
  String get shardsLabel => 'Okruchy czasu';

  @override
  String prestigeIncome(String mult) {
    return 'dochód $mult';
  }

  @override
  String get prestigeHabitHint =>
      'Wybrane umiejętności zachowają wszystkie poziomy.';

  @override
  String get habitForgotTitle => 'Wolny slot Nawyku';

  @override
  String get habitForgotBody =>
      'Wybrana umiejętność zachowa wszystkie poziomy. Bez wyboru stracisz:';

  @override
  String get habitForgotPick => 'Wybiorę';

  @override
  String get habitForgotStart => 'Zacznij bez wyboru';

  @override
  String get perkUndo => 'Cofnij';

  @override
  String get perkUndoHint =>
      'Pomyłka? Świeżo kupiony perk cofniesz tylko do zamknięcia tego ekranu.';

  @override
  String achievementBonus(String percent) {
    return '+$percent% dochodu na stałe';
  }

  @override
  String get adOfferGoldenCloudy => 'Pochmurny dzień: nagrody są dużo słabsze.';

  @override
  String get prestigeStartRun => 'Zacznij nową grę';

  @override
  String get prestigeConfirm1 =>
      'Stracisz zegary, umiejętności i Tiki. Chronony, Okruchy ✦, perki i osiągnięcia zostają. Zanim ruszy nowa gra, wydasz Okruchy na perki. Dalej?';

  @override
  String get prestigeConfirm2 => 'Na pewno? Czas zostanie cofnięty.';

  @override
  String get perksTitle => 'Perki';

  @override
  String perkRequires(String name) {
    return 'Wymaga: $name';
  }

  @override
  String get perkOwned => 'Masz';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String get cancel => 'Anuluj';

  @override
  String get ok => 'OK';

  @override
  String get skip => 'Pomiń';

  @override
  String modeBlind(int mult) {
    return 'Na ślepo ×$mult';
  }

  @override
  String get modeNextRound => 'od następnej rundy';

  @override
  String get modeSecond => 'Drugi zegar';

  @override
  String get modeAuto => 'Auto-kupiec';

  @override
  String autoBuying(String owned, String until) {
    return '$owned/$until';
  }

  @override
  String autoDone(String until) {
    return '✓ $until · wybierz';
  }

  @override
  String autoSheetHint(String seconds) {
    return 'Kupuje wskazany zegar, co $seconds s, aż do jego najbliższego progu. Zegar, który ma już wszystkie bonusy, kupuje bez końca.';
  }

  @override
  String autoContinue(String clock, String until) {
    return 'Następny: $clock → $until';
  }

  @override
  String get autoOff => 'Wyłącz';

  @override
  String get adTurbo => 'Turbo ×2';

  @override
  String adTurboLeft(String time) {
    return '×2 · $time';
  }

  @override
  String get adGolden => 'Złota Sekunda';

  @override
  String adBag(int minutes) {
    return '+$minutes min';
  }

  @override
  String adRescue(String count) {
    return 'Mnożnik $count przepadł! ▶ Przywróć za reklamę';
  }

  @override
  String get adDouble => '▶ ×2 za reklamę';

  @override
  String get adUnavailable => 'Reklama niedostępna';

  @override
  String adCooldown(String time) {
    return 'za $time';
  }

  @override
  String get adFull => 'Pełne';

  @override
  String get tip_golden => 'Złap złoty zegarek — następna runda będzie złota!';

  @override
  String get tip_combo => 'PERFEKT i 5.00 podnoszą mnożnik!';

  @override
  String get tip_prestige =>
      'Możesz cofnąć czas! Zaczniesz od nowa, ale z Chrononami, które na stałe przyspieszają dochód. Za Okruchy ✦ kupisz perki, które zostają po każdym resecie.';

  @override
  String tip_milestone(String need) {
    return 'Jeszcze kilka sztuk: przy $need zegar daje ×2 Tików!';
  }

  @override
  String milestoneProgress(String owned, String next, String mult) {
    return '$owned/$next → ×$mult';
  }

  @override
  String get milestoneMax => 'Wszystkie bonusy zdobyte';

  @override
  String milestoneToast(String name) {
    return 'Nowy bonus · $name';
  }

  @override
  String milestoneTitle(String generator, String mult) {
    return '$generator ×$mult';
  }

  @override
  String get synergyToast => 'Synergia!';

  @override
  String get tutorialAim =>
      'Dotknij, gdy złoty okrąg zetknie się z tarczą — na 5.00!';

  @override
  String tutorialEarned(String cost) {
    return 'To twoje Tiki. Zbierz $cost na pierwszy zegar!';
  }

  @override
  String get tutorialBuy => 'Kup Dziadka — będzie zbierał Tiki dla ciebie!';

  @override
  String tutorialInfo(String rate, String offline) {
    return 'Dziadek zbiera $rate Tika na sekundę. Gdy gra jest wyłączona, daje $offline przychodu.';
  }

  @override
  String get tutorialEarnedReplay => 'To twoje Tiki. Wydajesz je na zegary.';

  @override
  String goalBonus(String name, String have, String need, String mult) {
    return 'Cel: $name $have/$need → ×$mult';
  }

  @override
  String goalNewClock(String name) {
    return 'Cel: nowy zegar — $name';
  }

  @override
  String goalUnlockClock(int n, String have, String need) {
    return 'Cel: odblokuj $n. zegar — $have/$need Okruchów';
  }

  @override
  String get goalNewLoopChapter => 'Cel: nowa pętla — kolejny rozdział Kroniki';

  @override
  String get goalNewLoop => 'Cel: nowa pętla';

  @override
  String get statMultTitle => 'Mnożniki dochodu';

  @override
  String statMultChronons(int count) {
    return 'Chronony ($count)';
  }

  @override
  String statMultAchievements(int count) {
    return 'Osiągnięcia ($count)';
  }

  @override
  String get statMultLevels => 'Mistrzostwo zegarów';

  @override
  String get statMultTurbo => 'Turbo';

  @override
  String get statMultTotal => 'Razem';

  @override
  String get tutorialGotIt => 'OK';

  @override
  String get tutorialAutoStart =>
      'Od teraz stoper startuje sam: po każdym wyniku od razu rusza kolejna runda.';

  @override
  String tip_springs(String time) {
    return 'Sprężyny! Nakręcają się same — jedna co $time. Wydaj je na mistrzostwo zegarów: wzmacnia zegar na zawsze.';
  }

  @override
  String get tip_loop =>
      'Nowa pętla: wszystko od zera, ale Sprężyny i mistrzostwa zegarów zostają.';

  @override
  String tip_loopRule(String rule) {
    return 'Nowa pętla: wszystko od zera, ale Sprężyny i mistrzostwa zegarów zostają. Zasada Chronosa: $rule.';
  }

  @override
  String get tip_skills => 'Umiejętności wzmacniają twoje trafienia.';

  @override
  String get tip_modes => 'Nowy tryb! Dotknij, żeby włączyć.';

  @override
  String skillBuyLevel(String level) {
    return 'Kup poz. $level';
  }

  @override
  String generatorEarnsEach(String value) {
    return '+$value/s za sztukę';
  }

  @override
  String get helpTitle => 'Jak grać';

  @override
  String get helpReplay => 'Pokaż samouczek od nowa';

  @override
  String get help_goal_t => 'Cel gry';

  @override
  String get help_goal =>
      'Dziadek wiecznie spóźnia się na podwieczorek u Babci i chce zdobyć zegar, który się nie myli: Chronosa, boga czasu — ostatni i najdroższy zegar w grze. Zdobądź go, a historia potoczy się dalej.';

  @override
  String get help_tiki_t => 'Tiki';

  @override
  String get help_tiki =>
      'Tiki to waluta gry. Na górze ekranu:\n• duża liczba — ile masz Tików\n• pod nią — ile przybywa na sekundę\n• „5.00 = +…” — ile da trafienie równo 5.00\nTiki wydajesz w sklepie na dole: na zegary i umiejętności.';

  @override
  String get help_clocks_t => 'Zegary';

  @override
  String get help_clocks =>
      'Zegary grają rundy za ciebie i generują Tiki — także gdy gra jest zamknięta, do limitu czasu.\n• Kupienie zegara odkrywa następny: droższy i mocniejszy.\n• Liczba na ikonie — ile ich masz.\n• Każda kolejna sztuka tego samego zegara kosztuje trochę więcej.\n• ×1, ×10, ×100, MAX — ile sztuk kupujesz naraz.';

  @override
  String get help_upgrades_t => 'Bonusy zegarów';

  @override
  String help_upgrades(String need) {
    return 'Pasek pod zegarem pokazuje, ile sztuk brakuje do progu, np. „20/40 → ×2”. Po osiągnięciu progu wszystkie zegary tego rodzaju zarabiają tyle razy więcej, na stałe.\nSynergia: po $need sztuk dwóch pasujących zegarów (np. Dziadka i Babci) wzmacnia oba.';
  }

  @override
  String get help_skills_t => 'Umiejętności';

  @override
  String get help_skills =>
      'Umiejętności wzmacniają twoje trafienia i zegary. Dotknij karty, by zobaczyć dokładny efekt.';

  @override
  String get help_combo_t => 'Mnożnik (combo)';

  @override
  String help_combo(String step, String cap, String shieldHits) {
    return 'Mnożnik przy napisie COMBO mnoży wszystkie twoje wypłaty. PERFEKT podnosi go o $step, a równe 5.00 od razu do maksimum ($cap). ŚWIETNIE i DOBRZE go nie ruszają, BLISKO i pudło zerują.\nTarcza (umiejętność) chroni mnożnik przed jednym pudłem. Zużyty ładunek wraca po $shieldHits trafieniach.';
  }

  @override
  String get help_golden_t => 'Złota Sekunda';

  @override
  String help_golden(
    String interval,
    String frenzyMult,
    String frenzyTime,
    String luckyTime,
    String hotTime,
    String hotMult,
  ) {
    return 'Średnio co $interval przez ekran przelatuje złoty zegarek. Złap go, a dostaniesz Złotą Sekundę: następna runda będzie złota.\nTrafienie w złotej rundzie daje losową nagrodę:\n• Szał (45%) — cały dochód $frenzyMult przez $frenzyTime\n• Fart (45%) — od razu Tiki za $luckyTime pracy zegarów\n• Gorąca ręka (10%) — przez $hotTime każde trafienie liczy się jak PERFEKT i daje $hotMult Tików\nOd oceny zależy czas Szału i Gorącej ręki oraz wielkość Fartu: PERFEKT 100%, ŚWIETNIE 60%, DOBRZE 30%, pudło nic.';
  }

  @override
  String get help_modes_t => 'Przełączniki';

  @override
  String help_modes(String blindMult) {
    return 'Przełączniki nad zegarem zmieniają zasady rundy. Każdy pojawia się dopiero po odblokowaniu:\n• Na ślepo — cyfry i pasek znikają pod koniec rundy; trafienia są warte $blindMult.\n• Drugi zegar — dwa stopery naraz.\n• Auto-kupiec — kupuje wskazany zegar do najbliższego progu, a gdy ma on już wszystkie bonusy — bez końca.';
  }

  @override
  String get help_season_t => 'Wydarzenia';

  @override
  String get help_season =>
      'W czasie wydarzeń złoty zegarek zmienia wygląd. Postęp wydarzenia widzisz w oknie wyzwań (tarcza ze strzałą u góry) — za ukończenie dostajesz na stałe jego motyw.';

  @override
  String get help_prestige_t => 'Paradoks czasowy';

  @override
  String get help_prestige =>
      'Gdy zarobisz dość Tików, wir u góry się zaświeci. Cofnięcie czasu zeruje Tiki, zegary i umiejętności. W zamian dostajesz:\n• Chronony — stały mnożnik całego dochodu; ich liczba rośnie z Tikami zarobionymi w danej pętli\n• Okruchy czasu — tyle samo, co Chrononów; płacisz nimi za perki';

  @override
  String get help_icons_t => 'Ikony u góry';

  @override
  String get menuTitle => 'Menu';

  @override
  String get bonusTitle => 'Bonusy';

  @override
  String get help_icons =>
      '• Puchar — osiągnięcia (każde: +1% dochodu)\n• Tarcza — wygląd stopera\n• Wir — paradoks czasowy\n• Menu ☰ — statystyki, pomoc i ustawienia\n• Telewizor (na arenie) — bonusy za reklamę\n• Spirala — Sprężyny';

  @override
  String notificationTitle(String amount) {
    return 'Twoje zegary uzbierały $amount Tików!';
  }

  @override
  String get notificationAsk => 'Dać znać, gdy zegary uzbierają limit?';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsSound => 'Efekty dźwiękowe';

  @override
  String get settingsMusic => 'Muzyka';

  @override
  String get settingsHaptics => 'Wibracje';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get settingsAnalytics => 'Wysyłaj statystyki gry';

  @override
  String get settingsAnalyticsHint =>
      'Statystyki rozgrywki i raporty o awariach pomagają nam dopracować grę. Bez konta, imienia i identyfikatora reklamowego.';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Systemowy';

  @override
  String get settingsNotation => 'Zapis liczb';

  @override
  String get notationShort => 'Skrócony (12,4M)';

  @override
  String get notationScientific => 'Naukowy (1,24e7)';

  @override
  String get settingsReduceMotion => 'Tryb spokojny';

  @override
  String get settingsReduceMotionHint =>
      'Mniej ruchu i migania, spokojniejszy Szał';

  @override
  String get settingsSave => 'Zapis gry';

  @override
  String get settingsExport => 'Eksportuj';

  @override
  String get settingsExportDone =>
      'Zapis skopiowany do schowka. Schowaj go gdzieś bezpiecznie.';

  @override
  String get settingsImport => 'Importuj';

  @override
  String get settingsImportHint => 'Wklej tutaj tekst zapisu';

  @override
  String get settingsImportConfirm => 'Nadpisać obecną grę tym zapisem?';

  @override
  String get settingsImportBad => 'To nie wygląda na zapis Hit5.';

  @override
  String get settingsReset => 'Zacznij od nowa';

  @override
  String get settingsResetConfirm1 =>
      'Na pewno? Stracisz wszystko: Tiki, zegary, Chronony, Okruchy, perki i osiągnięcia. Ustawienia zostaną.';

  @override
  String settingsResetConfirm2(String word) {
    return 'Wpisz $word, aby potwierdzić.';
  }

  @override
  String get resetWord => 'RESET';

  @override
  String get settingsCredits => 'Autorzy i licencje';

  @override
  String get creditsLegalese =>
      'Grafika: własna, wygenerowana modelami Qwen-Image (Apache 2.0), Nano Banana 2.1 (Google) i Flux 3 (Black Forest Labs).\nCzcionki: Paytone One i Nunito (SIL Open Font License 1.1).\nDźwięki i muzyka: własne, syntezowane w kodzie.';

  @override
  String get settingsOther => 'Inne';

  @override
  String get upg_grandpa_1 => 'Okulary do czytania';

  @override
  String get upg_grandpa_1_desc => 'Wreszcie widzi wskazówki.';

  @override
  String get upg_grandpa_2 => 'Nowa bateria';

  @override
  String get upg_grandpa_2_desc => 'Pierwsza od czasów kasety magnetofonowej.';

  @override
  String get upg_grandpa_3 => 'Kapcie antypoślizgowe';

  @override
  String get upg_grandpa_3_desc => 'Stabilne stopy, stabilny kciuk.';

  @override
  String get upg_grandpa_4 => 'Krzyżówka z hasłem „CZAS”';

  @override
  String get upg_grandpa_4_desc => 'Rozwiązana w równe 5,00 s.';

  @override
  String get upg_grandpa_5 => 'Sanatorium';

  @override
  String get upg_grandpa_5_desc => 'Wraca wypoczęty i dwa razy celniejszy.';

  @override
  String get upg_grandpa_6 => 'Wnuk informatyk';

  @override
  String get upg_grandpa_6_desc =>
      'Zsynchronizował mu zegarek z serwerem atomowym.';

  @override
  String get upg_grandpa_7 => 'Medal za punktualność';

  @override
  String get upg_grandpa_7_desc => 'Przypięty dumnie do kamizelki.';

  @override
  String get upg_grandpa_8 => 'Zegarek po pradziadku';

  @override
  String get upg_grandpa_8_desc => 'Tyka w rodzinie od trzech pokoleń.';

  @override
  String get upg_grandma_1 => 'Jajka od szczęśliwych kur';

  @override
  String get upg_grandma_1_desc => 'Szczęśliwe kury, szczęśliwe minutniki.';

  @override
  String get upg_grandma_2 => 'Fartuch w kropki';

  @override
  String get upg_grandma_2_desc => 'Aerodynamiczny.';

  @override
  String get upg_grandma_3 => 'Drugi minutnik';

  @override
  String get upg_grandma_3_desc => 'Jeden na jajka, drugi na rosół.';

  @override
  String get upg_grandma_4 => 'Koło gospodyń';

  @override
  String get upg_grandma_4_desc => 'Szkolenie z kuchennej precyzji.';

  @override
  String get upg_grandma_5 => 'Książka „Dania w 5 sekund”';

  @override
  String get upg_grandma_5_desc => 'Same szybkie przepisy.';

  @override
  String get upg_grandma_6 => 'Kuchenka indukcyjna';

  @override
  String get upg_grandma_6_desc => 'Za moich czasów takich nie było.';

  @override
  String get upg_grandma_7 => 'Wnuczka influencerka';

  @override
  String get upg_grandma_7_desc => 'Nagrywa każde idealne 5,00.';

  @override
  String get upg_grandma_8 => 'Złoty wałek';

  @override
  String get upg_grandma_8_desc => 'Legenda całego osiedla.';

  @override
  String get upg_cuckoo_1 => 'Kurs dykcji';

  @override
  String get upg_cuckoo_1_desc => 'Ku-ku. Wyraźnie i na czas.';

  @override
  String get upg_cuckoo_2 => 'Nowe sprężynki';

  @override
  String get upg_cuckoo_2_desc => 'Wyskakuje jak z procy.';

  @override
  String get upg_cuckoo_3 => 'Gniazdo z widokiem';

  @override
  String get upg_cuckoo_3_desc => 'Ale znacznie wyższy czynsz.';

  @override
  String get upg_cuckoo_4 => 'Chór kukułek';

  @override
  String get upg_cuckoo_4_desc => 'Kukają w kanonie.';

  @override
  String get upg_cuckoo_5 => 'Lekcje u szwajcarskiego mistrza';

  @override
  String get upg_cuckoo_5_desc => 'Precyzja prosto z Alp.';

  @override
  String get upg_cuckoo_6 => 'Ziarna espresso';

  @override
  String get upg_cuckoo_6_desc => 'Kuka szybciej, niż chce.';

  @override
  String get upg_cuckoo_7 => 'Własny agent';

  @override
  String get upg_cuckoo_7_desc => 'Podpisała kontrakt na trasę koncertową.';

  @override
  String get upg_cuckoo_8 => 'Oryginał ze Schwarzwaldu';

  @override
  String get upg_cuckoo_8_desc => 'Z certyfikatem i rodowodem.';

  @override
  String get upg_metronome_1 => 'Nowy obciążnik';

  @override
  String get upg_metronome_1_desc => 'Mniej się waha, więcej trafia.';

  @override
  String get upg_metronome_2 => 'Smar do wahadła';

  @override
  String get upg_metronome_2_desc => 'Cisza. Tylko tik-tak.';

  @override
  String get upg_metronome_3 => 'Takt na sześć ósmych';

  @override
  String get upg_metronome_3_desc => 'Dla odmiany.';

  @override
  String get upg_metronome_4 => 'Posada w filharmonii';

  @override
  String get upg_metronome_4_desc => 'Sto skrzypiec patrzy tylko na niego.';

  @override
  String get upg_metronome_5 => 'Tryb techno';

  @override
  String get upg_metronome_5_desc =>
      '140 uderzeń na minutę i ani jednego obok.';

  @override
  String get upg_metronome_6 => 'Cyfrowy bliźniak';

  @override
  String get upg_metronome_6_desc => 'Rodzinna rywalizacja.';

  @override
  String get upg_metronome_7 => 'Trasa z kwartetem jazzowym';

  @override
  String get upg_metronome_7_desc => 'Swinguje, ale się nie spóźnia.';

  @override
  String get upg_metronome_8 => 'Złote wahadło';

  @override
  String get upg_metronome_8_desc => 'Rytm doskonały.';

  @override
  String get upg_watchmaker_1 => 'Nowa lupa';

  @override
  String get upg_watchmaker_1_desc => 'Widzi każdą zębatkę.';

  @override
  String get upg_watchmaker_2 => 'Zestaw śrubokrętów';

  @override
  String get upg_watchmaker_2_desc => '48 rozmiarów, wszystkie mikro.';

  @override
  String get upg_watchmaker_3 => 'Czeladnik';

  @override
  String get upg_watchmaker_3_desc => 'Uczy się za twoje Tiki.';

  @override
  String get upg_watchmaker_4 => 'Warsztat przy oknie';

  @override
  String get upg_watchmaker_4_desc => 'Dzienne światło, dzienna precyzja.';

  @override
  String get upg_watchmaker_5 => 'Mechanizm szwajcarski';

  @override
  String get upg_watchmaker_5_desc => 'Przywieziony w walizce na kłódkę.';

  @override
  String get upg_watchmaker_6 => 'Tourbillon';

  @override
  String get upg_watchmaker_6_desc => 'Kręci się, żeby nigdy się nie mylić.';

  @override
  String get upg_watchmaker_7 => 'Cech zegarmistrzów';

  @override
  String get upg_watchmaker_7_desc => 'Tajemna wiedza przekazywana szeptem.';

  @override
  String get upg_watchmaker_8 => 'Nadmiarowa śrubka';

  @override
  String get upg_watchmaker_8_desc => 'Nikt nie wie, co robi. Ale działa.';

  @override
  String get upg_sprintJudge_1 => 'Nowy gwizdek';

  @override
  String get upg_sprintJudge_1_desc => 'Fiuuu! Dokładnie na czas.';

  @override
  String get upg_sprintJudge_2 => 'Fotokomórka';

  @override
  String get upg_sprintJudge_2_desc => 'Widzi różnicę jednej setnej.';

  @override
  String get upg_sprintJudge_3 => 'Pistolet startowy';

  @override
  String get upg_sprintJudge_3_desc => 'Bez naboi, za to z wyczuciem.';

  @override
  String get upg_sprintJudge_4 => 'Wysokie krzesło';

  @override
  String get upg_sprintJudge_4_desc => 'Z widokiem prosto na metę.';

  @override
  String get upg_sprintJudge_5 => 'Licencja olimpijska';

  @override
  String get upg_sprintJudge_5_desc => 'Teraz to już oficjalne.';

  @override
  String get upg_sprintJudge_6 => 'Powtórka wideo';

  @override
  String get upg_sprintJudge_6_desc => 'Klatka po klatce.';

  @override
  String get upg_sprintJudge_7 => 'Rekord świata w sędziowaniu';

  @override
  String get upg_sprintJudge_7_desc => '9,58 s? Za wolno.';

  @override
  String get upg_sprintJudge_8 => 'Złoty stoper';

  @override
  String get upg_sprintJudge_8_desc => 'Mierzy czas, jakby go wymyślił.';

  @override
  String get upg_stationClock_1 => 'Nowy rozkład jazdy';

  @override
  String get upg_stationClock_1_desc => 'Teraz uwzględnia rzeczywistość.';

  @override
  String get upg_stationClock_2 => 'Umyta tarcza';

  @override
  String get upg_stationClock_2_desc => 'Widać ją z peronu piątego.';

  @override
  String get upg_stationClock_3 => 'Komunikat z megafonu';

  @override
  String get upg_stationClock_3_desc =>
      '„Pociąg o 5,00 przyjedzie punktualnie.”';

  @override
  String get upg_stationClock_4 => 'Zawiadowca stacji';

  @override
  String get upg_stationClock_4_desc =>
      'Czapka z daszkiem i śmiertelna powaga.';

  @override
  String get upg_stationClock_5 => 'Kolej dużych prędkości';

  @override
  String get upg_stationClock_5_desc => 'Mniej opóźnień, więcej trafień.';

  @override
  String get upg_stationClock_6 => 'Zegar sterowany radiowo';

  @override
  String get upg_stationClock_6_desc => 'Radio wie, która godzina.';

  @override
  String get upg_stationClock_7 => 'Dworzec centralny';

  @override
  String get upg_stationClock_7_desc =>
      'Tysiąc pasażerów patrzy na jeden zegar.';

  @override
  String get upg_stationClock_8 => 'Punktualny pociąg';

  @override
  String get upg_stationClock_8_desc => 'Legenda, w którą nikt nie wierzył.';

  @override
  String get upg_quartz_1 => 'Świeży kryształ';

  @override
  String get upg_quartz_1_desc => 'Drga jak nowy.';

  @override
  String get upg_quartz_2 => 'Porządne lutowanie';

  @override
  String get upg_quartz_2_desc => 'Bez zimnych lutów, bez wymówek.';

  @override
  String get upg_quartz_3 => 'Wyświetlacz LCD';

  @override
  String get upg_quartz_3_desc => 'Cyferki jak z lat 80.';

  @override
  String get upg_quartz_4 => 'Kompensacja temperatury';

  @override
  String get upg_quartz_4_desc => 'Pogoda go nie obchodzi.';

  @override
  String get upg_quartz_5 => 'Podwójny oscylator';

  @override
  String get upg_quartz_5_desc => 'Dwa razy 32 768.';

  @override
  String get upg_quartz_6 => 'Fabryka w Szwajcarii';

  @override
  String get upg_quartz_6_desc => 'Ironia losu.';

  @override
  String get upg_quartz_7 => 'Kalkulator w zestawie';

  @override
  String get upg_quartz_7_desc => 'Liczy Tiki w locie.';

  @override
  String get upg_quartz_8 => 'Kryształ górski';

  @override
  String get upg_quartz_8_desc => 'Ten z legend.';

  @override
  String get upg_atomic_1 => 'Chłodzenie laserowe';

  @override
  String get upg_atomic_1_desc => 'Atomy prawie stoją. Prawie.';

  @override
  String get upg_atomic_2 => 'Czystszy cez';

  @override
  String get upg_atomic_2_desc => 'Cez 133, bez dodatków.';

  @override
  String get upg_atomic_3 => 'Fontanna atomowa';

  @override
  String get upg_atomic_3_desc => 'Atomy podskakują w rytm.';

  @override
  String get upg_atomic_4 => 'Zegar optyczny';

  @override
  String get upg_atomic_4_desc => 'Mierzy czas światłem.';

  @override
  String get upg_atomic_5 => 'Pułapka jonowa';

  @override
  String get upg_atomic_5_desc => 'Jeden jon, zero wymówek.';

  @override
  String get upg_atomic_6 => 'Sieć laboratoriów';

  @override
  String get upg_atomic_6_desc => 'Każda sekunda przechodzi głosowanie.';

  @override
  String get upg_atomic_7 => 'Sekunda przestępna';

  @override
  String get upg_atomic_7_desc => 'Dodana, gdy nikt nie patrzył.';

  @override
  String get upg_atomic_8 => 'Zegar jądrowy';

  @override
  String get upg_atomic_8_desc => 'Tor-229 nie zna żartów.';

  @override
  String get upg_gps_1 => 'Lepsza antena';

  @override
  String get upg_gps_1_desc => 'Słyszy Ziemię wyraźniej.';

  @override
  String get upg_gps_2 => 'Poprawka relatywistyczna';

  @override
  String get upg_gps_2_desc => 'Einstein byłby dumny.';

  @override
  String get upg_gps_3 => 'Większy panel słoneczny';

  @override
  String get upg_gps_3_desc => 'Więcej mocy, więcej tików.';

  @override
  String get upg_gps_4 => 'Konstelacja';

  @override
  String get upg_gps_4_desc => '31 przyjaciół na orbicie.';

  @override
  String get upg_gps_5 => 'Poprawka jonosferyczna';

  @override
  String get upg_gps_5_desc => 'Przez chmury i burze.';

  @override
  String get upg_gps_6 => 'Stacja naziemna';

  @override
  String get upg_gps_6_desc => 'Ktoś pilnuje z dołu.';

  @override
  String get upg_gps_7 => 'Łącze laserowe';

  @override
  String get upg_gps_7_desc => 'Satelity szepczą do siebie światłem.';

  @override
  String get upg_gps_8 => 'Orbita geostacjonarna';

  @override
  String get upg_gps_8_desc => 'Zawsze w tym samym miejscu. Zawsze na czas.';

  @override
  String get upg_pulsar_1 => 'Większy radioteleskop';

  @override
  String get upg_pulsar_1_desc => 'Słyszy każde stuknięcie.';

  @override
  String get upg_pulsar_2 => 'Pulsar milisekundowy';

  @override
  String get upg_pulsar_2_desc => '700 obrotów na sekundę.';

  @override
  String get upg_pulsar_3 => 'Mapa nieba';

  @override
  String get upg_pulsar_3_desc => 'Wreszcie wiadomo, gdzie patrzeć.';

  @override
  String get upg_pulsar_4 => 'Sieć pulsarów';

  @override
  String get upg_pulsar_4_desc => 'Kosmiczny chór metronomów.';

  @override
  String get upg_pulsar_5 => 'Fale grawitacyjne';

  @override
  String get upg_pulsar_5_desc => 'Czasoprzestrzeń drży w takt.';

  @override
  String get upg_pulsar_6 => 'Magnetar';

  @override
  String get upg_pulsar_6_desc => 'Pulsar, ale z charakterem.';

  @override
  String get upg_pulsar_7 => 'Kosmiczna latarnia';

  @override
  String get upg_pulsar_7_desc => 'Prowadzi statki do domu. Na czas.';

  @override
  String get upg_pulsar_8 => 'Serce galaktyki';

  @override
  String get upg_pulsar_8_desc => 'Cała Droga Mleczna tyka razem z nim.';

  @override
  String get upg_timeMachine_1 => 'Kondensator strumienia';

  @override
  String get upg_timeMachine_1_desc => '1,21 gigawata, ani wata mniej.';

  @override
  String get upg_timeMachine_2 => 'Pasy bezpieczeństwa';

  @override
  String get upg_timeMachine_2_desc => 'Na wypadek paradoksu.';

  @override
  String get upg_timeMachine_3 => 'Liścik z przyszłości';

  @override
  String get upg_timeMachine_3_desc => '„Kliknij teraz.”';

  @override
  String get upg_timeMachine_4 => 'Pętla czasowa';

  @override
  String get upg_timeMachine_4_desc => 'Ćwiczy te same 5 sekund w kółko.';

  @override
  String get upg_timeMachine_5 => 'Zapasowa linia czasu';

  @override
  String get upg_timeMachine_5_desc => 'Tak na wszelki wypadek.';

  @override
  String get upg_timeMachine_6 => 'Wycieczki do 5,00';

  @override
  String get upg_timeMachine_6_desc => 'Z przewodnikiem.';

  @override
  String get upg_timeMachine_7 => 'Spotkanie z samym sobą';

  @override
  String get upg_timeMachine_7_desc => 'Uprzejme, ale dziwne.';

  @override
  String get upg_timeMachine_8 => 'Koniec czasu';

  @override
  String get upg_timeMachine_8_desc => 'Bilet w jedną stronę.';

  @override
  String get upg_schrodinger_1 => 'Większe pudełko';

  @override
  String get upg_schrodinger_1_desc => 'Więcej miejsca na niepewność.';

  @override
  String get upg_schrodinger_2 => 'Karma kwantowa';

  @override
  String get upg_schrodinger_2_desc => 'Zjedzona i niezjedzona.';

  @override
  String get upg_schrodinger_3 => 'Splątany kłębek';

  @override
  String get upg_schrodinger_3_desc => 'Splątanie na życzenie.';

  @override
  String get upg_schrodinger_4 => 'Kocimiętka superpozycji';

  @override
  String get upg_schrodinger_4_desc => 'Mruczy w dwóch stanach naraz.';

  @override
  String get upg_schrodinger_5 => 'Obserwator na urlopie';

  @override
  String get upg_schrodinger_5_desc => 'Nikt nie patrzy, wszystko trafia.';

  @override
  String get upg_schrodinger_6 => 'Druga kotka';

  @override
  String get upg_schrodinger_6_desc => 'Teraz stany są cztery.';

  @override
  String get upg_schrodinger_7 => 'Wiele światów';

  @override
  String get upg_schrodinger_7_desc => 'W którymś zawsze jest 5,00.';

  @override
  String get upg_schrodinger_8 => 'Otwarte pudełko';

  @override
  String get upg_schrodinger_8_desc => 'Trafił. Zdecydowanie trafił.';

  @override
  String get upg_chronos_1 => 'Naostrzona kosa';

  @override
  String get upg_chronos_1_desc => 'Tnie sekundy na setne.';

  @override
  String get upg_chronos_2 => 'Klepsydra z Olimpu';

  @override
  String get upg_chronos_2_desc => 'Piasek prosto od bogów.';

  @override
  String get upg_chronos_3 => 'Świątynia';

  @override
  String get upg_chronos_3_desc => 'Wierni przynoszą zegarki.';

  @override
  String get upg_chronos_4 => 'Rozmowa z Kairosem';

  @override
  String get upg_chronos_4_desc => 'O właściwym momencie.';

  @override
  String get upg_chronos_5 => 'Tron z zębatek';

  @override
  String get upg_chronos_5_desc => 'Wygodny, choć tyka.';

  @override
  String get upg_chronos_6 => 'Panteon punktualnych';

  @override
  String get upg_chronos_6_desc => 'Bogowie, którzy zawsze zdążą.';

  @override
  String get upg_chronos_7 => 'Wieczność';

  @override
  String get upg_chronos_7_desc => 'Ma czas. Dosłownie.';

  @override
  String get upg_chronos_8 => 'Sekunda absolutna';

  @override
  String get upg_chronos_8_desc => '5,00. Od zawsze i na zawsze.';

  @override
  String get settingsPrivacyPolicy => 'Polityka prywatności';

  @override
  String get settingsAdPrivacy => 'Prywatność reklam';

  @override
  String get dailyTitle => 'Dzienna premia';

  @override
  String dailyDay(int day, int total) {
    return 'Dzień $day z $total';
  }

  @override
  String dailyHint(int total, String spring) {
    String _temp0 = intl.Intl.selectLogic(spring, {
      'yes': ', a ostatni daje Sprężynę',
      'other': '',
    });
    return 'Wracaj codziennie — przez $total dni premia rośnie$_temp0. Jeden dzień przerwy w tygodniu seria wybacza.';
  }

  @override
  String get adOfferHow =>
      'Krótka reklama wideo. Nagroda po obejrzeniu do końca.';

  @override
  String get adWatch => '▶ Obejrzyj';

  @override
  String get adNotNow => 'Nie teraz';

  @override
  String get adOfferTurboTitle => 'Turbo';

  @override
  String adOfferTurboReward(int mult, int minutes) {
    return '×$mult Tików przez $minutes min';
  }

  @override
  String adOfferTurboDetail(int hours) {
    return 'Wszystkie zarobki są podwojone. Czas Turbo płynie tylko, gdy grasz; zapas do $hours h.';
  }

  @override
  String adOfferTurboStock(String time) {
    return 'Masz jeszcze $time — reklama doda kolejne 30 min.';
  }

  @override
  String get adOfferGoldenTitle => 'Złota Sekunda';

  @override
  String get adOfferGoldenReward => 'Złoty zegarek od razu';

  @override
  String get adOfferGoldenDetail =>
      'Po reklamie przyleci złoty zegarek. Złap go, a następna runda da losową premię: Szał, Fart albo Gorącą rękę.';

  @override
  String get adOfferBagTitle => 'Worek Tików';

  @override
  String adOfferBagDetail(int minutes) {
    return 'Zyskaj tyle, ile twoje zegary zarabiają w $minutes min (bez Szału i Turbo).';
  }

  @override
  String get adNoReward =>
      'Reklama nie została obejrzana do końca. Możesz spróbować ponownie.';

  @override
  String adDoneTurbo(String time) {
    return 'Turbo włączone! ×2 jeszcze przez $time.';
  }

  @override
  String get adDoneGolden => 'Leci złoty zegarek — złap go!';

  @override
  String get adDoneBag => 'Worek Tików odebrany!';

  @override
  String get adDoneRescue => 'Mnożnik przywrócony!';

  @override
  String get adDoneOffline => 'Dochód offline podwojony!';

  @override
  String get season_valentine => 'Walentynki';

  @override
  String get season_valentine_items => 'Serca';

  @override
  String get season_easter => 'Wielkanoc';

  @override
  String get season_easter_items => 'Pisklęta';

  @override
  String get season_summer => 'Lato';

  @override
  String get season_summer_items => 'Słońca';

  @override
  String get season_halloween => 'Halloween';

  @override
  String get season_halloween_items => 'Dynie';

  @override
  String get season_christmas => 'Boże Narodzenie';

  @override
  String get season_christmas_items => 'Prezenty';

  @override
  String get season_newYear => 'Sylwester';

  @override
  String get season_newYear_items => 'Konfetti';

  @override
  String seasonUntil(String date) {
    return 'Wydarzenie do $date';
  }

  @override
  String get seasonHow =>
      'Złoty zegarek przybiera świąteczną postać. Łap go i trafiaj (DOBRZE lub lepiej), a zdobędziesz nagrodę.';

  @override
  String get seasonHits => 'Trafienia';

  @override
  String seasonReward(String amount, String name) {
    return 'Nagroda: +$amount Tików, motyw „$name” na zawsze i osiągnięcie.';
  }

  @override
  String seasonDone(String name) {
    return 'Ukończone! Motyw „$name” możesz wybrać w Ustawieniach.';
  }

  @override
  String seasonCompleted(String name, String amount) {
    return '$name ukończone! +$amount Tików';
  }

  @override
  String get seasonStart => 'Zaczynamy!';

  @override
  String ach_season(String name) {
    return '$name';
  }

  @override
  String ach_season_desc(String name) {
    return 'Ukończ wydarzenie „$name”';
  }

  @override
  String get themeTitle => 'Motyw';

  @override
  String get themeAuto => 'Sezonowy';

  @override
  String get themeClassic => 'Klasyczny';

  @override
  String get themeHint =>
      '„Sezonowy” zmienia się sam z wydarzeniami. Motywy z ukończonych wydarzeń zostają na zawsze.';

  @override
  String get diagSeason => 'Podgląd wydarzenia';

  @override
  String get diagSeasonNone => 'Według daty';

  @override
  String perfectNow(String amount) {
    return 'PERFEKT teraz: +$amount';
  }

  @override
  String perfectNowSeconds(String amount, String seconds) {
    return 'PERFEKT teraz: +$amount (≈ $seconds s dochodu zegarów)';
  }

  @override
  String jackpotPrice(String target, String amount) {
    return '$target = +$amount';
  }

  @override
  String generatorTotal(String perSecond) {
    return 'razem $perSecond';
  }

  @override
  String get generatorBonuses => 'Bonusy';

  @override
  String generatorBonusLine(String count, String name, String mult) {
    return '$count szt. · $name · ×$mult';
  }

  @override
  String get generatorSynergies => 'Synergie';

  @override
  String generatorSynergyOn(String name) {
    return '$name ✓ aktywna';
  }

  @override
  String generatorSynergyEffect(String pct, String other) {
    return '+$pct% za każdą sztukę: $other';
  }

  @override
  String generatorSynergyNeeds(
    String need,
    String a,
    String aOwned,
    String b,
    String bOwned,
  ) {
    return 'Włącza się przy $need szt. obu: $a $aOwned/$need, $b $bOwned/$need';
  }

  @override
  String get season_fiveDay => 'Dzień Piątki';

  @override
  String get season_fiveDay_items => 'Piątki';

  @override
  String get skill_power_info =>
      'Trafienie daje stałą liczbę Tików: PERFEKT 6, ŚWIETNIE 3, DOBRZE 1. Każdy poziom dodaje 150% tej wartości (PERFEKT: 6 → 15 → 24…).';

  @override
  String get skill_fastForward_info =>
      'Każdy poziom przesuwa start stopera o ok. 0,13 s, do 2,00 s na maksymalnym poziomie.';

  @override
  String get skill_ticking_info =>
      'Od 4.00 do 5.00 słychać tykanie i czuć wibracje.';

  @override
  String get skill_wideEye_info =>
      'Każdy poziom poszerza okna ŚWIETNIE i DOBRZE o ok. 5%. Działa też na zegary.';

  @override
  String get skill_combo_info => 'Mnoży wypłatę za trafienie.';

  @override
  String get skill_magnet_info =>
      'Okno PERFEKT rośnie o ok. 0,7 ms na poziom. Działa też na zegary.';

  @override
  String get skill_echo_info =>
      'Trafienie dodaje tyle Tików, ile twoje zegary zarabiają w ułamku sekundy — im lepsze trafienie i wyższy poziom, tym więcej.';

  @override
  String get skill_bulletTime_info =>
      'Okna PERFEKT, ŚWIETNIE, DOBRZE i BLISKO rosną do ×2,5 na maksymalnym poziomie. Okno 5.00 się nie zmienia. Tuż przy celu ekran pulsuje i słychać bicie serca. Nie działa na zegary.';

  @override
  String get skill_luck_info =>
      'Każdy poziom daje 2% szans, że trafienie wskoczy o próg wyżej. PERFEKT nie zmienia się w 5.00.';

  @override
  String skill_shield_info(String hits) {
    return 'Każdy poziom to jeden ładunek. Pudło zużywa ładunek, a mnożnik zostaje. Zużyty ładunek wraca po $hits trafieniach.';
  }

  @override
  String get skill_goldenTouch_info =>
      'Czas do pojawienia się złotego zegarka skraca się o 30 s, a nagrody ze Złotej Sekundy rosną o 5%. Szał i Gorąca ręka dostają wyższy mnożnik, nie dłuższy czas.';

  @override
  String springWound(String minutes) {
    return 'Sprężyna +$minutes min';
  }

  @override
  String get springsTitle => 'Sprężyny';

  @override
  String springsBadgeHits(String count, int hits) {
    String _temp0 = intl.Intl.pluralLogic(
      hits,
      locale: localeName,
      other: 'Zapas na $hits trafień',
      few: 'Zapas na $hits trafienia',
      one: 'Zapas na 1 trafienie',
      zero: 'Zapas pusty',
    );
    return 'Sprężyny: $count. $_temp0';
  }

  @override
  String springsBadgeFull(String count) {
    return 'Sprężyny: $count. Pełny magazyn.';
  }

  @override
  String get springsBadgeMax => 'MAX';

  @override
  String springsIntro(String time, String mult) {
    return 'Sprężyny nakręcają się same, także gdy nie grasz — jedna co $time. Wydawaj je na mistrzostwo zegarów: każdy stopień mnoży dochód zegara $mult, na zawsze.';
  }

  @override
  String springsNext(String time) {
    return 'Następna za $time';
  }

  @override
  String springsFull(String max) {
    return 'Pełny magazyn ($max). Wydaj Sprężyny, żeby nakręcać dalej.';
  }

  @override
  String get springsReserveTitle => 'Zapas dokręcania';

  @override
  String springsReserve(String left, String max) {
    return '$left z $max';
  }

  @override
  String springsReserveHow(String time, String refill) {
    return 'Każde równe 5.00 dokręca $time z zapasu. Zapas odnawia się w $refill.';
  }

  @override
  String get springEmpty => 'Zapas dokręcania pusty';

  @override
  String get adSpring => '▶ Napełnij za reklamę';

  @override
  String adSpringLeft(int left, int max) {
    return 'Reklamy na dziś: $left z $max';
  }

  @override
  String get adDoneSpring => 'Zapas pełny — traf 5.00!';

  @override
  String get springsNoClocks => 'Kup zegar, żeby podnieść jego mistrzostwo.';

  @override
  String get clockLevelTitle => 'Mistrzostwo zegara';

  @override
  String clockLevelLine(String level, String max, String mult) {
    return 'Stopień $level/$max · $mult';
  }

  @override
  String clockLevelUp(String cost) {
    return 'Podnieś · $cost';
  }

  @override
  String get clockLevelMax => 'Pełne mistrzostwo';

  @override
  String clockLevelTitleAt(String level, String title) {
    return 'Stopień $level: $title';
  }

  @override
  String get clockLevelLocked =>
      'Sprężyny pojawią się po pierwszym paradoksie.';

  @override
  String ach_mastery_desc(String generator, String level) {
    return '$generator: $level. stopień mistrzostwa';
  }

  @override
  String get dialTitle => 'Tarcza zegara';

  @override
  String dialLocked(String amount) {
    return 'Zarób $amount';
  }

  @override
  String get dialToast => 'Nowa tarcza zegara';

  @override
  String dialProgress(String have, String need) {
    return 'Zarobione łącznie: $have z $need';
  }

  @override
  String get updateReady => 'Nowa wersja jest gotowa';

  @override
  String get updateRestart => 'Uruchom ponownie';

  @override
  String get updateInstall => 'Zainstaluj nową wersję';

  @override
  String get updateInstallHint =>
      'Gra uruchomi się ponownie. Jeśli nie klikniesz, wersja zainstaluje się sama, gdy wyjdziesz z gry.';

  @override
  String get help_springs_t => 'Sprężyny i mistrzostwo zegarów';

  @override
  String help_springs(String perSpring, String max, String hit) {
    return 'Sprężyny działają od pierwszego cofnięcia czasu (spirala u góry).\n• Nakręcają się same: jedna co $perSpring, także gdy nie grasz. Możesz mieć najwyżej $max naraz.\n• Każde trafienie w 5.00 dokręca Sprężynę o $hit.\nSprężynami płacisz za mistrzostwo zegarów.';
  }

  @override
  String get help_dials_t => 'Tarcze zegara';

  @override
  String get help_dials =>
      'Tarcze zmieniają tylko wygląd stopera, nie wyniki. Wybierasz je przyciskiem z tarczą u góry ekranu.';

  @override
  String get dialLockedSeal => 'Trofeum pętli';

  @override
  String get dialTrack_earned => 'Zarobki';

  @override
  String get dialTrack_mastery => 'Mistrzostwo zegarów';

  @override
  String get dialTrack_loops => 'Pętle czasu';

  @override
  String get dialTrack_feat => 'Wyczyn';

  @override
  String get dialTrack_loyalty => 'Wierność';

  @override
  String dialLockedTiers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stopni',
      few: '$count stopnie',
      one: '1 stopień',
    );
    return '$_temp0 mistrzostwa';
  }

  @override
  String get dialLockedLoop => 'Zdobądź Chronosa';

  @override
  String dialLockedChronos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Chronosów',
      few: '$count Chronosy',
      one: '1 Chronos',
    );
    return '$_temp0 w jednej pętli';
  }

  @override
  String dialLockedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0 z odebraną dzienną premią';
  }

  @override
  String dialProgressCount(String have, String need) {
    return '$have z $need';
  }

  @override
  String loopNumber(int n) {
    return 'Pętla $n';
  }

  @override
  String get loopTitle => 'Pętla czasu';

  @override
  String get loopGoal => 'Cel pętli: zdobądź Chronosa';

  @override
  String get loopGoalDone => 'Cel osiągnięty: Chronos jest twój';

  @override
  String get loopNoRule => 'Bez zmienionej zasady';

  @override
  String get loopRuleLabel => 'Zasada Chronosa';

  @override
  String get loopEndTitle => 'Czas pokonany!';

  @override
  String loopEndWall(String time) {
    return 'Czas pętli: $time';
  }

  @override
  String durationDh(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dni',
      one: '1 dzień',
    );
    return '$_temp0 $hours h';
  }

  @override
  String loopEndStats(String time, int count) {
    return 'Czas gry: $time · Paradoksy: $count';
  }

  @override
  String get loopRewardChapter => 'Nowy rozdział Kroniki';

  @override
  String get loopRewardSeal => 'Zdobyta pieczęć — działa na zawsze';

  @override
  String loopRewardDial(String name) {
    return 'Tarcza zegara: $name';
  }

  @override
  String get loopNextTitle => 'Następna pętla';

  @override
  String get loopNextSeal => 'Pieczęć za jej ukończenie: ???';

  @override
  String get loopNextFree =>
      'Historia opowiedziana. Od teraz zasady każdej pętli wybierasz sam — w Kronice.';

  @override
  String get loopStay => 'Zostaję jeszcze';

  @override
  String loopStayHint(String springs, int left) {
    return 'Każdy bonus Chronosa w tej pętli daje Sprężyny: +$springs (zostało $left).';
  }

  @override
  String get loopStart => 'Nowa pętla';

  @override
  String get loopConfirmTitle => 'Zacząć nową pętlę?';

  @override
  String get loopConfirmResets =>
      'Wraca do zera: Tiki, zegary, umiejętności, Chronony, Okruchy i perki.';

  @override
  String get loopConfirmKeeps =>
      'Zostaje: Sprężyny, mistrzostwo zegarów, pieczęcie, osiągnięcia, tarcze i statystyki.';

  @override
  String get loopConfirmYes => 'Zaczynam od zera';

  @override
  String get loopConfirmNo => 'Jeszcze nie';

  @override
  String get loopBonusToast => 'Bonus Chronosa';

  @override
  String loopBonusToastBody(int count) {
    return 'Sprężyny: +$count';
  }

  @override
  String get chronicleTitle => 'Kronika';

  @override
  String get chronicleOpen => 'Otwórz Kronikę';

  @override
  String get chronicleChapters => 'Rozdziały';

  @override
  String get chronicleSeals => 'Pieczęcie';

  @override
  String chronicleChapter(int n) {
    return 'Rozdział $n';
  }

  @override
  String chronicleChapterLocked(int n) {
    return 'Ukończ pętlę $n';
  }

  @override
  String get chronicleSealLocked =>
      'Ukończ pętlę z tą zasadą, żeby zdobyć pieczęć';

  @override
  String chronicleBest(String time) {
    return 'Rekord: $time';
  }

  @override
  String get chroniclePick => 'Zasady następnej pętli';

  @override
  String get chroniclePickAll =>
      'Za pętlę ze wszystkimi naraz jest siódma pieczęć.';

  @override
  String get chronicleAllLocked => 'Ukończ pętlę ze wszystkimi zasadami naraz';

  @override
  String get chroniclePickHint => 'Wybierz dowolne, kilka naraz albo żadną.';

  @override
  String chronicleLoopWall(String time) {
    return 'Od początku pętli: $time';
  }

  @override
  String chronicleLoopTime(String time, int count) {
    return 'W tej pętli: $time gry, paradoksy: $count';
  }

  @override
  String get statLoop => 'Pętla czasu';

  @override
  String get help_loop_t => 'Pętla czasu i Kronika';

  @override
  String help_loop(String springs) {
    return 'Kupienie Chronosa kończy pętlę czasu: otwiera rozdział Kroniki i pozwala zacząć nową pętlę.\n• Nowa pętla zeruje wszystko, także Chronony i perki.\n• Zostają Sprężyny, mistrzostwo zegarów, osiągnięcia i tarcze.\n• Od drugiej pętli Chronos zmienia w każdej jedną zasadę. Ukończenie takiej pętli daje pieczęć: mały stały bonus i tarczę zegara.\n• Każdy bonus Chronosa zdobyty przed wyjściem z pętli daje Sprężyny: +$springs.';
  }

  @override
  String get rule_blindfold => 'Zepsuty stoper';

  @override
  String get rule_blindfold_desc => 'Tryb Na ślepo jest zawsze włączony.';

  @override
  String get rule_blindfold_quote =>
      '„Chcesz być punktualny? Naucz się czuć czas.”';

  @override
  String get seal_blindfold => 'Wyczucie';

  @override
  String get seal_blindfold_desc => 'Mnożnik na ślepo jest zwiększony o 1.';

  @override
  String get rule_inflation => 'Drożyzna';

  @override
  String get rule_inflation_desc =>
      'Każdy kupiony zegar podnosi cenę następnego o 20% zamiast o 15%.';

  @override
  String get rule_inflation_quote =>
      '„Punktualności nie da się kupić. Ale proszę bardzo, próbuj.”';

  @override
  String get seal_inflation => 'Stały klient';

  @override
  String get seal_inflation_desc =>
      'Pierwsze 10 sztuk każdego zegara za pół ceny.';

  @override
  String get rule_noGold => 'Pochmurny dzień';

  @override
  String get rule_noGold_desc => 'Nagrody ze Złotych Sekund są dużo słabsze.';

  @override
  String get rule_noGold_quote =>
      '„Prawie bez fartu. Zobaczymy, ile w tym talentu.”';

  @override
  String get seal_noGold => 'Promyk';

  @override
  String get seal_noGold_desc =>
      'Po powrocie po co najmniej godzinie złoty zegarek przylatuje w 30 sekund.';

  @override
  String get rule_shortFuse => 'Krótki lont';

  @override
  String get rule_shortFuse_desc =>
      'Mnożnik może urosnąć o 0,50 wyżej niż zwykle, ale zeruje go wszystko poza PERFEKTEM. Nie ma Tarczy.';

  @override
  String get rule_shortFuse_quote => '„Jedno spóźnienie i po randce.”';

  @override
  String get seal_shortFuse => 'Długi lont';

  @override
  String get seal_shortFuse_desc => 'Mnożnik może urosnąć o 0,20 wyżej.';

  @override
  String get rule_precision => 'Szwajcarska precyzja';

  @override
  String get rule_precision_desc =>
      'DOBRZE nic ci nie płaci. Liczy się tylko ŚWIETNIE i PERFEKT.';

  @override
  String get rule_precision_quote => '„Prawie na czas to też spóźnienie.”';

  @override
  String get seal_precision => 'Pewna ręka';

  @override
  String get seal_precision_desc => 'Okno PERFEKT szersze o 0,01 s.';

  @override
  String get rule_insomnia => 'Bezsenność';

  @override
  String get rule_insomnia_desc =>
      'Chronos zabiera trzy czwarte tego, co zegary zarobią pod twoją nieobecność. Bonusy nadal działają.';

  @override
  String get rule_insomnia_quote => '„Kto śpi, ten się spóźnia.”';

  @override
  String get rules_all => 'Wszystko naraz';

  @override
  String get seal_all => 'Łaska Chronosa';

  @override
  String get seal_all_desc => 'Cały dochód 5 razy większy, na zawsze.';

  @override
  String get statMultSeal => 'Łaska Chronosa';

  @override
  String get seal_insomnia => 'Dobry sen';

  @override
  String get seal_insomnia_desc =>
      'Limit dochodu offline zwiększony o 12 godzin.';

  @override
  String get chapter_1_t => 'Wezwany';

  @override
  String get chapter_1 =>
      '*: Garaż Dziadka. Ołtarz, dym i zapach sernika.\nchronos: Kto mnie wzywa?\ngrandpa: Ja. Codziennie o piątej muszę być w kuchni. I codziennie się spóźniam.\nchronos: Wezwałeś boga czasu, żeby zdążyć na podwieczorek.\ngrandpa: Na sernik. A wczoraj byłem prawie na czas! Dwie minuty po piątej.\ngrandma (z kuchni): Ciasto stygnie!\nchronos (nieruchomieje): Kto to był?\ngrandpa: Żona.\nchronos: …Dobrze. Pomogę ci. Ale po mojemu.\nchronos: Prawie na czas to też spóźnienie. Od teraz „dobrze” to za mało.';

  @override
  String get chapter_2_t => 'Oszczędności';

  @override
  String get chapter_2 =>
      'chronos: Już nie „prawie”. Lepiej.\nchronos: Dla kogo ta czwarta filiżanka?\ngrandpa: Babcia zawsze nakrywa o jedną za dużo. Nie pytam. Pięćdziesiąt lat nie pytam.\nchronos: …\ngrandpa (szybko): Nieważne. Mam oszczędności. Kupię najlepsze zegary w mieście i po kłopocie.\nchronos: Punktualności nie da się kupić.\ngrandpa: Wszystko da się kupić. Kwestia ceny.\nchronos: Proszę bardzo, próbuj. Od dziś każdy zegar kosztuje więcej.';

  @override
  String get chapter_3_t => 'Czternasty maja';

  @override
  String get chapter_3 =>
      'chronos: Drogo było?\ngrandpa: Mniej niż kwiaty na rocznicę. Ostatnio zapomniałem o nich, więc wyszło taniej.\nchronos (cicho): Czternastego maja.\ngrandpa: Skąd wiesz?\nchronos: Bogowie wiedzą różne rzeczy.\ngrandpa: Babcia też wie. Nigdy nie patrzy na zegarek. I nigdy się nie spóźnia.\nchronos: Bo ona czuje czas. A ty gapisz się w cyferki. Czas, żebyś przestał. Ostatnia sekunda zniknie ci z oczu.\nchronos: Chcesz być punktualny? Naucz się czuć czas.';

  @override
  String get chapter_4_t => 'Do świtu';

  @override
  String get chapter_4 =>
      'chronos: Na wyczucie. Nieźle.\ngrandpa (ziewa): Ćwiczyłem do świtu. Potem zdrzemnąłem się na chwilę.\ngrandma (z kuchni): Sernik wystygł!\ngrandpa: Ale zegary pracowały za mnie, jak spałem!\nchronos: Wygodnie. Ty śpisz, one pracują, a sernik stygnie.\nchronos: Od dziś, kiedy cię nie ma, one też ledwo ruszają wskazówkami.\nchronos: Kto śpi, ten się spóźnia.';

  @override
  String get chapter_5_t => 'Za drzwiami';

  @override
  String get chapter_5 =>
      '*: Kuchnia. Drzwi do garażu zamknięte.\ngrandma (do drzwi): Wiem, że tam jesteś.\nchronos (zza drzwi): Nie ma mnie.\ngrandma: Pięćdziesiąt lat cię nie ma. Sernik i tak kroję na cztery.\ngrandpa (szeptem, do ciebie): Z kim ona rozmawia?\n*: Później, w garażu.\ngrandpa: Babcia gadała dziś z drzwiami.\nchronos: Wyspany?\ngrandpa: Ani trochę. Ale wczoraj zdążyłem! Przeleciał złoty zegarek i poszło jak z płatka.\nchronos: Fart.\ngrandpa: Talent.\nchronos (patrzy w okno): Jutro będzie pochmurno. Złote zegarki ledwo błysną. Zobaczymy, ile w tym talentu.';

  @override
  String get chapter_6_t => 'Pięć sekund';

  @override
  String get chapter_6 =>
      'chronos: Jednak to talent. Niech ci będzie.\nchronos: Raz w życiu zatrzymałem czas dla człowieka.\ngrandpa: Na długo?\nchronos: Na pięć sekund.\ngrandpa: Dla kogo?\nchronos: Dla spóźnialskiego. Biegł z kwiatami na złamanie karku.\ngrandpa: Głupek.\nchronos: Mhm. Ona nie czekałaby ani sekundy dłużej. Jedno spóźnienie i po randce.\ngrandpa: Szczęściarz. Dostał drugą szansę.\nchronos: Ty jej nie dostaniesz. Ostatnia lekcja: jedno krzywe trafienie i wszystko od zera.';

  @override
  String get chapter_7_t => 'Punkt piąta';

  @override
  String get chapter_7 =>
      '*: Kuchnia Babci. Na zegarze 16:59.\n*: Drzwi. Dziadek. Pierwszy raz przed czasem.\ngrandma: Minuta przed czasem.\ngrandpa: Sam. Bez żadnych zegarów.\n*: Ktoś puka. Równo o piątej.\nchronos: Punktualnie.\ngrandma (nalewa do czwartej filiżanki): Siadaj.\nchronos: Nie przychodzę na herbaty.\ngrandma: Wiem. Pięćdziesiąt lat nie przychodzisz.\ngrandpa: Wy się znacie?\ngrandma: Od pięciu sekund. W siedemdziesiątym czwartym.\nchronos (siada): …Sernik?';

  @override
  String get help_round_t => 'Runda';

  @override
  String help_round(
    String perfect,
    String great,
    String good,
    String close,
    String exact,
  ) {
    return 'Dotknij ekranu, gdy stoper pokaże 5.00. Im bliżej, tym lepiej:\n• PERFEKT (±$perfect s) — najwięcej Tików, mnożnik rośnie\n• ŚWIETNIE (±$great s) i DOBRZE (±$good s) — mniej Tików, mnożnik bez zmian\n• BLISKO (±$close s) — kilka Tików, ale mnożnik spada do zera\nRówno 5.00 (±$exact s) to PERFEKT z premią: Tiki za kilka sekund pracy zegarów i mnożnik od razu na maksimum.';
  }

  @override
  String get help_res_t => 'Pozostałe zasoby';

  @override
  String get help_res_chronon => 'Chronony — stały mnożnik dochodu z paradoksu';

  @override
  String get help_res_shard => 'Okruchy czasu — waluta perków';

  @override
  String get help_res_spring => 'Sprężyny — waluta mistrzostw zegarów';

  @override
  String get helpLocked => 'Graj dalej, aby odblokować nowe mechaniki';

  @override
  String get notificationAskBody =>
      'Zegary zarabiają, gdy gra jest zamknięta — ale tylko do limitu czasu. Damy znać, gdy go osiągną, i przypomnimy o dziennej premii. Najwyżej dwa powiadomienia, nigdy w nocy.';

  @override
  String get notificationAskYes => 'Tak, daj znać';

  @override
  String get notificationAskNo => 'Nie, dziękuję';

  @override
  String get prologue_t => 'Prolog: Siedem minut';

  @override
  String get prologue =>
      '*: Kuchnia Babci. Stół nakryty na cztery filiżanki.\n*: Na zegarze piąta. Krzesło Dziadka stoi puste.\ngrandma (podaje ci stoper): Zmierz mu czas, dziecko.\n*: Siedem minut później.\ngrandma: Siedem minut.\ngrandpa: Niemożliwe. Mój zegarek pokazuje piątą.\ngrandma: Twój zegarek pokazuje piątą od pięćdziesięciu lat.\ngrandpa: Jutro będę co do sekundy. Potrzebuję tylko lepszego zegara.\ngrandma: Zegar, który się nie myli, jest tylko jeden.\ngrandpa: Chronos. Wiem. Czytałem.\ngrandma (patrzy na czwartą filiżankę): Przy stole się o nim nie mówi.\ngrandpa (szeptem, do ciebie): Ale zdobyć go można. Zaczniemy od mniejszych zegarów.';

  @override
  String get prologueGoal => 'Cel: zdobądź Chronosa';

  @override
  String get prologueGo => 'Do dzieła!';

  @override
  String get chroniclePrologue => 'Prolog';

  @override
  String get calibTitle => 'Kalibracja';

  @override
  String get calibIntro =>
      'Zmierzmy twój telefon: dotknij 10 razy na 5.00, a gra dopasuje się do jego opóźnienia.';

  @override
  String calibCurrent(String offset) {
    return 'Obecne przesunięcie: $offset';
  }

  @override
  String get calibStart => 'Zacznij';

  @override
  String get calibTapHint => 'Dotknij na 5.00';

  @override
  String get calibNoTap => 'Bez dotknięcia — jeszcze raz';

  @override
  String calibResultLate(int ms) {
    return 'Twoje dotknięcia są liczone średnio $ms ms po czasie.';
  }

  @override
  String calibResultEarly(int ms) {
    return 'Twoje dotknięcia są liczone średnio $ms ms przed czasem.';
  }

  @override
  String get calibResultZero =>
      'Twoje dotknięcia trafiają średnio w punkt — przesunięcie nie jest potrzebne.';

  @override
  String get calibUnreliable =>
      'Wyniki są mocno rozrzucone. Powtórz test spokojnie, patrząc na cyfry.';

  @override
  String calibApply(String offset) {
    return 'Zastosuj ($offset)';
  }

  @override
  String get calibRepeat => 'Powtórz';

  @override
  String get calibReset => 'Wyzeruj';

  @override
  String settingsCalibration(String offset) {
    return 'Kalibracja opóźnienia: $offset';
  }

  @override
  String settingsCalibrationHint(String offset) {
    return 'Twoje ostatnie dotknięcia to średnio $offset — kalibracja może pomóc.';
  }

  @override
  String get adShowFailed =>
      'Nie udało się wyświetlić reklamy. Spróbuj za chwilę.';

  @override
  String get welcomeTitle => 'Witaj z powrotem!';

  @override
  String get collectAll => 'Odbierz wszystko';

  @override
  String welcomeSeason(String season) {
    return 'Trwa wydarzenie: $season! Postęp pokazuje plakietka u góry.';
  }

  @override
  String get dailyGrace => 'Ominął cię jeden dzień, ale seria trwa dalej.';

  @override
  String get statsAskTitle => 'Pomożesz dopracować grę?';

  @override
  String get statsAskBody =>
      'Czy gra może wysyłać anonimowe statystyki rozgrywki i raporty o awariach? Bez konta, imienia i identyfikatora reklamowego. Zmienisz to w każdej chwili w ustawieniach.';

  @override
  String get statsAskYes => 'Tak, wysyłaj';

  @override
  String get statsAskNo => 'Nie, dziękuję';

  @override
  String get buyAmountNext => 'PRÓG';

  @override
  String get notificationOfflineBody =>
      'Limit offline jest pełny, wróć do gry, by go odnowić!';

  @override
  String notificationDailyTitle(int day, int days) {
    return 'Dzienna premia czeka — dzień $day/$days';
  }

  @override
  String get notificationDailyBody =>
      'Wpadnij ją odebrać, żeby seria trwała dalej.';

  @override
  String get notificationReserveTitle => 'Zapas dokręcania pełny';

  @override
  String notificationReserveBody(String time) {
    return 'Każde równe 5.00 dokręca Sprężynę o $time.';
  }

  @override
  String get settingsNotificationsHint =>
      'Tylko ważne przypomnienia, najwyżej dwa i nigdy w nocy.';

  @override
  String get cloudOfferTitle => 'Zapis w chmurze';

  @override
  String cloudOfferBody(
    String cloudTime,
    String cloudEarned,
    String localTime,
    String localEarned,
  ) {
    return 'W Google Play Gry jest zapis z większym postępem:\n• w chmurze: $cloudTime gry, $cloudEarned Tików łącznie\n• na tym telefonie: $localTime gry, $localEarned Tików łącznie\nWczytać zapis z chmury? Postęp z tego telefonu zostanie zastąpiony.';
  }

  @override
  String get cloudLoad => 'Wczytaj z chmury';

  @override
  String get cloudKeep => 'Zostaw ten z telefonu';

  @override
  String get settingsCloud => 'Zapis w chmurze (Google Play Games)';

  @override
  String get settingsCloudOn =>
      'Połączono: gra zapisuje się w chmurze przy każdym wyjściu.';

  @override
  String get settingsCloudConnect => 'Połącz z Google Play Games';

  @override
  String get settingsCloudRestore => 'Wczytaj z chmury';

  @override
  String get settingsCloudNothing =>
      'W chmurze nie ma zapisu z większym postępem niż na tym telefonie.';

  @override
  String get challengesTitle => 'Wyzwania';

  @override
  String get challengesToday => 'Dzisiaj';

  @override
  String get challengesWeek => 'Ten tydzień';

  @override
  String get challengesRerollHint =>
      'Któreś nie pasuje? ↻ wymienia je — raz dziennie.';

  @override
  String challengesDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dni',
      few: 'Zostały $days dni',
      one: 'Ostatni dzień',
    );
    return '$_temp0';
  }

  @override
  String chGreat(int n) {
    return 'Traf ŚWIETNIE lub lepiej $n razy';
  }

  @override
  String chStreak(int n) {
    return '$n trafień z rzędu';
  }

  @override
  String chJackpot(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n razy',
      one: 'raz',
    );
    return 'Traf 5.00 $_temp0';
  }

  @override
  String chPerfectWindow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n PERFEKTÓW',
      few: '$n PERFEKTY',
      one: '1 PERFEKT',
    );
    return '$_temp0 w 10 kolejnych rundach';
  }

  @override
  String chHitEarnings(String amount) {
    return 'Zarób trafieniami $amount Tików';
  }

  @override
  String chBuyClocks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zegarów',
      few: '$n zegary',
      one: '1 zegar',
    );
    return 'Kup $_temp0';
  }

  @override
  String chMilestones(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bonusów zegarów',
      few: '$n bonusy zegarów',
      one: 'bonus zegara',
    );
    return 'Zdobądź $_temp0';
  }

  @override
  String chSkillLevels(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n poziomów',
      few: '$n poziomy',
      one: '1 poziom',
    );
    return 'Kup $_temp0 umiejętności';
  }

  @override
  String chGolden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n złotych zegarków',
      few: '$n złote zegarki',
      one: 'złoty zegarek',
    );
    return 'Złap $_temp0';
  }

  @override
  String chSpring(String hours) {
    return 'Nakręć Sprężynę o $hours h trafieniami w 5.00';
  }

  @override
  String get challengeClaimedTitle => 'Nagroda odebrana!';

  @override
  String get challengeClaimed => 'Odebrane';

  @override
  String get challengeReroll => 'Wylosuj inne (raz dziennie)';

  @override
  String challengeBonus(int done, int total) {
    return 'Premia za komplet: $done/$total';
  }

  @override
  String get challengeBonusDone => 'Dziś wszystkie trzy — brawo!';

  @override
  String challengeBonusPaid(String amount) {
    return 'Wszystkie trzy dzisiaj! Premia +$amount Tików';
  }

  @override
  String get challengeDone => 'Wyzwanie ukończone!';

  @override
  String get challengeOpen => 'Odbierz';

  @override
  String challengeCarry(String what) {
    return 'Nagrody za wczorajsze wyzwania: $what';
  }

  @override
  String challengeCarrySprings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n Sprężyn',
      few: '+$n Sprężyny',
      one: '+1 Sprężyna',
    );
    return '$_temp0';
  }

  @override
  String get tip_challenges =>
      'Trzy wyzwania dziennie i jedno tygodniowe. Dotknij, by zobaczyć!';

  @override
  String get help_challenges_t => 'Wyzwania';

  @override
  String help_challenges(String dailyMinutes, int weeklySprings) {
    String _temp0 = intl.Intl.pluralLogic(
      weeklySprings,
      locale: localeName,
      other: '$weeklySprings Sprężyn',
      few: '$weeklySprings Sprężyny',
      one: '1 Sprężynę',
    );
    return 'Codziennie dostajesz trzy wyzwania, a co tydzień jedno większe.\n• Każde dzienne daje $dailyMinutes min dochodu zegarów.\n• Tygodniowe daje $_temp0 (przed pierwszym paradoksem: godzinę dochodu).';
  }

  @override
  String chPerfect(int n) {
    return 'Traf PERFEKT $n razy';
  }

  @override
  String get story_atomic_t => 'Zegar atomowy';

  @override
  String get story_atomic =>
      'grandpa: Zegar atomowy. Teraz już na pewno zdążę.\ngrandma: Mówiłeś to przy kukułce. I przy metronomie. I przy kwarcu.\ngrandpa: Kwarc się nie liczy. Kwarc był na baterie.';

  @override
  String get story_paradox_t => 'Do tyłu';

  @override
  String get story_paradox =>
      '*: Wszystkie zegary w garażu kręcą się do tyłu.\ngrandpa: Udało się! Cofnęliśmy czas!\ngrandma (z kuchni): Znowu coś przepaliłeś?\nchronos (z bardzo daleka): Kto mi grzebie w zegarach?\ngrandpa (szeptem, do ciebie): Udajemy, że nic nie było.';

  @override
  String get story_timeMachine_t => 'Siedemdziesiąty czwarty';

  @override
  String get story_timeMachine =>
      'grandpa: Maszyna czasu. Mógłbym wrócić do siedemdziesiątego czwartego.\ngrandma: Po co?\ngrandpa: Zobaczyć swoją najlepszą chwilę. Pierwsza randka, a ja punktualnie, co do sekundy!\ngrandma: Co do sekundy?\ngrandpa: No… biegłem.\ngrandma (cicho): Spóźniłeś się pięć sekund.\ngrandpa: Co?';

  @override
  String get story_altar_t => 'Ołtarz';

  @override
  String get story_altar =>
      'grandpa: Ołtarz gotowy. Jeszcze trochę Tików i wezwiemy Chronosa.\ngrandma: To chociaż się uczesz.\ngrandpa: Po co?\ngrandma: Przy gościach nie chodzi się rozczochranym.\ngrandpa (szeptem, do ciebie): Jakich gościach?';

  @override
  String get storyNext => 'Dalej';

  @override
  String get storySkip => 'Pomiń';

  @override
  String get storyTapHint => 'Dotknij, aby kontynuować';

  @override
  String get who_grandpa => 'Dziadek';

  @override
  String get who_grandma => 'Babcia';

  @override
  String get who_chronos => 'Chronos';

  @override
  String get welcomeLine_1 =>
      'grandpa: Jesteś! Babcia już nakryła. Jak zwykle o jedną filiżankę za dużo.';

  @override
  String get welcomeLine_2 =>
      'grandma: Siadaj. Dziadek mówi, że będzie za pięć minut. Powtarza tak od rana.';

  @override
  String get welcomeLine_3 =>
      'grandpa: Zegary zarabiały całą noc, a ja spałem. Najlepsza praca na świecie.';

  @override
  String get welcomeLine_4 =>
      'grandma: Sernik jest. Zegar jest. Dziadka nie ma. Zwykły dzień.';

  @override
  String get welcomeLine_5 =>
      'grandpa: Nastawiłem wszystkie zegary w domu. Teraz każdy jest punktualny.\ngrandma: Oprócz ciebie.';

  @override
  String get welcomeLine_6 =>
      'grandma: Tej czwartej filiżanki nie ruszaj. Ona na kogoś czeka.';

  @override
  String get welcomeLine_7 =>
      'grandpa: Babcia ani razu się nie spóźniła. Pięćdziesiąt lat. To nie jest normalne.';

  @override
  String get master_grandpa_5 => 'Emerytowany zegarmistrz';

  @override
  String get master_grandpa_5_desc =>
      'Naprawia zegarki sąsiadom. Za darmo, ale z wykładem.';

  @override
  String get master_grandpa_10 => 'Dziadek wie lepiej';

  @override
  String get master_grandpa_10_desc => 'I ma rację. Niestety.';

  @override
  String get master_grandma_5 => 'Jajko idealne';

  @override
  String get master_grandma_5_desc => 'Ani sekundy za długo.';

  @override
  String get master_grandma_10 => 'Babcia wie lepiej';

  @override
  String get master_grandma_10_desc => 'I nie musi tego mówić.';

  @override
  String get master_cuckoo_5 => 'Kukułka z dyplomem';

  @override
  String get master_cuckoo_5_desc =>
      'Kuka równo. Wymaga, żeby mówić „pani magister”.';

  @override
  String get master_cuckoo_10 => 'Kukułka-celebrytka';

  @override
  String get master_cuckoo_10_desc => 'Wychodzi z domku tylko na wywiady.';

  @override
  String get master_metronome_5 => 'Wirtuoz tyknięcia';

  @override
  String get master_metronome_5_desc => 'Tik. Tak. Brawa.';

  @override
  String get master_metronome_10 => 'Metronom filharmonii';

  @override
  String get master_metronome_10_desc => 'Dyryguje dyrygentem.';

  @override
  String get master_watchmaker_5 => 'Złota lupa';

  @override
  String get master_watchmaker_5_desc => 'Widzi atomy. I kurz na nich.';

  @override
  String get master_watchmaker_10 => 'Mistrz cechu';

  @override
  String get master_watchmaker_10_desc => 'Ostatnio nakręcał zegar słoneczny.';

  @override
  String get master_sprintJudge_5 => 'Oko sokoła';

  @override
  String get master_sprintJudge_5_desc =>
      'Widzi falstart, zanim zawodnik o nim pomyśli.';

  @override
  String get master_sprintJudge_10 => 'Sędzia olimpijski';

  @override
  String get master_sprintJudge_10_desc =>
      'Gwizdek ma pozłacany. Cierpliwość nie.';

  @override
  String get master_stationClock_5 => 'Pociąg o czasie';

  @override
  String get master_stationClock_5_desc =>
      'Pasażerowie nie wierzą. Robią zdjęcia.';

  @override
  String get master_stationClock_10 => 'Dworzec bez opóźnień';

  @override
  String get master_stationClock_10_desc =>
      'Komunikat „może ulec zmianie” trafił do muzeum.';

  @override
  String get master_quartz_5 => 'Kryształ bez skazy';

  @override
  String get master_quartz_5_desc =>
      'Drga dokładnie 32 768 razy. Sprawdzaliśmy.';

  @override
  String get master_quartz_10 => 'Kwarc królewski';

  @override
  String get master_quartz_10_desc => 'Na dworze nosi się go zamiast korony.';

  @override
  String get master_atomic_5 => 'Cezar czasu';

  @override
  String get master_atomic_5_desc => 'Cez tyka, cezar rządzi.';

  @override
  String get master_atomic_10 => 'Wzorzec sekundy';

  @override
  String get master_atomic_10_desc => 'Sekunda trwa tyle, ile on mówi.';

  @override
  String get master_gps_5 => 'Satelita bez zgubień';

  @override
  String get master_gps_5_desc => 'Nigdy nie mówi „zawróć, gdy to możliwe”.';

  @override
  String get master_gps_10 => 'Pan orbity';

  @override
  String get master_gps_10_desc => 'Inne satelity ustawiają się według niego.';

  @override
  String get master_pulsar_5 => 'Pulsar z rytmem';

  @override
  String get master_pulsar_5_desc => 'Wszechświat tupie nogą do taktu.';

  @override
  String get master_pulsar_10 => 'Latarnia galaktyki';

  @override
  String get master_pulsar_10_desc =>
      'Statki obcych synchronizują po nim zegarki.';

  @override
  String get master_timeMachine_5 => 'Bilet powrotny';

  @override
  String get master_timeMachine_5_desc =>
      'Wraca, zanim wyjedzie. Bez spóźnień.';

  @override
  String get master_timeMachine_10 => 'Pętla doskonała';

  @override
  String get master_timeMachine_10_desc =>
      'Spotkała samą siebie. Obie trafiły w 5.00.';

  @override
  String get master_schrodinger_5 => 'Kot obserwowany';

  @override
  String get master_schrodinger_5_desc =>
      'Trafia, gdy patrzysz. Gdy nie patrzysz, też.';

  @override
  String get master_schrodinger_10 => 'Kot w obu pudełkach';

  @override
  String get master_schrodinger_10_desc => 'Śpi i trafia jednocześnie.';

  @override
  String get master_chronos_5 => 'Chronos na urlopie';

  @override
  String get master_chronos_5_desc => 'Czas płynie sam, a i tak równo.';

  @override
  String get master_chronos_10 => 'Czas we własnej osobie';

  @override
  String get master_chronos_10_desc =>
      'Nie spóźnia się. To inni przychodzą za wcześnie.';

  @override
  String get trait_grandpa_1 => 'Drzemka po obiedzie';

  @override
  String trait_grandpa_1_desc(String a) {
    return 'Limit dochodu offline +$a.';
  }

  @override
  String get trait_grandpa_2 => 'Chrapie równo';

  @override
  String trait_grandpa_2_desc(String a) {
    return 'Dochód offline +$a.';
  }

  @override
  String get trait_grandma_1 => 'Babcia pamięta';

  @override
  String get trait_grandma_1_desc =>
      'Opuszczony dzień nigdy nie przerywa serii dziennych premii.';

  @override
  String get trait_grandma_2 => 'Niedzielny obiad';

  @override
  String trait_grandma_2_desc(String a) {
    return '7. dzień dziennej premii daje $a Sprężyny zamiast 1.';
  }

  @override
  String get trait_cuckoo_1 => 'Kuku o pełnej';

  @override
  String get trait_cuckoo_1_desc =>
      'O każdej pełnej godzinie w czasie gry wylatuje dodatkowy złoty zegarek.';

  @override
  String get trait_cuckoo_2 => 'Kuku o wpół do';

  @override
  String get trait_cuckoo_2_desc => 'Złoty zegarek wylatuje też o wpół do.';

  @override
  String get trait_metronome_1 => 'Równe tempo';

  @override
  String trait_metronome_1_desc(String a) {
    return 'Zapas dokręcania odnawia się $a szybciej.';
  }

  @override
  String get trait_metronome_2 => 'Dłuższy takt';

  @override
  String trait_metronome_2_desc(String a) {
    return 'Zapas dokręcania jest $a większy.';
  }

  @override
  String get trait_watchmaker_1 => 'Rabat u pana Henia';

  @override
  String trait_watchmaker_1_desc(String a) {
    return 'Perki tańsze o $a.';
  }

  @override
  String get trait_watchmaker_2 => 'Po znajomości';

  @override
  String trait_watchmaker_2_desc(String a, String b) {
    return 'Perki tanieją o kolejne $a (razem $b).';
  }

  @override
  String get trait_sprintJudge_1 => 'Na start!';

  @override
  String trait_sprintJudge_1_desc(String a, String b, String c) {
    return 'Po co najmniej $a przerwy następne $b trafień daje więcej Tików — im dłuższa przerwa, tym więcej (najwyżej $c).';
  }

  @override
  String get trait_sprintJudge_2 => 'Długi sprint';

  @override
  String trait_sprintJudge_2_desc(String a) {
    return '„Na start!” obejmuje $a trafień.';
  }

  @override
  String get trait_stationClock_1 => 'Według rozkładu';

  @override
  String trait_stationClock_1_desc(String a) {
    return 'Złoty zegarek pojawia się $a częściej.';
  }

  @override
  String get trait_stationClock_2 => 'Ekspres';

  @override
  String trait_stationClock_2_desc(String a) {
    return 'Co $a. Złota Sekunda daje dwa razy większą nagrodę.';
  }

  @override
  String get trait_quartz_1 => 'Kwarcowy chód';

  @override
  String trait_quartz_1_desc(String a) {
    return 'Wszystkie zegary dają +$a dochodu.';
  }

  @override
  String get trait_quartz_2 => 'Synchronizacja';

  @override
  String trait_quartz_2_desc(String a, String b) {
    return '+$a do wszystkich zegarów za każdy zegar z 5. stopniem mistrzostwa (teraz +$b).';
  }

  @override
  String get trait_atomic_1 => 'Co do sekundy';

  @override
  String trait_atomic_1_desc(String a) {
    return 'Sprężyna nakręca się $a szybciej.';
  }

  @override
  String get trait_atomic_2 => 'Rozpad połowiczny';

  @override
  String trait_atomic_2_desc(String a, String b) {
    return 'Sprężyna nakręca się jeszcze $a szybciej (razem $b).';
  }

  @override
  String get trait_gps_1 => 'Wyznaczona trasa';

  @override
  String trait_gps_1_desc(String a) {
    return 'Komplet trzech wyzwań dziennych nakręca dodatkowo $a Sprężyny.';
  }

  @override
  String get trait_gps_2 => 'Cel osiągnięty';

  @override
  String trait_gps_2_desc(String a) {
    return 'Wyzwanie tygodnia daje +$a Sprężynę.';
  }

  @override
  String get trait_pulsar_1 => 'Sygnał z kosmosu';

  @override
  String trait_pulsar_1_desc(String a) {
    return 'Nagrody ze Złotej Sekundy są o $a większe.';
  }

  @override
  String get trait_pulsar_2 => 'Długi impuls';

  @override
  String trait_pulsar_2_desc(String a) {
    return 'Szał trwa o $a dłużej.';
  }

  @override
  String get trait_timeMachine_1 => 'Bilet powrotny';

  @override
  String trait_timeMachine_1_desc(String a) {
    return 'Nowa pętla zaczyna się z $a Chrononami i Okruchami.';
  }

  @override
  String get trait_timeMachine_2 => 'Bagaż podręczny';

  @override
  String trait_timeMachine_2_desc(String a, String b) {
    return 'Na start pętli dostajesz jeszcze $a Chrononów i Okruchów (razem $b).';
  }

  @override
  String get trait_schrodinger_1 => 'Żyje czy nie?';

  @override
  String trait_schrodinger_1_desc(String a, String b) {
    return 'Przy paradoksie rzut monetą: $a szans na +$b Chrononów.';
  }

  @override
  String get trait_schrodinger_2 => 'Dziewięć żyć';

  @override
  String trait_schrodinger_2_desc(String a, String b) {
    return 'Wygrany rzut daje jeszcze $a Chrononów więcej (razem +$b).';
  }

  @override
  String get trait_chronos_1 => 'Znajomość z Czasem';

  @override
  String trait_chronos_1_desc(String a, String b) {
    return 'Perk „Chronos” kosztuje $a zamiast $b Okruchów.';
  }

  @override
  String get trait_chronos_2 => 'Hojny Czas';

  @override
  String trait_chronos_2_desc(String a) {
    return 'Każdy bonus Chronosa daje $a Sprężyny zamiast 1.';
  }

  @override
  String get dial_classic => 'Klasyczna';

  @override
  String get dial_classic_desc => 'Biała, czysta, niezawodna.';

  @override
  String get dial_wood => 'Drewniak';

  @override
  String get dial_wood_desc => 'Pachnie warsztatem dziadka.';

  @override
  String get dial_porcelain => 'Porcelana babci';

  @override
  String get dial_porcelain_desc =>
      'Z serwisu na specjalne okazje. Pudło zostawia rysę, 5.00 skleja ją złotem.';

  @override
  String get dial_brass => 'Mosiądz';

  @override
  String get dial_brass_desc =>
      'Błyszczy jak klamka w ratuszu. Po pudle matowieje.';

  @override
  String get dial_spring => 'Pozytywka';

  @override
  String get dial_spring_desc =>
      'Kluczyk sam się nakręca, a dobre trafienie gra melodyjkę.';

  @override
  String get dial_station => 'Ołtarz';

  @override
  String get dial_station_desc =>
      'Cztery świece na mosiężnych spodkach i sernik. Pudło gasi jedną.';

  @override
  String get dial_bouquet => 'Bukiet z 1974';

  @override
  String get dial_bouquet_desc =>
      'Bluszcz, róże i stokrotki z ich pierwszej randki.';

  @override
  String get dial_golden => 'Mechanizm';

  @override
  String get dial_golden_desc =>
      'Kółka zębate na wierzchu. DOBRZE to dla niego za mało: zgrzyta.';

  @override
  String get dial_cosmic => 'Bomba';

  @override
  String get dial_cosmic_desc =>
      'Lont pali się do 5.00. Pudło kończy się sadzą, 5.00 fajerwerkami.';

  @override
  String get dial_grandmaster => 'Zegar szachowy';

  @override
  String get dial_grandmaster_desc =>
      'Skoczek i król na tacy, zbite figury liczą mnożnik.';

  @override
  String get dial_swiss => 'Scyzoryk';

  @override
  String get dial_swiss_desc =>
      'Sześć narzędzi dookoła tarczy. Przy 5.00 otwierają się wszystkie.';

  @override
  String get dial_master => 'Zegarek Dziadka';

  @override
  String get dial_master_desc =>
      'Kieszonkowy, z dewizką. Przy 5.00 zatrzaskuje wieczko.';

  @override
  String get dial_atomic => 'Świnka-skarbonka';

  @override
  String get dial_atomic_desc =>
      'Każde dobre trafienie to moneta. Po pudle kicha.';

  @override
  String get dial_quartz => 'Stłuczony stoper';

  @override
  String get dial_quartz_desc =>
      'Każde pudło to nowa rysa na szkiełku. 5.00 wymienia szybkę.';

  @override
  String get dial_neon => 'Herbata w pochmurny dzień';

  @override
  String get dial_neon_desc =>
      'Nad filiżanką chmurka. Przy 5.00 wychodzi słońce.';

  @override
  String get dial_hourglass => 'Klepsydra Chronosa';

  @override
  String get dial_hourglass_desc =>
      'Prawdziwy piasek. Przy 5.00 klepsydra robi trzy obroty.';

  @override
  String get dial_calendar => 'Kalendarz dworcowy';

  @override
  String get dial_calendar_desc =>
      'Dworcowe klapki z dzisiejszą datą. Przy 5.00 same się przerzucają.';

  @override
  String get dial_rift => 'Przedwieczny';

  @override
  String get dial_rift_desc => 'Drzemie za ramką. Lepiej go nie budzić pudłem.';

  @override
  String get dial_finale => 'Punkt piąta';

  @override
  String get dial_finale_desc =>
      'Złoty zegarek Chronosa, herbata i sernik na półmisku.';

  @override
  String traitTier(String level) {
    return 'Stopień $level';
  }

  @override
  String traitHidden(String level) {
    return 'Odsłoni się po stopniu $level';
  }

  @override
  String get traitActive => 'Działa';

  @override
  String get traitsTitle => 'Cechy zegara';

  @override
  String traitToastNew(String clock) {
    return 'Nowa cecha · $clock';
  }

  @override
  String traitCuckooToast(String time) {
    return 'Kukułka · $time';
  }

  @override
  String get traitCuckooTitle => 'Kuku! Leci złoty zegarek!';

  @override
  String get traitWarmUpToast => 'Na start! · Sędzia sprintu';

  @override
  String traitWarmUpTitle(int hits, String mult) {
    String _temp0 = intl.Intl.pluralLogic(
      hits,
      locale: localeName,
      other: '$hits trafień',
      few: '$hits trafienia',
      one: 'trafienie',
    );
    return 'Następne $_temp0: $mult!';
  }

  @override
  String get traitExpressToast => 'Ekspres · Zegar dworcowy';

  @override
  String get traitExpressTitle => 'Ta Złota Sekunda jest mocniejsza!';

  @override
  String get traitLoopToast => 'Maszyna czasu';

  @override
  String traitLoopTitle(int count) {
    return 'Na start pętli: +$count ✦';
  }

  @override
  String traitExpressCount(int count, int every) {
    return 'Do Ekspresu: $count/$every';
  }

  @override
  String chipWarmUp(String mult, int hits) {
    return 'Na start! $mult · zostało $hits';
  }

  @override
  String coinWon(int count) {
    return 'Kot żyje! Rzut wygrany: +$count ✦';
  }

  @override
  String get coinLost => 'Kot… tym razem nie. Rzut przegrany.';

  @override
  String coinChance(String chance, String bonus) {
    return 'Kot Schrödingera: $chance szans na +$bonus Chrononów';
  }

  @override
  String traitGpsPaid(String time) {
    return 'Wyznaczona trasa: Sprężyna +$time';
  }

  @override
  String perkDiscount(String pct) {
    return 'Zegarmistrz: perki −$pct';
  }

  @override
  String get testerAllDials => 'Tryb testera: wszystkie tarcze odblokowane';
}
