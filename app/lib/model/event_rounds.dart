/// Christmas event "Wigilia u Babci" (docs/23): round variants, what wins
/// a round in each of them, the twelve dishes and how many wins each one
/// asks of this player. Pure Dart, a test implementation: nothing in the
/// game uses it yet.
///
/// Every variant keeps the core of the game, a tap on time, and changes
/// one thing about it:
///
/// | Variant | What changes |
/// |---|---|
/// | wafer (Opłatek) | two taps a round: 2.50 and 5.00 |
/// | blizzard (Zamieć) | snow covers the digits and the ring at 3.2–3.6 s |
/// | sleigh (Kulig) | the stopwatch runs ×1.5: 5.00 on the dial after 3.33 s |
/// | shifted (Babcia przestawiła zegar) | the target is 3.00–8.00, shown before the round |
/// | minute (Dwanaście potraw) | 12 rounds whose times must add up to 60.00 |
library;

import 'dart:math' as math;

import 'grading.dart';

enum EventVariant { wafer, blizzard, sleigh, shifted, minute }

/// What has to happen for a round (or a 12-round minute) to count.
enum WinRule {
  /// Every tap of the round GOOD or better.
  allGood,

  /// Every tap of the round GREAT or better.
  allGreat,

  /// The twelve times of a minute add up to 60.00 within the GOOD window.
  sumGood,

  /// … within the GREAT window.
  sumGreat,

  /// A Christmas gift caught (the seasonal item in place of the golden
  /// clock).
  gift,

  /// An exact 5.00 in an ordinary round (the jackpot window).
  jackpot,
}

/// One round of a variant: where on the dial the player has to tap.
class VariantRound {
  const VariantRound({required this.targets, this.speed = 1, this.hideAt});

  /// Dial times to tap, in order.
  final List<double> targets;

  /// Dial seconds per real second.
  final double speed;

  /// Dial time at which snow covers the digits and the ring, or null.
  final double? hideAt;

  /// Real seconds the round takes, the result pause included.
  double realSeconds(double resultPause) => targets.last / speed + resultPause;

  /// Real seconds the player has to time without seeing the dial.
  double get blindSeconds =>
      hideAt == null ? 0 : math.max(0, targets.last - hideAt!) / speed;
}

/// Variant rules: the numbers a designer tunes.
abstract final class Variants {
  static const waferFirst = 2.5;
  static const target = 5.0;
  static const blizzardFrom = 3.2;
  static const blizzardTo = 3.6;
  static const sleighSpeed = 1.5;
  static const shiftedMin = 3.0;
  static const shiftedMax = 8.0;

  /// Shifted targets come in quarter seconds: 3.00, 3.25 … 8.00.
  static const shiftedStep = 0.25;
  static const minuteRounds = 12;

  /// A round nobody taps ends this long after its last target (R-RUNDA-5).
  static const autoEndAfter = 0.3;

  static VariantRound roll(EventVariant v, math.Random rng) => switch (v) {
    EventVariant.wafer => const VariantRound(targets: [waferFirst, target]),
    EventVariant.blizzard => VariantRound(
      targets: const [target],
      hideAt: blizzardFrom + rng.nextDouble() * (blizzardTo - blizzardFrom),
    ),
    EventVariant.sleigh => const VariantRound(
      targets: [target],
      speed: sleighSpeed,
    ),
    EventVariant.shifted => VariantRound(
      targets: [
        shiftedMin +
            rng.nextInt(((shiftedMax - shiftedMin) / shiftedStep).round() + 1) *
                shiftedStep,
      ],
    ),
    EventVariant.minute => const VariantRound(targets: [target]),
  };
}

/// A judged variant round.
class VariantResult {
  const VariantResult(this.grades);

  /// One grade per target, in order; a target nobody tapped is a miss.
  final List<Grade> grades;

  bool meets(Tier worst) =>
      grades.every((g) => g.tier != Tier.miss && g.tier.index <= worst.index);
}

/// Grades the taps of a round in dial time. Each tap goes to the nearest
/// target still free (a wafer tap at 2.6 is the first one, at 4.9 the
/// second). Extra taps are ignored, like taps after a result.
VariantResult judgeRound(VariantRound r, List<double> taps, Windows w) {
  final free = [for (var i = 0; i < r.targets.length; i++) i];
  final errors = List<double?>.filled(r.targets.length, null);
  for (final t in taps) {
    if (free.isEmpty) break;
    free.sort(
      (a, b) => (t - r.targets[a]).abs().compareTo((t - r.targets[b]).abs()),
    );
    final i = free.removeAt(0);
    errors[i] = t - r.targets[i];
  }
  return VariantResult([
    for (final e in errors)
      e == null
          ? const Grade(Tier.miss, Variants.autoEndAfter, MissKind.noTap)
          : grade(e, w),
  ]);
}

/// Twelve rounds of "Dwanaście potraw": the times add up, the screen shows
/// the running sum, and a late round can be made up by an early one.
class MinuteRun {
  final List<double> times = [];

  bool get done => times.length >= Variants.minuteRounds;
  double get sum => times.fold(0, (a, b) => a + b);
  double get goal => Variants.minuteRounds * Variants.target;

  /// What the next round should stop at to land on 60.00 (the player has
  /// to work it out from the running sum; the game does not show it).
  double get nextIdeal =>
      goal - sum - (Variants.minuteRounds - times.length - 1) * Variants.target;

  /// Adds one round: the dial time of the tap, or null for no tap.
  void add(double? tap) =>
      times.add(tap ?? Variants.target + Variants.autoEndAfter);

  /// The finished minute's error, `sum − 60.00`.
  double get error => sum - goal;

  bool meets(WinRule rule, Windows w) =>
      done &&
      error.abs() <
          switch (rule) {
            WinRule.sumGreat => w.great,
            _ => w.good,
          };
}

/// One plate on the table.
class EventDish {
  const EventDish(
    this.id,
    this.opensOn,
    this.variant,
    this.rule, {
    this.maxTarget = 30,
  });

  final String id;

  /// Day of the event the plate uncovers (0 = 18.12).
  final int opensOn;

  /// Null for the dishes played in ordinary rounds (gift, jackpot).
  final EventVariant? variant;
  final WinRule rule;
  final int maxTarget;
}

/// The twelve dishes (docs/23 §3): each variant gets an easier and
/// a harder one, the carp swims from the first day.
const eventDishes = [
  EventDish('barszcz', 0, EventVariant.wafer, WinRule.allGood),
  EventDish('uszka', 0, EventVariant.wafer, WinRule.allGreat),
  EventDish('karp', 0, null, WinRule.gift, maxTarget: 2),
  EventDish('pierogi', 1, EventVariant.blizzard, WinRule.allGood),
  EventDish('kapusta', 1, EventVariant.blizzard, WinRule.allGreat),
  EventDish('grzybowa', 2, EventVariant.sleigh, WinRule.allGood),
  EventDish('sledzie', 2, EventVariant.sleigh, WinRule.allGreat),
  EventDish('kompot', 3, EventVariant.shifted, WinRule.allGood),
  EventDish('kutia', 3, EventVariant.shifted, WinRule.allGreat),
  EventDish('pierniki', 4, EventVariant.minute, WinRule.sumGood, maxTarget: 1),
  EventDish('makowiec', 4, EventVariant.minute, WinRule.sumGreat, maxTarget: 1),
  EventDish('sernik', 5, null, WinRule.jackpot, maxTarget: 10),
];

/// Mean real seconds between two gifts while the carp is not caught: half
/// the golden clock's usual 5–15 min, so two gifts take about a quarter
/// of an hour of play, not half an hour.
const eventGiftEvery = 300.0;

/// How a player's taps change in a variant. These are assumptions, not
/// measurements; the browser prototype (docs/wizualizacje/23-warianty.html)
/// is there to check them on real people.
class TapModel {
  const TapModel({
    this.twoTapSpread = 1.1,
    this.blindCv = 0.06,
    this.newTargetSpread = 1.1,
    this.minuteCorrection = 0.8,
  });

  /// Two targets in one round split attention: errors ×1.1.
  final double twoTapSpread;

  /// Timing without seeing the dial: the error grows with the hidden time
  /// (Weber's law), σ = cv · hidden seconds, on top of the usual error.
  final double blindCv;

  /// A target other than 5.00 is less practiced: errors ×1.1.
  final double newTargetSpread;

  /// Of the time a minute is behind (or ahead), the share the player puts
  /// right in the next round.
  final double minuteCorrection;
}

/// What the planner knows about the player.
class EventPlayer {
  const EventPlayer({
    required this.recentErrors,
    required this.windows,
    required this.jackpotWindow,
    this.resultPause = 0.7,
    this.goldenEvery = eventGiftEvery,
    this.giftCatchShare = 0.8,
    this.model = const TapModel(),
  });

  /// The player's last tapped errors in ordinary rounds (seconds).
  final List<double> recentErrors;
  final Windows windows;
  final double jackpotWindow;
  final double resultPause;

  /// Mean real seconds between two gifts (golden `intervalMin/Max`).
  final double goldenEvery;

  /// Share of gifts the player catches.
  final double giftCatchShare;
  final TapModel model;

  /// A player with fewer taps is planned as a newcomer, like challenges.
  static const minTaps = 20;
  static const newcomerSigma = 0.075;

  /// One tap of this player in an ordinary round, in real seconds.
  double baseError(math.Random rng) => recentErrors.length >= minTaps
      ? recentErrors[rng.nextInt(recentErrors.length)]
      : gauss(rng) * newcomerSigma;

  /// One tap at [target] of round [r], as an error in dial seconds.
  double tapError(VariantRound r, math.Random rng, {required bool twoTaps}) {
    var e = baseError(rng);
    if (twoTaps) e *= model.twoTapSpread;
    if (r.targets.last != Variants.target) e *= model.newTargetSpread;
    if (r.hideAt != null) e += gauss(rng) * model.blindCv * r.blindSeconds;
    // The player times in real seconds; the dial shows them × speed.
    return e * r.speed;
  }
}

double gauss(math.Random rng) =>
    math.sqrt(-2 * math.log(1 - rng.nextDouble())) *
    math.cos(2 * math.pi * rng.nextDouble());

/// Plays a variant for the simulations: the real seconds it took to get
/// [wins] wins, capped at [limit].
abstract final class EventSim {
  /// One round (or for [EventVariant.minute] one whole minute) of [d]:
  /// whether it won and the real seconds it took.
  static (bool, double) attempt(EventDish d, EventPlayer p, math.Random rng) {
    final w = p.windows;
    switch (d.rule) {
      case WinRule.gift:
        // The gift arrives on its own; the time is the wait for it.
        final wait = -math.log(1 - rng.nextDouble()) * p.goldenEvery;
        return (rng.nextDouble() < p.giftCatchShare, wait);
      case WinRule.jackpot:
        final e = p.baseError(rng);
        return (e.abs() < p.jackpotWindow, Variants.target + p.resultPause);
      case WinRule.sumGood || WinRule.sumGreat:
        final run = MinuteRun();
        var seconds = 0.0;
        while (!run.done) {
          final r = Variants.roll(EventVariant.minute, rng);
          // The player aims at 5.00 plus the share of the gap they fix.
          final aim =
              Variants.target +
              p.model.minuteCorrection * (run.nextIdeal - Variants.target);
          final e = p.tapError(r, rng, twoTaps: false);
          run.add(aim + e);
          seconds += aim + p.resultPause;
        }
        return (run.meets(d.rule, w), seconds);
      case WinRule.allGood || WinRule.allGreat:
        final r = Variants.roll(d.variant!, rng);
        final two = r.targets.length > 1;
        final taps = [
          for (final t in r.targets) t + p.tapError(r, rng, twoTaps: two),
        ];
        final worst = d.rule == WinRule.allGood ? Tier.good : Tier.great;
        return (
          judgeRound(r, taps, w).meets(worst),
          r.realSeconds(p.resultPause),
        );
    }
  }

  /// Wins of [d] in [seconds] of play.
  static int winsIn(
    EventDish d,
    EventPlayer p,
    double seconds,
    math.Random rng,
  ) {
    var t = 0.0;
    var wins = 0;
    while (true) {
      final (won, s) = attempt(d, p, rng);
      t += s;
      if (t > seconds) return wins;
      if (won) wins++;
    }
  }

  /// Real seconds to get [wins] wins of [d], at most [limit].
  static double secondsTo(
    EventDish d,
    EventPlayer p,
    int wins,
    math.Random rng, {
    double limit = 3600,
  }) {
    var t = 0.0;
    var n = 0;
    while (n < wins && t < limit) {
      final (won, s) = attempt(d, p, rng);
      t += s;
      if (won) n++;
    }
    return math.min(t, limit);
  }
}

/// How many wins a dish asks of this player: what they reach in
/// [reachShare] of simulated sessions of [seconds] play, like challenges
/// (R-WYZ-2). Never 0: a plate always needs at least one win.
abstract final class EventPlanner {
  static const trials = 160;

  static int target(
    EventDish d,
    EventPlayer p,
    math.Random rng, {
    double seconds = 240,
    double reachShare = 0.6,
  }) {
    // A minute is one long attempt, a gift comes when it comes: one win.
    if (d.maxTarget <= 1) return 1;
    if (d.rule == WinRule.gift) return d.maxTarget;
    final results = [
      for (var t = 0; t < trials; t++) EventSim.winsIn(d, p, seconds, rng),
    ]..sort();
    final n = results[((1 - reachShare) * (trials - 1)).floor()];
    return n.clamp(1, d.maxTarget);
  }
}
