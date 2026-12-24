import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/arena/arena_game.dart';
import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/engine/round_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/app.dart';
import 'package:hit10/ui/game_controller.dart';
import 'package:hit10/ui/game_screen.dart';
import 'package:hit10/ui/providers.dart';
import 'package:hit10/ui/widgets/mode_row.dart';

import 'helpers.dart';

/// The dials never get too small (U-1a): two clocks with everything under
/// them at once (Blind, the auto buyer, a loop with two rules, Frenzy and
/// "Na start!" over the arena, the goal bar) on common phone windows. The
/// game's real fonts are loaded: the test font's square glyphs make every
/// chip far wider than on a phone.
void main() {
  final balance = loadBalance();

  setUpAll(() async {
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = File('assets/fonts/$f').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }

    await load('PaytoneOne', ['PaytoneOne-Regular.ttf']);
    await load('Nunito', [
      'Nunito-400.ttf',
      'Nunito-600.ttf',
      'Nunito-700.ttf',
      'Nunito-800.ttf',
    ]);
  });

  GameState everything() => GameState()
    ..tutorialDone = true
    ..dailyKey = dateKey(DateTime.now())
    ..tipsSeen.addAll(['prologue', 'modes', 'notifyAsked', ...storyScenesSeen])
    ..lifetime.perfects =
        1000 // Blind unlocked
    ..modeBlind = true
    ..perks.addAll(['secondClock', 'autoBuyer'])
    ..secondClockOn = true
    ..autoBuyerOn = true
    ..loop = 12
    ..loopRules.addAll(['precision', 'shortFuse'])
    ..frenzyLeft = 60
    ..warmUpHits = 5
    ..warmUpMultiplier = 2
    ..tiki = 1.34e7
    ..owned['grandpa'] = 10
    ..owned['grandma'] = 1;

  Future<Rect> pumpArena(
    WidgetTester tester,
    Size window, {
    double text = 1,
    String lang = 'pl',
    void Function(GameController)? onController,
  }) async {
    final c = GameController(
      balance: balance,
      state: everything(),
      store: MemorySaveStore(),
    )..checkOffline();
    onController?.call(c);
    tester.view.physicalSize = window * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
        ],
        child: Hit5App(locale: Locale(lang)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byKey(const Key('arena')));
  }

  // Stage.radiusOf with two clocks, from the arena's size.
  double twoClockRadius(Rect a) => math.min(
    a.width * 0.23,
    (a.height - Stage.adTilesInset) * Stage.heightShare,
  );

  // App windows (status and navigation bars taken off) of common phones,
  // from a 6.1" 360 dp one up.
  for (final (w, h, text) in [
    (360.0, 690.0, 1.0),
    (393.0, 780.0, 1.0),
    (412.0, 860.0, 1.0),
    (393.0, 780.0, 1.3),
    (412.0, 860.0, 1.3),
  ]) {
    for (final lang in ['pl', 'en']) {
      testWidgets('two dials keep their size: ${w.round()}×${h.round()} dp, '
          'text ×$text, $lang', (tester) async {
        final a = await pumpArena(tester, Size(w, h), text: text, lang: lang);
        expect(
          twoClockRadius(a),
          greaterThanOrEqualTo(Stage.minRadius - 0.5),
          reason: 'arena $a',
        );
        // The shop list keeps at least one card.
        expect(
          tester.getSize(find.byKey(const Key('shop-list'))).height,
          greaterThanOrEqualTo(ArenaShopLayout.minShopHeight - 1),
        );
      });
    }
  }

  testWidgets('a short window: the arena keeps its minimum, the shop a card', (
    tester,
  ) async {
    // Since the pause button and the ad tiles left the arena (2.12.2026)
    // a short phone fits both without squeezing either.
    final a = await pumpArena(tester, const Size(360, 592));
    final shop = tester.getSize(find.byKey(const Key('shop-list'))).height;
    expect(shop, greaterThanOrEqualTo(ArenaShopLayout.minShopHeight - 1));
    expect(a.height, greaterThanOrEqualTo(Stage.minArenaHeight - 1));
  });

  testWidgets('the dials right over the shop, what is read over them', (
    tester,
  ) async {
    // Owner, 3.12.2026: the dials are tapped all the time, so they sit
    // low, where a thumb reaches; goal, modes and combo go over them.
    final a = await pumpArena(tester, const Size(393, 780));
    final info = tester.getRect(find.byKey(const Key('info-strip')));
    // Frenzy is on, so the status line shows it in the goal's place.
    final goal = tester.getRect(find.byKey(const Key('status-line')));
    final modes = tester.getRect(find.byKey(const Key('mode-row')));
    final combo = tester.getRect(find.byKey(const Key('combo')));
    final shop = tester.getRect(find.byKey(const Key('shop-list')));
    expect(info.bottom, lessThanOrEqualTo(a.top + 0.5));
    expect(goal.bottom, lessThanOrEqualTo(modes.top + 0.5));
    expect(modes.bottom, lessThanOrEqualTo(combo.top + 0.5));
    expect(a.bottom + ArenaShopLayout.shopGap, lessThanOrEqualTo(shop.top));
    // The arena reaches past the screen's middle, into a thumb's reach.
    expect(a.bottom, greaterThan(780 * 0.6));
  });

  testWidgets('a switch waiting for the next round keeps its height', (
    tester,
  ) async {
    // The mode row sits over the dials: a taller chip would move them.
    Widget chip(String? note) => MaterialApp(
      home: Center(
        child: ModeChip(
          key: const Key('chip'),
          label: 'Na ślepo ×3',
          note: note,
          color: Colors.white,
          textColor: Colors.black,
        ),
      ),
    );
    await tester.pumpWidget(chip(null));
    final plain = tester.getSize(find.byKey(const Key('chip'))).height;
    await tester.pumpWidget(chip('od następnej rundy'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getSize(find.byKey(const Key('chip'))).height, plain);
  });

  testWidgets('effects coming and going do not move the dials', (tester) async {
    // The status line over the arena keeps its height: Frenzy starts and
    // "Na start!" runs out in the middle of play.
    late GameController c;
    final on = await pumpArena(
      tester,
      const Size(393, 780),
      onController: (x) => c = x,
    );
    expect(find.byKey(const Key('chip-frenzy')), findsOneWidget);
    c.engine.frenzyLeft = 0;
    c.state.warmUpHits = 0;
    c.notifyListeners();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('chip-frenzy')), findsNothing);
    expect(find.byKey(const Key('chip-warmup')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('arena'))), on);
  });

  testWidgets('a tap a little under the dials still counts (R-DRUGI-1)', (
    tester,
  ) async {
    late GameController c;
    final a = await pumpArena(
      tester,
      const Size(393, 780),
      onController: (x) => c = x,
    );
    RoundPhase phase(int i) => c.clocks[i].round.phase;
    expect(phase(0), RoundPhase.waiting);
    expect(phase(1), RoundPhase.waiting);
    // The middle of the row under the dials swipes the shop and leaves
    // the clocks be.
    final row = a.bottom + ArenaShopLayout.shopGap + 1;
    final handle = tester.getRect(find.byKey(const Key('shop-toggle')));
    expect(handle.width, closeTo(a.width / 3, 1));
    await tester.flingFrom(
      Offset(handle.left + 5, row),
      const Offset(0, -80),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.getRect(find.byKey(const Key('tab-0'))).top, lessThan(a.top));
    // With the shop open over the arena nothing reaches the clocks.
    await tester.tapAt(Offset(60, a.bottom + 4));
    await tester.tapAt(Offset(60, row));
    expect(phase(0), RoundPhase.waiting);
    expect(phase(1), RoundPhase.waiting);
    await tester.tap(find.byKey(const Key('shop-toggle')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 600));
    // Beside the handle it counts, down to the tabs, each half its own
    // clock: over "max", and under the middle of the left dial.
    final low = tester.getRect(find.byKey(const Key('tab-0'))).top - 1;
    final max = tester.getRect(find.byKey(const Key('amount-max')));
    await tester.tapAt(Offset(max.center.dx, low));
    expect(phase(1), RoundPhase.running);
    expect(phase(0), RoundPhase.waiting);
    await tester.tapAt(Offset(a.width * 0.26, low));
    expect(phase(0), RoundPhase.running);
  });
}
