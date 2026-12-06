import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';

/// "+16,0K/s" over a clock's buy button right after the player bought it:
/// what the purchase added to the income, then gone (owner, 6.12.2026:
/// the bonus toast covered the header's "/s"). A purchase that reached a
/// bonus shows in gold. It lets taps through to the button.
class GainFloat extends StatefulWidget {
  const GainFloat({
    super.key,
    required this.controller,
    required this.id,
    required this.child,
  });
  final GameController controller;

  /// The clock this button buys.
  final String id;
  final Widget child;

  @override
  State<GainFloat> createState() => _GainFloatState();
}

class _GainFloatState extends State<GainFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  late final StreamSubscription<({String id, double gain, bool bonus})> _sub;
  double _gain = 0;
  bool _bonus = false;

  /// Where this one pops up, a little off the button's middle each time
  /// (owner, 6.12.2026): mostly towards the tile's text, a bit up or down.
  Offset _at = Offset.zero;
  static final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _sub = widget.controller.incomeGains.listen((g) {
      if (!mounted || g.id != widget.id) return;
      setState(() {
        _gain = g.gain;
        _bonus = g.bonus;
        _at = Offset(-36 + _rng.nextDouble() * 44, -6 + _rng.nextDouble() * 14);
      });
      _a.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = Fmt.of(context, widget.controller);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _a,
              builder: (context, _) {
                final t = _a.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                // Pops in over the button, floats up to its top edge,
                // fades out.
                final fade = t < 0.1
                    ? t / 0.1
                    : t > 0.65
                    ? (1 - t) / 0.35
                    : 1.0;
                final pop = t < 0.12
                    ? 0.6 + 0.4 * Curves.easeOutBack.transform(t / 0.12)
                    : 1.0;
                // Its own size, not the button's (a tight box stretched it).
                return OverflowBox(
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: Transform.translate(
                    offset: _at.translate(0, -22 * Curves.easeOut.transform(t)),
                    child: Opacity(
                      opacity: fade.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: pop,
                        child: Container(
                          key: Key('gain-${widget.id}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Palette.outline,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _bonus ? Palette.perfect : Colors.white,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '+${f.perSecond(_gain)}',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontFamily: Fonts.display,
                              fontSize: _bonus ? 15 : 13,
                              color: _bonus
                                  ? Palette.perfect
                                  : const Color(0xFF8CF08C),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
