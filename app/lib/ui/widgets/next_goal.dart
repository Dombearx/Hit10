import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'res_text.dart';

/// What to aim for next, with its progress as the fill (R-TUT-7), for the
/// whole game: the inside of the status line's pill ([StatusLine] draws
/// the pill and its outline).
class NextGoalBar extends StatelessWidget {
  const NextGoalBar({super.key, required this.controller, required this.onTap});
  final GameController controller;

  /// Opens the place the goal is reached in.
  final ValueChanged<NextGoal> onTap;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final goal = c.nextGoal;
    if (goal == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final id = goal.generator;
    final text = switch (goal.kind) {
      GoalKind.bonus => l.goalBonus(
        generatorName(l, id!),
        '${goal.have.round()}',
        '${goal.need.round()}',
        f.round(c.econ.milestoneMultiplier(id)),
      ),
      GoalKind.newClock => l.goalNewClock(generatorName(l, id!)),
      GoalKind.unlockClock => l.goalUnlockClock(
        c.balance.generators.indexWhere((g) => g.id == id) + 1,
        '${goal.have.round()}',
        '${goal.need.round()}',
      ),
      GoalKind.newLoop =>
        c.econ.storyDone ? l.goalNewLoop : l.goalNewLoopChapter,
    };
    return GestureDetector(
      key: Key('next-goal-${goal.kind.name}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(goal),
      child: Stack(
        children: [
          if (goal.kind != GoalKind.newLoop)
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: goal.progress,
                child: const ColoredBox(color: Palette.perfect),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ResText(
                  text,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Palette.outline,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
