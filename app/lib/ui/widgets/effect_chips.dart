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
      formatNumber(e.frenzyMultiplier, decimalSeparator: l.decimalSeparator),
    );
    final hotHand = l.chipHotHand(
      formatNumber(e.hotHandMultiplier, decimalSeparator: l.decimalSeparator),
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
              ? '$hotHand · ${clock(e.hotHandLeft)}'
              : '$hotHand · ${l.chipLastRound}',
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
    // Where the goal's progress fills the pill, the effects' time left
    // drains from full to empty (owner, 13.12.2026), one band each.
    final drains = [
      if (e.frenzyLeft > 0)
        _Drain(
          key: const Key('drain-frenzy'),
          share: e.frenzyShare,
          color: Palette.neonMagenta,
        ),
      if (e.hotHandLeft > 0)
        _Drain(
          key: const Key('drain-hothand'),
          share: e.hotHandShare,
          color: Palette.perfectDeep,
        ),
    ];
    final Widget rest;
    if (chips.isNotEmpty) {
      rest = Stack(
        children: [
          if (drains.isNotEmpty)
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final d in drains) Expanded(child: d)],
              ),
            ),
          Positioned.fill(child: _chipRow(chips)),
        ],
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

  Widget _chipRow(List<Widget> chips) => Padding(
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
}

/// An effect's time left as a band filling the goal's place from the left,
/// shrinking as it runs out; smoothed over the controller's 10 Hz updates.
class _Drain extends StatelessWidget {
  const _Drain({super.key, required this.share, required this.color});
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedFractionallySizedBox(
    duration: const Duration(milliseconds: 120),
    alignment: Alignment.centerLeft,
    widthFactor: share.clamp(0.0, 1.0),
    child: ColoredBox(color: color.withValues(alpha: 0.5)),
  );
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
