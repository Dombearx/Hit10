import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/arena/arena_game.dart';
import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/app.dart';
import 'package:hit10/ui/game_controller.dart';
import 'package:hit10/ui/game_screen.dart';
import 'package:hit10/ui/providers.dart';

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
  }) async {
    final c = GameController(
      balance: balance,
      state: everything(),
      store: MemorySaveStore(),
    )..checkOffline();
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
}
