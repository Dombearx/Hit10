import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../model/achievements.dart';
import '../achievement_text.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/emoji_card.dart';
import '../widgets/game_card.dart';
import '../widgets/res_text.dart';
import 'sheet.dart';

/// Whether the player has seen clock [id]: owned now, owned before (an
/// "own N" achievement), or next in line in the shop (docs/04 §3).
bool generatorDiscovered(GameController c, String id) {
  if (c.econ.owned(id) > 0) return true;
  if (c.state.achievements.any((x) => x.startsWith('owned_${id}_'))) {
    return true;
  }
  final gens = c.balance.generators;
  final i = gens.indexWhere((g) => g.id == id);
  return i == 0 ||
      (i > 0 &&
          c.econ.generatorUnlocked(id) &&
          c.econ.owned(gens[i - 1].id) > 0);
}

Future<void> showAchievements(BuildContext context, GameController c) {
  return showGameSheet(
    context,
    c,
    title: (l) => l.achievementsTitle,
    builder: (context) => _Achievements(controller: c),
  );
}

/// How far along the player is with [a], "123/500" and 0..1; null for one
/// that is simply done or not.
(String, double)? achievementProgress(
  GameController c,
  Fmt f,
  AchievementDef a,
) {
  final value = a.value;
  if (value == null) return null;
  final have = math.min(
    a.goal,
    value(c.state, AchievementContext(passive: c.econ.passive())),
  );
  // The multiplier counts in steps; the player knows it as ×1,5.
  String show(double v) => a.category == AchievementCategory.combo
      ? f.mult(1 + c.balance.combo.multiplierPerStep * v)
      : f.round(v);
  return ('${show(have)}/${show(a.goal)}', have / a.goal);
}

class _Achievements extends StatelessWidget {
  const _Achievements({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final all = c.achievements;
    final got = c.state.achievements;
    // One from an event switched off now still pays, but is not listed.
    final listed = all.where((a) => got.contains(a.id)).length;
    final pct = (got.length * c.balance.achievements.bonusEach * 100)
        .toStringAsFixed(0);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.achievementsSummary(listed, all.length, pct),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              GameProgressBar(value: listed / all.length),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 96 * scale.clamp(1.0, 1.5),
              mainAxisExtent: 82 + 44 * scale,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: all.length,
            itemBuilder: (context, i) {
              final a = all[i];
              final unlocked = got.contains(a.id);
              // A clock not discovered yet stays a silhouette here too
              // (playtest: the list spoiled every clock in the game).
              final undiscovered =
                  a.generator != null &&
                  !unlocked &&
                  !generatorDiscovered(c, a.generator!);
              final secret = (a.hidden && !unlocked) || undiscovered;
              final progress = unlocked || secret
                  ? null
                  : achievementProgress(c, f, a);
              return Semantics(
                button: true,
                child: GestureDetector(
                  key: Key('achievement-${a.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showDetails(
                    context,
                    c,
                    a,
                    secret: secret,
                    undiscovered: undiscovered,
                  ),
                  child: Column(
                    children: [
                      Opacity(
                        opacity: unlocked ? 1 : 0.45,
                        child: EmojiCard(
                          art: achievementArt(a),
                          size: 62,
                          circle: true,
                          locked: secret,
                        ),
                      ),
                      // On its way: how far, at a glance.
                      SizedBox(
                        height: 14,
                        width: 58,
                        child: progress == null || progress.$2 < 0.02
                            ? null
                            : Center(
                                child: GameProgressBar(
                                  value: progress.$2,
                                  height: 7,
                                ),
                              ),
                      ),
                      Expanded(
                        child: FitLabel(
                          secret ? '???' : achievementText(l, f, a).$1,
                          maxLines: 3,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            color: Palette.outline.withValues(
                              alpha: unlocked ? 1 : 0.7,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A tapped badge: its whole name, what it takes and how far along the
/// player is.
Future<void> _showDetails(
  BuildContext context,
  GameController c,
  AchievementDef a, {
  required bool secret,
  required bool undiscovered,
}) => showSmallSheet<void>(
  context,
  builder: (context) {
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final unlocked = c.state.achievements.contains(a.id);
    final (name, desc) = achievementText(l, f, a);
    final progress = secret || unlocked ? null : achievementProgress(c, f, a);
    return Padding(
      key: const Key('achievement-details'),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      child: Row(
        children: [
          EmojiCard(
            art: achievementArt(a),
            size: 84,
            circle: true,
            locked: secret,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  secret ? '???' : name,
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 20,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                ResText(
                  undiscovered
                      ? l.undiscoveredAchievement
                      : secret
                      ? l.hiddenAchievement
                      : desc,
                  style: const TextStyle(fontSize: 15, height: 1.3),
                ),
                const SizedBox(height: 10),
                if (progress != null) ...[
                  GameProgressBar(value: progress.$2),
                  const SizedBox(height: 4),
                  Text(
                    progress.$1,
                    key: const Key('achievement-progress'),
                    style: const TextStyle(
                      fontFamily: Fonts.display,
                      fontSize: 15,
                      color: Palette.perfectText,
                    ),
                  ),
                ],
                if (unlocked)
                  Text(
                    '✓ ${l.achievementUnlocked} · ${l.achievementBonus((c.balance.achievements.bonusEach * 100).toStringAsFixed(0))}',
                    key: const Key('achievement-done'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF137A70),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);
