import '../balance/balance.dart';
import 'game_state.dart';
import 'grading.dart';

enum AchievementCategory {
  earned,
  owned,
  perfects,
  perfectStreak,
  combo,
  golden,
  prestige,
  mode,
  season,
  hidden,
  // Added after playtest 25, after Cookie Clicker's kinds (docs/02 §8).
  exact,
  rounds,
  income,
  clocks,
  skillLevels,
  blindPerfects,
  playTime,
  meta,
  daily,
  shield,

  /// One-off feats with a fixed name, like [mode].
  feat,

  /// A clock's Mainspring level reached a master title (docs/12 R-SPR-6).
  mastery,
}

/// What the latest event knows that the saved state does not (docs/02 §8).
class AchievementContext {
  const AchievementContext({
    this.now,
    this.lastHitBlind = false,
    this.streak = 0,
    this.comboFull = false,
    this.lastHitPerfect = false,
    this.passive,
  });

  /// Local wall-clock time of the event (punctual / tenth-day badges).
  final DateTime? now;
  final bool lastHitBlind;

  /// Multiplier steps right after the hit (docs/15).
  final int streak;

  /// The multiplier is at its cap.
  final bool comboFull;
  final bool lastHitPerfect;

  /// Passive income per second without temporary boosts, when known
  /// (the once-a-second check).
  final double? passive;
}

class AchievementDef {
  const AchievementDef(
    this.id,
    this.category,
    this.check, {
    this.threshold = 0,
    this.generator,
    this.tier = 0,
    this.value,
    this.goal = 0,
  });

  /// One reached by counting [value] up to [goal]: its progress can be
  /// shown.
  AchievementDef.counted(
    String id,
    AchievementCategory category,
    double Function(GameState s, AchievementContext ctx) value,
    double goal, {
    double? threshold,
    String? generator,
    int tier = 0,
  }) : this(
         id,
         category,
         (s, c) => value(s, c) >= goal,
         threshold: threshold ?? goal,
         generator: generator,
         tier: tier,
         value: value,
         goal: goal,
       );

  /// How far along the player is; null for a feat done or not done.
  final double Function(GameState s, AchievementContext ctx)? value;
  final double goal;

  /// The mastery tier a master title is given at.
  final int tier;

  final String id;
  final AchievementCategory category;
  final bool Function(GameState s, AchievementContext ctx) check;

  /// Display number (amount, count…) for the localized name.
  final double threshold;
  final String? generator;

  bool get hidden => category == AchievementCategory.hidden;

  /// Name and description are fixed texts, not a template with a number.
  bool get fixedText =>
      category == AchievementCategory.mode ||
      category == AchievementCategory.hidden ||
      category == AchievementCategory.feat;
}

/// The full list (≈100), built from the thresholds in the balance file
/// (R-OSIAG-2). Each gives +1 % to the global multiplier (R-OSIAG-1).
List<AchievementDef> buildAchievements(Balance b) {
  final a = b.achievements;
  final list = <AchievementDef>[];
  for (final t in a.earnedThresholds) {
    list.add(
      AchievementDef.counted(
        'earned_${t.toStringAsExponential(0)}',
        AchievementCategory.earned,
        (s, _) => s.lifetime.earnedEver,
        t,
      ),
    );
  }
  for (final (i, g) in b.generators.indexed) {
    for (final n in a.ownedThresholdsFor(i)) {
      list.add(
        AchievementDef.counted(
          'owned_${g.id}_$n',
          AchievementCategory.owned,
          (s, _) => (s.owned[g.id] ?? 0).toDouble(),
          n.toDouble(),
          generator: g.id,
        ),
      );
    }
  }
  void counts(
    String prefix,
    AchievementCategory cat,
    List<int> thresholds,
    int Function(GameState s) value,
  ) {
    for (final n in thresholds) {
      list.add(
        AchievementDef.counted(
          '${prefix}_$n',
          cat,
          (s, _) => value(s).toDouble(),
          n.toDouble(),
        ),
      );
    }
  }

  counts(
    'perfects',
    AchievementCategory.perfects,
    a.perfectThresholds,
    (s) => s.lifetime.perfects,
  );
  counts(
    'perfectStreak',
    AchievementCategory.perfectStreak,
    a.perfectStreakThresholds,
    (s) => s.lifetime.bestPerfectStreak,
  );
  // The multiplier reached (docs/15): the id keeps the steps, the
  // threshold is the multiplier the texts show.
  for (final n in a.comboThresholds) {
    list.add(
      AchievementDef.counted(
        'combo_$n',
        AchievementCategory.combo,
        (s, _) => s.lifetime.bestCombo.toDouble(),
        n.toDouble(),
        threshold: 1 + b.combo.multiplierPerStep * n,
      ),
    );
  }
  counts(
    'golden',
    AchievementCategory.golden,
    a.goldenThresholds,
    (s) => s.lifetime.goldenCaught,
  );
  counts(
    'prestige',
    AchievementCategory.prestige,
    a.prestigeThresholds,
    (s) => s.prestiges,
  );
  counts(
    'exact',
    AchievementCategory.exact,
    a.exactThresholds,
    (s) => s.lifetime.exactHits,
  );
  counts(
    'rounds',
    AchievementCategory.rounds,
    a.roundThresholds,
    (s) => s.stats.rounds,
  );
  for (final t in a.incomeThresholds) {
    list.add(
      AchievementDef.counted(
        'income_${t.toStringAsExponential(0)}',
        AchievementCategory.income,
        (s, c) => c.passive ?? 0,
        t,
      ),
    );
  }
  counts(
    'clocks',
    AchievementCategory.clocks,
    a.clocksThresholds,
    (s) => s.owned.values.fold(0, (x, n) => x + n),
  );
  counts(
    'skillLevels',
    AchievementCategory.skillLevels,
    a.skillLevelThresholds,
    (s) => s.skills.values.fold(0, (x, n) => x + n),
  );
  counts(
    'blindPerfects',
    AchievementCategory.blindPerfects,
    a.blindPerfectThresholds,
    (s) => s.lifetime.blindPerfects,
  );
  counts(
    'playHours',
    AchievementCategory.playTime,
    a.playHoursThresholds,
    (s) => (s.lifetime.secondsPlayed / 3600).floor(),
  );
  counts(
    'achievements',
    AchievementCategory.meta,
    a.achievementCountThresholds,
    (s) => s.achievements.length,
  );
  counts(
    'daily',
    AchievementCategory.daily,
    a.dailyClaimThresholds,
    (s) => s.lifetime.dailyClaims,
  );
  counts(
    'shield',
    AchievementCategory.shield,
    a.shieldSaveThresholds,
    (s) => s.lifetime.shieldSaves,
  );
  // Master titles: levels bought with Mainsprings (docs/12 R-SPR-6).
  for (final g in b.generators) {
    // The id and the texts go by the title's key, the check by its tier.
    for (final (i, lv) in b.springs.titleLevels.indexed) {
      final key = b.springs.titleKeys[i];
      list.add(
        AchievementDef.counted(
          'mastery_${g.id}_$key',
          AchievementCategory.mastery,
          (s, _) => (s.clockLevels[g.id] ?? 0).toDouble(),
          lv.toDouble(),
          threshold: key.toDouble(),
          generator: g.id,
          tier: lv,
        ),
      );
    }
  }
  AchievementDef feat(String id, bool Function(GameState s) check) =>
      AchievementDef(id, AchievementCategory.feat, (s, _) => check(s));
  list.addAll([
    feat('feat_goldenFast', (s) => s.lifetime.goldenFast > 0),
    feat('feat_goldenFrenzy', (s) => s.lifetime.goldenInFrenzy > 0),
    AchievementDef.counted(
      'feat_dailyWeek',
      AchievementCategory.feat,
      (s, _) => s.dailyStreak.toDouble(),
      7,
    ),
    feat('feat_offlineFull', (s) => s.lifetime.offlineFull > 0),
    feat('feat_bothClocks', (s) => s.lifetime.bothClocksPerfects > 0),
    AchievementDef.counted(
      'feat_allPerks',
      AchievementCategory.feat,
      (s, _) => b.prestige.perks
          .where((p) => s.perks.contains(p.id))
          .length
          .toDouble(),
      b.prestige.perks.length.toDouble(),
    ),
    feat(
      'feat_noHands',
      (s) => s.earnedThisRun >= a.noHandsEarned && s.runTaps <= a.noHandsTaps,
    ),
    // The Time Loops: the story told, and a loop with every rule at once.
    AchievementDef.counted(
      'feat_story',
      AchievementCategory.feat,
      (s, _) => s.loopsDone.toDouble(),
      b.loops.storyChapters.toDouble(),
    ),
    feat('feat_allRules', (s) => s.seals.contains(LoopsConfig.allSeal)),
    AchievementDef(
      'mode_blind',
      AchievementCategory.mode,
      (s, c) => c.lastHitPerfect && c.lastHitBlind,
    ),
    AchievementDef(
      'mode_fast',
      AchievementCategory.mode,
      (s, c) => c.lastHitPerfect && c.lastHitBlind && c.streak >= 10,
    ),
    AchievementDef(
      'mode_both',
      AchievementCategory.mode,
      (s, c) => c.lastHitPerfect && c.lastHitBlind && c.comboFull,
    ),
    // One per calendar event, for reaching its goal in any year (§14).
    for (final se in b.seasons.list)
      AchievementDef(
        'season_${se.id}',
        AchievementCategory.season,
        (s, _) => s.seasonsDone.any((k) => k.startsWith('${se.id}-')),
      ),
    AchievementDef(
      'hidden_impatient',
      AchievementCategory.hidden,
      (s, _) => s.lifetime.earlyTaps >= a.impatientEarlyTaps,
    ),
    AchievementDef(
      'hidden_nap',
      AchievementCategory.hidden,
      (s, _) => s.lifetime.missedInARow >= a.napMissedRounds,
    ),
    AchievementDef('hidden_almost', AchievementCategory.hidden, (s, _) {
      // Just under, then just over the target (4.99, 5.01 on the dial).
      final e = s.stats.recentErrors;
      if (e.length < 2) return false;
      // Compare what the dial showed: a hit inside the jackpot window
      // reads exactly 5.00 (R-RUNDA-9), so -0.008 s is 5.00, not 4.99.
      final t = (b.round.target * 100).round();
      int shown(double err) => err.abs() < b.jackpot.window
          ? t
          : ((b.round.target + err) * 100).round();
      return shown(e[e.length - 2]) == t - 1 && shown(e.last) == t + 1;
    }),
    AchievementDef(
      'hidden_punctual',
      AchievementCategory.hidden,
      (s, c) =>
          c.lastHitPerfect &&
          c.now != null &&
          (c.now!.hour == 5 || c.now!.hour == 17) &&
          c.now!.minute == 0,
    ),
    AchievementDef(
      'hidden_tenth',
      AchievementCategory.hidden,
      (s, c) =>
          c.now != null &&
          c.now!.day == 5 &&
          s.lifetime.tenthDayPerfects >= a.tenthDayPerfects,
    ),
    AchievementDef(
      'hidden_fullCollection',
      AchievementCategory.hidden,
      (s, _) => b.skills.every((k) => (s.skills[k.id] ?? 0) >= k.maxLevel),
    ),
    AchievementDef(
      'hidden_museum',
      AchievementCategory.hidden,
      (s, _) => b.generators.every((g) => (s.owned[g.id] ?? 0) > 0),
    ),
    AchievementDef(
      'hidden_boiledEgg',
      AchievementCategory.hidden,
      (s, _) => (s.owned['grandma'] ?? 0) >= a.boiledEggGrandmas,
    ),
    AchievementDef(
      'hidden_midnight',
      AchievementCategory.hidden,
      (s, c) =>
          c.lastHitPerfect &&
          c.now != null &&
          c.now!.hour == 0 &&
          c.now!.minute == 0,
    ),
    AchievementDef(
      'hidden_stubborn',
      AchievementCategory.hidden,
      (s, _) => s.stats.byTier[Tier.miss]! >= a.stubbornMisses,
    ),
    AchievementDef(
      'hidden_atomic',
      AchievementCategory.hidden,
      (s, _) =>
          s.stats.nearErrors.length >= a.atomicSamples &&
          s.stats.typicalError <= a.atomicTypicalError,
    ),
  ]);
  return list;
}

/// Unlocks every achievement whose condition now holds; returns the new
/// ones (for toasts).
List<AchievementDef> unlockAchievements(
  List<AchievementDef> all,
  GameState s,
  AchievementContext ctx,
) {
  final out = <AchievementDef>[];
  for (final a in all) {
    if (s.achievements.contains(a.id)) continue;
    if (a.check(s, ctx)) {
      s.achievements.add(a.id);
      out.add(a);
    }
  }
  return out;
}
