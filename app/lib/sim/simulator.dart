import 'dart:math' as math;

import '../balance/balance.dart';
import '../engine/game_engine.dart';
import '../model/economy.dart';
import '../model/game_state.dart';
import '../model/grading.dart';

/// Rewarded-ad offers the simulated player always takes (docs/03 §5).
class SimAds {
  const SimAds({
    this.turboMultiplier = 2,
    this.turboDuration = 1800,
    this.turboMaxStock = 14400,
    this.bagSeconds = 300,
    this.bagCooldown = 1800,
    this.goldenCooldown = 1800,
    this.rescueMinStreak = 15,
    this.rescueCooldown = 900,
  });

  factory SimAds.fromBalance(AdsConfig a) => SimAds(
    turboMultiplier: a.turboMultiplier,
    turboDuration: a.turboDuration,
    turboMaxStock: a.turboMaxStock,
    bagSeconds: a.bagProductionSeconds,
    bagCooldown: a.bagCooldown,
    goldenCooldown: a.goldenCooldown,
    rescueMinStreak: a.rescueMinStreak,
    rescueCooldown: a.rescueCooldown,
  );

  final double turboMultiplier;
  final double turboDuration;
  final double turboMaxStock;
  final double bagSeconds;
  final double bagCooldown;
  final double goldenCooldown;
  final int rescueMinStreak;
  final double rescueCooldown;
}

class SimConfig {
  const SimConfig({
    this.hours = 8,
    this.sigma = 0.030,
    this.idleAfterMinutes,
    this.chronons = 0,
    this.seed = 10,
    this.ads,
    this.skillFutureWeight = 0,
    this.blind = false,
    this.blindSpread = 1.5,
    this.buys = true,
  });

  /// False: the bot never shops by itself, [Simulator.onStep] does
  /// (tool/autobuyer_sim.dart models a player who looks in rarely).
  final bool buys;

  /// Plays every round blind (docs/02 §10): pays the mode's multiplier,
  /// timing spread ×[blindSpread] (docs/13 assumes ×1.5).
  final bool blind;
  final double blindSpread;

  /// How much more than its in-run payback the bot values a skill that
  /// survives the paradox (0: only this run counts).
  final double skillFutureWeight;

  final double hours;

  /// Player's timing spread in real seconds.
  final double sigma;

  /// Tap only for the first N minutes, then only buy.
  final double? idleAfterMinutes;
  final int chronons;
  final int seed;
  final SimAds? ads;
}

class HourSample {
  const HourSample(this.hour, this.passive, this.active, this.earned);
  final double hour;
  final double passive;
  final double active;
  final double earned;
}

class SimResult {
  final Map<String, double> firstGenerator = {};
  final List<(double, String, int)> skillLog = [];
  final List<HourSample> hourly = [];
  final List<double> buyTimes = [];
  final List<(double, double)> earnedLog = [];
  final List<(double, String)> adLog = [];
  late GameState state;

  double earnedAt(double t) {
    var best = 0.0;
    for (final (tt, e) in earnedLog) {
      if (tt > t) break;
      best = e;
    }
    return best;
  }

  double timeTo(double target) {
    for (final (tt, e) in earnedLog) {
      if (e >= target) return tt;
    }
    return double.infinity;
  }
}

/// A greedy bot that plays the game with the real economy code (T-4), the
/// Dart port of `design/sim.py`. It taps with a normal timing error, buys
/// whatever pays back fastest, catches every golden second and (optionally)
/// takes every rewarded offer.
class Simulator {
  /// [state] continues an existing game (multi-day runs); by default a
  /// fresh one with [SimConfig.chronons].
  Simulator(this.b, this.cfg, {GameState? state})
    : rnd = math.Random(cfg.seed),
      s = state ?? (GameState()..chronons = cfg.chronons) {
    e = GameEngine(b, s, random: math.Random(cfg.seed * 7919 + 1));
  }

  final Balance b;
  final SimConfig cfg;
  final math.Random rnd;
  final GameState s;
  late final GameEngine e;
  Economy get econ => e.econ;

  // ------------------------------------------------- analytic estimates --

  double _passive() => econ.passive();

  /// Mean combo streak over renewal cycles (design/sim.py avg_streak).
  static double avgStreak(double inc, double pMiss, int cap) {
    if (inc <= 0) return 0;
    if (pMiss <= 1e-12) return cap.toDouble();
    final q = 1 - pMiss;
    final kCap = math.max(1, (cap / inc).ceil());
    var total = 0.0;
    for (var k = 1; k < kCap; k++) {
      total += math.pow(q, k) * inc * k;
    }
    total += cap * math.pow(q, kCap) / (1 - q);
    return pMiss * total;
  }

  bool get _blind => cfg.blind && e.blindUnlocked();

  double get _sigma => _blind ? cfg.sigma * cfg.blindSpread : cfg.sigma;

  double get _mode => _blind ? e.blindMultiplier() : 1;

  TierOdds _playerOdds() =>
      econ.odds(_sigma, econ.playerWindows(), luck: econ.luckChance());

  static final _ladderCache = <String, double>{};

  /// Mean multiplier steps under the ladder: the stationary state of the
  /// climb (0…cap), a Shield charge taking a miss as often as the hits
  /// refill one. Under "Short fuse" a GREAT or GOOD breaks it like a miss.
  double _ladderSteps(ComboLadder l, TierOdds o) {
    final fuse = econ.ruleOn('shortFuse');
    final cap = econ.comboCap();
    final pJ = math.min(o.perfect, pWithin(b.jackpot.window, _sigma));
    final pM = 1 - o.hit;
    final recharge = s.perks.contains('shieldRecharge')
        ? b.perk('shieldRecharge').params['steps']!
        : l.rechargeHits.toDouble();
    final pReset = econ.shieldCharges() > 0
        ? math.max(0.0, pM - o.hit / recharge)
        : pM;
    final floor = s.perks.contains('comboFloor')
        ? b.perk('comboFloor').params['floor']!.round()
        : 0;
    final good = l.steps['good']!;
    String r(double x) => x.toStringAsFixed(4);
    final key =
        '$cap ${r(o.perfect)} ${r(o.great)} ${r(o.good)} ${r(pJ)} '
        '${r(pReset)} $floor $good $fuse';
    return _ladderCache.putIfAbsent(key, () {
      var dist = List<double>.filled(cap + 1, 1 / (cap + 1));
      for (var it = 0; it < 400; it++) {
        final next = List<double>.filled(cap + 1, 0);
        for (var c = 0; c <= cap; c++) {
          final m = dist[c];
          if (m == 0) continue;
          int to(int d) => (c + d).clamp(0, cap);
          next[to(l.steps['perfect']!)] += m * (o.perfect - pJ);
          next[to(l.steps['perfect']! + l.jackpot)] += m * pJ;
          if (fuse) {
            next[math.min(c, floor)] += m * (o.great + o.good);
          } else {
            next[to(l.steps['great']!)] += m * o.great;
            next[to(good)] += m * o.good;
          }
          next[math.min(c, floor)] += m * pReset;
          next[c] += m * (pM - pReset);
        }
        dist = next;
      }
      var mean = 0.0;
      for (var c = 0; c <= cap; c++) {
        mean += c * dist[c];
      }
      return mean;
    });
  }

  double _activeIncome(double passive) {
    final o = _playerOdds();
    var pMiss = 1 - o.hit;
    // Expected combo steps per round (docs/02 §2).
    final inc =
        o.perfect * b.tier('perfect').comboStep +
        o.great * b.tier('great').comboStep +
        o.good * b.tier('good').comboStep;
    if (econ.shieldCharges() > 0) {
      pMiss = pMiss * math.max(0.0, 1 - (inc / 10) / math.max(1e-9, pMiss));
    }
    final ladder = b.combo.ladder;
    final combo =
        1 +
        b.combo.multiplierPerStep *
            (ladder != null
                ? _ladderSteps(ladder, o)
                : avgStreak(inc, pMiss, econ.comboCap()));
    final flat =
        econ.expectedReward(o) *
        econ.strikePower() *
        econ.permanentMultiplier();
    final echo =
        econ.echoSeconds() *
        (o.perfect +
            o.great * b.tier('great').echoShare +
            o.good * b.tier('good').echoShare) *
        passive;
    // The 10.00 jackpot: its own window, never widened (docs/02 §2).
    final jackpot =
        pWithin(b.jackpot.window, _sigma) *
        b.jackpot.productionSeconds *
        passive;
    return (flat + echo + jackpot) * combo * _mode / econ.roundSeconds();
  }

  double _goldenStrength() {
    final o = _playerOdds();
    final ts = b.golden.tierStrength;
    return (o.perfect * ts['perfect']! +
            o.great * ts['great']! +
            o.good * ts['good']!) *
        econ.goldenStrengthFactor();
  }

  double _goldenInterval() =>
      (b.golden.intervalMin + b.golden.intervalMax) /
      2 *
      econ.goldenIntervalFactor();

  double totalIncome(bool idle) {
    final p = _passive();
    if (idle) return p;
    final active = _activeIncome(p);
    final total = p + active;
    final str = _goldenStrength();
    final iv = _goldenInterval();
    final fr = b.golden.effect('frenzy');
    final lucky = b.golden.effect('lucky');
    final hot = b.golden.effect('hotHand');
    // The upgrades raise the multiplier, not the time (R-ZLOTA-3); the
    // product, all that counts here, is the same.
    final frenzyShare = fr.weight * fr.duration * str / iv;
    final luckyIncome = lucky.weight * lucky.productionSeconds * str * p / iv;
    // Hot hand: the hits pay ×multiplier for a while (all PERFECT is a
    // small extra, left out).
    final hotIncome =
        active * (hot.multiplier - 1) * hot.weight * hot.duration * str / iv;
    return total * (1 + (fr.multiplier - 1) * frenzyShare) +
        luckyIncome +
        hotIncome;
  }

  // ------------------------------------------------------------- buying --

  /// Analysis hooks (tool/skill_report.dart): what one more [kind] [key]
  /// adds to the income, and the shop right now.
  double gainOf(String kind, String key, {bool idle = false}) =>
      _gainOf(kind, key, idle);
  Iterable<(String, String, double)> candidates() => _candidates();

  /// Called after each step's purchases with the play time in seconds.
  void Function(double t)? onStep;

  Iterable<(String, String, double)> _candidates() sync* {
    for (final g in b.generators) {
      if (!econ.generatorUnlocked(g.id)) continue;
      // Milestones and synergies come free with the units (R-ULEP-1):
      // a unit that crosses one is worth that much more here.
      yield ('gen', g.id, econ.generatorCost(g.id));
    }
    for (final sk in b.skills) {
      if (sk.id == 'ticking') continue; // no income effect
      final c = econ.skillCost(sk.id);
      if (c != null) yield ('skill', sk.id, c);
    }
  }

  double _gainOf(String kind, String key, bool idle) {
    final before = totalIncome(idle);
    void apply(int d) {
      switch (kind) {
        case 'gen':
          s.owned[key] = econ.owned(key) + d;
        case 'skill':
          s.skills[key] = econ.level(key) + d;
      }
    }

    if (kind == 'skill' &&
        idle &&
        !{'wideEye', 'magnet', 'luck'}.contains(key)) {
      return 0;
    }
    apply(1);
    final after = totalIncome(idle);
    apply(-1);
    return after - before;
  }

  void _buy(String kind, String key) {
    switch (kind) {
      case 'gen':
        e.buyGenerators(key, 1);
      case 'skill':
        e.buySkill(key);
    }
  }

  double _gauss() {
    final u1 = 1 - rnd.nextDouble();
    final u2 = rnd.nextDouble();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }

  // -------------------------------------------------------------- run --

  SimResult run() {
    final res = SimResult()..state = s;
    final ads = cfg.ads;
    var t = 0.0;
    var nextHour = 3600.0;
    var nextBag = 0.0, nextAdGolden = 0.0, nextRescue = 0.0;
    var turboUntil = -1.0;
    final end = cfg.hours * 3600;
    while (t < end) {
      final idle =
          cfg.idleAfterMinutes != null && t >= cfg.idleAfterMinutes! * 60;
      e.turbo = ads != null && t < turboUntil ? ads.turboMultiplier : 1;
      e.goldenEnabled = !idle;
      final dt = idle ? 5.0 : econ.roundSeconds();
      // Passive income and effect timers for the whole round, as the game's
      // own tick does (T-4: no second copy of the rules here).
      e.tick(dt);
      if (!idle) {
        if (ads != null) {
          if (turboUntil - t < 60) {
            turboUntil = math.min(
              math.max(turboUntil, t) + ads.turboDuration,
              t + ads.turboMaxStock,
            );
            res.adLog.add((t, 'turbo'));
          }
          if (t >= nextBag) {
            final f = e.frenzy, tu = e.turbo;
            e.frenzy = 1;
            e.turbo = 1;
            s.earn(e.passive() * ads.bagSeconds);
            e.frenzy = f;
            e.turbo = tu;
            nextBag = t + ads.bagCooldown;
            res.adLog.add((t, 'bag'));
          }
          if (t >= nextAdGolden && e.goldenVisibleLeft == 0 && !e.goldenArmed) {
            e.summonGolden();
            nextAdGolden = t + ads.goldenCooldown;
            res.adLog.add((t, 'golden'));
          }
        }
        // The bot catches every golden clock; the next round is golden.
        e.claimGolden();
        e.onRoundStart();
        final err = _gauss() * _sigma;
        final o = e.resolveRound(grade(err, econ.playerWindows()), mode: _mode);
        if (ads != null &&
            o.comboBroken &&
            o.streakBefore >= ads.rescueMinStreak &&
            t >= nextRescue) {
          s.comboStreak = o.streakBefore;
          nextRescue = t + ads.rescueCooldown;
          res.adLog.add((t, 'rescue'));
        }
      }
      t += dt;
      e.turbo = 1;
      final frenzyNow = e.frenzy;
      e.frenzy = 1;
      // Greedy: best payback first, while affordable.
      while (cfg.buys) {
        (double, String, String, double)? best;
        final income = math.max(1e-9, totalIncome(idle));
        for (final (kind, key, cost) in _candidates()) {
          var d = _gainOf(kind, key, idle);
          if (d <= 0) continue;
          if (kind == 'skill') d *= 1 + cfg.skillFutureWeight;
          final score = cost / d + math.max(0.0, cost - s.tiki) / income;
          if (best == null || score < best.$1) best = (score, kind, key, cost);
        }
        if (best == null || best.$4 > s.tiki) break;
        final (_, kind, key, _) = best;
        _buy(kind, key);
        res.buyTimes.add(t);
        if (kind == 'gen') res.firstGenerator.putIfAbsent(key, () => t);
        if (kind == 'skill') res.skillLog.add((t, key, econ.level(key)));
      }
      onStep?.call(t);
      e.frenzy = frenzyNow;
      res.earnedLog.add((t, s.earnedTotal));
      if (t >= nextHour) {
        final base = _passive();
        res.hourly.add(
          HourSample(t / 3600, base, totalIncome(idle) - base, s.earnedTotal),
        );
        nextHour += 3600;
      }
    }
    return res;
  }
}
