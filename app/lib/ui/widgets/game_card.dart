import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The outlined card the sheets are built from: a flat colour, the dark
/// line of the game and, when [raised], the same hard shadow as the
/// buttons.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(12),
    this.raised = false,
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final bool raised;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Palette.outline, width: 2.5),
      boxShadow: [
        if (raised)
          const BoxShadow(color: Palette.outline, offset: Offset(0, 3)),
      ],
    ),
    child: child,
  );
}

/// A progress bar in the game's look: a dark line around, a round end.
class GameProgressBar extends StatelessWidget {
  const GameProgressBar({
    super.key,
    required this.value,
    this.color = Palette.perfect,
    this.height = 12,
  });
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final line = height >= 10 ? 2.0 : 1.5;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: Palette.outline, width: line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.isNaN ? 0 : value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}

/// A short name under an icon: wraps between words and gets smaller when a
/// word would not fit, instead of breaking it in the middle or cutting the
/// name off (testers, 12.2026: "Przedwieczn-y", "Herbata w pochmurny").
class FitLabel extends StatelessWidget {
  const FitLabel(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.minSize = 8,
    this.width,
  });
  final String text;

  /// The room it has, when the caller knows it; measured otherwise. Needed
  /// inside an [IntrinsicHeight], where nothing can be measured.
  final double? width;

  /// With a font size: the largest one used.
  final TextStyle style;
  final int maxLines;
  final double minSize;

  @override
  Widget build(BuildContext context) => width != null
      ? _fitted(context, width!)
      : LayoutBuilder(
          builder: (context, box) => _fitted(context, box.maxWidth),
        );

  /// Where a line may break: at a space or after a hyphen.
  static final _breaks = RegExp(r'\s+|(?<=-)');

  Widget _fitted(BuildContext context, double room) {
    final scaler = MediaQuery.textScalerOf(context);
    final full = DefaultTextStyle.of(context).style.merge(style);
    final direction = Directionality.of(context);
    TextPainter lay(String text, double size, {int? lines, double? width}) =>
        TextPainter(
          text: TextSpan(
            text: text,
            style: full.copyWith(fontSize: size),
          ),
          textAlign: TextAlign.center,
          textDirection: direction,
          textScaler: scaler,
          maxLines: lines,
        )..layout(maxWidth: width ?? double.infinity);
    // Each word measured alone: the paragraph's own minIntrinsicWidth is too
    // small once it has already broken a word to make it fit.
    bool fits(double size) {
      for (final word in text.split(_breaks)) {
        final p = lay(word, size);
        final w = p.width;
        p.dispose();
        if (w > room) return false;
      }
      final p = lay(text, size, lines: maxLines, width: room);
      final ok = !p.didExceedMaxLines;
      p.dispose();
      return ok;
    }

    var size = style.fontSize!;
    while (size > minSize && !fits(size)) {
      size = math.max(minSize, size - 0.5);
    }
    return Text(
      text,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      style: style.copyWith(fontSize: size),
    );
  }
}
