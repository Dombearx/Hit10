/// Typed view of `assets/balance.json` — every gameplay number lives there
/// (docs/05-technika.md T-5). Pure Dart: no Flutter imports, so the game,
/// the tests and `tool/simulate.dart` all read the same data.
library;

import 'dart:convert';

class BalanceException implements Exception {
  BalanceException(this.errors);
  final List<String> errors;
  @override
  String toString() => 'Invalid balance.json:\n  ${errors.join('\n  ')}';
}

double _d(Object? v) => (v as num).toDouble();
int _i(Object? v) => (v as num).toInt();
List<double> _dl(Object? v) => (v as List).map(_d).toList(growable: false);
Map<String, Object?> _m(Object? v) => (v as Map).cast<String, Object?>();
List<Map<String, Object?>> _ml(Object? v) =>
    (v as List).map(_m).toList(growable: false);

class RoundConfig {
  RoundConfig(Map<String, Object?> j)
    : target = _d(j['target']),
      autoEndAfter = _d(j['autoEndAfter']),
      inputGraceAfterStart = _d(j['inputGraceAfterStart']),
      ignoreTapsBefore = _d(j['ignoreTapsBefore']),
      resultPause = _d(j['resultPause']),
      latestStart = _d(j['latestStart']),
      bulletZone = _d(j['bulletZone']),
      idleStopAfter = _i(j['idleStopAfter']);
  final double target;
  final double autoEndAfter;
  final double inputGraceAfterStart;

  /// A tap more than this many seconds of stopwatch time before the target
  /// is taken as accidental and ignored: the round goes on, the streak
  /// stays (R-RUNDA-5a, playtest: stray touches broke streaks).
  final double ignoreTapsBefore;
  final double resultPause;

  /// Where Start później's last level starts the stopwatch.
  final double latestStart;
  final double bulletZone;

  /// Untapped rounds in a row after which the stopwatch waits for a touch
  /// instead of starting the next round (phone put down, playtest 08).
  final int idleStopAfter;
}

/// BLISKO (docs/02 §2): a player's miss within [window] still pays
/// [reward] (in units of the tier rewards) but breaks the combo.
class CloseConfig {
  CloseConfig(Map<String, Object?> j)
    : window = _d(j['window']),
      reward = _d(j['reward']);
  final double window;
  final double reward;
}

/// Daily bonus (playtest 08): a 7-day streak; day N pays [minutes][N-1]
/// minutes of passive income, at least [floorPerDay]·N Tiki.
/// The 10.00 jackpot (docs/02 §2): a tap within [window] of 10.00 (as the
/// dial shows it; no skill widens it) also pays [productionSeconds] of the
/// clocks' income, at least [perfectMultiple] base PERFECTs.
class JackpotConfig {
  JackpotConfig(Map<String, Object?> j)
    : window = _d(j['window']),
      productionSeconds = _d(j['productionSeconds']),
      perfectMultiple = _d(j['perfectMultiple']);
  final double window;
  final double productionSeconds;
  final double perfectMultiple;
}

/// Calendar events (docs/02 §14): dates, the goal and its reward.
class SeasonsConfig {
  SeasonsConfig(Map<String, Object?> j)
    : catches = _i(j['catches']),
      hits = _i(j['hits']),
      rewardMinutes = _d(j['rewardMinutes']),
      rewardFloor = _d(j['rewardFloor']),
      all = _ml(j['list']).map(SeasonConfig.new).toList(growable: false);

  /// Seasonal items to catch (they replace the golden clock).
  final int catches;

  /// Hits (GOOD or better) to make while the season runs.
  final int hits;

  /// The reward: this many minutes of passive income, at least the floor.
  final double rewardMinutes;
  final double rewardFloor;

  /// Every season in the file, the switched-off ones too: QA previews them.
  final List<SeasonConfig> all;

  /// The seasons that run by the calendar.
  late final List<SeasonConfig> list = [
    for (final s in all)
      if (s.on) s,
  ];
}

class SeasonConfig {
  SeasonConfig(Map<String, Object?> j)
    : id = j['id']! as String,
      on = j['on'] != false,
      from = _md(j['from']),
      to = _md(j['to']),
      easterFrom = j['easterFrom'] == null ? null : _i(j['easterFrom']),
      easterTo = j['easterTo'] == null ? null : _i(j['easterTo']);
  final String id;

  /// `"on": false` in the balance file keeps the season for later: it does
  /// not start by date, and its theme and achievement are not offered.
  final bool on;

  /// Fixed dates as (month, day), inclusive…
  final (int, int)? from;
  final (int, int)? to;

  /// …or days relative to Easter Sunday.
  final int? easterFrom;
  final int? easterTo;

  static (int, int)? _md(Object? v) {
    if (v == null) return null;
    final p = (v as String).split('-');
    return (int.parse(p[0]), int.parse(p[1]));
  }
}

class DailyConfig {
  DailyConfig(Map<String, Object?> j)
    : minutes = [for (final m in j['minutes']! as List) _d(m)],
      floorPerDay = _d(j['floorPerDay']),
      lastDaySprings = _i(j['lastDaySprings']);
  final List<double> minutes;
  final double floorPerDay;

  /// Mainsprings the streak's last day adds, once they are unlocked
  /// (R-DZIEN-2).
  final int lastDaySprings;
}

/// Daily and weekly challenges (docs/02 §18).
class ChallengesConfig {
  ChallengesConfig(Map<String, Object?> j)
    : unlockPlaySeconds = _d(j['unlockPlaySeconds']),
      dailySeconds = _d(j['dailySeconds']),
      weeklySeconds = _d(j['weeklySeconds']),
      reachShare = _d(j['reachShare']),
      firstReachShare = _d(j['firstReachShare']),
      dailyMinutes = _d(j['dailyMinutes']),
      dailyFloor = _d(j['dailyFloor']),
      bonusMinutes = _d(j['bonusMinutes']),
      bonusFloor = _d(j['bonusFloor']),
      weeklyMinutes = _d(j['weeklyMinutes']),
      weeklyFloor = _d(j['weeklyFloor']),
      weeklySprings = _i(j['weeklySprings']);

  /// Challenges start this much play after the tutorial ended — never
  /// during it — usually still in the first session, so the first one
  /// gives a reason to come back.
  final double unlockPlaySeconds;

  /// A daily challenge is sized for about this much play, the weekly one
  /// for [weeklySeconds] over several sessions.
  final double dailySeconds;
  final double weeklySeconds;

  /// Share of simulated sessions of the player's own taps that reach a
  /// target (docs/14 §1).
  final double reachShare;

  /// The very first set is easier: the first visit should pay quickly.
  final double firstReachShare;

  /// Rewards: minutes of passive income, at least the floor in Tiki; the
  /// weekly pays [weeklySprings] Mainsprings once they are unlocked.
  final double dailyMinutes;
  final double dailyFloor;
  final double bonusMinutes;
  final double bonusFloor;
  final double weeklyMinutes;
  final double weeklyFloor;
  final int weeklySprings;
}

/// "Beginner's luck" (playtest 08): the first [rounds] rounds of a new
/// game pay more, so a new player buys within a minute. The windows stay
/// as they are: hitting 10.00 must stay an achievement.
class BeginnerConfig {
  BeginnerConfig(Map<String, Object?> j)
    : rounds = _i(j['rounds']),
      rewardMultiplier = _d(j['rewardMultiplier']),
      fadeRounds = _i(j['fadeRounds']),
      closeReward = _d(j['closeReward']);
  final int rounds;

  /// After [rounds], the bonus fades out linearly over this many rounds
  /// instead of stopping at once.
  final int fadeRounds;
  final double rewardMultiplier;

  /// What BLISKO pays during beginner's luck (instead of `close.reward`).
  final double closeReward;
}

class TierConfig {
  TierConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      window = _d(j['window']),
      reward = _d(j['reward']),
      echoShare = _d(j['echoShare']),
      comboStep = _i(j['comboStep']);
  final String id;
  final double window;
  final double reward;
  final double echoShare;
  final int comboStep;
}

class ComboConfig {
  ComboConfig(Map<String, Object?> j)
    : multiplierPerStep = _d(j['multiplierPerStep']),
      baseCap = _i(j['baseCap']),
      shieldRechargeSteps = _i(j['shieldRechargeSteps']),
      ladder = j['ladder'] == null ? null : ComboLadder(_m(j['ladder']));
  final double multiplierPerStep;
  final int baseCap;
  final int shieldRechargeSteps;

  /// The multiplier ladder (combo redesign); null = the streak rules.
  final ComboLadder? ladder;
}

/// Combo redesign (design/combo_sim.py): the multiplier climbs by
/// [steps] per tier, never past the cap; a miss resets it (a Shield
/// charge takes the miss); an exact 5.00 adds [jackpot] more. A Shield
/// charge comes back every [rechargeHits] hits.
class ComboLadder {
  ComboLadder(Map<String, Object?> j)
    : steps = {
        for (final t in const ['perfect', 'great', 'good'])
          t: _i(_m(j['steps'])[t]),
      },
      jackpot = _i(j['jackpot']),
      rechargeHits = _i(j['rechargeHits']);
  final Map<String, int> steps;
  final int jackpot;
  final int rechargeHits;
}

class SkillConfig {
  SkillConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      maxLevel = _i(j['maxLevel']),
      baseCost = _d(j['baseCost']),
      costGrowth = _d(j['costGrowth']),
      perLevel = _d(j['perLevel']);
  final String id;
  final int maxLevel;
  final double baseCost;
  final double costGrowth;
  final double perLevel;
}

class GeneratorConfig {
  GeneratorConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      sigma = _d(j['sigma']),
      baseCost = _d(j['baseCost']),
      baseRate = _d(j['baseRate']),
      requiresPerk = j['requiresPerk'] as String?;
  final String id;
  final double sigma;
  final double baseCost;
  final double baseRate;
  final String? requiresPerk;
}

/// Free ×[multiplier] for a generator at each owned count in [thresholds]
/// (R-ULEP-1: automatic, shown as a progress bar on the clock's card).
class MilestonesConfig {
  MilestonesConfig(Map<String, Object?> j)
    : thresholds = (j['thresholds'] as List).map(_i).toList(growable: false),
      lateFrom = _i(_m(j['late'])['fromGenerator']),
      thresholdsLate = (_m(j['late'])['thresholds'] as List)
          .map(_i)
          .toList(growable: false),
      lastFrom = _i(_m(j['last'])['fromGenerator']),
      thresholdsLast = (_m(j['last'])['thresholds'] as List)
          .map(_i)
          .toList(growable: false),
      multiplier = _d(j['multiplier']),
      multiplierLate = _d(_m(j['late'])['multiplier']),
      multiplierLast = _d(_m(j['last'])['multiplier']);

  /// Counts for the first clocks. Later clocks cost far more, so their
  /// counts are lower: every milestone (and its funny name) has to be
  /// reachable in a full game (playtest 27, tool/achievement_report.dart).
  final List<int> thresholds;
  final int lateFrom;
  final List<int> thresholdsLate;
  final int lastFrom;
  final List<int> thresholdsLast;
  final double multiplier;

  /// Later clocks reach all 8 milestones on fewer pieces, so each one
  /// gives less: about what they used to get from the few they reached
  /// (×2 everywhere sent a full game into a runaway, playtest 27).
  final double multiplierLate;
  final double multiplierLast;

  /// What each milestone multiplies the generator at [index] by.
  double multiplierFor(int index) => index >= lastFrom
      ? multiplierLast
      : index >= lateFrom
      ? multiplierLate
      : multiplier;

  /// The milestone counts of the generator at [index].
  List<int> thresholdsFor(int index) => index >= lastFrom
      ? thresholdsLast
      : index >= lateFrom
      ? thresholdsLate
      : thresholds;

  List<List<int>> get groups => [thresholds, thresholdsLate, thresholdsLast];
}

class SynergyConfig {
  SynergyConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      a = j['a'] as String,
      b = j['b'] as String,
      aPerB = _d(j['aPerB']),
      bPerA = _d(j['bPerA']),
      requires = _i(j['requires']);
  final String id;
  final String a;
  final String b;
  final double aPerB;
  final double bPerA;

  /// Active, for free, once the player owns this many of both (R-SYN-1).
  final int requires;
}

class GoldenEffectConfig {
  GoldenEffectConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      weight = _d(j['weight']),
      multiplier = j['multiplier'] == null ? 1 : _d(j['multiplier']),
      duration = j['duration'] == null ? 0 : _d(j['duration']),
      productionSeconds = j['productionSeconds'] == null
          ? 0
          : _d(j['productionSeconds']);
  final String id;
  final double weight;
  final double multiplier;
  final double duration;
  final double productionSeconds;
}

class GoldenConfig {
  GoldenConfig(Map<String, Object?> j)
    : intervalMin = _d(j['intervalMin']),
      intervalMax = _d(j['intervalMax']),
      visibleFor = _d(j['visibleFor']),
      tierStrength = _m(j['tierStrength']).map((k, v) => MapEntry(k, _d(v))),
      effects = _ml(j['effects']).map(GoldenEffectConfig.new).toList();
  final double intervalMin;
  final double intervalMax;
  final double visibleFor;
  final Map<String, double> tierStrength;
  final List<GoldenEffectConfig> effects;

  GoldenEffectConfig effect(String id) => effects.firstWhere((e) => e.id == id);
}

class ModeConfig {
  ModeConfig(Map<String, Object?> j)
    : unlockPerfects = _i(j['unlockPerfects']),
      rewardMultiplier = _d(j['rewardMultiplier']),
      hideDigitsAt = j['hideDigitsAt'] == null ? null : _d(j['hideDigitsAt']),
      hideDigitsTo = j['hideDigitsTo'] == null ? null : _d(j['hideDigitsTo']);
  final int unlockPerfects;
  final double rewardMultiplier;

  /// Blind hides the clock at a moment drawn each round from
  /// [hideDigitsAt]…[hideDigitsTo] (game time); without [hideDigitsTo]
  /// always at [hideDigitsAt].
  final double? hideDigitsAt;
  final double? hideDigitsTo;

  /// The moment this round's clock goes, for a uniform [r] in 0…1.
  double? hideAt(double r) {
    final from = hideDigitsAt;
    if (from == null) return null;
    final to = hideDigitsTo ?? from;
    return from + (to - from) * r;
  }
}

class OfflineConfig {
  OfflineConfig(Map<String, Object?> j)
    : capHours = _d(j['capHours']),
      efficiency = _d(j['efficiency']),
      minAwaySeconds = _d(j['minAwaySeconds']);
  final double capHours;
  final double efficiency;
  final double minAwaySeconds;
}

class AchievementsConfig {
  AchievementsConfig(Map<String, Object?> j)
    : bonusEach = _d(j['bonusEach']),
      earnedThresholds = _dl(j['earnedThresholds']),
      ownedThresholds = _ints(j['ownedThresholds']),
      ownedLateFrom = _i(_m(j['ownedThresholdsLate'])['fromGenerator']),
      ownedThresholdsLate = _ints(_m(j['ownedThresholdsLate'])['thresholds']),
      ownedLastFrom = _i(_m(j['ownedThresholdsLast'])['fromGenerator']),
      ownedThresholdsLast = _ints(_m(j['ownedThresholdsLast'])['thresholds']),
      perfectThresholds = _ints(j['perfectThresholds']),
      perfectStreakThresholds = _ints(j['perfectStreakThresholds']),
      comboThresholds = _ints(j['comboThresholds']),
      goldenThresholds = _ints(j['goldenThresholds']),
      prestigeThresholds = _ints(j['prestigeThresholds']),
      impatientEarlyTaps = _i(j['impatientEarlyTaps']),
      napMissedRounds = _i(j['napMissedRounds']),
      boiledEggGrandmas = _i(j['boiledEggGrandmas']),
      tenthDayPerfects = _i(j['tenthDayPerfects']),
      exactThresholds = _ints(j['exactThresholds']),
      roundThresholds = _ints(j['roundThresholds']),
      incomeThresholds = _dl(j['incomeThresholds']),
      clocksThresholds = _ints(j['clocksThresholds']),
      skillLevelThresholds = _ints(j['skillLevelThresholds']),
      blindPerfectThresholds = _ints(j['blindPerfectThresholds']),
      playHoursThresholds = _ints(j['playHoursThresholds']),
      achievementCountThresholds = _ints(j['achievementCountThresholds']),
      dailyClaimThresholds = _ints(j['dailyClaimThresholds']),
      shieldSaveThresholds = _ints(j['shieldSaveThresholds']),
      noHandsEarned = _d(j['noHandsEarned']),
      noHandsTaps = _i(j['noHandsTaps']),
      stubbornMisses = _i(j['stubbornMisses']),
      atomicTypicalError = _d(j['atomicTypicalError']),
      atomicSamples = _i(j['atomicSamples']);
  static List<int> _ints(Object? v) =>
      (v as List).map(_i).toList(growable: false);
  final double bonusEach;
  final List<double> earnedThresholds;
  final List<int> ownedThresholds;

  /// Later clocks cost far more: fewer pieces count (playtest 25, the
  /// achievement report showed 200 of the last clocks out of reach).
  final int ownedLateFrom;
  final List<int> ownedThresholdsLate;
  final int ownedLastFrom;
  final List<int> ownedThresholdsLast;

  /// Piece counts with an achievement for the generator at [index].
  List<int> ownedThresholdsFor(int index) => index >= ownedLastFrom
      ? ownedThresholdsLast
      : index >= ownedLateFrom
      ? ownedThresholdsLate
      : ownedThresholds;
  final List<int> perfectThresholds;
  final List<int> perfectStreakThresholds;
  final List<int> comboThresholds;
  final List<int> goldenThresholds;
  final List<int> prestigeThresholds;
  final int impatientEarlyTaps;
  final int napMissedRounds;
  final int boiledEggGrandmas;
  final int tenthDayPerfects;
  final List<int> exactThresholds;
  final List<int> roundThresholds;
  final List<double> incomeThresholds;
  final List<int> clocksThresholds;
  final List<int> skillLevelThresholds;
  final List<int> blindPerfectThresholds;
  final List<int> playHoursThresholds;
  final List<int> achievementCountThresholds;
  final List<int> dailyClaimThresholds;
  final List<int> shieldSaveThresholds;
  final double noHandsEarned;
  final int noHandsTaps;
  final int stubbornMisses;
  final double atomicTypicalError;
  final int atomicSamples;
}

class PerkConfig {
  PerkConfig(Map<String, Object?> j)
    : id = j['id'] as String,
      cost = _i(j['cost']),
      requires = j['requires'] as String?,
      params = j['params'] == null
          ? const {}
          : _m(j['params']).map((k, v) => MapEntry(k, _d(v)));
  final String id;
  final int cost;
  final String? requires;
  final Map<String, double> params;
}

class PrestigeConfig {
  PrestigeConfig(Map<String, Object?> j)
    : divisor = _d(j['divisor']),
      root = _d(j['root']),
      bonusPerChronon = _d(j['bonusPerChronon']),
      perks = _ml(j['perks']).map(PerkConfig.new).toList();
  final double divisor;

  /// Chronons grow with the [root]-th root of lifetime Tiki (R-PRES-2).
  final double root;
  final double bonusPerChronon;
  final List<PerkConfig> perks;
}

class AdsConfig {
  AdsConfig(Map<String, Object?> j)
    : unlockAfterSeconds = _d(j['unlockAfterSeconds']),
      offlineMultiplier = _d(_m(j['offline'])['multiplier']),
      offlineMinAwaySeconds = _d(_m(j['offline'])['minAwaySeconds']),
      turboMultiplier = _d(_m(j['turbo'])['multiplier']),
      turboDuration = _d(_m(j['turbo'])['duration']),
      turboMaxStock = _d(_m(j['turbo'])['maxStock']),
      turboCooldown = _d(_m(j['turbo'])['cooldown']),
      bagProductionSeconds = _d(_m(j['bag'])['productionSeconds']),
      bagCooldown = _d(_m(j['bag'])['cooldown']),
      rescueMinStreak = _i(_m(j['rescue'])['minStreak']),
      rescueCooldown = _d(_m(j['rescue'])['cooldown']),
      rescueOfferSeconds = _d(_m(j['rescue'])['offerSeconds']),
      goldenCooldown = _d(_m(j['golden'])['cooldown']),
      springPerDay = _i(_m(j['spring'])['perDay']);
  final double unlockAfterSeconds;
  final double offlineMultiplier;
  final double offlineMinAwaySeconds;
  final double turboMultiplier;
  final double turboDuration;
  final double turboMaxStock;

  /// Between two Turbo ads (playtest 08: players chained 8 in 3 minutes).
  final double turboCooldown;
  final double bagProductionSeconds;
  final double bagCooldown;
  final int rescueMinStreak;
  final double rescueCooldown;
  final double rescueOfferSeconds;
  final double goldenCooldown;

  /// "Wind it" ads a local day: each refills the winding reserve (R-SPR-3b).
  final int springPerDay;
}

/// Mainsprings and clock levels (docs/12 §3.1, R-SPR): a currency that
/// winds itself in real time and faster with exact hits, spent on levels
/// that survive the paradox.
class SpringsConfig {
  SpringsConfig(Map<String, Object?> j)
    : secondsPerSpring = _d(j['secondsPerSpring']),
      hitSeconds = _d(j['hitSeconds']),
      hitReserve = _d(j['hitReserve']),
      hitReserveRefill = _d(j['hitReserveRefill']),
      maxStock = _i(j['maxStock']),
      firstGift = _i(j['firstGift']),
      levelFactor = _d(j['levelFactor']),
      maxLevel = _i(j['maxLevel']),
      titleLevels = [for (final v in j['titleLevels']! as List) _i(v)],
      titleKeys = [for (final v in j['titleKeys']! as List) _i(v)];

  /// Real seconds that wind one Mainspring (R-SPR-2).
  final double secondsPerSpring;

  /// Seconds one exact hit winds (R-SPR-3).
  final double hitSeconds;

  /// The winding reserve: the most the hits can wind at once, and the
  /// seconds of it that come back per real second (R-SPR-3).
  final double hitReserve;
  final double hitReserveRefill;

  /// Real seconds an empty reserve takes to fill up.
  double get reserveRefillSeconds =>
      hitReserveRefill > 0 ? hitReserve / hitReserveRefill : double.infinity;

  /// Ready Mainsprings kept; winding stops while full (R-SPR-4).
  final int maxStock;

  /// Given with the first paradox, to try a level right away.
  final int firstGift;

  /// What each mastery tier multiplies the clock by, and the most tiers
  /// (R-SPR-5).
  final double levelFactor;
  final int maxLevel;

  /// Tiers that give a master title (an achievement, R-SPR-6), and the key
  /// each title's texts and achievement id go by (the levels they were at
  /// when there were ten: saves keep their titles).
  final List<int> titleLevels;
  final List<int> titleKeys;

  /// The texts' key of the title given at [level], or null.
  int? titleKeyAt(int level) {
    final i = titleLevels.indexOf(level);
    return i < 0 ? null : titleKeys[i];
  }

  /// Mainsprings level [level] (1-based) costs: N for level N.
  int costOf(int level) => level;
}

/// The ways to a stopwatch face (docs/17 §5). Each track shows its own
/// next face in the gallery (R-TARCZA-2).
enum DialTrack {
  /// Tiki earned in all runs (`earned`): the first days only (docs/17 §1).
  earned,

  /// Clock mastery tiers in total (`tiers`, R-SPR-5).
  mastery,

  /// The story: Time Loops finished (`loops`) and their seals (`seal`,
  /// R-PETLA-5).
  loops,

  /// Chronos owned in one loop (`chronosInLoop`): for staying on.
  feat,

  /// Days the daily bonus was claimed (`dailyClaims`), no streak needed.
  loyalty,
}

/// A stopwatch face and what unlocks it (docs/17 §5): one of `earned`,
/// `tiers`, `loops`, `seal`, `chronosInLoop`, `dailyClaims`. A face with
/// none of them (the classic) is there from the start.
class DialConfig {
  DialConfig(Map<String, Object?> j)
    : id = j['id']! as String,
      earned = j['earned'] == null ? 0 : _d(j['earned']),
      seal = j['seal'] as String?,
      tiers = j['tiers'] == null ? 0 : _i(j['tiers']),
      loops = j['loops'] == null ? 0 : _i(j['loops']),
      chronosInLoop = j['chronosInLoop'] == null ? 0 : _i(j['chronosInLoop']),
      dailyClaims = j['dailyClaims'] == null ? 0 : _i(j['dailyClaims']),
      conditions = const [
        'earned',
        'seal',
        'tiers',
        'loops',
        'chronosInLoop',
        'dailyClaims',
      ].where(j.containsKey).length;
  final String id;
  final double earned;
  final String? seal;
  final int tiers;
  final int loops;
  final int chronosInLoop;
  final int dailyClaims;

  /// How many unlock keys the entry has (the balance check wants one).
  final int conditions;

  DialTrack get track => seal != null || loops > 0
      ? DialTrack.loops
      : tiers > 0
      ? DialTrack.mastery
      : chronosInLoop > 0
      ? DialTrack.feat
      : dailyClaims > 0
      ? DialTrack.loyalty
      : DialTrack.earned;

  /// The count the face needs on its track (0 for a seal and the classic).
  double get need => switch (track) {
    DialTrack.earned => earned,
    DialTrack.mastery => tiers.toDouble(),
    DialTrack.loops => loops.toDouble(),
    DialTrack.feat => chronosInLoop.toDouble(),
    DialTrack.loyalty => dailyClaims.toDouble(),
  };
}

/// One changed rule of a Time Loop and the seal finishing it gives
/// (docs/13 §5.2, R-PETLA-4/5).
class LoopRuleConfig {
  LoopRuleConfig(Map<String, Object?> j)
    : id = j['id']! as String,
      params = j['params'] == null
          ? const {}
          : _m(j['params']).map((k, v) => MapEntry(k, _d(v))),
      seal = _m(j['seal']).map((k, v) => MapEntry(k, _d(v))),
      story = j['story'] != false;
  final String id;

  /// Part of the story (brought in order, R-PETLA-4); false: only to pick
  /// once the story is done (R-PETLA-8).
  final bool story;
  final Map<String, double> params;
  final Map<String, double> seal;
}

/// Time Loops (docs/13 §5.2): the goal that ends one, and the rules of the
/// next ones in the order Chronos brings them.
class LoopsConfig {
  LoopsConfig(Map<String, Object?> j)
    : goal = j['goal']! as String,
      goalBonusSprings = _i(j['goalBonusSprings']),
      storyChapters = _i(j['storyChapters']),
      allIncomeMultiplier = _d(_m(j['allSeal'])['incomeMultiplier']),
      rules = _ml(j['rules']).map(LoopRuleConfig.new).toList();

  /// The clock whose first unit ends the loop (R-PETLA-1).
  final String goal;

  /// Mainsprings each bonus of that clock pays, once a loop (R-PETLA-2a).
  final int goalBonusSprings;
  final int storyChapters;

  /// The seal for a loop with every rule at once (R-PETLA-9): what it
  /// multiplies all income by, for good.
  final double allIncomeMultiplier;

  /// That seal's id, next to the rules' own.
  static const allSeal = 'all';
  final List<LoopRuleConfig> rules;

  LoopRuleConfig rule(String id) => rules.firstWhere((r) => r.id == id);

  /// The rules the story brings, in order.
  Iterable<LoopRuleConfig> get storyRules => rules.where((r) => r.story);
}

class UiConfig {
  UiConfig(Map<String, Object?> j)
    : skillRevealFraction = _d(j['skillRevealFraction']),
      generatorPopupsPerSecond = _d(j['generatorPopupsPerSecond']);
  final double skillRevealFraction;
  final double generatorPopupsPerSecond;
}

/// Clock traits (docs/18 §4, R-CECHA): what each clock's master titles
/// add to the game. Per clock two parameter maps: the first comes with the
/// first title tier (`springs.titleLevels[0]`), the second with the
/// second and adds to it; a key in both takes the second's value (a total,
/// not a step: "perks −20% in all").
class TraitsConfig {
  TraitsConfig(Map<String, Object?> j)
    : tiers = {
        for (final e in j.entries)
          e.key: [
            for (final t in e.value! as List)
              {for (final p in _m(t).entries) p.key: _d(p.value)},
          ],
      };

  /// Clock → [tier I params, tier II params].
  final Map<String, List<Map<String, double>>> tiers;

  /// The parameters of clock [id]'s trait tier [tier] (0 or 1).
  Map<String, double> of(String id, int tier) {
    final t = tiers[id];
    return t == null || tier >= t.length ? const {} : t[tier];
  }
}

class Balance {
  Balance._(Map<String, Object?> j)
    : version = _i(j['version']),
      economyTickHz = _d(j['economyTickHz']),
      round = RoundConfig(_m(j['round'])),
      tiers = _ml(j['tiers']).map(TierConfig.new).toList(),
      combo = ComboConfig(_m(j['combo'])),
      skills = _ml(j['skills']).map(SkillConfig.new).toList(),
      generators = _ml(j['generators']).map(GeneratorConfig.new).toList(),
      generatorCostGrowth = _d(j['generatorCostGrowth']),
      milestones = MilestonesConfig(_m(j['milestones'])),
      synergies = _ml(j['synergies']).map(SynergyConfig.new).toList(),
      golden = GoldenConfig(_m(j['golden'])),
      blind = ModeConfig(_m(_m(j['modes'])['blind'])),
      offline = OfflineConfig(_m(j['offline'])),
      achievements = AchievementsConfig(_m(j['achievements'])),
      prestige = PrestigeConfig(_m(j['prestige'])),
      ads = AdsConfig(_m(j['ads'])),
      beginner = BeginnerConfig(_m(j['beginner'])),
      close = CloseConfig(_m(j['close'])),
      daily = DailyConfig(_m(j['daily'])),
      challenges = ChallengesConfig(_m(j['challenges'])),
      seasons = SeasonsConfig(_m(j['seasons'])),
      jackpot = JackpotConfig(_m(j['jackpot'])),
      springs = SpringsConfig(_m(j['springs'])),
      traits = TraitsConfig(_m(j['traits'])),
      loops = LoopsConfig(_m(j['loops'])),
      dials = _ml(j['dials']).map(DialConfig.new).toList(growable: false),
      ui = UiConfig(_m(j['ui']));

  /// Parses and validates; throws [BalanceException] listing every problem.
  factory Balance.fromJsonString(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw BalanceException(['not valid JSON: ${e.message}']);
    }
    final Balance b;
    try {
      b = Balance._(_m(decoded));
    } on Object catch (e) {
      // A missing field or wrong type surfaces as a cast error.
      throw BalanceException(['missing or mistyped field: $e']);
    }
    final errors = b.validate();
    if (errors.isNotEmpty) throw BalanceException(errors);
    return b;
  }

  final int version;
  final double economyTickHz;
  final RoundConfig round;
  final List<TierConfig> tiers;
  final ComboConfig combo;
  final List<SkillConfig> skills;
  final List<GeneratorConfig> generators;
  final double generatorCostGrowth;
  final MilestonesConfig milestones;
  final List<SynergyConfig> synergies;
  final GoldenConfig golden;
  final ModeConfig blind;
  final OfflineConfig offline;
  final AchievementsConfig achievements;
  final PrestigeConfig prestige;
  final AdsConfig ads;
  final BeginnerConfig beginner;
  final CloseConfig close;
  final DailyConfig daily;
  final ChallengesConfig challenges;
  final SeasonsConfig seasons;
  final JackpotConfig jackpot;
  final SpringsConfig springs;
  final TraitsConfig traits;
  final LoopsConfig loops;
  final List<DialConfig> dials;
  final UiConfig ui;

  TierConfig tier(String id) => tiers.firstWhere((t) => t.id == id);
  SkillConfig skill(String id) => skills.firstWhere((s) => s.id == id);
  GeneratorConfig generator(String id) =>
      generators.firstWhere((g) => g.id == id);
  PerkConfig perk(String id) => prestige.perks.firstWhere((p) => p.id == id);

  /// Cross-field checks (T-6). Returns human-readable problems; empty = valid.
  List<String> validate() {
    final e = <String>[];
    final ch = challenges;
    for (final share in [ch.reachShare, ch.firstReachShare]) {
      if (share <= 0 || share >= 1) {
        e.add('challenges: reach shares must be between 0 and 1');
      }
    }
    if (ch.dailySeconds <= 0 || ch.weeklySeconds < ch.dailySeconds) {
      e.add('challenges: dailySeconds > 0 and weeklySeconds >= dailySeconds');
    }
    void unique(String what, Iterable<String> ids) {
      final seen = <String>{};
      for (final id in ids) {
        if (!seen.add(id)) e.add('duplicate $what id "$id"');
      }
    }

    const tierOrder = ['perfect', 'great', 'good'];
    if (tiers.map((t) => t.id).join(',') != tierOrder.join(',')) {
      e.add('tiers must be exactly ${tierOrder.join(', ')} in that order');
    }
    if (daily.minutes.isEmpty) e.add('daily.minutes must not be empty');
    if (tiers.map((t) => t.id).join(',') == tierOrder.join(',') &&
        close.window <= tier('good').window) {
      e.add('close.window must be wider than the good window');
    }
    for (var i = 1; i < tiers.length; i++) {
      if (tiers[i].window <= tiers[i - 1].window) {
        e.add(
          'tier "${tiers[i].id}" window must be wider than "${tiers[i - 1].id}"',
        );
      }
    }
    const skillIds = {
      'power',
      'fastForward',
      'ticking',
      'wideEye',
      'combo',
      'magnet',
      'echo',
      'bulletTime',
      'luck',
      'shield',
      'goldenTouch',
    };
    unique('skill', skills.map((s) => s.id));
    final missingSkills = skillIds.difference(skills.map((s) => s.id).toSet());
    if (missingSkills.isNotEmpty) e.add('missing skills: $missingSkills');
    for (final s in skills) {
      if (s.maxLevel < 1) e.add('skill "${s.id}" maxLevel must be ≥ 1');
      if (s.baseCost <= 0) e.add('skill "${s.id}" baseCost must be > 0');
      if (s.maxLevel > 1 && s.costGrowth <= 1) {
        e.add('skill "${s.id}" costGrowth must be > 1');
      }
    }
    if (e.isEmpty) {
      // Perfect window must stay inside great even with both skills maxed (R-PROG-2).
      final magnet = skill('magnet');
      final wide = skill('wideEye');
      final perfectMax =
          tier('perfect').window + magnet.perLevel * magnet.maxLevel;
      final greatMin = tier('great').window;
      if (perfectMax >= greatMin) {
        e.add(
          'max perfect window $perfectMax must be below great window $greatMin',
        );
      }
      if (wide.perLevel < 0) e.add('wideEye perLevel must be ≥ 0');
      final bt = skill('bulletTime');
      if (1 - bt.perLevel * bt.maxLevel <= 0) {
        e.add('bulletTime at max level must leave a positive divisor');
      }
      final ff = skill('fastForward');
      if (ff.perLevel <= 0) e.add('fastForward perLevel must be > 0');
    }
    unique('generator', generators.map((g) => g.id));
    double? prevCost;
    for (final g in generators) {
      if (g.sigma < 0) e.add('generator "${g.id}" sigma must be ≥ 0');
      if (g.baseRate <= 0) e.add('generator "${g.id}" baseRate must be > 0');
      if (prevCost != null && g.baseCost <= prevCost) {
        e.add('generator "${g.id}" must cost more than the previous one');
      }
      prevCost = g.baseCost;
    }
    if (generatorCostGrowth <= 1) e.add('generatorCostGrowth must be > 1');
    final ms = milestones;
    for (final t in ms.groups) {
      if (t.isEmpty || t.first <= 0) {
        e.add('milestones thresholds must start above 0');
      }
      for (var i = 1; i < t.length; i++) {
        if (t[i] <= t[i - 1]) e.add('milestones thresholds must increase');
      }
      // One funny name per milestone (tools/l10n/upgrades.py writes 8).
      if (t.length != ms.thresholds.length) {
        e.add('every milestones group needs the same number of counts');
      }
    }
    if (ms.lateFrom > ms.lastFrom) {
      e.add('milestones late group must start before the last one');
    }
    if (ms.multiplier <= 1 ||
        ms.multiplierLate <= 1 ||
        ms.multiplierLast <= 1) {
      e.add('milestones multiplier must be > 1');
    }
    final genIds = generators.map((g) => g.id).toSet();
    final perkIds = prestige.perks.map((p) => p.id).toSet();
    unique('synergy', synergies.map((s) => s.id));
    for (final s in synergies) {
      for (final partner in [s.a, s.b]) {
        if (!genIds.contains(partner)) {
          e.add('synergy "${s.id}" unknown generator "$partner"');
        }
      }
      if (s.requires <= 0) e.add('synergy "${s.id}" requires must be > 0');
    }
    unique('perk', prestige.perks.map((p) => p.id));
    for (final p in prestige.perks) {
      if (p.requires != null && !perkIds.contains(p.requires)) {
        e.add('perk "${p.id}" requires unknown perk "${p.requires}"');
      }
    }
    for (final g in generators) {
      if (g.requiresPerk != null && !perkIds.contains(g.requiresPerk)) {
        e.add('generator "${g.id}" requires unknown perk "${g.requiresPerk}"');
      }
    }
    const goldenIds = {'frenzy', 'lucky', 'hotHand'};
    if (golden.effects
            .map((x) => x.id)
            .toSet()
            .difference(goldenIds)
            .isNotEmpty ||
        golden.effects.length != goldenIds.length) {
      e.add('golden effects must be exactly $goldenIds');
    }
    if (golden.intervalMin <= 0 || golden.intervalMax < golden.intervalMin) {
      e.add('golden interval must satisfy 0 < min ≤ max');
    }
    for (final t in tierOrder) {
      if (!golden.tierStrength.containsKey(t)) {
        e.add('golden tierStrength missing "$t"');
      }
    }
    if (offline.efficiency < 0 || offline.efficiency > 1) {
      e.add('offline efficiency must be within 0..1');
    }
    if (prestige.divisor <= 0 || prestige.root <= 0) {
      e.add('prestige divisor and root must be > 0');
    }
    if (round.latestStart < 0 ||
        round.latestStart > round.target - round.bulletZone - 2.8 + 1e-9) {
      e.add('latestStart must leave at least 2.8 s before the focus zone');
    }
    for (final se in seasons.all) {
      final fixed = se.from != null && se.to != null;
      final easter = se.easterFrom != null && se.easterTo != null;
      if (fixed == easter) {
        e.add('season ${se.id} needs from/to or easterFrom/easterTo');
      }
    }
    unique('season', seasons.all.map((x) => x.id));
    if (jackpot.window > tier('perfect').window) {
      e.add('the jackpot window must not exceed the base PERFECT window');
    }
    if (seasons.catches < 1 || seasons.hits < 1) {
      e.add('season goals must be ≥ 1');
    }
    final sp = springs;
    if (sp.secondsPerSpring <= 0 || sp.maxStock < 1 || sp.maxLevel < 1) {
      e.add('springs secondsPerSpring, maxStock and maxLevel must be positive');
    }
    if (sp.hitSeconds < 0 || sp.hitReserve < 0 || sp.levelFactor < 1) {
      e.add('springs hitSeconds, hitReserve ≥ 0 and levelFactor ≥ 1');
    }
    if (sp.hitReserveRefill < 0) e.add('springs hitReserveRefill ≥ 0');
    if (ads.springPerDay < 0) e.add('ads spring perDay must be ≥ 0');
    // Otherwise the dearest levels could never be afforded (idle_sim:
    // a bot saving for level 8 sat on a full stock of 7 for months).
    if (sp.maxStock < sp.costOf(sp.maxLevel)) {
      e.add('springs maxStock must cover the dearest level');
    }
    for (final t in sp.titleLevels) {
      if (t < 1 || t > sp.maxLevel) e.add('springs titleLevels within 1..max');
    }
    if (sp.titleKeys.length != sp.titleLevels.length) {
      e.add('springs titleKeys: one for each of titleLevels');
    }
    // Each clock's two traits, one per master title (docs/18 §4).
    for (final id in traits.tiers.keys) {
      if (!generators.any((g) => g.id == id)) {
        e.add('traits: "$id" is not a generator');
      }
    }
    for (final g in generators) {
      final t = traits.tiers[g.id];
      if (t == null || t.length != sp.titleLevels.length) {
        e.add('traits "${g.id}": one entry per title level');
      }
    }
    unique('loop rule', loops.rules.map((r) => r.id));
    if (!generators.any((g) => g.id == loops.goal)) {
      e.add('loops goal "${loops.goal}" is not a generator');
    }
    unique('dial', dials.map((d) => d.id));
    if (dials.isEmpty ||
        dials.first.track != DialTrack.earned ||
        dials.first.earned != 0) {
      e.add('the first dial must be free (earned 0)');
    }
    for (final d in dials) {
      if (d.conditions > 1) e.add('dial "${d.id}": one condition only');
    }
    // On each track a face needs more than the one before it (docs/17 §5).
    final last = <DialTrack, double>{};
    for (final d in dials.skip(1)) {
      if (d.seal != null) {
        if (!loops.rules.any((r) => r.id == d.seal)) {
          e.add('dial "${d.id}": unknown loop rule "${d.seal}"');
        }
        continue;
      }
      final before = last[d.track] ?? (d.track == DialTrack.earned ? 0 : -1);
      if (d.need <= before) {
        e.add('dial "${d.id}" must need more than the previous one');
      }
      last[d.track] = d.need;
    }
    final maxTiers = generators.length * springs.maxLevel;
    if (dials.any((d) => d.tiers > maxTiers)) {
      e.add('a dial needs more mastery tiers than there are ($maxTiers)');
    }
    if (ads.turboMaxStock < ads.turboDuration) {
      e.add('ads turbo maxStock must be ≥ duration');
    }
    return e;
  }
}
