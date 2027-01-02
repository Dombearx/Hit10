import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One line of text with "∞" drawn by us: the game's fonts have no such
/// glyph, and the phone's own is far too thin beside their heavy digits.
class InfinityText extends StatelessWidget {
  const InfinityText(
    this.text, {
    super.key,
    required this.style,
    this.weight = 0.15,
    this.maxLines,
  });
  final String text;
  final TextStyle style;

  /// Stroke width in ems; match it to the font's stems.
  final double weight;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final at = text.indexOf('∞');
    final wrap = maxLines != 1;
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    if (at < 0) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        softWrap: wrap,
        overflow: overflow,
      );
    }
    // WidgetSpans are scaled with the text around them by RichText.
    final em = style.fontSize!;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Padding(
              // Centred on the digits, which are about 0.7 em tall.
              padding: EdgeInsets.only(bottom: em * 0.07),
              child: CustomPaint(
                size: Size(em * 1.1, em * 0.56),
                painter: _InfinityPainter(style.color!, em * weight),
              ),
            ),
          ),
          TextSpan(text: text.substring(at + 1)),
        ],
      ),
      style: style,
      maxLines: maxLines,
      softWrap: wrap,
      overflow: overflow,
      semanticsLabel: text,
    );
  }
}

class _InfinityPainter extends CustomPainter {
  const _InfinityPainter(this.color, this.stroke);
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    // Two round loops joined by the straight lines that touch both.
    final r = (size.height - stroke) / 2;
    final d = (size.width - stroke) / 2 - r;
    final mid = size.center(Offset.zero);
    final gap = math.acos(r / d);
    final sweep = 2 * (math.pi - gap);
    Rect loop(double dx) =>
        Rect.fromCircle(center: mid.translate(dx, 0), radius: r);
    final path = Path()
      ..arcTo(loop(d), math.pi + gap, sweep, true)
      ..arcTo(loop(-d), -gap, -sweep, false)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_InfinityPainter old) =>
      old.color != color || old.stroke != stroke;
}
