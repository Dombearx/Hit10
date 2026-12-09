import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../../model/challenges.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'burst.dart';

/// Always-visible combo (R-COMBO-4): a pill with the multiplier, a flame
/// that grows with it and the shield's charges, glowing at the top; beside
/// it, a pill of the same height with [trailing] (what a 5.00 pays).
/// Shakes when the multiplier breaks. The streak shows only while a
/// "streak" challenge is on and under way (docs/15).
class ComboMeter extends StatefulWidget {
  const ComboMeter({super.key, required this.controller, this.trailing});
  final GameController controller;

  /// In a pill of its own beside the combo's (the 5.00 price).
  final Widget? trailing;

  @override
  State<ComboMeter> createState() => _ComboMeterState();
}

class _ComboMeterState extends State<ComboMeter>
    with SingleTickerProviderStateMixin {
  /// The flame at full heat: as tall as the pill's inside.
  static const _flame = 28.0;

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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
        // Two pills side by side, of one height whatever is in them (owner,
        // 9.12.2026): the combo with what guards it, and what a 5.00 pays.
        // A narrow phone or large text shrinks both alike rather than
        // overflowing.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Pill(
                  key: const Key('combo-pill'),
                  color: Palette.paper,
                  glow: heat >= 1,
                  children: [
                    // The flame grows inside a box sized for its largest
                    // size: a scale alone only paints bigger (playtest).
                    SizedBox.square(
                      dimension: _flame,
                      child: Center(
                        child: AnimatedScale(
                          scale: 0.55 + 0.45 * heat,
                          duration: const Duration(milliseconds: 200),
                          child: Opacity(
                            opacity: steps > 0 ? 1 : 0.35,
                            child: Image.asset(
                              EmojiArt.path('icons/mnoznik'),
                              width: _flame,
                              height: _flame,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    _Stat(
                      label: l.comboLabel,
                      value: Text(
                        '×${mult.toStringAsFixed(2).replaceAll('.', l.decimalSeparator)}',
                        key: const Key('combo'),
                        style: TextStyle(
                          fontFamily: Fonts.display,
                          fontSize: 18 + 4 * heat,
                          height: 1,
                          color: Color.lerp(
                            Palette.outline,
                            Palette.accent,
                            heat,
                          ),
                        ),
                      ),
                    ),
                    // Only while a streak challenge runs and the streak is
                    // under way: "0/130" said nothing (testers, 9.12.2026).
                    if (challenge != null && challenge.run > 0) ...[
                      const _Divider(),
                      Semantics(
                        label: l.streakLabel(
                          challenge.run,
                          challenge.target.round(),
                        ),
                        excludeSemantics: true,
                        child: _Stat(
                          key: const Key('challenge-streak'),
                          label: l.streakTitle,
                          value: Text(
                            '${challenge.run}/${challenge.target.round()}',
                            style: const TextStyle(
                              fontFamily: Fonts.display,
                              fontSize: 15,
                              height: 1,
                              color: Palette.outline,
                            ),
                          ),
                        ),
                      ),
                    ],
                    // One shield and the charges left, not a shield per
                    // charge, nor "5/5": the most is known from the skill.
                    if (shields > 0) ...[
                      const _Divider(),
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
                            const SizedBox(width: 3),
                            Text(
                              '${c.state.shieldCharges}',
                              style: const TextStyle(
                                fontFamily: Fonts.display,
                                fontSize: 16,
                                color: Palette.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (widget.trailing case final t?) ...[
                  const SizedBox(width: 8),
                  _Pill(
                    key: const Key('price-pill'),
                    color: Palette.perfectSoft,
                    children: [t],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded pill of the combo row, at least a finger high; its height is
/// the row's, so the two pills always match.
class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.color,
    required this.children,
    this.glow = false,
  });
  final Color color;
  final List<Widget> children;

  /// The combo at its top: a warm glow round the pill.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.outline, width: 2),
        boxShadow: glow
            ? const [
                BoxShadow(color: Color(0xFFFFE07A), spreadRadius: 2),
                BoxShadow(color: Color(0x88FF7A1F), blurRadius: 14),
              ]
            : const [],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// A small caps label over its value ("COMBO" over "×2,25").
class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: Palette.outline.withValues(alpha: 0.6),
          ),
        ),
        value,
      ],
    );
  }
}

/// A thin line between the parts of the combo's pill.
class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Palette.outline.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
