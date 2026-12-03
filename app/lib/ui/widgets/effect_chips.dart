import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../model/number_format.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'mode_row.dart';

/// Active golden-second effects with a countdown (R-ZLOTA-4).
class EffectChips extends StatelessWidget {
  const EffectChips({super.key, required this.controller});
  final GameController controller;

  /// A mode chip's height: a finger's target.
  static const slotHeight = 36.0;

  @override
  Widget build(BuildContext context) {
    final e = controller.engine;
    final l = AppLocalizations.of(context);
    String clock(double s) {
      final t = s.ceil();
      return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
    }

    // At 0:00 a chip stays, faded, while a round that started inside the
    // effect is still running: that round gets it (R-ZLOTA-7).
    final frenzy = l.chipFrenzy(
      formatNumber(controller.balance.golden.effect('frenzy').multiplier),
    );
    final loop = controller.state.loop > 1;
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
      if (controller.state.warmUpHits > 0)
        _Chip(
          key: const Key('chip-warmup'),
          text: l.chipWarmUp(
            Fmt.of(context, controller).mult(controller.state.warmUpMultiplier),
            controller.state.warmUpHits,
          ),
          color: Palette.great,
        ),
    ];
    // A line of its own height whether or not an effect is on: it sits
    // over the dials (ArenaShopLayout), and Frenzy starting or "Na start!"
    // running out mid-play must not move them. Empty, it is the air under
    // the header. The loop's chip first, at full size (a finger's target):
    // it lasts, the effects come and go and shrink to the line's height
    // and the width left.
    return ConstrainedBox(
      key: const Key('effect-slot'),
      constraints: const BoxConstraints(minHeight: slotHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loop)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: chips.isEmpty
                        ? box.maxWidth
                        : box.maxWidth * 0.45,
                  ),
                  child: LoopChip(controller: controller),
                ),
              if (loop && chips.isNotEmpty) const SizedBox(width: 6),
              if (chips.isNotEmpty)
                Flexible(
                  child: SizedBox(
                    height: slotHeight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (i, c) in chips.indexed) ...[
                            if (i > 0) const SizedBox(width: 6),
                            c,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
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
