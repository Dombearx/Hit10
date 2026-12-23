import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/ads/rewarded_ads.dart';
import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/app.dart';
import 'package:hit10/ui/game_controller.dart';
import 'package:hit10/ui/providers.dart';
import 'package:hit10/ui/screens/prestige_screen.dart';

import 'helpers.dart';

/// R-PRES-6a: the Shards a paradox pays can buy perks before the new run.
void main() {
  final balance = loadBalance();
  const now = 1800000000000;

  GameState ready() => GameState()
    ..tutorialDone = true
    ..tipsSeen.addAll(storyScenesSeen)
    ..playSeconds = 1000
    ..dailyKey = dateKey(DateTime.fromMillisecondsSinceEpoch(now))
    ..dailyStreak = 1
    ..earnedTotal =
        1e8 *
        1000 // 10 Chronons
    ..owned['grandma'] = 10
    ..skills['echo'] = 9;

  GameController controller(GameState s) => GameController(
    balance: balance,
    state: s,
    store: MemorySaveStore(),
    wallClockMs: () => now,
    localNow: () => DateTime.fromMillisecondsSinceEpoch(now),
  );

  testWidgets('rewind, buy Muscle memory, then the run resets', (tester) async {
    final c = controller(ready());
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
          rewardedAdsProvider.overrideWithValue(
            FakeRewardedAds(delay: Duration.zero),
          ),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    unawaited(showPrestige(tester.element(find.byKey(const Key('arena'))), c));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prestige-go')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();

    expect(c.rewindPending, isTrue);
    expect(c.state.shards, 10);
    expect(c.state.skills['echo'], 9);
    expect(
      tester.widget<Text>(find.byKey(const Key('prestige-shards-left'))).data,
      '10',
    );

    final sheetList = find.byType(Scrollable).last;
    final perk = find.byKey(const Key('perk-muscleMemory1'));
    await tester.scrollUntilVisible(perk, 200, scrollable: sheetList);
    await tester.tap(perk);
    await tester.pump();
    expect(c.state.perks, contains('muscleMemory1'));

    final start = find.byKey(const Key('prestige-start'));
    await tester.scrollUntilVisible(start, -200, scrollable: sheetList);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(c.rewindPending, isFalse);
    expect(c.state.skills['echo'], 5); // 50 % of 9, rounded up
    expect(c.state.owned, isEmpty);
  });

  testWidgets('a Habit bought at the paradox is filled before the reset', (
    tester,
  ) async {
    final c = controller(
      ready()
        ..shards = 40
        ..skills['magnet'] = 3,
    );
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
          rewardedAdsProvider.overrideWithValue(
            FakeRewardedAds(delay: Duration.zero),
          ),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    unawaited(showPrestige(tester.element(find.byKey(const Key('arena'))), c));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prestige-go')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();

    final sheetList = find.byType(Scrollable).last;
    final perk = find.byKey(const Key('perk-habit1'));
    await tester.scrollUntilVisible(perk, 200, scrollable: sheetList);
    await tester.ensureVisible(perk);
    await tester.pumpAndSettle();
    await tester.tap(perk);
    await tester.pump();
    expect(c.state.perks, contains('habit1'));

    final pick = find.byKey(const Key('habit-echo'));
    await tester.scrollUntilVisible(pick, -200, scrollable: sheetList);
    await tester.ensureVisible(pick);
    await tester.pumpAndSettle();
    await tester.tap(pick);
    await tester.pump();
    expect(c.engine.activeHabits, ['echo']);

    final start = find.byKey(const Key('prestige-start'));
    await tester.scrollUntilVisible(start, -200, scrollable: sheetList);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(c.state.skills['echo'], 9); // kept whole
    expect(c.state.skills.containsKey('magnet'), isFalse); // no Muscle memory
  });

  testWidgets('the Altar of Chronos stays ??? until the cat box is bought', (
    tester,
  ) async {
    final c = controller(ready()..shards = 600);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
          rewardedAdsProvider.overrideWithValue(
            FakeRewardedAds(delay: Duration.zero),
          ),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    unawaited(showPrestige(tester.element(find.byKey(const Key('arena'))), c));
    await tester.pumpAndSettle();

    final sheetList = find.byType(Scrollable).last;
    final altar = find.byKey(const Key('perk-unlockChronos'));
    await tester.scrollUntilVisible(altar, 200, scrollable: sheetList);
    await tester.pumpAndSettle();
    expect(find.text('Ołtarz Chronosa'), findsNothing);
    expect(find.text('???'), findsOneWidget);

    final box = find.byKey(const Key('perk-unlockSchrodinger'));
    await tester.scrollUntilVisible(box, -200, scrollable: sheetList);
    await tester.ensureVisible(box);
    await tester.pumpAndSettle();
    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(c.state.perks, contains('unlockSchrodinger'));
    await tester.scrollUntilVisible(altar, 200, scrollable: sheetList);
    await tester.pumpAndSettle();
    expect(find.text('Ołtarz Chronosa'), findsOneWidget);
    expect(find.text('???'), findsNothing);
  });

  testWidgets('a clock behind a perk shows locked, with where its key is', (
    tester,
  ) async {
    final s = ready()..prestiges = 1;
    for (final g in balance.generators) {
      if (g.requiresPerk == null) s.owned[g.id] = 1;
    }
    final c = controller(s);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
          rewardedAdsProvider.overrideWithValue(
            FakeRewardedAds(delay: Duration.zero),
          ),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The goal names the clock's number, not the perk.
    expect(find.textContaining('Cel: odblokuj 13. zegar'), findsOneWidget);
    expect(find.textContaining('Pudełko'), findsNothing);
    // The shop ends with the cat, locked; Chronos stays out of sight.
    final locked = find.byKey(const Key('locked-schrodinger'));
    await tester.scrollUntilVisible(
      locked,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.text('Zamknięty — klucz znajdziesz wśród perków paradoksu'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('locked-chronos')), findsNothing);
    // Tapping it opens the perks.
    await tester.tap(locked);
    await tester.pumpAndSettle();
    final box = find.byKey(const Key('perk-unlockSchrodinger'));
    await tester.scrollUntilVisible(
      box,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(box, findsOneWidget);
  });

  Future<void> open(WidgetTester tester, GameController c) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
          rewardedAdsProvider.overrideWithValue(
            FakeRewardedAds(delay: Duration.zero),
          ),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    unawaited(showPrestige(tester.element(find.byKey(const Key('arena'))), c));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(find.byKey(Key(key), skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('a perk just bought can be undone until the screen closes', (
    tester,
  ) async {
    final c = controller(ready()..shards = 30);
    await open(tester, c);
    await tapKey(tester, 'perk-muscleMemory1');
    expect(c.state.shards, 20);
    await tapKey(tester, 'perk-undo-muscleMemory1');
    expect(c.state.perks, isEmpty);
    expect(c.state.shards, 30);
    // Bought again and the screen closed: for keeps.
    await tapKey(tester, 'perk-muscleMemory1');
    await tapKey(tester, 'sheet-close');
    unawaited(showPrestige(tester.element(find.byKey(const Key('arena'))), c));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('perk-undo-muscleMemory1')), findsNothing);
    c.undoPerk('muscleMemory1');
    expect(c.state.perks, {'muscleMemory1'});
    expect(c.state.shards, 20);
  });

  test('undo: tiers from the top, at the price paid', () {
    final c = controller(ready()..shards = 100);
    c.buyPerk('muscleMemory1');
    c.buyPerk('muscleMemory2');
    expect(c.engine.canUndoPerk('muscleMemory1'), isFalse);
    expect(c.engine.undoPerk('muscleMemory2'), isTrue);
    expect(c.engine.undoPerk('muscleMemory1'), isTrue);
    expect(c.state.shards, 100);
    expect(c.engine.undoPerk('muscleMemory1'), isFalse);
  });

  test('undo: not once the clock behind the perk was bought', () {
    final c = controller(ready()..shards = 1000);
    c.buyPerk('unlockSchrodinger');
    expect(c.engine.canUndoPerk('unlockSchrodinger'), isTrue);
    c.state.owned['schrodinger'] = 1;
    expect(c.engine.canUndoPerk('unlockSchrodinger'), isFalse);
  });

  group('a Habit slot left empty', () {
    Future<GameController> pending(WidgetTester tester) async {
      final c = controller(ready()..perks.add('habit1'));
      await open(tester, c);
      c.beginPrestige();
      await tester.pumpAndSettle();
      return c;
    }

    for (final way in ['prestige-start', 'sheet-close', 'swipe', 'back']) {
      testWidgets('asks before the new run: $way', (tester) async {
        final c = await pending(tester);
        Future<void> leave() async {
          switch (way) {
            case 'swipe':
              await tester.fling(
                find.text('Paradoks czasowy'),
                const Offset(0, 300),
                1500,
              );
            case 'back':
              await tester.binding.handlePopRoute();
            default:
              await tester.tap(find.byKey(Key(way)));
          }
          await tester.pumpAndSettle();
        }

        await leave();
        expect(find.byKey(const Key('habit-forgot')), findsOneWidget);
        await tester.tap(find.byKey(const Key('habit-forgot-pick')));
        await tester.pumpAndSettle();
        expect(c.rewindPending, isTrue);
        await leave();
        await tester.tap(find.byKey(const Key('habit-forgot-start')));
        await tester.pumpAndSettle();
        expect(c.rewindPending, isFalse);
        expect(c.state.skills['echo'], isNull);
      });
    }

    testWidgets('filled: no question', (tester) async {
      final c = await pending(tester);
      await tapKey(tester, 'habit-echo');
      await tester.tap(find.byKey(const Key('prestige-start')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('habit-forgot')), findsNothing);
      expect(c.rewindPending, isFalse);
      expect(c.state.skills['echo'], 9);
    });
  });

  test('an app closed while choosing perks starts the new run on load', () {
    final s = ready()
      ..chronons = 10
      ..shards = 10
      ..rewindPending = true;
    final c = controller(s);
    expect(c.rewindPending, isFalse);
    expect(s.owned, isEmpty);
    expect(s.skills, isEmpty);
  });
}
