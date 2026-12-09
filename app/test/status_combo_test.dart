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
