import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../model/number_format.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'mode_row.dart';

/// The status line over the dials (owner, 9.12.2026): one pill with the
/// loop at its dark start (from the second loop), then the next goal, or,
/// while golden-second effects run, those effects with their countdowns
/// (R-ZLOTA-4). It replaced a row of its own for the loop and the effects
/// that stood empty in the first loop, and its height never changes while
/// playing, so Frenzy starting or "Na start!" running out can't move the
/// dials under it.
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.controller, required this.goal});
  final GameController controller;

  /// The next goal's inside ([NextGoalBar]), rebuilt on its own, slower
  /// clock; empty when there is no goal.
  final Widget goal;

  /// A mode chip's height: a finger's target (the loop's part is tapped).
  static const height = 36.0;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final e = c.engine;
    final l = AppLocalizations.of(context);
    String clock(double s) {
      final t = s.ceil();
      return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
    }

    // At 0:00 a chip stays, faded, while a round that started inside the
    // effect is still running: that round gets it (R-ZLOTA-7).
    final frenzy = l.chipFrenzy(
      formatNumber(c.balance.golden.effect('frenzy').multiplier),
    );
    final chips = <Widget>[
      if (e.frenzyLeft > 0 || e.frenzyLastRound)
        _Chip(
          key: const Key('chip-frenzy'),
          text: e.frenzyLeft > 0
              ? '$frenzy · ${clock(e.frenzyLeft)}'
              : '$frenzy · ${l.chipLastRound}',
          color: Palette.neonMagenta,
          faded: e.frenzyLeft <= 0,
        ),
      if (e.hotHandLeft > 0 || e.hotHandLastRound)
        _Chip(
          key: const Key('chip-hothand'),
          text: e.hotHandLeft > 0
              ? '${l.chipHotHand} · ${clock(e.hotHandLeft)}'
              : '${l.chipHotHand} · ${l.chipLastRound}',
          color: Palette.perfectDeep,
          faded: e.hotHandLeft <= 0,
        ),
      // "Na start!" (Sprint judge, docs/18): the hits left that pay more.
      if (c.state.warmUpHits > 0)
        _Chip(
          key: const Key('chip-warmup'),
          text: l.chipWarmUp(
            Fmt.of(context, c).mult(c.state.warmUpMultiplier),
            c.state.warmUpHits,
          ),
          color: Palette.great,
        ),
    ];
    final loop = c.state.loop > 1;
    final hasGoal = c.nextGoal != null;
    // In the tutorial there is no goal yet and nothing else to show: no
    // line, no empty band over the dials.
    if (!loop && !hasGoal && chips.isEmpty) {
      return c.state.tutorialDone
          ? const SizedBox(key: Key('status-line'), height: height)
          : const SizedBox.shrink(key: Key('status-line'));
    }
    final Widget rest;
    if (chips.isNotEmpty) {
      rest = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, chip) in chips.indexed) ...[
                  if (i > 0) const SizedBox(width: 5),
                  chip,
                ],
              ],
            ),
          ),
        ),
      );
    } else {
      rest = goal;
    }
    // A loop with nothing after it (every clock bought, no effect): the
    // loop's part alone, not a long empty pill.
    final alone = loop && !hasGoal && chips.isEmpty;
    final pill = Container(
      key: const Key('status-line'),
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      // The outline over the fill: under it, the goal's square fill
      // covered the rounded border at the start.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: Palette.outline, width: 2),
      ),
      child: Row(
        mainAxisSize: alone ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (loop) LoopChip(controller: c, compact: chips.length > 1),
          if (!alone) Expanded(child: rest),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: alone ? Center(child: pill) : pill,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.text,
    required this.color,
    this.faded = false,
  });
  final String text;
  final Color color;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    return Opacity(opacity: faded ? 0.6 : 1, child: _box());
  }

  Widget _box() {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Palette.outline, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: Fonts.display,
          fontSize: 14,
          color: Colors.white,
        ),
      ),
    );
  }
}
