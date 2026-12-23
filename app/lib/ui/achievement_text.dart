import 'package:flutter/painting.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/master_texts.dart';
import '../model/achievements.dart';
import 'catalog.dart';
import 'format.dart';
import 'seasons_ui.dart';

/// Localized name and description of an achievement (templates for the
/// counted ones, fixed texts for the rest).
(String, String) achievementText(AppLocalizations l, Fmt f, AchievementDef a) {
  final n = a.threshold;
  final count = f.round(n);
  switch (a.category) {
    case AchievementCategory.earned:
      return (l.ach_earned(count), l.ach_earned_desc(count));
    case AchievementCategory.owned:
      final g = generatorName(l, a.generator!);
      return (l.ach_owned(g, count), l.ach_owned_desc(g, count));
    case AchievementCategory.perfects:
      return (l.ach_perfects(count), l.ach_perfects_desc(count));
    case AchievementCategory.perfectStreak:
      return (l.ach_perfectStreak(count), l.ach_perfectStreak_desc(count));
    case AchievementCategory.combo:
      final m = f.mult(n);
      return (l.ach_combo(m), l.ach_combo_desc(m));
    case AchievementCategory.golden:
      return (l.ach_golden(count), l.ach_golden_desc(count));
    case AchievementCategory.prestige:
      return (l.ach_prestige(count), l.ach_prestige_desc(count));
    case AchievementCategory.season:
      final name = seasonName(l, a.id.substring('season_'.length));
      return (l.ach_season(name), l.ach_season_desc(name));
    case AchievementCategory.exact:
      return (l.ach_exact(count), l.ach_exact_desc(count));
    case AchievementCategory.rounds:
      return (l.ach_rounds(count), l.ach_rounds_desc(count));
    case AchievementCategory.income:
      return (l.ach_income(count), l.ach_income_desc(count));
    case AchievementCategory.clocks:
      return (l.ach_clocks(count), l.ach_clocks_desc(count));
    case AchievementCategory.skillLevels:
      return (l.ach_skillLevels(count), l.ach_skillLevels_desc(count));
    case AchievementCategory.blindPerfects:
      return (l.ach_blindPerfects(count), l.ach_blindPerfects_desc(count));
    case AchievementCategory.playTime:
      return (l.ach_playHours(count), l.ach_playHours_desc(count));
    case AchievementCategory.meta:
      return (l.ach_achievements(count), l.ach_achievements_desc(count));
    case AchievementCategory.daily:
      return (l.ach_daily(count), l.ach_daily_desc(count));
    case AchievementCategory.shield:
      return (l.ach_shield(count), l.ach_shield_desc(count));
    case AchievementCategory.mastery:
      final g = generatorName(l, a.generator!);
      final lv = n.round();
      return (
        masterTexts(l, a.generator!, lv)?.$1 ?? '$g $lv',
        l.ach_mastery_desc(g, '${a.tier}'),
      );
    case AchievementCategory.mode:
    case AchievementCategory.hidden:
    case AchievementCategory.feat:
      return (
        fixedAchievementName(l, a.id) ?? a.id,
        fixedAchievementDescription(l, a.id) ?? '',
      );
  }
}

/// Badge emoji per category (docs/04 U-12).
EmojiArt achievementArt(AchievementDef a) {
  const bg = EmojiArt('icons/a_earned', _gold);
  return switch (a.category) {
    AchievementCategory.earned => bg,
    AchievementCategory.owned || AchievementCategory.mastery => EmojiArt(
      generatorArt[a.generator]!.main,
      generatorArt[a.generator]!.background,
    ),
    AchievementCategory.perfects => const EmojiArt('icons/perfekt', _gold),
    AchievementCategory.perfectStreak => const EmojiArt(
      'icons/a_perfectStreak',
      _peach,
    ),
    AchievementCategory.combo => const EmojiArt('icons/mnoznik', _peach),
    AchievementCategory.golden => const EmojiArt('icons/zloty_zegarek', _gold),
    AchievementCategory.prestige => const EmojiArt('icons/chronony', _lilac),
    AchievementCategory.mode => EmojiArt(
      a.id == 'mode_fast' ? 'musical_note' : 'icons/blindfold',
      _lilac,
    ),
    AchievementCategory.season =>
      seasonLooks[a.id.substring('season_'.length)]?.art ??
          const EmojiArt('trophy', _gold),
    AchievementCategory.hidden => EmojiArt(
      'icons/h_${a.id.substring('hidden_'.length)}',
      _gold,
    ),
    AchievementCategory.exact => const EmojiArt('icons/rowne_500', _peach),
    AchievementCategory.rounds => const EmojiArt('icons/a_rounds', _lilac),
    AchievementCategory.income => const EmojiArt('icons/a_income', _gold),
    AchievementCategory.clocks => const EmojiArt('icons/a_clocks', _lilac),
    AchievementCategory.skillLevels => const EmojiArt(
      'icons/ch_skillLevels',
      _peach,
    ),
    AchievementCategory.blindPerfects => const EmojiArt(
      'icons/a_blindPerfects',
      _lilac,
    ),
    AchievementCategory.playTime => const EmojiArt('icons/a_playTime', _gold),
    AchievementCategory.meta => const EmojiArt('icons/osiagniecia', _lilac),
    AchievementCategory.daily => const EmojiArt('icons/a_daily', _peach),
    AchievementCategory.shield => const EmojiArt('icons/tarcza', _lilac),
    AchievementCategory.feat => EmojiArt(switch (a.id) {
      'feat_story' => 'icons/h_punctual',
      'feat_allRules' => 'icons/gen_chronos',
      _ => 'icons/f_${a.id.substring('feat_'.length)}',
    }, _gold),
  };
}

const _gold = Color(0xFFFFE6A7);
const _peach = Color(0xFFFFC2A8);
const _lilac = Color(0xFFD7C4FF);
