import 'dart:math' as math;

import '../balance/balance.dart';
import '../model/challenges.dart';
import '../model/economy.dart';
import '../model/game_state.dart';
import '../model/grading.dart';
import '../model/seasons.dart';

enum BuyResult { ok, tooExpensive, unavailable }

enum GoldenEffect { frenzy, lucky, hotHand }

/// What a golden round gave (R-ZLOTA-2/3).
class GoldenOutcome {
  const GoldenOutcome(
    this.effect,
    this.strength,
    this.amount, {
    this.express = false,
    this.multiplier = 1,
  });
  final GoldenEffect? effect; // null = "it escaped!" (miss)
  final double strength;

  /// The Station clock's "Express": this one was twice as strong.
  final bool express;

  /// Seconds of effect for Frenzy/Hot hand, Tiki for Lucky.
  final double amount;

  /// What the Frenzy / Hot hand multiplies by from now on.
  final double multiplier;
}

/// What a round took with it when it started (R-ZLOTA-7): the golden
/// round belongs to one clock, and a Frenzy or Hot hand running at the
/// start still counts for that round if its timer ends mid-round.
class RoundTicket {
  const RoundTicket({
    this.golden = false,
    this.frenzy = false,
    this.hotHand = false,
  });
  static const none = RoundTicket();
  final bool golden;
  final bool frenzy;
  final bool hotHand;
}

/// Everything that happened when a round was graded (docs/02 §3).
class RoundOutcome {
  const RoundOutcome({
    required this.raw,
    required this.tier,
    required this.payout,
    required this.combo,
    required this.streak,
    required this.streakBefore,
    required this.comboBroken,
    required this.shieldUsed,
    required this.bumpedByLuck,
    required this.hotHand,
    this.golden,
    this.jackpot = 0,
    this.frenzyGrace = false,
    this.hotHandGrace = false,
    this.warmUp = 1,
  });

  /// "Na start!" (Sprint judge): what this hit's pay was multiplied by
  /// (1 = not a warm-up hit).
  final double warmUp;

  /// The grade before Luck / Hot hand.
  final Grade raw;
  final Tier tier;
  final double payout;
  final double combo;
  final int streak;
  final int streakBefore;
  final bool comboBroken;
  final bool shieldUsed;
  final bool bumpedByLuck;
  final bool hotHand;
  final GoldenOutcome? golden;

  /// Tiki of the 10.00 jackpot in [payout] (0 = none).
  final double jackpot;

  /// The Frenzy / Hot hand timer ran out during this round, but the round
  /// started inside it and still got the bonus (R-ZLOTA-7).
  final bool frenzyGrace;
  final bool hotHandGrace;
}

/// Offline income waiting for the player to collect it (R-OFF-1…2).
class OfflineReport {
  const OfflineReport(this.awaySeconds, this.countedSeconds, this.amount);
  final double awaySeconds;

  /// Away time after the cap.
  final double countedSeconds;
  final double amount;
}

/// The game rules that change state: economy ticks, payouts, purchases and
/// offline income. Pure Dart (T-3); the Flutter controller drives it.
class GameEngine {
  GameEngine(this.b, this.s, {math.Random? random})
    : econ = Economy(b, s),
      rng = random ?? math.Random() {
    if (s.goldenNextAt <= s.playSeconds) _scheduleGolden();
    // A Frenzy saved before a restart goes on where it was.
    if (s.frenzyLeft > 0) frenzy = frenzyMultiplier;
  }

  final Balance b;
  final GameState s;
  final Economy econ;
  final math.Random rng;

  /// Temporary global multipliers. [frenzy] follows the golden-second effect;
  /// [turbo] is set by the ad offers (M4).
  double frenzy = 1;
  double turbo = 1;

  // --------------------------------------------------------- golden second --

  /// Golden seconds are off during the tutorial (R-ZLOTA-5).
  bool goldenEnabled = true;

  /// Seconds left of the visible golden clock; 0 = none on screen.
  double get goldenVisibleLeft => s.goldenVisibleLeft;
  set goldenVisibleLeft(double v) => s.goldenVisibleLeft = v;

  /// The player caught the clock: the next round is golden. Kept in the
  /// save ([GameState.goldenArmed]) until the golden round is played out,
  /// so an app update or restart does not lose it.
  bool get goldenArmed => s.goldenArmed && !goldenRound;

  /// What each clock's round in progress took at its start (not saved: a
  /// round cut off by a restart leaves the golden round armed for the
  /// next one, R-ZLOTA-6).
  final Map<int, RoundTicket> _tickets = {};

  /// The ticket of [clock]'s round in progress.
  RoundTicket ticket(int clock) => _tickets[clock] ?? RoundTicket.none;

  /// A round in progress on some clock is golden.
  bool get goldenRound => _tickets.values.any((t) => t.golden);

  /// The Frenzy / Hot hand timer is over, but a round that started inside
  /// it is still running and will get the bonus (R-ZLOTA-7).
  bool get frenzyLastRound =>
      frenzyLeft <= 0 && _tickets.values.any((t) => t.frenzy);
  bool get hotHandLastRound =>
      hotHandLeft <= 0 && _tickets.values.any((t) => t.hotHand);

  double get frenzyLeft => s.frenzyLeft;
  set frenzyLeft(double v) => s.frenzyLeft = v;
  double get hotHandLeft => s.hotHandLeft;
  set hotHandLeft(double v) => s.hotHandLeft = v;

  /// What the running (or last) Frenzy / Hot hand multiplies by. Kept
  /// after the timer ends for the rounds holding a ticket (R-ZLOTA-7).
  double get frenzyMultiplier => s.frenzyMultiplier > 0
      ? s.frenzyMultiplier
      : b.golden.effect('frenzy').multiplier;
  double get hotHandMultiplier => s.hotHandMultiplier > 0
      ? s.hotHandMultiplier
      : b.golden.effect('hotHand').multiplier;

  /// How long the Frenzy / Hot hand ran when it last started or was
  /// extended: the status line drains from full to empty over it. Not
  /// saved: after a reload the rest counts as full ([updateEffects]).
  double _frenzyFull = 0, _hotHandFull = 0;

  /// The part of the Frenzy still to run, 1 to 0.
  double get frenzyShare => _share(frenzyLeft, _frenzyFull);

  /// The part of the Hot hand still to run, 1 to 0.
  double get hotHandShare => _share(hotHandLeft, _hotHandFull);

  static double _share(double left, double full) =>
      left <= 0 ? 0 : left / math.max(left, full);

  /// What was left of the regular wait when the Cuckoo sent a Golden
  /// Second: it is extra, the regular one still comes (docs/18).
  double? _goldenResume;

  void _scheduleGolden() {
    final resume = _goldenResume;
    if (resume != null) {
      _goldenResume = null;
      s.goldenNextAt = s.playSeconds + resume;
      return;
    }
    final g = b.golden;
    final interval =
        (g.intervalMin + rng.nextDouble() * (g.intervalMax - g.intervalMin)) *
        goldenIntervalScale();
    s.goldenNextAt = s.playSeconds + interval;
  }

  /// How much shorter (<1) the wait for the golden clock is: Golden Touch,
  /// the Station clock's trait and the Gold rush perk.
  double goldenIntervalScale() =>
      econ.goldenIntervalFactor() *
      (s.perks.contains('goldRush')
          ? b.perk('goldRush').params['intervalMultiplier']!
          : 1);

  /// The average wait for the golden clock, in play seconds (help text).
  double goldenIntervalAverage() =>
      (b.golden.intervalMin + b.golden.intervalMax) / 2 * goldenIntervalScale();

  /// Advances golden-second and effect timers by [dt] seconds of play.
  /// Returns true when a golden clock just appeared.
  bool updateEffects(double dt) {
    // After a reload the rest counts as the whole; an effect over forgets.
    _frenzyFull = frenzyLeft > 0 ? math.max(_frenzyFull, frenzyLeft) : 0;
    _hotHandFull = hotHandLeft > 0 ? math.max(_hotHandFull, hotHandLeft) : 0;
    frenzyLeft = math.max(0, frenzyLeft - dt);
    hotHandLeft = math.max(0, hotHandLeft - dt);
    frenzy = frenzyLeft > 0 ? frenzyMultiplier : 1;
    if (goldenVisibleLeft > 0) {
      goldenVisibleLeft = math.max(0, goldenVisibleLeft - dt);
      if (goldenVisibleLeft == 0) _scheduleGolden(); // it flew away
      return false;
    }
    if (!goldenEnabled || goldenArmed || goldenRound) {
      return false;
    }
    if (s.playSeconds >= s.goldenNextAt) {
      goldenVisibleLeft = b.golden.visibleFor;
      return true;
    }
    return false;
  }

  /// The Cuckoo (docs/18): a Golden Second on the full (half) hour, on
  /// top of the regular ones. Returns whether one came.
  bool cuckooGolden() {
    if (!goldenEnabled) return false;
    if (goldenVisibleLeft > 0 || goldenArmed || goldenRound) return false;
    _goldenResume = math.max(0, s.goldenNextAt - s.playSeconds);
    goldenVisibleLeft = b.golden.visibleFor;
    return true;
  }

  /// The player is back after [awaySeconds]: "Na start!" starts (Sprint
  /// judge; returns whether it did), and with the seal of "cloudy day" a
  /// golden second comes within half a minute (R-PETLA-5). An unused
  /// warm-up worth more than the new one (extra pay × hits left) stays.
  bool onReturn(double awaySeconds) {
    final warm = econ.warmUpMultiplier(awaySeconds);
    final starts =
        warm > 1 &&
        (warm - 1) * econ.warmUpHits >= (s.warmUpMultiplier - 1) * s.warmUpHits;
    if (starts) {
      s
        ..warmUpHits = econ.warmUpHits
        ..warmUpMultiplier = warm;
    }
    _sealReturn(awaySeconds);
    return starts;
  }

  /// The Golden Second after a break with the seal of "cloudy day".
  void _sealReturn(double awaySeconds) {
    if (!econ.sealed('noGold')) return;
    final seal = b.loops.rule('noGold').seal;
    if (awaySeconds < seal['awaySeconds']!) return;
    if (goldenVisibleLeft > 0 || goldenArmed || goldenRound) return;
    s.goldenNextAt = math.min(
      s.goldenNextAt,
      s.playSeconds + rng.nextDouble() * seal['goldenWithin']!,
    );
  }

  /// The player tapped the flying golden clock.
  bool claimGolden() {
    if (goldenVisibleLeft <= 0) return false;
    final l = s.lifetime;
    if (b.golden.visibleFor - goldenVisibleLeft <= 1) l.goldenFast++;
    if (frenzyLeft > 0) l.goldenInFrenzy++;
    goldenVisibleLeft = 0;
    s.goldenArmed = true;
    if (_seasonRunning) {
      s.seasonCatches++;
      _checkSeasonGoal();
    }
    return true;
  }

  // ------------------------------------------------------------- seasons --

  /// The calendar event running now (docs/02 §14), set by the controller
  /// from the local date.
  Season? season;

  /// Tiki paid when the season's goal was reached; the UI shows it once
  /// and clears it.
  double? seasonRewardPaid;

  /// Switches to [se]; a new run of a season counts from zero, one seen
  /// before picks up where it was.
  void setSeason(Season? se) {
    season = se;
    if (se != null && s.seasonKey != se.key) {
      if (s.seasonKey.isNotEmpty && !s.seasonsDone.contains(s.seasonKey)) {
        s.seasonStash[s.seasonKey] = [s.seasonCatches, s.seasonHits];
      }
      final back = s.seasonStash.remove(se.key);
      s
        ..seasonKey = se.key
        ..seasonCatches = back?[0] ?? 0
        ..seasonHits = back?[1] ?? 0;
    }
  }

  bool get seasonDone => season != null && s.seasonsDone.contains(season!.key);

  bool get _seasonRunning => season != null && !seasonDone;

  /// What finishing the season pays: minutes of passive income.
  double seasonReward() {
    final c = b.seasons;
    return math.max(c.rewardFloor, passive() * 60 * c.rewardMinutes);
  }

  void _checkSeasonGoal() {
    final c = b.seasons;
    if (s.seasonCatches < c.catches || s.seasonHits < c.hits) return;
    final amount = seasonReward();
    s.seasonsDone.add(season!.key);
    s.earn(amount);
    seasonRewardPaid = amount;
  }

  /// Ad offer "Golden second now" (R-AD): show the clock immediately.
  void summonGolden() {
    if (goldenVisibleLeft > 0 || goldenArmed || goldenRound) return;
    goldenVisibleLeft = b.golden.visibleFor;
  }

  /// [clock]'s round starts: it takes the golden round if one is armed
  /// and no other clock holds it, and a ticket for the effects running
  /// now (R-ZLOTA-7).
  RoundTicket onRoundStart([int clock = 0]) {
    _tickets.remove(clock);
    return _tickets[clock] = RoundTicket(
      golden: goldenArmed,
      frenzy: frenzyLeft > 0,
      hotHand: hotHandLeft > 0,
    );
  }

  /// A round was abandoned (pause): an armed golden round stays armed.
  void onRoundCancelled([int clock = 0]) => _tickets.remove(clock);

  GoldenOutcome _resolveGolden(Tier tier) {
    s.goldenArmed = false;
    _scheduleGolden();
    if (tier == Tier.miss) return const GoldenOutcome(null, 0, 0);
    s.lifetime.goldenCaught++;
    // The grade sets how long Frenzy and Hot hand last, the upgrades how
    // much they give (R-ZLOTA-3): only "Long Pulse" makes one longer.
    final grade = b.golden.tierStrength[tier.name]!;
    final power = econ.goldenStrengthFactor();
    // "Express" (Station clock): every n-th one caught pays twice as much,
    // to the letter: a ×7 Frenzy becomes ×14.
    var twice = 1.0;
    var express = false;
    final every = econ.expressEvery;
    if (every > 0) {
      s.expressCount++;
      if (s.expressCount >= every) {
        s.expressCount = 0;
        express = true;
        twice = econ.trait('stationClock', 'expressStrength') ?? 1;
      }
    }
    final strength = grade * power * twice;
    final total = b.golden.effects.fold<double>(0, (a, e) => a + e.weight);
    var r = rng.nextDouble() * total;
    var pick = b.golden.effects.last;
    for (final e in b.golden.effects) {
      r -= e.weight;
      if (r < 0) {
        pick = e;
        break;
      }
    }
    switch (pick.id) {
      case 'frenzy':
        final secs = pick.duration * grade * econ.frenzyDurationFactor();
        final mult = econ.goldenMultiplier(pick.multiplier, power) * twice;
        // The same effect again extends it, at the stronger multiplier of
        // the two (R-ZLOTA-4).
        s.frenzyMultiplier = frenzyLeft > 0
            ? math.max(frenzyMultiplier, mult)
            : mult;
        frenzyLeft += secs;
        _frenzyFull = frenzyLeft;
        frenzy = frenzyMultiplier;
        return GoldenOutcome(
          GoldenEffect.frenzy,
          strength,
          secs,
          express: express,
          multiplier: frenzyMultiplier,
        );
      case 'lucky':
        // No cap on the bank (playtest 25): the player spends as they go,
        // so "10 % of what you have" made it worth almost nothing.
        final amount = strength * passive() * pick.productionSeconds;
        s.earn(amount);
        return GoldenOutcome(
          GoldenEffect.lucky,
          strength,
          amount,
          express: express,
        );
      default:
        final secs = pick.duration * grade;
        final mult = econ.goldenMultiplier(pick.multiplier, power) * twice;
        s.hotHandMultiplier = hotHandLeft > 0
            ? math.max(hotHandMultiplier, mult)
            : mult;
        hotHandLeft += secs;
        _hotHandFull = hotHandLeft;
        return GoldenOutcome(
          GoldenEffect.hotHand,
          strength,
          secs,
          express: express,
          multiplier: hotHandMultiplier,
        );
    }
  }

  // ------------------------------------------------------------ the round --

  /// Applies Luck, Hot hand, the combo and the Shield, pays out and records
  /// statistics (docs/02 §2–§3, §6). [mode] is the risk-mode multiplier.
  RoundOutcome resolveRound(Grade g, {double mode = 1, int clock = 0}) {
    final ticket = _tickets.remove(clock) ?? RoundTicket.none;
    // No touch at all is a skipped round, not a miss (playtest 08): looking
    // at the shop or putting the phone down costs nothing but the round.
    if (g.missKind == MissKind.noTap) {
      s.lifetime.missedInARow++;
      GoldenOutcome? golden;
      if (ticket.golden) golden = _resolveGolden(Tier.miss);
      final combo = comboMultiplier();
      return RoundOutcome(
        raw: g,
        tier: Tier.miss,
        payout: 0,
        combo: combo,
        streak: s.comboStreak,
        streakBefore: s.comboStreak,
        comboBroken: false,
        shieldUsed: false,
        bumpedByLuck: false,
        hotHand: false,
        golden: golden,
      );
    }
    var tier = g.tier;
    var bumped = false;
    // R-ZLOTA-7: a round that started inside Hot hand keeps it to the end.
    final hotGrace = ticket.hotHand && hotHandLeft <= 0;
    final hot = (hotHandLeft > 0 || ticket.hotHand) && tier != Tier.miss;
    if (hot) {
      tier = Tier.perfect;
    } else if ((tier == Tier.great || tier == Tier.good) &&
        rng.nextDouble() < econ.luckChance()) {
      tier = tier == Tier.great ? Tier.perfect : Tier.great;
      bumped = true;
    }
    if (tier != Tier.miss && _seasonRunning) {
      s.seasonHits++;
      _checkSeasonGoal();
    }
    final before = s.comboStreak;
    var broken = false;
    var shieldUsed = false;
    final ladder = b.combo.ladder;
    if (ladder != null) {
      (broken, shieldUsed) = _climbLadder(ladder, g, tier);
    } else if (tier == Tier.miss) {
      if (s.shieldCharges > 0 && before > 0) {
        s.shieldCharges--;
        s.lifetime.shieldSaves++;
        shieldUsed = true;
        // The next charge starts from zero: a used Shield does not come
        // back with the very next hit (playtest).
        s.shieldProgress = 0;
      } else {
        final floor = s.perks.contains('comboFloor')
            ? b.perk('comboFloor').params['floor']!.round()
            : 0;
        s.comboStreak = math.min(before, floor);
        broken = before > s.comboStreak;
      }
    } else {
      final step = b.tier(tier.name).comboStep;
      // The streak itself keeps counting; only its multiplier stops at
      // the cap (R-COMBO-2).
      s.comboStreak = before + step;
      s.shieldProgress += step;
      final perCharge = shieldRechargeSteps();
      while (s.shieldProgress >= perCharge) {
        s.shieldProgress -= perCharge;
        s.shieldCharges = math.min(maxShieldCharges(), s.shieldCharges + 1);
      }
    }
    final combo = comboMultiplier();
    // R-ZLOTA-7: a round that started inside a Frenzy is paid as in it,
    // even if the timer ran out mid-round. Passive income is not.
    final frenzyGrace = ticket.frenzy && frenzy == 1;
    final keptFrenzy = frenzy;
    if (frenzyGrace) frenzy = frenzyMultiplier;
    final double jackpot;
    double payout;
    try {
      // The 10.00 jackpot goes by the raw tap: Luck and Hot hand don't win.
      jackpot = isJackpot(g) ? jackpotAmount() * combo * mode : 0.0;
      // Hot hand also multiplies what the hit pays (playtest 25: turning
      // hits into PERFECTs alone was worth a second of income).
      final hotPay = hot ? hotHandMultiplier : 1.0;
      payout =
          hitPayout(
                Grade(tier, g.error, g.missKind, g.close),
                combo: combo,
                mode: mode,
              ) *
              hotPay +
          jackpot;
    } finally {
      frenzy = keptFrenzy;
    }
    // "Na start!" (Sprint judge): the first hits after a break pay more.
    var warmUp = 1.0;
    if (s.warmUpHits > 0 && tier != Tier.miss) {
      warmUp = s.warmUpMultiplier;
      payout *= warmUp;
      s.warmUpHits--;
    }
    s.earn(payout);
    _recordStats(g, tier);
    final golden = ticket.golden ? _resolveGolden(tier) : null;
    return RoundOutcome(
      raw: g,
      tier: tier,
      payout: payout,
      combo: combo,
      streak: s.comboStreak,
      streakBefore: before,
      comboBroken: broken,
      shieldUsed: shieldUsed,
      bumpedByLuck: bumped,
      hotHand: hot,
      golden: golden,
      jackpot: jackpot,
      frenzyGrace: frenzyGrace && payout > 0,
      hotHandGrace: hotGrace && hot,
      warmUp: warmUp,
    );
  }

  /// The multiplier ladder (combo redesign, design/combo_sim.py). Under
  /// "Short fuse" anything short of a PERFECT breaks it like a miss.
  (bool, bool) _climbLadder(ComboLadder ladder, Grade raw, Tier t) {
    final before = s.comboStreak;
    final fuse = econ.ruleOn('shortFuse') && t != Tier.perfect;
    if (t == Tier.miss || fuse) {
      if (s.shieldCharges > 0 && before > 0) {
        s.shieldCharges--;
        s.lifetime.shieldSaves++;
        s.shieldProgress = 0;
        return (false, true);
      }
      final keep = s.perks.contains('comboFloor')
          ? b.perk('comboFloor').params['floor']!.round()
          : 0;
      s.comboStreak = math.min(before, keep);
      return (before > s.comboStreak, false);
    }
    var step = ladder.steps[t.name]!;
    if (isJackpot(raw)) step += ladder.jackpot;
    s.comboStreak = (before + step).clamp(0, econ.comboCap());
    s.shieldProgress++;
    if (s.shieldProgress >= shieldRechargeHits()) {
      s.shieldProgress = 0;
      s.shieldCharges = math.min(maxShieldCharges(), s.shieldCharges + 1);
    }
    return (false, false);
  }

  /// A tap that shows 10.00 on the dial (docs/02 §2): within the jackpot
  /// window whatever skills widen the PERFECT window.
  bool isJackpot(Grade g) =>
      g.tier == Tier.perfect && g.error.abs() < b.jackpot.window;

  /// The jackpot before combo and mode: seconds of the clocks' income, at
  /// least a few base PERFECTs (so it counts from the first minute).
  double jackpotAmount() {
    final j = b.jackpot;
    final perfect =
        b.tier('perfect').reward *
        econ.strikePower() *
        globalMultiplier() *
        econ.beginnerPay();
    return math.max(
      j.productionSeconds * passive(),
      j.perfectMultiple * perfect,
    );
  }

  /// `combo = 1 + step · min(streak, cap)` (R-COMBO-2): the streak counts
  /// on past the cap, the multiplier does not.
  double comboMultiplier([int? streak]) =>
      1 +
      b.combo.multiplierPerStep *
          math.min(streak ?? s.comboStreak, econ.comboCap());

  /// Shield level plus the "shield at start" perk (docs/02 §9.1).
  int maxShieldCharges() => econ.shieldCharges();

  /// Hits that bring back a used Shield charge on the multiplier ladder:
  /// fewer with the Shield recharge perk.
  int shieldRechargeHits() => s.perks.contains('shieldRecharge')
      ? b.perk('shieldRecharge').params['steps']!.round()
      : b.combo.ladder?.rechargeHits ?? b.combo.shieldRechargeSteps;

  /// Combo steps that refill one Shield charge: fewer with the Shield
  /// recharge perk.
  int shieldRechargeSteps() => s.perks.contains('shieldRecharge')
      ? b.perk('shieldRecharge').params['steps']!.round()
      : b.combo.shieldRechargeSteps;

  void _recordStats(Grade raw, Tier tier) {
    s.stats.record(Grade(tier, raw.error, raw.missKind), tapped: true);
    s.runTaps++;
    final l = s.lifetime;
    if (tier == Tier.perfect) {
      l.perfects++;
      // Counted by the same rule that makes the dial read 5.00
      // (R-RUNDA-9): the jackpot window, not hundredth rounding.
      if (raw.error.abs() < b.jackpot.window) l.exactHits++;
      l.perfectStreak++;
      l.bestPerfectStreak = math.max(l.bestPerfectStreak, l.perfectStreak);
    } else {
      l.perfectStreak = 0;
    }
    l.bestCombo = math.max(l.bestCombo, s.comboStreak);
    if (raw.missKind == MissKind.early) l.earlyTaps++;
    l.missedInARow = 0;
  }

  double passive() => econ.passive(frenzy: frenzy, turbo: turbo);

  /// Global multiplier G for hit rewards (docs/03 §2).
  double globalMultiplier() => econ.permanentMultiplier() * frenzy * turbo;

  /// Earns passive income for [dt] seconds of play (T-14).
  void tick(double dt) {
    if (dt <= 0) return;
    updateEffects(dt);
    s.earn(passive() * dt);
    s.playSeconds += dt;
    s.loopPlaySeconds += dt;
    s.lifetime.secondsPlayed += dt;
  }

  /// R-WYPLATA-1: what a graded tap pays.
  double hitPayout(Grade g, {double combo = 1, double mode = 1}) {
    if (!g.isHit) {
      // BLISKO: a small consolation, no echo (docs/02 §2).
      if (!g.close) return 0;
      // Beginner's luck lifts BLISKO towards a GOOD (playtest: imprecise
      // players waited minutes for the first grandpa).
      final reward =
          b.close.reward +
          (b.beginner.closeReward - b.close.reward) * econ.beginnerShare;
      return reward *
          econ.strikePower() *
          globalMultiplier() *
          econ.beginnerPay() *
          combo *
          mode;
    }
    // "Swiss precision" (R-PETLA-4): a GOOD pays the player nothing.
    if (g.tier == Tier.good && econ.ruleOn('precision')) return 0;
    final t = b.tier(g.tier.name);
    final flat =
        t.reward * econ.strikePower() * globalMultiplier() * econ.beginnerPay();
    final echo = econ.echoSeconds() * t.echoShare * passive();
    return (flat + echo) * combo * mode;
  }

  /// What a [tier] hit would pay on the next tap: the combo after that
  /// hit's step and the risk mode on now. A PERFECT is priced as a 10.00,
  /// jackpot included (the header's "10.00 = +X").
  double nextHitPayout(Tier tier) {
    final ladder = b.combo.ladder;
    final step = ladder == null
        ? b.tier(tier.name).comboStep
        : ladder.steps[tier.name]! +
              (tier == Tier.perfect ? ladder.jackpot : 0);
    final combo = comboMultiplier(s.comboStreak + step);
    final mode = modeMultiplier();
    final jackpot = tier == Tier.perfect ? jackpotAmount() * combo * mode : 0;
    return hitPayout(Grade(tier, 0), combo: combo, mode: mode) + jackpot;
  }

  // ------------------------------------------------------------- shopping --

  BuyResult buyGenerators(String id, int count) {
    if (count <= 0 || !econ.generatorUnlocked(id)) return BuyResult.unavailable;
    if (!s.spend(econ.bulkCost(id, count))) return BuyResult.tooExpensive;
    s.owned[id] = econ.owned(id) + count;
    s.everOwned.add(id);
    return BuyResult.ok;
  }

  BuyResult buySkill(String id) {
    final cost = econ.skillCost(id);
    if (cost == null) return BuyResult.unavailable;
    if (!s.spend(cost)) return BuyResult.tooExpensive;
    s.skills[id] = econ.level(id) + 1;
    // A new Shield level arrives charged.
    if (id == 'shield') s.shieldCharges = maxShieldCharges();
    // Golden Touch shortens the wait right away.
    if (id == 'goldenTouch' && goldenVisibleLeft == 0 && !goldenArmed) {
      final before = s.goldenNextAt;
      _scheduleGolden();
      s.goldenNextAt = math.min(before, s.goldenNextAt);
    }
    return BuyResult.ok;
  }

  // ----------------------------------------------------------- risk modes --

  bool blindUnlocked() => s.lifetime.perfects >= b.blind.unlockPerfects;

  /// "Broken stopwatch" (R-PETLA-4) keeps Blind on for the whole loop.
  bool get blindForced => econ.ruleOn('blindfold');

  bool get blindActive => blindForced || (s.modeBlind && blindUnlocked());

  /// Reward multiplier of the mode switched on (R-TRYB-1).
  double modeMultiplier() => blindActive ? blindMultiplier() : 1;

  /// What Blind pays when on: ×3, ×4 with Daredevil, one more with the
  /// seal of "broken stopwatch".
  double blindMultiplier() =>
      (s.perks.contains('daredevil')
          ? b.perk('daredevil').params['blindMultiplier']!
          : b.blind.rewardMultiplier) +
      (econ.sealed('blindfold')
          ? b.loops.rule('blindfold').seal['blindBonus']!
          : 0);

  /// "Dziesiątka": counts perfects made on a 10th of the month.
  void recordPerfectDate(DateTime local) {
    final key = local.year * 10000 + local.month * 100 + local.day;
    final l = s.lifetime;
    if (l.tenthDayKey != key) {
      l.tenthDayKey = key;
      l.tenthDayPerfects = 0;
    }
    if (local.day == 5) l.tenthDayPerfects++; // "Piątka": the 5th
  }

  // ------------------------------------------------------------- prestige --

  bool canPrestige() => econ.prestigeGain() >= 1;

  /// Share of every skill's levels that survives a paradox: the best
  /// Muscle memory perk owned (0 without one, R-PRES-5a).
  double keptSkillShare() {
    var keep = 0.0;
    for (final p in b.prestige.perks) {
      final n = p.params['keepShare'];
      if (n != null && s.perks.contains(p.id)) keep = math.max(keep, n);
    }
    return keep;
  }

  /// Habit slots owned: each keeps one chosen skill whole (R-PRES-5b).
  int habitSlots() {
    var n = 0;
    for (final p in b.prestige.perks) {
      final k = p.params['habitSlots'];
      if (k != null && s.perks.contains(p.id)) n = math.max(n, k.round());
    }
    return n;
  }

  /// Skills in a Habit slot that is owned (a save may hold more).
  List<String> get activeHabits => s.habits.take(habitSlots()).toList();

  /// Levels of [id] the next paradox leaves: all of them in a Habit slot,
  /// else the Muscle memory share, rounded half up.
  int keptLevels(String id) {
    final level = econ.level(id);
    if (activeHabits.contains(id)) return level;
    return (level * keptSkillShare() + 1e-9).round().clamp(0, level);
  }

  /// Puts [id] in a Habit slot (the oldest one moves out when all are
  /// taken) or takes it out. Returns whether it is in a slot now.
  bool toggleHabit(String id) {
    final slots = habitSlots();
    if (s.habits.remove(id)) return false;
    if (slots == 0) return false;
    s.habits.add(id);
    while (s.habits.length > slots) {
      s.habits.removeAt(0);
    }
    return true;
  }

  /// Time paradox (R-PRES-1…5): converts lifetime Tiki into Chronons and
  /// Shards, resets the run, keeps what the perks keep. Returns the gain.
  int prestige() {
    final gain = beginPrestige();
    finishPrestige();
    return gain;
  }

  /// First half of the paradox (R-PRES-6a): Chronons and Shards are paid
  /// out, but the run is reset only by [finishPrestige], so perks bought in
  /// between (Muscle memory, Head start, Shield) already shape the new run.
  int beginPrestige() {
    if (s.rewindPending) return 0;
    var gain = econ.prestigeGain();
    if (gain < 1) return 0;
    // Schrödinger's cat (docs/18): a coin for more Chronons.
    lastCoin = null;
    if (econ.coinChance > 0) {
      final bonus = math.max(1, (gain * econ.coinBonus).round());
      lastCoin = rng.nextDouble() < econ.coinChance ? bonus : 0;
      s.chrononGift += lastCoin!;
      gain += lastCoin!;
    }
    s.chronons += gain;
    s.shards += gain;
    s.prestiges++;
    s.loopPrestiges++;
    // The first paradox brings the Mainsprings, one ready to try (R-SPR-1).
    if (s.prestiges == 1) {
      s.springs += b.springs.firstGift;
      s.springClockMs = 0;
    }
    s.rewindPending = true;
    return gain;
  }

  /// The next Golden Second caught is the Station clock's Express.
  bool get nextGoldenExpress =>
      econ.expressEvery > 0 && s.expressCount == econ.expressEvery - 1;

  /// The cat's coin at the last paradox: Chronons won, 0 when lost, null
  /// without the trait.
  int? lastCoin;

  /// Second half of the paradox: resets the run. No-op unless
  /// [beginPrestige] ran.
  void finishPrestige() {
    if (!s.rewindPending) return;
    s.rewindPending = false;
    // Muscle memory and Habits (R-PRES-5a, 5b).
    final kept = <String, int>{
      for (final id in s.skills.keys) id: keptLevels(id),
    };
    s
      ..tiki = 0
      ..earnedThisRun = 0
      ..peakTiki = 0
      ..comboStreak = 0
      ..shieldProgress = 0
      ..runTaps = 0
      ..autoTarget = null
      ..autoUntil = 0;
    s.owned.clear();
    s.skills
      ..clear()
      ..addAll(kept..removeWhere((_, v) => v <= 0));
    if (s.perks.contains('headStart')) {
      final p = b.perk('headStart').params;
      s.owned['grandpa'] = p['grandpas']!.round();
      s.everOwned.add('grandpa');
      s.tiki = p['tiki']!;
      s.peakTiki = s.tiki;
    }
    s.shieldCharges = maxShieldCharges();
    goldenVisibleLeft = 0;
    s.goldenArmed = false;
    _tickets.clear();
    frenzyLeft = 0;
    hotHandLeft = 0;
    frenzy = 1;
    _scheduleGolden();
  }

  // ----------------------------------------- time loops (docs/13 §5.2) --

  /// Checks the loop's goal and its clock's bonuses (R-PETLA-1, 2a). Call
  /// after purchases and now and then. Returns whether the goal was
  /// reached just now, and the Mainsprings paid for new bonuses.
  /// [nowMs] is the time by the wall clock: a record needs it.
  ({bool goalReached, int springs}) checkLoop([int? nowMs]) {
    final goal = b.loops.goal;
    var reached = false;
    // In the first loop a Chronos bought before loops existed counts.
    if (!s.loopGoal &&
        (econ.owned(goal) > 0 || (s.loop == 1 && s.everOwned.contains(goal)))) {
      s
        ..loopGoal = true
        ..loopGoalSeconds = s.loopPlaySeconds
        ..loopsDone = math.max(s.loopsDone, s.loop);
      final won = [...s.loopRules, if (econ.allRulesOn) LoopsConfig.allSeal];
      // The whole time since the start, away included. A clock set back
      // cannot make it shorter than the time played.
      if (nowMs != null && s.loopStartMs > 0) {
        final wall = math.max(
          s.loopPlaySeconds,
          (nowMs - s.loopStartMs) / 1000,
        );
        s.loopGoalWall = wall;
        for (final k in won.isEmpty ? [''] : won) {
          final best = s.loopBest[k];
          if (best == null || wall < best) s.loopBest[k] = wall;
        }
      }
      s.seals.addAll(won);
      reached = true;
    }
    var springs = 0;
    if (s.loopGoal) {
      final have = econ.milestonesReached(goal);
      if (have > s.loopBonusPaid) {
        springs = (have - s.loopBonusPaid) * econ.goalBonusSprings();
        s
          ..loopBonusPaid = have
          ..springs += springs; // a gift: may go over the stock's cap
        s.lifetime.springsWound += springs;
      }
    }
    return (goalReached: reached, springs: springs);
  }

  /// A new Time Loop (R-PETLA-3): everything a paradox resets, and the
  /// Chronons, Shards and perks too. Mainsprings, mastery, seals,
  /// achievements and statistics stay. Returns whether it started.
  bool startLoop(int nowMs) {
    if (!s.loopGoal) return false;
    final rules = econ.nextLoopRules();
    s
      ..tiki = 0
      ..earnedThisRun = 0
      ..earnedTotal = 0
      ..peakTiki = 0
      // Time machine (docs/18): a few Chronons to start the loop with.
      ..chronons = econ.loopStartChronons
      ..shards = econ.loopStartChronons
      ..chrononGift = econ.loopStartChronons
      ..comboStreak = 0
      ..shieldProgress = 0
      ..runTaps = 0
      ..rewindPending = false
      ..secondClockOn = false
      ..autoBuyerOn = false
      ..autoTarget = null
      ..autoUntil = 0
      ..loop = s.loop + 1
      ..loopGoal = false
      ..loopEndSeen = false
      ..loopBonusPaid = 0
      ..loopPlaySeconds = 0
      ..loopGoalSeconds = 0
      ..loopGoalWall = 0
      ..loopPrestiges = 0
      ..loopStartMs = nowMs;
    s.owned.clear();
    s.skills.clear();
    s.perks.clear();
    _newPerks.clear();
    s.habits.clear();
    s.nextRules.clear();
    s.loopRules
      ..clear()
      ..addAll(rules);
    s.shieldCharges = maxShieldCharges();
    goldenVisibleLeft = 0;
    s.goldenArmed = false;
    _tickets.clear();
    frenzyLeft = 0;
    hotHandLeft = 0;
    frenzy = 1;
    _scheduleGolden();
    return true;
  }

  /// Perk can be bought now: not owned, prerequisite owned, enough Shards.
  bool perkAvailable(String id) {
    final p = b.perk(id);
    if (s.perks.contains(id)) return false;
    if (p.requires != null && !s.perks.contains(p.requires)) return false;
    return true;
  }

  /// Perks bought since the paradox screen opened, with the Shards paid:
  /// only these can be given back (R-PRES-7). Not saved: closing the app
  /// closes the screen.
  final _newPerks = <String, int>{};

  /// Whether [id] can still be given back: bought on this visit to the
  /// paradox screen, no owned perk builds on it, and the clock it unlocks
  /// was not bought meanwhile (the auto buyer).
  bool canUndoPerk(String id) =>
      _newPerks.containsKey(id) &&
      s.perks.contains(id) &&
      !b.prestige.perks.any(
        (p) => p.requires == id && s.perks.contains(p.id),
      ) &&
      !b.generators.any((g) => g.requiresPerk == id && econ.owned(g.id) > 0);

  /// Gives [id] back for all its Shards. Returns whether it did.
  bool undoPerk(String id) {
    if (!canUndoPerk(id)) return false;
    s.perks.remove(id);
    s.shards += _newPerks.remove(id)!;
    return true;
  }

  /// The paradox screen closed (or opened): what is bought stays bought.
  void settlePerks() => _newPerks.clear();

  /// Skills the next paradox would cut although a Habit slot is free,
  /// highest level first; empty when there is nothing to warn about.
  List<String> get habitForgotten {
    final used = activeHabits.where((id) => econ.level(id) > 0).length;
    if (used >= habitSlots()) return const [];
    return [
      for (final k in b.skills)
        if (keptLevels(k.id) < econ.level(k.id)) k.id,
    ]..sort((x, y) => econ.level(y).compareTo(econ.level(x)));
  }

  BuyResult buyPerk(String id) {
    if (!perkAvailable(id)) return BuyResult.unavailable;
    final cost = econ.perkCost(id);
    if (s.shards < cost) return BuyResult.tooExpensive;
    s.shards -= cost;
    s.perks.add(id);
    _newPerks[id] = cost;
    return BuyResult.ok;
  }

  // ---------------------------------------- mainsprings (docs/12 §3.1) --

  /// Brings the winding up to [nowMs] (R-SPR-2), offline time included.
  /// A clock set back winds nothing (like R-OFF-3). Returns the
  /// Mainsprings that became ready.
  int windSprings(int nowMs) {
    if (!econ.springsUnlocked) return 0;
    final last = s.springClockMs;
    s.springClockMs = nowMs;
    if (last <= 0 || nowMs <= last) return 0;
    return _windSeconds((nowMs - last) / 1000);
  }

  /// The winding reserve at [nowMs] (R-SPR-3): what exact hits may still
  /// wind. It refills by itself; a clock set back refills nothing.
  double springReserveAt(int nowMs) {
    final max = econ.hitReserve();
    if (s.springReserveMs <= 0) return max;
    final away = math.max(0, nowMs - s.springReserveMs) / 1000;
    return math.min(max, s.springReserve + away * econ.hitReserveRefill());
  }

  void _syncReserve(int nowMs) {
    s
      ..springReserve = springReserveAt(nowMs)
      ..springReserveMs = nowMs;
  }

  /// Seconds until the reserve is full again (0 when it is).
  double springReserveFullIn(int nowMs) {
    final missing = econ.hitReserve() - springReserveAt(nowMs);
    if (missing <= 0) return 0;
    final refill = econ.hitReserveRefill();
    return refill > 0 ? missing / refill : double.infinity;
  }

  /// The stock is full: the spring winds nothing until one is spent
  /// (R-SPR-4).
  bool get springsFull => s.springs >= b.springs.maxStock;

  /// Seconds of winding that still fit before the stock is full.
  double get springRoom {
    final c = b.springs;
    final free = c.maxStock - s.springs;
    if (free <= 0) return 0;
    return free * econ.secondsPerSpring() - s.springProgress;
  }

  /// An exact hit (the dial read 5.00) winds [SpringsConfig.hitSeconds]
  /// out of the reserve (R-SPR-3). Returns the seconds wound (0 when the
  /// reserve is empty). A full stock takes nothing from the reserve; the
  /// last spring takes only what it still needs (R-SPR-4).
  double springHit(int nowMs) {
    if (!econ.springsUnlocked || springsFull) return 0;
    final c = b.springs;
    _syncReserve(nowMs);
    final add = math.min(math.min(c.hitSeconds, s.springReserve), springRoom);
    // Less than a minute is not worth a "+0 min" on the dial.
    if (add < 60) return 0;
    s.springReserve -= add;
    _windSeconds(add);
    return add;
  }

  /// Fills the reserve up at once (the "wind it" ad, R-SPR-3b).
  void refillSpringReserve(int nowMs) {
    s
      ..springReserve = econ.hitReserve()
      ..springReserveMs = nowMs;
  }

  int _windSeconds(double secs) {
    final c = b.springs;
    var ready = 0;
    final per = econ.secondsPerSpring();
    s.springProgress += secs;
    while (s.springProgress >= per && s.springs < c.maxStock) {
      s.springProgress -= per;
      s.springs++;
      s.lifetime.springsWound++;
      ready++;
    }
    // Full: the spring stops winding until one is spent (R-SPR-4).
    if (s.springs >= c.maxStock) {
      s.lifetime.springSecondsLost += s.springProgress;
      s.springProgress = 0;
    }
    return ready;
  }

  /// Share of the next Mainspring wound (0..1), 1 when the stock is full.
  double springFraction() => s.springs >= b.springs.maxStock
      ? 1
      : (s.springProgress / econ.secondsPerSpring()).clamp(0.0, 1.0);

  /// Raises clock [id] one level for Mainsprings (R-SPR-5).
  BuyResult levelClock(String id) {
    if (!econ.clockLevelable(id)) return BuyResult.unavailable;
    final cost = econ.clockLevelCost(id)!;
    if (s.springs < cost) return BuyResult.tooExpensive;
    // Spending from a full stock starts the winding again from now.
    s.springs -= cost;
    s.clockLevels[id] = econ.clockLevel(id) + 1;
    return BuyResult.ok;
  }

  // ----------------------------------------------------------- auto buyer --

  double _autoBuyAcc = 0;

  /// The "automatic buyer" perk (docs/02 §9.3): buys the clock the player
  /// picked, one every few seconds while it can afford it, up to that
  /// clock's next bonus, then waits for the next pick. A clock with every
  /// bonus already has nothing to stop at: it is bought without end.
  bool get autoBuyerActive => s.perks.contains('autoBuyer') && s.autoBuyerOn;

  /// Switched on and standing still: no clock picked yet, or the picked one
  /// reached its bonus.
  bool get autoBuyerWaiting =>
      autoBuyerActive &&
      (s.autoTarget == null ||
          (!autoEndless && econ.owned(s.autoTarget!) >= s.autoUntil));

  /// The picked clock had every bonus when picked: no goal, no stop.
  bool get autoEndless => s.autoTarget != null && s.autoUntil == 0;

  /// The owned count the next pick of [id] buys up to: its next bonus, or
  /// null (no limit) once every bonus is reached.
  int? autoGoalFor(String id) => econ.nextMilestone(id);

  /// Clocks the shop shows: owned, or the next one in line (R-GEN-4).
  bool shopShows(String id) {
    if (!econ.generatorUnlocked(id)) return false;
    final i = b.generators.indexWhere((g) => g.id == id);
    return i == 0 ||
        econ.owned(id) > 0 ||
        econ.owned(b.generators[i - 1].id) > 0;
  }

  /// Points the auto buyer at [id], up to its next bonus (or no limit).
  bool setAutoTarget(String id) {
    if (!shopShows(id)) return false;
    s
      ..autoTarget = id
      ..autoUntil = autoGoalFor(id) ?? 0;
    _autoBuyAcc = 0;
    return true;
  }

  /// Returns the id bought, if any.
  String? autoBuy(double dt) {
    if (autoBuyerWaiting || !autoBuyerActive) return null;
    _autoBuyAcc += dt;
    final every = b.perk('autoBuyer').params['intervalSeconds']!;
    if (_autoBuyAcc < every) return null;
    _autoBuyAcc = 0;
    final id = s.autoTarget!;
    if (econ.generatorCost(id) > s.tiki) return null;
    return buyGenerators(id, 1) == BuyResult.ok ? id : null;
  }

  // --------------------------------------------------------------- offline --

  double offlineCapSeconds() {
    var hours = b.offline.capHours;
    for (final id in ['longNap1', 'longNap2']) {
      if (s.perks.contains(id)) {
        hours = math.max(hours, b.perk(id).params['capHours']!);
      }
    }
    // The seal of "insomnia" (R-PETLA-5).
    if (econ.sealed('insomnia')) {
      hours += b.loops.rule('insomnia').seal['offlineCapHours']!;
    }
    // Grandpa sleeps longer (docs/18).
    hours += econ.trait('grandpa', 'offlineCapHours') ?? 0;
    return hours * 3600;
  }

  double offlineEfficiency() {
    var e = b.offline.efficiency;
    for (final id in ['deepSleep1', 'deepSleep2']) {
      if (s.perks.contains(id)) {
        e = math.max(e, b.perk(id).params['efficiency']!);
      }
    }
    // Grandpa (docs/18): a little more, also past 100%.
    e *= 1 + (econ.trait('grandpa', 'offlineEfficiency') ?? 0);
    // "Insomnia" (R-PETLA-4): a share of what it would be, every bonus
    // included, so the perks and Grandpa still help (owner, 23.12.2026).
    if (econ.ruleOn('insomnia')) {
      e *= b.loops.rule('insomnia').params['offlineFactor']!;
    }
    return e;
  }

  /// Income for the time since [GameState.lastSeenMs] (R-OFF-1, R-OFF-3).
  /// Null when there is nothing to report. Does not credit it.
  /// A summary shown but not collected (the app was closed over it) is
  /// carried over and adds up with the new absence, within one cap.
  OfflineReport? offlineSince(int nowMs) {
    final carried = s.offlineAmount > 0
        ? OfflineReport(s.offlineAway, s.offlineCounted, s.offlineAmount)
        : null;
    if (s.lastSeenMs <= 0) return carried;
    final away = (nowMs - s.lastSeenMs) / 1000;
    // Also a clock set back.
    if (away < b.offline.minAwaySeconds) return carried;
    final rate = econ.passive() * offlineEfficiency();
    final before = carried?.countedSeconds ?? 0;
    final counted = math.min(before + away, offlineCapSeconds());
    final extra = rate * math.max(0, counted - before);
    if (carried == null) {
      return extra > 0 ? OfflineReport(away, counted, extra) : null;
    }
    return OfflineReport(
      carried.awaySeconds + away,
      math.max(before, counted),
      carried.amount + extra,
    );
  }

  /// Keeps the summary on screen in the save until it is collected.
  void holdOffline(OfflineReport? r) {
    s
      ..offlineAway = r?.awaySeconds ?? 0
      ..offlineCounted = r?.countedSeconds ?? 0
      ..offlineAmount = r?.amount ?? 0;
  }

  /// Today's daily bonus, or null when already claimed today or the
  /// tutorial isn't done (playtest 08). [now] is local time.
  DailyBonus? dailyFor(DateTime now) {
    if (!s.tutorialDone) return null;
    final key = dateKey(now);
    if (key == s.dailyKey) return null;
    final today = DateTime(now.year, now.month, now.day);
    // Calendar days, not 24 h: DateTime arithmetic on dates crosses DST.
    int daysAgo(int n) =>
        dateKey(DateTime(today.year, today.month, today.day - n));
    final days = b.daily.minutes.length;
    var grace = false;
    final int day;
    if (s.dailyKey == daysAgo(1)) {
      day = s.dailyStreak % days + 1;
    } else if (s.dailyKey == daysAgo(2) &&
        s.dailyStreak > 0 &&
        (!s.dailyGraceUsed || econ.graceEveryDay)) {
      // One missed day keeps the streak, once a week (R-DZIEN-3); with
      // Grandma's trait every time (docs/18).
      day = s.dailyStreak % days + 1;
      grace = true;
    } else {
      day = 1;
    }
    final amount = math.max(
      b.daily.floorPerDay * day,
      passive() * 60 * b.daily.minutes[day - 1],
    );
    // The week's last day also brings a Mainspring, once they exist.
    final springs = day == days && econ.springsUnlocked
        ? econ.dailyLastDaySprings()
        : 0;
    return DailyBonus(key, day, amount, springs: springs, grace: grace);
  }

  // --------------------------------------------- challenges (02 §18) --

  /// Challenges start a little play after the tutorial ended — never
  /// during it, nor right as its last bubble closes (R-WYZ-1).
  bool get challengesUnlocked =>
      s.tutorialDone &&
      s.lifetime.secondsPlayed - s.tutorialEndPlay >=
          b.challenges.unlockPlaySeconds;

  /// The daily challenges (slots 0–2, in order) and the weekly one.
  List<Challenge> get dailyChallenges =>
      [...s.challenges.where((c) => !c.weekly)]
        ..sort((a, b) => a.slot.compareTo(b.slot));
  Challenge? get weeklyChallenge =>
      s.challenges.where((c) => c.weekly).firstOrNull;

  /// Brings the board to [now]: a new day hands out three new daily
  /// challenges, a new week a new weekly one. Done but unclaimed ones are
  /// paid first — nothing earned is lost (R-WYZ-5). Returns what that paid.
  ChallengePay refreshChallenges(
    DateTime now,
    ChallengePlayer Function() player,
    math.Random rng,
  ) {
    if (!challengesUnlocked) return const ChallengePay();
    var tiki = 0.0;
    var springs = 0;
    var bonus = 0.0;
    void payOut(Iterable<Challenge> list) {
      for (final c in list) {
        if (c.done && !c.claimed) {
          final p = claimChallenge(c);
          tiki += p.tiki;
          springs += p.springs;
          bonus += p.bonus;
        }
      }
    }

    final day = dateKey(now);
    if (s.challengeDay != day) {
      payOut(dailyChallenges);
      // Not the same kind two days running in a slot.
      final yesterday = {for (final c in dailyChallenges) c.slot: c.kind};
      s.challenges.removeWhere((c) => !c.weekly);
      final p = player();
      for (var slot = 0; slot < weeklySlot; slot++) {
        s.challenges.add(
          ChallengePlanner.pick(slot, p, rng, avoid: yesterday[slot]),
        );
      }
      s.challengeDay = day;
    }
    // A slot can be empty: a kind retired in an update drops out of the
    // save. Fill it rather than leave the day without its bonus.
    for (var slot = 0; slot < weeklySlot; slot++) {
      if (!s.challenges.any((c) => c.slot == slot)) {
        s.challenges.add(ChallengePlanner.pick(slot, player(), rng));
      }
    }
    final week = weekKey(now);
    if (s.challengeWeek != week) {
      final last = weeklyChallenge;
      if (last != null) payOut([last]);
      s.challenges.removeWhere((c) => c.weekly);
      s.challenges.add(
        ChallengePlanner.pick(weeklySlot, player(), rng, avoid: last?.kind),
      );
      s.challengeWeek = week;
    }
    // A weekly one that can no longer move — Golden Seconds stopped by
    // "Cloudy day", a full Mainspring with nothing to spend it on — is
    // swapped rather than left stuck for the rest of the week.
    final w = weeklyChallenge;
    if (w != null &&
        !w.done &&
        !w.claimed &&
        (w.kind == ChallengeKind.goldenWeek ||
            w.kind == ChallengeKind.springWeek)) {
      final p = player();
      if (!ChallengePlanner.available(weeklySlot, p).contains(w.kind)) {
        s.challenges
          ..remove(w)
          ..add(ChallengePlanner.pick(weeklySlot, p, rng, avoid: w.kind));
      }
    }
    return ChallengePay(tiki: tiki, springs: springs, bonus: bonus);
  }

  /// After a paradox or a new loop hits pay far less than when today's
  /// "earn N Tiki from hits" was set: its target is set again for the new
  /// run, keeping the share already done.
  void replanAfterReset(ChallengePlayer player, math.Random rng) {
    for (var i = 0; i < s.challenges.length; i++) {
      final c = s.challenges[i];
      if (c.kind != ChallengeKind.hitEarnings || c.done || c.claimed) {
        continue;
      }
      final target = ChallengePlanner.target(c.kind, player, rng);
      if (target >= c.target) continue;
      s.challenges[i] = Challenge(
        c.kind,
        target,
        progress: c.fraction * target,
      );
    }
  }

  /// What a challenge pays: minutes of passive income (at least a floor),
  /// or Mainsprings for the weekly one once they are unlocked.
  double challengeTiki(Challenge c) {
    if (challengeSprings(c) > 0) return 0;
    final cfg = b.challenges;
    return c.weekly
        ? math.max(cfg.weeklyFloor, passive() * 60 * cfg.weeklyMinutes)
        : math.max(cfg.dailyFloor, passive() * 60 * cfg.dailyMinutes);
  }

  int challengeSprings(Challenge c) => c.weekly && econ.springsUnlocked
      ? b.challenges.weeklySprings + econ.weeklyTraitSprings
      : 0;

  /// The bonus for all three daily challenges in one day.
  double challengeBonusTiki() {
    final cfg = b.challenges;
    return math.max(cfg.bonusFloor, passive() * 60 * cfg.bonusMinutes);
  }

  /// Mainsprings (a share of one) the GPS's trait adds to the all-three
  /// bonus (docs/18); 0 without it.
  double get challengeBonusSprings =>
      econ.springsUnlocked ? econ.dailyAllSpring : 0;

  /// Whether today's all-three bonus is still to come.
  bool get challengeBonusOpen => s.challengeBonusDay != s.challengeDay;

  /// Pays a finished challenge (and the day's bonus when it was the last of
  /// the three). Nothing for one not done or already paid.
  ChallengePay claimChallenge(Challenge c) {
    if (!c.done || c.claimed) return const ChallengePay();
    c.claimed = true;
    s.lifetime.challengesDone++;
    final tiki = challengeTiki(c);
    final springs = challengeSprings(c);
    // Gifts may go past the stock limit (R-SPR-4).
    s.springs += springs;
    if (tiki > 0) s.earn(tiki);
    var bonus = 0.0;
    var wound = 0.0;
    final daily = dailyChallenges;
    if (!c.weekly &&
        challengeBonusOpen &&
        daily.length == weeklySlot &&
        daily.every((d) => d.claimed)) {
      bonus = challengeBonusTiki();
      s.earn(bonus);
      s.challengeBonusDay = s.challengeDay;
      // GPS (docs/18): half a Mainspring wound on top.
      if (challengeBonusSprings > 0) {
        wound = challengeBonusSprings * econ.secondsPerSpring();
        _windSeconds(wound);
      }
    }
    return ChallengePay(
      tiki: tiki,
      springs: springs,
      bonus: bonus,
      springSeconds: wound,
    );
  }

  /// Today's free re-roll is still there.
  bool get challengeRerollOpen => s.challengeRerollDay != s.challengeDay;

  /// Swaps the daily challenge in [slot] for another kind, once a day,
  /// before it is done. Returns the new one, or null.
  Challenge? rerollChallenge(
    int slot,
    ChallengePlayer player,
    math.Random rng,
  ) {
    if (slot == weeklySlot || !challengeRerollOpen) return null;
    final i = s.challenges.indexWhere((c) => c.slot == slot);
    if (i < 0) return null;
    final old = s.challenges[i];
    if (old.done || old.claimed) return null;
    final fresh = ChallengePlanner.pick(slot, player, rng, avoid: old.kind);
    s.challenges[i] = fresh;
    s.challengeRerollDay = s.challengeDay;
    return fresh;
  }

  void claimDaily(DailyBonus d) {
    s.earn(d.amount);
    s.springs += d.springs; // a gift: may go over the stock's cap (R-SPR-4)
    s.dailyKey = d.key;
    s.dailyStreak = d.day;
    s.lifetime.dailyClaims++;
    if (d.grace) {
      s.dailyGraceUsed = true;
    } else if (d.day == 1) {
      s.dailyGraceUsed = false; // a new week, a new grace day
    }
  }

  void claimOffline(OfflineReport r, {double multiplier = 1}) {
    s.earn(r.amount * multiplier);
    if (r.countedSeconds < r.awaySeconds) s.lifetime.offlineFull++;
    holdOffline(null);
  }
}

/// yyyymmdd of a local date.
int dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// yyyymmdd of the Monday of [d]'s week (local calendar).
int weekKey(DateTime d) =>
    dateKey(DateTime(d.year, d.month, d.day - (d.weekday - 1)));

/// What claiming a challenge paid (docs/02 §18).
class ChallengePay {
  const ChallengePay({
    this.tiki = 0,
    this.springs = 0,
    this.bonus = 0,
    this.springSeconds = 0,
  });
  final double tiki;
  final int springs;

  /// Seconds of Mainspring the GPS's trait wound for all three (docs/18).
  final double springSeconds;

  /// The all-three bonus, when this claim completed the day.
  final double bonus;
}

/// The daily bonus on offer: streak [day] (1–7) pays [amount] and, on the
/// last day, [springs] Mainsprings. [grace]: yesterday was missed and this
/// week's grace day kept the streak.
class DailyBonus {
  const DailyBonus(
    this.key,
    this.day,
    this.amount, {
    this.springs = 0,
    this.grace = false,
  });
  final int key;
  final int day;
  final double amount;
  final int springs;
  final bool grace;
}
