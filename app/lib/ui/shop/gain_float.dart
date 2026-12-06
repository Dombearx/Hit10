import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';

/// "+16,0K/s" on a clock's tile, between its picture and its buy button,
/// right after the player bought it:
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

  /// Where this one pops up over the tile's text, somewhere else each time
  /// (owner, 6.12.2026).
  Alignment _at = Alignment.center;
  static const _green = Color(0xFF157A36);
  static final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _sub = widget.controller.incomeGains.listen((g) {
      if (!mounted || g.id != widget.id) return;
      setState(() {
        _gain = g.gain;
        _bonus = g.bonus;
        _at = Alignment(
          -0.2 + _rng.nextDouble() * 1.1,
          -0.3 + _rng.nextDouble() * 0.8,
        );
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
                // Pops in, floats up a little, fades out.
                final fade = t < 0.1
                    ? t / 0.1
                    : t > 0.65
                    ? (1 - t) / 0.35
                    : 1.0;
                final pop = t < 0.12
                    ? 0.6 + 0.4 * Curves.easeOutBack.transform(t / 0.12)
                    : 1.0;
                // Only the words, with a solid white outline so they read
                // over the tile's own text (owner: no box, no frame).
                final text = '+${f.perSecond(_gain)}';
                final size = _bonus ? 20.0 : 17.0;
                final word = Stack(
                  children: [
                    Text(
                      text,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: size,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 5
                          ..strokeJoin = StrokeJoin.round
                          ..color = Colors.white,
                      ),
                    ),
                    Text(
                      text,
                      key: Key('gain-${widget.id}'),
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: size,
                        color: _bonus ? Palette.perfectText : _green,
                      ),
                    ),
                  ],
                );
                return Align(
                  alignment: _at,
                  child: Transform.translate(
                    offset: Offset(0, -18 * Curves.easeOut.transform(t)),
                    child: Opacity(
                      opacity: fade.clamp(0.0, 1.0),
                      child: Transform.scale(scale: pop, child: word),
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
