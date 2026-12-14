import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/model/challenges.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/app.dart';
import 'package:hit10/ui/game_controller.dart';
import 'package:hit10/ui/providers.dart';

import 'helpers.dart';

/// The status line and the combo row over the dials (owner, 9.12.2026):
/// no empty band in the first loop, the loop at the goal's start, the
/// effects in the goal's place; the combo and the 5.00 price in two pills
/// of one height, the streak only while it runs.
void main() {
  final balance = loadBalance();

  GameState base() => GameState()
    ..tutorialDone = true
    ..dailyKey = dateKey(DateTime.now())
    ..tipsSeen.addAll(['prologue', 'modes', 'notifyAsked', ...storyScenesSeen])
    ..tiki = 1.34e7
    ..owned['grandpa'] = 10
    ..owned['grandma'] = 1;

  Future<GameController> pump(WidgetTester tester, GameState s) async {
    final c = GameController(
      balance: balance,
      state: s,
      store: MemorySaveStore(),
    )..checkOffline();
    tester.view.physicalSize = const Size(393 * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(balance),
          gameControllerProvider.overrideWithValue(c),
        ],
        child: const Hit5App(locale: Locale('pl')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    return c;
  }

  testWidgets('first loop: the goal right under the header, no loop', (
    tester,
  ) async {
    await pump(tester, base());
    expect(find.byKey(const Key('loop-chip')), findsNothing);
    final line = tester.getRect(find.byKey(const Key('status-line')));
    final goal = tester.getRect(find.byKey(const Key('next-goal-newClock')));
    // The goal fills the line: nothing empty over it.
    expect(goal.top, closeTo(line.top, 2.5));
    expect(line.height, 36);
  });

  testWidgets('a later loop: its part at the line\'s start, tap → Chronicle', (
    tester,
  ) async {
    await pump(tester, base()..loop = 3);
    final line = tester.getRect(find.byKey(const Key('status-line')));
    final loop = tester.getRect(find.byKey(const Key('loop-chip')));
    final goal = tester.getRect(find.byKey(const Key('next-goal-newClock')));
    expect(loop.left, closeTo(line.left, 0.5));
    expect(goal.left, closeTo(loop.right, 0.5));
    expect(find.byKey(const Key('loop-chip')).hitTestable(), findsOneWidget);
  });

  testWidgets('effects take the goal\'s place and leave it, same height', (
    tester,
  ) async {
    final c = await pump(
      tester,
      base()
        ..loop = 3
        ..frenzyLeft = 30,
    );
    expect(find.byKey(const Key('chip-frenzy')), findsOneWidget);
    expect(find.byKey(const Key('next-goal-newClock')), findsNothing);
    final arena = tester.getRect(find.byKey(const Key('arena')));
    c.engine.frenzyLeft = 0;
    c.notifyListeners();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('chip-frenzy')), findsNothing);
    expect(find.byKey(const Key('next-goal-newClock')), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('arena'))), arena);
  });

  testWidgets('an effect\'s time left drains in the goal\'s place', (
    tester,
  ) async {
    final c = await pump(
      tester,
      base()
        ..loop = 3
        ..frenzyLeft = 30,
    );
    Finder band(String key) => find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(ColoredBox),
    );
    double width(String key) => tester.getSize(band(key)).width;
    final line = tester.getRect(find.byKey(const Key('status-line')));
    // The band eases to its new width over a few frames.
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    final loop = tester.getRect(find.byKey(const Key('loop-chip')));
    final full = line.right - loop.right;
    // A reload mid-Frenzy: what is left counts as the whole.
    c.engine.updateEffects(0);
    c.notifyListeners();
    await settle();
    expect(width('drain-frenzy'), closeTo(full, 1));
    // A quarter gone: a quarter shorter.
    c.engine.updateEffects(7.5);
    c.notifyListeners();
    await settle();
    expect(width('drain-frenzy'), closeTo(full * .75, 1));
    // Hot hand as well: a band each, one over the other.
    c.engine.hotHandLeft = 10;
    c.notifyListeners();
    await settle();
    final f = tester.getRect(band('drain-frenzy'));
    final h = tester.getRect(band('drain-hothand'));
    expect(h.top, closeTo(f.bottom, .5));
    // (the loop's part is narrower with two chips)
    final wide =
        line.right - tester.getRect(find.byKey(const Key('loop-chip'))).right;
    expect(h.width, closeTo(wide, 1));
    expect(f.width, closeTo(wide * .75, 1));
    // Over: no band.
    c.engine.frenzyLeft = 0;
    c.engine.hotHandLeft = 0;
    c.notifyListeners();
    await settle();
    expect(find.byKey(const Key('drain-frenzy')), findsNothing);
    expect(find.byKey(const Key('drain-hothand')), findsNothing);
  });

  test('the drain refills when the effect is extended', () {
    final e = GameEngine(balance, GameState());
    e.frenzyLeft = 20;
    e.updateEffects(10);
    expect(e.frenzyShare, closeTo(.5, 1e-9));
    e.frenzyLeft = 0;
    e.updateEffects(1);
    expect(e.frenzyShare, 0);
    e.frenzyLeft = 8; // a new, shorter one: full again
    e.updateEffects(0);
    expect(e.frenzyShare, 1);
  });

  testWidgets('the combo and the price: two pills of one height', (
    tester,
  ) async {
    await pump(
      tester,
      base()
        ..skills['shield'] = 3
        ..shieldCharges = 3,
    );
    final combo = tester.getRect(find.byKey(const Key('combo-pill')));
    final price = tester.getRect(find.byKey(const Key('price-pill')));
    expect(combo.height, price.height);
    expect(combo.top, price.top);
    expect(find.byKey(const Key('combo-shields')), findsOneWidget);
  });

  testWidgets('the streak shows only while it runs', (tester) async {
    final c = await pump(tester, base());
    c.state.challenges.removeWhere(
      (x) => x.slot == Challenge(ChallengeKind.streak, 1).slot,
    );
    final ch = Challenge(ChallengeKind.streak, 130);
    c.state.challenges.add(ch);
    c.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('challenge-streak')), findsNothing);
    ch.run = 12;
    c.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('challenge-streak')), findsOneWidget);
    expect(find.text('12/130'), findsOneWidget);
  });
}
