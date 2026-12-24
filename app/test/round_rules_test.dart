import 'dart:math' as math;

import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/model/grading.dart';
import 'package:hit10/model/settings.dart';
import 'package:hit10/persistence/save_codec.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Random that returns a fixed sequence (loops).
class SeqRandom implements math.Random {
  SeqRandom(this.values);
  final List<double> values;
  int _i = 0;
  @override
  double nextDouble() => values[_i++ % values.length];
  @override
  int nextInt(int max) => (nextDouble() * max).floor();
  @override
  bool nextBool() => nextDouble() < 0.5;
}

const perfect = Grade(Tier.perfect, 0);
const great = Grade(Tier.great, 0.01);
const good = Grade(Tier.good, 0.04);
const early = Grade(Tier.miss, -1, MissKind.early);
const noTap = Grade(Tier.miss, 0.3, MissKind.noTap);

void main() {
  final b = loadBalance();
  late GameState s;
  late GameEngine e;

  GameEngine make(List<double> rolls) =>
      GameEngine(b, s, random: SeqRandom(rolls));

  setUp(() {
    s = GameState();
    e = make([0.99]);
  });

  group('combo (R-COMBO-1…3, docs/15)', () {
    // A PERFECT outside the 5.00 window (|error| ≥ 0.010 s).
    const perfect1 = Grade(Tier.perfect, 0.012);

    test('steps: PERFECT +1, GREAT and GOOD 0, a miss resets', () {
      s.skills['combo'] = 1; // cap 7
      expect(e.resolveRound(perfect1).streak, 1);
      expect(e.resolveRound(great).streak, 1);
      expect(e.resolveRound(good).streak, 1);
      expect(e.resolveRound(perfect1).streak, 2);
      final miss = e.resolveRound(early);
      expect(miss.streak, 0);
      expect(miss.comboBroken, isTrue);
    });

    test('an exact 5.00 fills the multiplier', () {
      s.skills['combo'] = 3; // cap 11
      final o = e.resolveRound(perfect); // error 0: the 5.00 window
      expect(o.streak, 11);
      expect(o.combo, closeTo(1 + 0.05 * 11, 1e-12));
      expect(s.lifetime.bestCombo, 11);
    });

    test('the multiplier stops at its cap: 5 + 2·level', () {
      for (var i = 0; i < 10; i++) {
        e.resolveRound(perfect1);
      }
      expect(s.comboStreak, 5);
      expect(e.comboMultiplier(), closeTo(1.25, 1e-12));
      s.skills['combo'] = 3;
      final o = e.resolveRound(perfect1);
      expect(o.streak, 6);
      expect(e.nextHitPayout(Tier.good), greaterThan(0));
    });

    test('combo multiplies the whole payout including echo (R-COMBO-3)', () {
      s.stats.rounds = 30; // past beginner's luck
      s.owned['grandma'] = 5; // 5/s
      s.skills.addAll({'echo': 2, 'combo': 10});
      s.comboStreak = 9; // → 10 after this PERFECT
      final o = e.resolveRound(perfect1);
      final echo = 2 * b.skill('echo').perLevel; // seconds of clock work
      expect(o.payout, closeTo((6 + echo * 0.6 * 5) * 1.5, 1e-9));
    });

    test('a Shield takes a miss and comes back every 10 hits', () {
      s.skills['shield'] = 1;
      s.shieldCharges = 1;
      s.comboStreak = 4;
      final o = e.resolveRound(early);
      expect(o.shieldUsed, isTrue);
      expect(s.comboStreak, 4);
      expect(s.shieldCharges, 0);
      for (var i = 0; i < 9; i++) {
        e.resolveRound(good);
      }
      expect(s.shieldCharges, 0);
      e.resolveRound(good); // the 10th hit
      expect(s.shieldCharges, 1);
    });

    test('a GOOD does not use a Shield', () {
      s.skills['shield'] = 1;
      s.shieldCharges = 1;
      s.comboStreak = 4;
      expect(e.resolveRound(good).shieldUsed, isFalse);
      expect(s.shieldCharges, 1);
    });

    test('Quick shield perk: a charge every 7 hits', () {
      s.perks.add('shieldRecharge');
      s.skills['shield'] = 1;
      for (var i = 0; i < 6; i++) {
        e.resolveRound(good);
      }
      expect(s.shieldCharges, 0);
      e.resolveRound(good);
      expect(s.shieldCharges, 1);
    });

    test('combo floor perk keeps 5 steps after a miss', () {
      s.perks.add('comboFloor');
      s.skills['combo'] = 5;
      s.comboStreak = 12;
      e.resolveRound(early);
      expect(s.comboStreak, 5);
    });

    test('Short fuse: a higher cap, but only PERFECTs keep it', () {
      s.loopRules.add('shortFuse');
      s.skills['combo'] = 5; // cap 15, here 25
      expect(e.econ.comboCap(), 25);
      e.resolveRound(perfect); // 5.00: straight to the cap
      expect(s.comboStreak, 25);
      expect(e.resolveRound(great).comboBroken, isTrue);
      expect(s.comboStreak, 0);
      e.resolveRound(const Grade(Tier.perfect, 0.012));
      expect(s.comboStreak, 1);
      e.resolveRound(good);
      expect(s.comboStreak, 0);
    });
  });

  group('luck and hot hand', () {
    test('luck bumps great→perfect, good→great, never a miss', () {
      s.skills['luck'] = 10; // 20 %
      e = make([0.1]);
      expect(e.resolveRound(great).tier, Tier.perfect);
      expect(e.resolveRound(good).tier, Tier.great);
      expect(e.resolveRound(early).tier, Tier.miss);
      e = make([0.5]);
      expect(e.resolveRound(great).tier, Tier.great);
    });

    test('hot hand turns every hit into perfect and pays ×10', () {
      s.stats.rounds = 30; // past beginner's luck
      final plain = e.hitPayout(perfect);
      e.hotHandLeft = 10;
      final o = e.resolveRound(good);
      expect(o.tier, Tier.perfect);
      expect(o.payout, closeTo(10 * plain * o.combo, 1e-6));
      expect(e.resolveRound(early).tier, Tier.miss);
    });
  });

  test('lifetime stats for achievements', () {
    e.resolveRound(perfect);
    e.resolveRound(perfect);
    e.resolveRound(great);
    e.resolveRound(early);
    e.resolveRound(noTap);
    e.resolveRound(noTap);
    final l = s.lifetime;
    expect(l.perfects, 2);
    expect(l.bestPerfectStreak, 2);
    expect(l.perfectStreak, 0);
    expect(l.earlyTaps, 1);
    expect(l.missedInARow, 2);
    expect(s.stats.recentErrors, hasLength(4)); // no-taps not recorded
  });

  group('golden second (R-ZLOTA-1…5)', () {
    test('appears after the interval, flies away after 12 s', () {
      final next = s.goldenNextAt;
      expect(next, inInclusiveRange(300, 900));
      s.playSeconds = next;
      expect(e.updateEffects(0.1), isTrue);
      expect(e.goldenVisibleLeft, 12);
      e.updateEffects(12);
      expect(e.goldenVisibleLeft, 0);
      expect(s.goldenNextAt, greaterThan(next));
    });

    test('caught → next round golden → effect scaled by tier', () {
      e = make([0.0]); // first effect in the list: frenzy
      e.summonGolden();
      expect(e.claimGolden(), isTrue);
      e.onRoundStart();
      expect(e.goldenRound, isTrue);
      final o = e.resolveRound(great);
      expect(o.golden!.effect, GoldenEffect.frenzy);
      expect(o.golden!.amount, closeTo(77 * 0.6, 1e-9));
      expect(e.frenzy, 7);
      e.updateEffects(77 * 0.6);
      expect(e.frenzy, 1);
    });

    group('upgrades give more, not longer (R-ZLOTA-3)', () {
      GoldenOutcome golden(Grade g) {
        s.goldenArmed = true;
        e.onRoundStart();
        return e.resolveRound(g).golden!;
      }

      void maxOut() {
        s.skills['goldenTouch'] = b.skill('goldenTouch').maxLevel;
        for (final id in ['pulsar', 'stationClock']) {
          s.clockLevels[id] = b.springs.titleLevels.last;
        }
      }

      test('Frenzy: the strongest one is ×21.3 for 115.5 s', () {
        e = make([0.0]);
        maxOut();
        s.expressCount = 4; // the next one is the Express
        final o = golden(perfect);
        expect(o.express, isTrue);
        expect(o.multiplier, closeTo(2 * (1 + 6 * 1.4 * 1.15), 1e-9));
        expect(e.frenzy, o.multiplier);
        expect(o.amount, closeTo(77 * 1.5, 1e-9));
        expect(
          o.amount,
          lessThanOrEqualTo(2 * b.golden.effect('frenzy').duration),
        );
      });

      test('the Express alone doubles the reward exactly', () {
        for (final (roll, mult) in [(0.0, 14.0), (0.99, 20.0)]) {
          e = make([roll]);
          s.clockLevels['stationClock'] = b.springs.titleLevels.last;
          s.expressCount = 4;
          expect(golden(perfect).multiplier, closeTo(mult, 1e-9));
        }
      });

      test('Hot hand: 60 s whatever the upgrades', () {
        e = make([0.99]);
        maxOut();
        final o = golden(perfect);
        expect(o.effect, GoldenEffect.hotHand);
        expect(o.amount, closeTo(60, 1e-9));
        expect(e.hotHandMultiplier, closeTo(1 + 9 * 1.4 * 1.15, 1e-9));
      });

      test('a second Frenzy adds its time and keeps the stronger ×', () {
        e = make([0.0]);
        maxOut();
        s.expressCount = 4;
        final strong = golden(perfect).multiplier;
        golden(perfect); // a plain one on top
        expect(e.frenzyLeft, closeTo(2 * 77 * 1.5, 1e-9));
        expect(e.frenzy, strong);
        e.updateEffects(1000);
        expect(e.frenzy, 1);
        // Over: the next one starts from its own multiplier.
        expect(golden(perfect).multiplier, lessThan(strong));
      });

      test('the multiplier survives a restart', () {
        e = make([0.0]);
        maxOut();
        final mult = golden(perfect).multiplier;
        final back = saveFromJsonString(
          saveToJsonString(SaveData(s, Settings())),
        ).state;
        expect(GameEngine(b, back).frenzy, closeTo(mult, 1e-9));
      });
    });

    test('lucky pays 600 s of clocks, whatever the bank', () {
      e = make([0.5]); // middle of the weights: lucky
      s.owned['grandma'] = 1; // 1/s → 600
      s.tiki = 0; // no cap on the bank any more
      e.summonGolden();
      e.claimGolden();
      e.onRoundStart();
      final o = e.resolveRound(perfect);
      expect(o.golden!.effect, GoldenEffect.lucky);
      expect(o.golden!.amount, closeTo(600, 1e-6));
    });

    test('a miss lets it escape', () {
      e.summonGolden();
      e.claimGolden();
      e.onRoundStart();
      expect(e.resolveRound(early).golden!.effect, isNull);
    });

    test('pausing a golden round keeps it armed', () {
      e.summonGolden();
      e.claimGolden();
      e.onRoundStart();
      e.onRoundCancelled();
      expect(e.goldenArmed, isTrue);
      expect(e.goldenRound, isFalse);
    });

    test('a caught clock survives a restart (app update)', () {
      e.summonGolden();
      e.claimGolden();
      e.frenzyLeft = 30;
      final back = saveFromJsonString(saveToJsonString(SaveData(s, Settings())))
          .state;
      final again = GameEngine(b, back, random: SeqRandom([0.99]));
      expect(again.goldenArmed, isTrue);
      expect(again.frenzyLeft, 30);
      expect(again.frenzy, greaterThan(1));
      again.onRoundStart();
      expect(again.goldenRound, isTrue);
      expect(again.resolveRound(perfect).golden, isNotNull);
      expect(again.goldenArmed, isFalse);
    });

    test('restarted during the golden round: still armed', () {
      e.summonGolden();
      e.claimGolden();
      e.onRoundStart();
      final back = saveFromJsonString(saveToJsonString(SaveData(s, Settings())))
          .state;
      expect(GameEngine(b, back).goldenArmed, isTrue);
    });

    test('disabled during the tutorial', () {
      e.goldenEnabled = false;
      s.playSeconds = s.goldenNextAt + 1;
      expect(e.updateEffects(0.1), isFalse);
    });
  });
}
