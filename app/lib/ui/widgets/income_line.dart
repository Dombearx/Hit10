import 'dart:async';

import 'package:flutter/material.dart';

import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import 'toasts.dart';

/// The header's "/s" line. After a bonus it reads "▲ +16,0K/s" for a few
/// seconds, what the purchase added (owner, 5.12.2026: the bonus toast
/// covered the line and left no way to tell). It waits for the toast to
/// slide away, then swaps with the total in place: nothing moves.
class IncomeLine extends StatefulWidget {
  const IncomeLine({
    super.key,
    required this.controller,
    required this.text,
    required this.style,
  });
  final GameController controller;
  final String text;
  final TextStyle style;

  @override
  State<IncomeLine> createState() => _IncomeLineState();
}

class _IncomeLineState extends State<IncomeLine>
    with SingleTickerProviderStateMixin {
  static const _show = Duration(milliseconds: 3200);
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: _show,
  );
  late final StreamSubscription<double> _sub;

  /// Gains still to show (several bonuses in a row add up).
  double _pending = 0;
  double _shown = 0;

  @override
  void initState() {
    super.initState();
    _sub = widget.controller.incomeGains.listen((g) {
      _pending += g;
      _maybeShow();
    });
    AchievementToasts.busy.addListener(_maybeShow);
  }

  void _maybeShow() {
    if (!mounted || _pending <= 0 || AchievementToasts.busy.value) return;
    // A gain while one is on screen joins it.
    final on = _a.isAnimating;
    setState(() {
      _shown = (on ? _shown : 0) + _pending;
      _pending = 0;
    });
    if (on) {
      // Back to fully shown, then the usual hold.
      _a.value = 0.1;
      _a.forward();
    } else {
      _a.forward(from: 0);
    }
  }

  @override
  void dispose() {
    AchievementToasts.busy.removeListener(_maybeShow);
    _sub.cancel();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = Fmt.of(context, widget.controller);
    final total = Text(widget.text, style: widget.style);
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final t = _a.value;
        if (_shown <= 0 || t == 0 || t == 1) return total;
        // In fast with a little pop, hold, out slowly.
        final k = t < 0.08
            ? t / 0.08
            : t > 0.82
            ? (1 - t) / 0.18
            : 1.0;
        final pop = t < 0.08
            ? 0.7 + 0.3 * Curves.easeOutBack.transform(k)
            : 1.0;
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Opacity(opacity: 1 - k, child: total),
            Opacity(
              opacity: k,
              child: Transform.scale(
                scale: pop,
                child: Container(
                  key: const Key('income-gain'),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Palette.outline,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '▲ +${f.perSecond(_shown)}',
                    maxLines: 1,
                    softWrap: false,
                    style: widget.style.copyWith(color: _green),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static const _green = Color(0xFF8CF08C);
}
