import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/model/event_rounds.dart';
import 'package:hit10/model/grading.dart';

import 'helpers.dart';

/// docs/23: the Christmas event's round variants (test implementation).
void main() {
  final b = loadBalance();
  final w = Windows(
    perfect: b.tier('perfect').window,
    great: b.tier('great').window,
    good: b.tier('good').window,
  );

  EventPlayer player(double sigma, {TapModel model = const TapModel()}) {
    final r = math.Random((sigma * 1e4).round());
    return EventPlayer(
      recentErrors: [for (var i = 0; i < 2000; i++) gauss(r) * sigma],
      windows: w,
      jackpotWindow: b.jackpot.window,
      resultPause: b.round.resultPause,
      model: model,
    );
  }

  EventDish dish(String id) => eventDishes.firstWhere((d) => d.id == id);

  group('rules of a round', () {
    test('wafer: both taps count, in either order of arrival', () {
      const r = VariantRound(targets: [2.5, 5.0]);
      expect(judgeRound(r, [2.51, 4.98], w).meets(Tier.good), isTrue);
      expect(judgeRound(r, [2.51, 4.98], w).meets(Tier.great), isTrue);
      // A second tap close to 2.50 still goes to the free 5.00: a miss.
      expect(judgeRound(r, [2.51, 2.6], w).meets(Tier.good), isFalse);
      // One tap only: the other target is a miss.
      expect(judgeRound(r, [4.99], w).meets(Tier.good), isFalse);
      expect(judgeRound(r, [2.45, 5.0], w).grades.first.tier, Tier.good);
    });

    test('sleigh: graded on the dial, so real errors count ×1.5', () {
      final r = Variants.roll(EventVariant.sleigh, math.Random(1));
      expect(r.speed, 1.5);
      expect(r.realSeconds(0), closeTo(5 / 1.5, 1e-9));
      // 20 ms late in real time is 30 ms on the dial: GOOD, not GREAT.
      final g = judgeRound(r, [5 + 0.02 * r.speed], w).grades.single;
      expect(g.tier, Tier.good);
    });

    test('blizzard: snow comes at 3.2–3.6 s, 1.4–1.8 s before 5.00', () {
      final rng = math.Random(2);
      for (var i = 0; i < 200; i++) {
        final r = Variants.roll(EventVariant.blizzard, rng);
        expect(r.hideAt, inInclusiveRange(3.2, 3.6));
        expect(r.blindSeconds, inInclusiveRange(1.4, 1.8));
      }
    });

    test('shifted: targets 3.00–8.00 in quarter seconds, all of them', () {
      final rng = math.Random(3);
      final seen = <double>{};
      for (var i = 0; i < 2000; i++) {
        final t = Variants.roll(EventVariant.shifted, rng).targets.single;
        expect(t, inInclusiveRange(3.0, 8.0));
        expect((t * 4) % 1, 0);
        seen.add(t);
      }
      expect(seen.length, 21);
    });

    test('minute: 12 times add up to 60.00, a late round can be made up', () {
      final run = MinuteRun();
      for (var i = 0; i < 11; i++) {
        run.add(5.04);
      }
      // 11 × 5.04 = 55.44: the last round has to stop at 4.56.
      expect(run.nextIdeal, closeTo(4.56, 1e-9));
      run.add(4.57);
      expect(run.done, isTrue);
      expect(run.error, closeTo(0.01, 1e-9));
      expect(run.meets(WinRule.sumGreat, w), isTrue);
      final late = MinuteRun();
      for (var i = 0; i < 12; i++) {
        late.add(i == 5 ? null : 5.0); // a round nobody tapped: 5.30
      }
      expect(late.error, closeTo(0.3, 1e-9));
      expect(late.meets(WinRule.sumGood, w), isFalse);
    });
  });

  group('the table', () {
    test('12 dishes, 2 per variant, uncovered by 23.12', () {
      expect(eventDishes, hasLength(12));
      for (final v in EventVariant.values) {
        expect(eventDishes.where((d) => d.variant == v), hasLength(2));
      }
      expect(eventDishes.map((d) => d.opensOn).reduce(math.max), 5);
      expect(eventDishes.map((d) => d.id).toSet(), hasLength(12));
    });
  });

  // Feasibility: every dish, for players from 20 ms to 150 ms of typical
  // error, asks at least one win and takes minutes, not hours.
  group('feasibility', () {
    const sigmas = [0.02, 0.04, 0.06, 0.08, 0.10, 0.15];
    for (final d in eventDishes) {
      test(d.id, () {
        final rng = math.Random(d.id.hashCode);
        for (final s in sigmas) {
          final p = player(s);
          final n = EventPlanner.target(d, p, rng);
          expect(n, greaterThanOrEqualTo(1));
          final mins = [
            for (var i = 0; i < 200; i++) EventSim.secondsTo(d, p, n, rng) / 60,
          ]..sort();
          final median = mins[100], p90 = mins[180];
          // The gift comes when it comes: about every 5 min.
          final (mMax, pMax) = d.rule == WinRule.gift ? (15, 35) : (6, 20);
          expect(median, lessThan(mMax), reason: '${d.id} σ=$s median');
          expect(p90, lessThan(pMax), reason: '${d.id} σ=$s 90th');
        }
      });
    }

    test('a whole table is about an hour of play for everyone', () {
      final rng = math.Random(5);
      for (final s in sigmas) {
        final p = player(s);
        var total = 0.0;
        for (final d in eventDishes) {
          final n = EventPlanner.target(d, p, rng);
          final runs = [
            for (var i = 0; i < 60; i++) EventSim.secondsTo(d, p, n, rng),
          ]..sort();
          total += runs[30];
        }
        expect(total / 60, inInclusiveRange(25, 75), reason: 'σ=$s');
      }
    });

    test('the minute needs the correction: without it, it is a lottery', () {
      final d = dish('makowiec');
      double share(TapModel m) {
        final p = player(0.06, model: m);
        final rng = math.Random(6);
        var won = 0;
        for (var i = 0; i < 2000; i++) {
          if (EventSim.attempt(d, p, rng).$1) won++;
        }
        return won / 2000;
      }

      final fixing = share(const TapModel());
      final blind = share(const TapModel(minuteCorrection: 0));
      expect(fixing, greaterThan(0.3));
      expect(blind, lessThan(0.15));
    });

    test('snow evens players out: blizzard is the best variant for 150 ms', () {
      final rng = math.Random(8);
      double share(String id, double s) {
        final p = player(s);
        var won = 0;
        for (var i = 0; i < 3000; i++) {
          if (EventSim.attempt(dish(id), p, rng).$1) won++;
        }
        return won / 3000;
      }

      expect(share('pierogi', 0.15), greaterThan(share('barszcz', 0.15)));
      expect(share('pierogi', 0.02), lessThan(share('barszcz', 0.02)));
    });
  });
}
