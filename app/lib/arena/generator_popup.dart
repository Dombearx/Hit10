import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../model/grading.dart';
import 'baked.dart';
import '../ui/theme.dart';

/// "Grandpa: 10.00! +12" bubble that floats up beside the dial
/// (docs/04 §3, "Trafienie generatora"). The arena places it with
/// [moveTo] once it knows its [bubbleSize].
class GeneratorPopup extends PositionComponent {
  GeneratorPopup({
    required this.emoji,
    required String time,
    required String reward,
    required this.tier,
    required double scale,
    this.compact = false,
  }) : _scaleK = scale,
       _time = _painter(time, _tierColor(tier), 15 * scale),
       _reward = _painter(reward, Palette.outline, 13 * scale),
       super(anchor: Anchor.center, priority: -1);

  static const life = 1.6;

  /// How far it floats up over its [life], in px at scale 1.
  static const rise = _speed * life;
  static const _speed = 26.0;

  /// [rise] at this bubble's scale.
  double get risePx => rise * _scaleK;

  /// Only the clock's picture in a ring of the grade's colour, where a
  /// skin leaves too little room for the whole bubble (owner, 5.12.2026).
  final bool compact;

  /// Part of [life] (and so of [rise]) it lives: less in a low, narrow
  /// strip. It always floats at the same speed (owner, 6.12.2026: a slower
  /// bubble seemed to stand still); a short flight just ends sooner.
  double _lifeK = 1;

  /// The bubble's width and height on screen.
  Vector2 get bubbleSize {
    final (w, h) = _box;
    return Vector2(w + 4, h + 4);
  }

  (double, double) get _box {
    final icon = (compact ? 23 : 24) * _scaleK;
    final pad = (compact ? 3 : 6) * _scaleK;
    if (compact) return (icon + pad * 2, icon + pad * 2);
    final textW = _time.width > _reward.width ? _time.width : _reward.width;
    return (
      pad * 3 + icon + textW,
      pad * 2 + _time.height + _reward.height * 0.85,
    );
  }

  /// Where it starts, and how much of its [life] it flies. Always behind
  /// the dials: a painted skin comes first (owner, 3.12.2026).
  void moveTo(Vector2 at, {double lifeK = 1}) {
    position.setFrom(at);
    _lifeK = lifeK;
  }

  final ui.Image? emoji;
  final Tier tier;
  final double _scaleK;
  final TextPainter _time;
  final TextPainter _reward;
  double _t = 0;
  final _bg = Paint()..color = const Color(0xFFFFFFFF);
  final _border = Paint()
    ..color = Palette.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final _img = Paint()..filterQuality = FilterQuality.medium;
  late final _ring = Paint()
    ..color = _tierColor(tier)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5 * _scaleK;

  static Color _tierColor(Tier t) => switch (t) {
    Tier.perfect => Palette.perfectDeep,
    Tier.great => Palette.great,
    Tier.good => Palette.good,
    Tier.miss => Palette.miss,
  };

  static TextPainter _painter(String s, Color c, double size) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(fontFamily: Fonts.display, fontSize: size, color: c),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Seconds into a quick fade-out once a newer bubble took this place.
  double? _leaving;

  /// A newer bubble appeared on this side: fade out fast so they never pile
  /// up on each other.
  void dismiss() => _leaving ??= 0;

  @override
  void update(double dt) {
    _t += dt;
    position.y -= _speed * dt * _scaleK;
    final leaving = _leaving;
    if (leaving != null) _leaving = leaving + dt;
    if (_t >= life * _lifeK || (_leaving ?? 0) >= _fadeOut) {
      removeFromParent();
    }
  }

  static const _fadeOut = 0.2;

  Baked? _baked;

  @override
  void onRemove() {
    _baked?.dispose();
    super.onRemove();
  }

  Baked _bake() {
    final icon = (compact ? 23 : 24) * _scaleK;
    final pad = (compact ? 3 : 6) * _scaleK;
    final (w, h) = _box;
    return Baked(w + 4, h + 4, (canvas) {
      canvas.translate(2, 2);
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        Radius.circular(h / 2),
      );
      canvas.drawRRect(r, _bg);
      canvas.drawRRect(r, _border);
      final img = emoji;
      if (compact) {
        // The grade's colour just inside the outline.
        canvas.drawRRect(r.deflate(2 * _scaleK), _ring);
        if (img != null) {
          canvas.drawImageRect(
            img,
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
            Rect.fromLTWH(pad, pad, icon, icon),
            _img,
          );
        }
        return;
      }
      if (img != null) {
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          Rect.fromLTWH(pad, (h - icon) / 2, icon, icon),
          _img,
        );
      }
      final tx = pad * 2 + icon;
      _time.paint(canvas, Offset(tx, pad * 0.8));
      _reward.paint(canvas, Offset(tx, pad * 0.8 + _time.height * 0.9));
    });
  }

  @override
  void render(Canvas canvas) {
    final k = _t / (life * _lifeK);
    var alpha = k < 0.1 ? k / 0.1 : (k > 0.7 ? (1 - k) / 0.3 : 1.0);
    final leaving = _leaving;
    if (leaving != null) alpha *= (1 - leaving / _fadeOut).clamp(0.0, 1.0);
    alpha *= 0.94;
    final pop = k < 0.12 ? 0.7 + 0.3 * (k / 0.12) : 1.0;
    final baked = _baked ??= _bake();
    canvas.save();
    canvas.scale(pop);
    baked.draw(canvas, alpha);
    canvas.restore();
  }
}
