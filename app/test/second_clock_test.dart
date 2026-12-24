import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/engine/round_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/game_controller.dart';

import 'helpers.dart';

class _TimedController extends GameController {
  _TimedController({required super.balance, required super.state})
    : super(store: MemorySaveStore());

  double time = 100;

  @override
  double now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final balance = loadBalance();

  // R-DRUGI-1 (owner, 24.12.2026): the right clock used to start by itself
  // half a round after the left one.
  for (final (name, tapped) in [('left', 0), ('right', 1)]) {
    test('a tap on the $name clock never starts the other one', () {
      final c = _TimedController(
        balance: balance,
        state: GameState()
          ..tutorialDone = true
          ..perks.add('secondClock')
          ..secondClockOn = true,
      );
      expect(c.clocks, hasLength(2));
      c.onPointerDown(Duration.zero, clock: tapped);
      expect(c.clocks[tapped].round.phase, RoundPhase.running);
      // Past the whole round and into the next one.
      final end = c.time + balance.round.target * 1.5;
      while (c.time < end) {
        c.time += 1 / 60;
        c.tick();
        expect(c.clocks[1 - tapped].round.phase, RoundPhase.waiting);
      }
    });
  }
}
