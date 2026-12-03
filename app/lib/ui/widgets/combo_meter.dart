import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../../model/challenges.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'burst.dart';

/// Always-visible combo (R-COMBO-4): multiplier, flame that grows with it,
/// shield charges. Shakes red when the multiplier breaks. The streak shows
/// only while a "streak" challenge is on, counted from zero (docs/15).
class ComboMeter extends StatefulWidget {
  const ComboMeter({super.key, required this.controller, this.trailing});
  final GameController controller;

  /// Shown after the multiplier, past a dot (the 5.00 price).
  final Widget? trailing;

  @override
  State<ComboMeter> createState() => _ComboMeterState();
}

class _ComboMeterState extends State<ComboMeter>
    with SingleTickerProviderStateMixin {
  /// The flame at full heat: as tall as the row.
  static const _flame = 30.0;

  late final AnimationController _break = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  int _last = 0;

  @override
  void didUpdateWidget(ComboMeter old) {
    super.didUpdateWidget(old);
    final now = widget.controller.state.comboStreak;
    if (now < _last && _last >= 3) {
      // Calm mode (U-6): no shaking row, only the (fewer) shards.
      if (!widget.controller.settings.reduceMotion) _break.forward(from: 0);
      // The counter "shatters" (docs/04 §3).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showBurst(
          context,
          colors: shardColors,
          count: 12,
          spread: 0.7,
          reduceMotion: widget.controller.settings.reduceMotion,
        );
      });
    }
    _last = now;
  }

  @override
  void dispose() {
    _break.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final l = AppLocalizations.of(context);
    final steps = c.state.comboStreak;
    final cap = c.econ.comboCap();
    final mult = c.engine.comboMultiplier();
    final heat = cap == 0 ? 0.0 : (steps / cap).clamp(0.0, 1.0);
    final challenge = streakChallenge(c.state.challenges);
    final shields = c.engine.maxShieldCharges();
    return AnimatedBuilder(
      animation: _break,
      builder: (context, child) {
        final k = _break.value;
        final dx = k == 0
            ? 0.0
            : 8 * (1 - k) * (k * 40).remainder(2) - 4 * (1 - k);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      // The goal bar's side margins: a full row (streak, price, shields)
      // shrinks a little rather than reaching the screen's edges.
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        // At full heat (big label, shields) the row can outgrow a narrow
        // phone: shrink it instead of overflowing.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${l.comboLabel} ×${mult.toStringAsFixed(2).replaceAll('.', l.decimalSeparator)}',
                key: const Key('combo'),
                style: TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 18 + 6 * heat,
                  color: Color.lerp(Palette.outline, Palette.accent, heat),
                ),
              ),
              const SizedBox(width: 6),
              // The flame grows inside a box sized for its largest size:
              // a scale alone only paints bigger, and at full heat it
              // covered the multiplier, the streak and the dial's foot
              // (playtest).
              SizedBox.square(
                dimension: _flame,
                child: Center(
                  child: AnimatedScale(
                    scale: 0.5 + 0.5 * heat,
                    duration: const Duration(milliseconds: 200),
                    child: Opacity(
                      opacity: steps > 0 ? 1 : 0.3,
                      child: Image.asset(
                        EmojiArt.path('icons/mnoznik'),
                        width: _flame,
                        height: _flame,
                      ),
                    ),
                  ),
                ),
              ),
              if (challenge != null) ...[
                const SizedBox(width: 4),
                Text(
                  l.streakLabel(challenge.run, challenge.target.round()),
                  key: const Key('challenge-streak'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Palette.outline.withValues(alpha: 0.7),
                  ),
                ),
              ],
              if (widget.trailing case final t?) ...[
                Text(
                  '  ·  ',
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 15,
                    color: Palette.outline.withValues(alpha: 0.5),
                  ),
                ),
                t,
              ],
              // One shield and the charges left, not a shield per charge:
              // five of them took the whole width (owner, 3.12.2026).
              if (shields > 0) ...[
                const SizedBox(width: 8),
                Opacity(
                  key: const Key('combo-shields'),
                  opacity: c.state.shieldCharges > 0 ? 1 : 0.35,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        EmojiArt.path('icons/tarcza'),
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${c.state.shieldCharges}/$shields',
                        style: const TextStyle(
                          fontFamily: Fonts.display,
                          fontSize: 14,
                          color: Palette.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
