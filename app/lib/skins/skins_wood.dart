import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'art_skin.dart';

/// Drewniak (2.12.2026): the second starting face, still a common one, but
/// painted like the rest. A carved oak stopwatch with a woodpecker on top
/// that taps the crown every second of a round; hits shake out shavings,
/// acorns and oak leaves, a miss startles the bird.
class WoodSkin extends ArtSkin {
  WoodSkin()
    : super(
        bezelName: 'drewniak_ramka',
        face: [hex('#FFF4DE'), hex('#EED8AE')],
        dig: hex('#4A2E12'),
        box: const [-1.4, 1.4, -1.85, 1.4],
      );

  /// Where the bird stands on the ring (feet), in R. The anchors below are
  /// the feet in each picture (not the tail tip, which hangs lower).
  static const _footX = -.45, _footY = -1.285;
  final List<_Bit> _bits = [];
  final List<double> _pecks = [];
  double _startle = -9, _flash = -9, _dull = -9, _lastSec = -1, _last = -1;

  void _peckAt(double t) => _pecks.add(t);

  bool _pecking(double now) {
    _pecks.removeWhere((t) => now - t > .3);
    return _pecks.any((t) => now >= t && now - t < .09);
  }

  void _tok([double f = 760]) {
    tone(f, .045, 'triangle', .13);
    noise(.03, .05, 2400);
  }

  void _spill(String n, int count, {double spread = 1}) {
    for (var i = 0; i < count; i++) {
      final a = -math.pi / 2 + (rng.nextDouble() - .5) * 2.2 * spread;
      final v = .6 + rng.nextDouble() * .7;
      _bits.add(
        _Bit(
          n,
          x: -.25 + (rng.nextDouble() - .5) * .3,
          y: -1.45,
          vx: math.cos(a) * v,
          vy: math.sin(a) * v - .3,
          vr: (rng.nextDouble() - .5) * 8,
          h: switch (n) {
            'drw_zoladz' => .26,
            'drw_lisc' => .28,
            'drw_trociny' => .32,
            _ => .24,
          },
          life: n == 'drw_lisc' ? 2.2 : 1.6,
        ),
      );
    }
  }

  @override
  void result(String kind, double now) {
    switch (kind) {
      case 'exact':
        _flash = now;
        for (var i = 0; i < 5; i++) {
          _peckAt(now + i * .11);
          later(i * .11, () => _tok(760 + i * 90.0));
        }
        later(.3, () {
          _spill('drw_zoladz', 4);
          _spill('drw_lisc', 5, spread: 1.4);
          _spill('drw_wior', 4);
        });
      case 'perfect':
        _flash = now;
        for (var i = 0; i < 3; i++) {
          _peckAt(now + i * .12);
          later(i * .12, () => _tok(800 + i * 70.0));
        }
        later(.2, () {
          _spill('drw_wior', 6);
          _spill('drw_lisc', 2);
        });
      case 'great':
        for (var i = 0; i < 2; i++) {
          _peckAt(now + i * .13);
          later(i * .13, _tok);
        }
        later(.15, () => _spill('drw_wior', 3));
      case 'good':
        _peckAt(now);
        _tok(620);
        _spill('drw_trociny', 1, spread: .2);
      default: // miss, early
        _startle = now;
        _dull = now;
        noise(.12, .12, 500);
        tone(180, .12, 'sine', .08);
        _spill('drw_trociny', 1, spread: .2);
    }
  }

  @override
  void bezel(SkinFrame f) {
    final now = f.now;
    final fl = math.max(0.0, 1 - (now - _flash) / .6),
        du = math.max(0.0, 1 - (now - _dull) / 1.0);
    ColorFilter? cf;
    if (du > 0) {
      cf = Fx.of(
        Fx.chain(Fx.saturate(1 - .5 * du), Fx.brightness(1 - .2 * du)),
      );
    } else if (fl > 0) {
      cf = Fx.of(Fx.brightness(1 + .25 * fl));
    }
    f.drawBezel(bezelName, cf: cf);
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, v = f.v;
    final dt = _last < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    // One tap on the crown per second of a running round (not in Blind:
    // the bird must not give the time away).
    if (v.running && !v.hid && !reduce) {
      final sec = v.t.floorToDouble();
      if (sec != _lastSec && sec >= 1) _peckAt(now);
      _lastSec = sec;
    } else {
      _lastSec = -1;
      // Waiting: a double tap now and then.
      if (!reduce && !v.running && (now % 4.2) < dt) {
        _peckAt(now);
        _peckAt(now + .18);
      }
    }
    final st = now - _startle;
    final hop = st < .6 && !reduce ? math.sin(st / .6 * math.pi) * .22 : 0.0;
    final tilt = st < .6 && !reduce ? -math.sin(st / .6 * math.pi) * .35 : 0.0;
    final peck = _pecking(now) && st >= .6;
    if (peck) {
      f.part(
        'drw_dzieciol_stuk',
        _footX,
        _footY - hop,
        .62,
        ax: .47,
        ay: .88,
        sx: -1,
      );
    } else {
      f.part(
        'drw_dzieciol',
        _footX,
        _footY - hop,
        .76,
        ax: .39,
        ay: .80,
        sx: -1,
        rot: tilt,
      );
    }
    // shavings, acorns, leaves and dust
    _bits.removeWhere((b) => (b.age += dt) >= b.life);
    for (final b in _bits) {
      final leaf = b.n == 'drw_lisc', dust = b.n == 'drw_trociny';
      b.vy +=
          (leaf
              ? .6
              : dust
              ? -.1
              : 2.4) *
          dt;
      if (leaf) b.vx = math.sin(b.age * 3 + b.vr) * .35;
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      b.rot += b.vr * dt * (leaf ? .3 : 1);
      final k = b.age / b.life;
      f.part(
        b.n,
        b.x,
        b.y,
        b.h * (dust ? 1 + k : 1),
        rot: dust ? 0 : b.rot,
        alpha: dust ? .8 * (1 - k) : (k < .75 ? 1 : (1 - k) / .25),
      );
    }
  }
}

class _Bit {
  _Bit(
    this.n, {
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.vr,
    required this.h,
    required this.life,
  });
  final String n;
  double x, y, vx, vy, rot = 0, age = 0;
  final double vr, h, life;
}
