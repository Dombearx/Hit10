import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'art_skin.dart';

// Legendary skins of partia 6 (docs/20). Spec: tools/grafika/skiny6.js, with
// the versions chosen on 2.12.2026 (Przedwieczny: whole head in front of the
// bezel, Punkt piąta: four separate slices on a flat plate).

/// A character's face with a short cross-fade and a small "pop" on change.
class _Face {
  String cur = '';
  String? prev;
  double swap = -9;
  (String, String?, double, double) at(double now, String want) {
    if (cur != want) {
      prev = cur.isEmpty ? null : cur;
      cur = want;
      swap = now;
    }
    final q = clamp01((now - swap) / .14);
    return (cur, q < 1 ? prev : null, q, 1 + .04 * math.sin(q * math.pi));
  }
}

/// The legendary skins' own particles (bubbles, crumbs), in R.
mixin _OwnParts on ArtSkin {
  final List<Part> own = [];
  void stepOwn(SkinFrame f, double dt) {
    own.removeWhere((p) => (p.age += dt) >= p.life);
    for (final p in own) {
      if (p.age < 0) continue;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += p.g * dt;
      final k = p.age / p.life,
          wob = p.wob > 0 ? math.sin(p.age * 6 + p.ph) * p.wob : 0.0;
      f.part(
        p.n,
        p.x + wob,
        p.y,
        p.h * (p.grow ? .6 + .4 * clamp01(p.age / .3) : 1),
        rot: p.rot != 0 ? p.age * p.rot : 0,
        alpha: math.min(1, (1 - k) * 2.5) * p.alpha,
      );
    }
  }
}

// ------------------------------------------------------------------ Przedwieczny
class ElderSkin extends ArtSkin with _OwnParts {
  ElderSkin({super.bezelName = 'prz_ramka'})
    : super(
        face: [hex('#1F6E7C'), hex('#0B2733')],
        dig: hex('#E6FFFB'),
        box: const [-2.0, 1.85, -1.9, 1.8],
      );
  static const _headX = -1.32, _headY = -.92;

  /// The head's height in R.
  double get headH => 1.45;
  static const _slots = [15.0, 62, -32, 108];
  static const _top = 1.5, _tentH = .95, _split = .47;
  static const _eyes = [(.37, .43), (.63, .43)];
  static const _ink = [
    (1.5, 1.0),
    (1.0, .72),
    (.62, 1.06),
    (1.17, -.36),
    (-.35, 1.18),
  ];
  String? ev;
  double evAt = -9, lastB = 0, _last = -1;
  final _face = _Face();
  final List<(bool, double, double)> tents = List.filled(4, (
    false,
    -9.0,
    1.0,
  )); // on, at, out
  List<(double, double, double, double, double)> ink =
      const []; // x, y, rot, delay, scale
  // the head as drawn in back(), drawn again in front()
  double hx = _headX, hy = _headY, hrot = 0, hpop = 1;
  List<(String, double)> hlist = const [];

  @override
  void result(String kind, double now) {
    ev = kind == 'early' ? 'miss' : kind;
    evAt = now;
    void bub(int n, bool gold) {
      for (var i = 0; i < n; i++) {
        own.add(
          Part(
            'b',
            n: gold ? 'prz_babel_zloty' : 'prz_babel',
            x: 1.25 + rng.nextDouble() * .35,
            y: -.4 + rng.nextDouble() * .6,
            vx: .05,
            vy: -.5 - rng.nextDouble() * .3,
            h: .1 + rng.nextDouble() * .08,
            wob: .04,
            ph: rng.nextDouble() * 6,
            age: -i * .12,
            life: 1.6,
            grow: true,
          ),
        );
      }
    }

    switch (ev) {
      case 'exact':
        for (var i = 0; i < 22; i++) {
          final L = i.isOdd ? 1 : -1;
          own.add(
            Part(
              'b',
              n: 'prz_babel_zloty',
              x: L * (1.55 + rng.nextDouble() * .35),
              y: 1.7,
              vy: -1.6 - rng.nextDouble() * .6,
              h: .1 + rng.nextDouble() * .1,
              wob: .06,
              ph: rng.nextDouble() * 6,
              age: -.3 - i * .07,
              life: 2.2,
              grow: true,
            ),
          );
        }
        tone(60, .9, 'sawtooth', .05, 40);
        for (var i = 0; i < 3; i++) {
          later(
            .3 + i * .12,
            () => tone([523, 659, 784][i] * 2.0, .2, 'sine', .04),
          );
        }
      case 'perfect':
        bub(5, true);
        tone(75, .6, 'sawtooth', .05, 20);
      case 'great':
        bub(1, false);
        tone(90, .35, 'sawtooth', .035, 10);
      case 'good':
        bub(1, false);
        noise(.28, .12, 260);
      default:
        later(.3, () {
          noise(.3, .4, 380);
          tone(55, .3, 'square', .06);
        });
        final idx = [0, 1, 2, 3, 4]..shuffle(rng);
        final pick = idx.take(rng.nextDouble() < .4 ? 2 : 1).toList();
        ink = [
          for (var j = 0; j < pick.length; j++)
            (
              _ink[pick[j]].$1,
              _ink[pick[j]].$2,
              rng.nextDouble() * 6,
              j * .12,
              .5 + rng.nextDouble() * .12,
            ),
        ];
    }
  }

  @override
  XForm? xf(double now) {
    if (ev == null) return null;
    final t = now - evAt;
    if (ev == 'miss') {
      final q = t - .3;
      return q > 0 && q < .8
          ? XForm(dx: .06 * wobble(q, 30, 6), rot: .025 * wobble(q, 24, 6))
          : null;
    }
    if (ev == 'exact') {
      if (t < .25) {
        return XForm(
          dy: .04 * easeOut(t / .25),
          sy: 1 - .03 * easeOut(t / .25),
        );
      }
      if (t < .8) {
        final q = easeOut((t - .25) / .55);
        return XForm(dy: .04 - .26 * q, rot: .02 * math.sin(q * math.pi));
      }
      if (t < 1.5) return XForm(dy: -.22 + .01 * math.sin((t - .8) * 6));
      final q = t - 1.5;
      if (q < .35) return XForm(dy: -.22 * (1 - easeIn(q / .35)));
      final k = q - .35;
      return k < .6
          ? XForm(
              sy: 1 - .03 * wobble(k, 18, 7),
              dy: .01 * math.max(0, wobble(k, 18, 7)),
            )
          : null;
    }
    if (ev == 'good') {
      return t < .3 ? XForm(dy: -.012 * math.sin(t / .3 * math.pi)) : null;
    }
    return null;
  }

  void _head(SkinFrame f) {
    for (final (n, al) in hlist) {
      final i = f.img('prz_glowa_$n');
      if (i == null) continue;
      f.part(
        'prz_glowa_$n',
        hx,
        hy,
        headH * i.height / 389 * hpop,
        rot: hrot,
        alpha: al,
        ay: .45,
      );
    }
  }

  void _tent(SkinFrame f, int i, double out, bool front) {
    final img = f.img('prz_macka1');
    if (img == null) return;
    final th = _slots[i] * math.pi / 180,
        r0 = _top - out * .55,
        R = f.R,
        H = _tentH * R,
        W = H * img.width / img.height;
    final fast = view.frenzy ? 3.0 : 1.0;
    final sway = f.idle
        ? math.sin(f.now * 1.3 * fast + i * 1.7) * .05 * fast
        : 0.0;
    final c = f.c;
    c.save();
    c.translate(f.cx + math.cos(th) * r0 * R, f.cy + math.sin(th) * r0 * R);
    c.rotate(th + math.pi / 2);
    c.translate(0, H);
    c.rotate(sway);
    c.translate(0, -H);
    c.clipRect(
      front
          ? Rect.fromLTWH(-W * .5 - 2, -2, W * _split + 2, H + 4)
          : Rect.fromLTWH(-W * .5 + W * _split, -2, W, H + 4),
    );
    final src = Rect.fromLTWH(
          0,
          0,
          img.width.toDouble(),
          img.height.toDouble(),
        ),
        dst = Rect.fromLTWH(-W * .5, 0, W, H);
    final al = front ? clamp01(1 - out * 2) : 1.0;
    if (front) {
      c.save();
      c.translate(R * .015, R * .03);
      f.blurred('prz_macka1', dst, const Color(0xFF0A141E), R * .05, .45 * al);
      c.restore();
    }
    f.image(img, src, dst, alpha: al);
    c.restore();
  }

  @override
  void back(SkinFrame f) {
    tentBack(f);
    headBack(f, ev, evAt, _headX, _headY);
  }

  /// The tentacles behind the ring (one per multiplier step).
  void tentBack(SkinFrame f) {
    final now = f.now;
    final want = math.max(0, math.min(4, (view.mult + 1e-6).floor() - 1));
    for (var i = 0; i < 4; i++) {
      var (on, at, out) = tents[i];
      final w = i < want;
      if (on != w) {
        on = w;
        at = now;
      }
      final q = now - at;
      out = on ? (q < 0 ? 1 : 1 - easeOutBack(q / .45)) : easeIn(q / .3);
      tents[i] = (on, at, out);
      if (out < 1) _tent(f, i, out, false);
    }
  }

  /// The head and its mood after [ev], at ([x0], [y0]) R from [f]'s centre.
  void headBack(SkinFrame f, String? ev, double evAt, double x0, double y0) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    var want2 = 'sleep';
    if (view.golden) {
      want2 = 'alert';
    } else if (view.frenzy) {
      want2 = 'watch';
    }
    if (ev == 'exact' && t < 3.2) {
      want2 = 'gold';
    } else if (ev == 'perfect' && t < 1.8) {
      want2 = 'pleased';
    } else if (ev == 'great' && t < 1.3) {
      want2 = 'watch';
    } else if (ev == 'miss' && t < 1.8) {
      want2 = 'wrath';
    }
    if (f.v.hid) want2 = 'sleep';
    final (cur, prev, q, pop) = _face.at(now, want2);
    final br = f.idle ? math.sin(now * 1.5) * .025 : 0.0;
    final jolt = ev == 'good' && t < .35
        ? -.06 * math.sin(t / .35 * math.pi)
        : 0.0;
    final wr = ev == 'miss' && t < 1.2 ? .04 * wobble(t - .3, 26, 5) : 0.0;
    final lift = ev == 'great' && t < 1.3
        ? (t < .3
              ? easeOutBack(t / .3)
              : t > .95
              ? 1 - easeInOut((t - .95) / .35)
              : 1.0)
        : 0.0;
    hx = x0 + .1 * lift;
    hy = y0 + br + jolt - .16 * lift;
    hrot = -.12 + wr + .08 * lift;
    hpop = pop * (1 + .04 * lift);
    hlist = prev != null ? [(prev, 1 - q), (cur, q)] : [(cur, 1.0)];
    _head(f);
    if ((view.golden || (ev == 'exact' && t < 3.2)) && !f.v.hid) {
      final R = f.R, pulse = reduce ? 1.0 : .8 + .2 * math.sin(now * 5);
      for (final (ex, ey) in _eyes) {
        final x = f.cx + (x0 + (ex - .5) * headH * .72) * R,
            y = f.cy + (y0 + br + (ey - .45) * headH) * R;
        f.c.drawCircle(
          Offset(x, y),
          R * .16,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(Offset(x, y), R * .16, [
              rgba(255, 215, 80, .75 * pulse),
              rgba(255, 215, 80, 0),
            ]),
        );
      }
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    final dt = _last < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    tentFront(f);
    headFront(f, [Offset(f.cx, f.cy)]);
    restFront(f, t, dt);
  }

  /// The tentacles' near halves, over the ring.
  void tentFront(SkinFrame f) {
    for (var i = 0; i < 4; i++) {
      if (tents[i].$3 < 1) _tent(f, i, tents[i].$3, true);
    }
  }

  /// The head again in front of the ring(s), never over the [faces] given
  /// (r < 1.02).
  void headFront(SkinFrame f, List<Offset> faces) {
    final R = f.R, c = f.c;
    if (hlist.isNotEmpty) {
      c.save();
      final cut = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R * 30));
      for (final o in faces) {
        cut.addOval(Rect.fromCircle(center: o, radius: R * 1.02));
      }
      c.clipPath(cut);
      c.save();
      c.translate(R * .012, R * .025);
      for (final (n, al) in hlist) {
        final i = f.img('prz_glowa_$n');
        if (i != null) {
          f.part(
            'prz_glowa_$n',
            hx,
            hy,
            headH * i.height / 389 * hpop,
            rot: hrot,
            alpha: al * .4,
            ay: .45,
            tint: const Color(0xFF050F19),
            blur: R * .05,
          );
        }
      }
      c.restore();
      _head(f);
      c.restore();
    }
  }

  /// The miss's blow and ink, the idle bubbles and the particles.
  void restFront(SkinFrame f, double t, double dt) {
    final now = f.now, R = f.R;
    if (ev == 'miss' && t < 1.5) {
      double rot;
      if (t < .22) {
        rot = -.55 * easeOut(t / .22);
      } else if (t < .3) {
        rot = -.55 + .55 * easeIn((t - .22) / .08);
      } else {
        rot = .05 * wobble(t - .3, 20, 6);
      }
      final al = t > 1.1 ? 1 - (t - 1.1) / .4 : clamp01(t / .1);
      f.part(
        'prz_macka_cios',
        1.75,
        -1.95,
        1.35,
        rot: math.pi / 4 + rot,
        alpha: al,
        ax: .3,
        ay: .02,
        shadow: (rgba(10, 20, 30, .45), R * .05, 0, R * .03),
      );
    }
    if (ev == 'miss' && t > .3 && t < 2.8) {
      for (final (x, y, rot, d, sc) in ink) {
        final q = t - .3 - d;
        if (q < 0) continue;
        final s = easeOutBack(q / .25), al = q > 2 ? 1 - (q - 2) / .5 : 1.0;
        f.part('prz_atrament', x, y, sc * s, rot: rot, alpha: al * .95);
      }
    }
    if (f.idle) {
      final per = view.frenzy ? .18 : 3.4;
      if (now - lastB > per) {
        lastB = now;
        own.add(
          Part(
            'b',
            n: 'prz_babel',
            x: 1.3 + rng.nextDouble() * .3,
            y: -.2 + rng.nextDouble() * .5,
            vx: .03,
            vy: -.35 - rng.nextDouble() * .2,
            h: .07 + rng.nextDouble() * .06,
            wob: .03,
            ph: rng.nextDouble() * 6,
            life: 1.8,
            grow: true,
            alpha: .9,
          ),
        );
        if (!view.frenzy) tone(520, .05, 'sine', .015, 200);
      }
    }
    stepOwn(f, dt);
  }
}

// ------------------------------------------------------------------ Punkt piąta
class FiveOClockSkin extends ArtSkin with _OwnParts {
  FiveOClockSkin({super.bezelName = 'pun_ramka'})
    : super(
        face: [hex('#FFF8E2'), hex('#F2D99A')],
        dig: hex('#5A3C00'),
        box: const [-2.55, 2.6, -2.35, 2.0],
      );
  static const _wingX = 1.3, _wingY = -.45, _wingH = 1.75;
  static const _chrX = 1.28, _chrY = -.82, _chrH = 1.75;
  static const _plateX = 1.6, _plateY = 1.55;
  static const _slices = [
    (3, -.24, -.07, -.08, .95),
    (2, .26, .08, -.07, 1.0),
    (4, .2, -.08, .06, .97),
    (1, -.3, .07, .1, 1.02),
  ];
  static const _eat = .45, _sandT = 40.0;
  String? ev;
  double evAt = -9, _lastB = -1, _lastF = -1;
  final _face = _Face();
  (double, int)? eat; // at, n
  int shown = 0;
  bool landed = false;
  final slAt = [-9.0, -9, -9, -9];
  final slOn = [false, false, false, false];
  final Set<String> eatF = {};
  double? sand;
  double flipBase = 0;
  double? flipAt, spinAt;

  @override
  void result(String kind, double now) {
    ev = kind == 'early' ? 'miss' : kind;
    evAt = now;
    void clink([double d = 0, double v = 1]) => later(d, () {
      tone(2350, .09, 'triangle', .05 * v);
      tone(3150, .16, 'sine', .03 * v);
    });
    void wings(double d) => later(d, () => noise(.22, .1, 1400));
    switch (ev) {
      case 'exact':
        spinAt = now;
        wings(0);
        wings(.25);
        clink(.9);
        for (var i = 0; i < 4; i++) {
          later(
            1.3 + i * .09,
            () =>
                tone(const [784.0, 988.0, 1175.0, 1568.0][i], .25, 'sine', .04),
          );
        }
      case 'perfect':
        spinAt = now + .15;
        later(.15, () => noise(.5, .05, 5000));
        wings(0);
        clink(.45);
      case 'great':
        wings(0);
        clink(.2, .6);
      case 'good':
        clink(.08, .4);
    }
    // a miss: Chronos eats the slices one by one (a negative slide is silent, as on the board)
    eat = ev == 'miss' ? (now + .4, shown) : null;
    if (eat != null) {
      for (var i = 0; i < eat!.$2; i++) {
        later(.4 + i * _eat, () {
          tone(180, .07, 'triangle', .05);
          noise(.08, .06, 900);
        });
      }
    }
  }

  @override
  XForm? xf(double now) {
    if (ev != 'exact') return null;
    final t = now - evAt;
    if (t < .2) {
      return XForm(dy: .03 * easeOut(t / .2), sy: 1 - .03 * easeOut(t / .2));
    }
    if (t < .9) {
      final q = easeOut((t - .2) / .7);
      return XForm(dy: .03 - .3 * q + .015 * math.sin(t * 18));
    }
    if (t < 1.4) return XForm(dy: -.27 + .02 * math.sin(t * 18));
    final q = t - 1.4;
    if (q < .3) return XForm(dy: -.27 * (1 - easeIn(q / .3)));
    final k = q - .3;
    return k < .6
        ? XForm(sy: 1 - .035 * wobble(k, 18, 7), sx: 1 + .02 * wobble(k, 18, 7))
        : null;
  }

  @override
  void back(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    var flap = 0.0, fold = 0.0;
    if (f.idle) {
      final q = cyc(now, 4.2, .5, .7);
      if (q >= 0) flap = .05 * math.sin(q * math.pi * 6) * (1 - q);
    }
    if (view.frenzy && f.idle) flap = .22 * math.sin(now * 16);
    if (ev == 'perfect' && t < 1.2) {
      flap = .3 * math.sin(t / .3 * math.pi * 2) * (1 - t / 1.2);
    }
    if (ev == 'great' && t < .6) {
      flap = .25 * math.sin(t / .3 * math.pi) * (t < .3 ? 1 : 0);
    }
    if (ev == 'exact' && t < 2.4) {
      flap =
          (t < 1.6
              ? -.25 * easeOut(t / .3)
              : -.25 * (1 - easeInOut((t - 1.6) / .8))) +
          .18 * math.sin(t * 18) * (t > .2 && t < 1.45 ? 1 : 0);
    }
    if (ev == 'miss' && t < 1.4) {
      fold = t < .12
          ? t / .12
          : t > 1.25
          ? 1 - (t - 1.25) / .15
          : 1;
    }
    wings(f, flap, fold, const [-1.0, 1.0]);
    chronos(f, ev, evAt, _chrX, _chrY);
  }

  /// The wings on [sides] (-1 left, 1 right) of the ring.
  void wings(SkinFrame f, double flap, double fold, List<double> sides) {
    for (final side in sides) {
      final x = side * _wingX;
      f.part(
        'pun_skrzydlo',
        x,
        _wingY,
        _wingH,
        rot: -side * flap,
        alpha: 1 - fold,
        ax: .88,
        ay: .86,
        sx: -side,
      );
      if (fold > 0) {
        f.part(
          'pun_skrzydlo_zlozone',
          x,
          _wingY + .1,
          _wingH * .95,
          alpha: fold,
          ax: .9,
          ay: .2,
          sx: -side,
        );
      }
    }
  }

  /// Chronos and his mood after [ev], at ([x0], [y0]) R from [f]'s centre;
  /// his bottom fades out (behind the wreath).
  void chronos(
    SkinFrame f,
    String? ev,
    double evAt,
    double x0,
    double y0, {
    double h = _chrH,
  }) {
    final now = f.now, t = ev != null ? now - evAt : 99.0, R = f.R, c = f.c;
    var want = 'spokojny';
    if (view.frenzy) want = 'zachwyt';
    if (ev == 'exact' && t < 3.2) {
      want = 'zachwyt';
    } else if ((ev == 'perfect' && t < 1.8) || (ev == 'great' && t < 1.1)) {
      want = 'zadowolony';
    } else if (ev == 'miss' && t < 2.2) {
      want = 'brew';
    }
    if (f.v.hid || (view.blind && view.running)) want = 'oczy';
    final (cur, prev, q, pop) = _face.at(now, want);
    var rot = 0.0, dy = 0.0, sc = 1.0;
    if (f.idle) {
      final k = cyc(now, 7.1, 1.4, 3);
      if (k >= 0) {
        rot = -.04 * math.sin(k * math.pi);
        dy = -.03 * math.sin(k * math.pi);
      }
    }
    if (view.golden) {
      rot = -.08;
      sc = 1.04;
      dy = .04;
    }
    if (ev == 'great' && t < .7) rot += .06 * math.sin(t / .35 * math.pi);
    if (ev == 'good' && t < .8) {
      final k = math.sin(t / .8 * math.pi);
      rot -= .05 * k;
      dy -= .035 * k;
    }
    if (ev == 'miss' && t < .4) dy -= .03 * math.sin(t / .4 * math.pi);
    final i0 = f.img('pun_chronos_$cur');
    if (i0 == null) return;
    // The figure, its bottom fading out behind the wreath: pictures with
    // the fade made once (a layer and a mask on every frame before).
    final H = h * R * sc * pop, W = H * i0.width / i0.height;
    c.save();
    c.translate(f.cx + x0 * R, f.cy + (y0 + dy) * R);
    c.rotate(rot);
    final box = Rect.fromLTWH(-W / 2, -H * .8, W, H);
    void draw(String n, double al) {
      final src = f.img('pun_chronos_$n');
      if (src == null || al <= 0) return;
      final im = _faded(src, i0.height / i0.width);
      f.image(
        im,
        Rect.fromLTWH(0, 0, im.width.toDouble(), im.height.toDouble()),
        Rect.fromLTWH(box.left, box.top, W, im.height / im.width * W),
        alpha: al,
      );
    }

    if (prev != null) draw(prev, 1 - q);
    draw(cur, prev != null ? q : 1);
    c.restore();
  }

  static final _fadedOf = Expando<ui.Image>();

  /// [im] with its bottom faded out, from .62 to .9 of the figure's height
  /// ([aspect]: the figure's height / width).
  static ui.Image _faded(ui.Image im, double aspect) {
    final had = _fadedOf[im];
    if (had != null) return had;
    final w = im.width.toDouble(), h = im.height.toDouble(), fh = w * aspect;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final all = Rect.fromLTWH(0, 0, w, h);
    c.saveLayer(all, Paint());
    c.drawImage(im, Offset.zero, Paint());
    c.drawRect(
      all,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = ui.Gradient.linear(Offset(0, fh * .62), Offset(0, fh * .9), [
          const Color(0x00000000),
          const Color(0xFF000000),
        ]),
    );
    c.restore();
    final pic = rec.endRecording();
    final out = pic.toImageSync(im.width, im.height);
    pic.dispose();
    return _fadedOf[im] = out;
  }

  @override
  void bezel(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0, R = f.R, c = f.c;
    final dt = _lastB < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _lastB));
    _lastB = now;
    final flash = ev == 'exact' && t > .6 && t < 2.2
        ? math.sin((t - .6) / 1.6 * math.pi)
        : 0.0;
    f.drawBezel(
      bezelName,
      cf: flash > 0
          ? Fx.of(
              Fx.chain(
                Fx.brightness(1 + .35 * flash),
                Fx.saturate(1 + .4 * flash),
              ),
            )
          : null,
    );
    if (flash > 0 && !reduce) {
      final k = clamp01((t - .6) / 1.2);
      c.save();
      f.clipRing(1.3, 1.8);
      for (final sd in [-1, 1]) {
        final ang = math.pi / 2 - sd * k * math.pi,
            x = f.cx + math.cos(ang) * R * 1.55,
            y = f.cy + math.sin(ang) * R * 1.55;
        c.drawCircle(
          Offset(x, y),
          R * .45,
          Paint()
            ..blendMode = BlendMode.srcATop
            ..shader = ui.Gradient.radial(Offset(x, y), R * .45, [
              rgba(255, 240, 170, .85),
              rgba(255, 240, 170, 0),
            ]),
        );
      }
      c.restore();
    }
    sand ??= .7;
    final run = f.idle;
    if (run && flipAt == null) sand = math.max(0, sand! - dt / _sandT);
    if (run && sand! <= 0 && flipAt == null) flipAt = now;
    var rot = flipBase;
    if (flipAt != null) {
      final q = (now - flipAt!) / .7;
      rot += math.pi * easeInOut(q);
      if (q >= 1) {
        flipBase += math.pi;
        sand = 1 - sand!;
        flipAt = null;
        rot = flipBase;
      }
    }
    if (spinAt != null) {
      final q = (now - spinAt!) / .9;
      if (q > 0) rot += 2 * math.pi * (q < 1 ? easeOutBack(q, 1.2) : 1);
      if (q >= 1.2) spinAt = null;
    }
    _hourglass(f, rot);
    final m = f.meta(bezelName);
    final kl = (m?['klepsydra'] as List?)?.cast<num>();
    if (view.golden && !f.v.hid && kl != null) {
      final x = f.cx + kl[0] * R,
          y = f.cy + kl[1] * R,
          p = reduce ? 1.0 : .75 + .25 * math.sin(now * 5);
      c.drawCircle(
        Offset(x, y),
        R * .5,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(Offset(x, y), R * .5, [
            rgba(255, 210, 80, .5 * p),
            rgba(255, 210, 80, 0),
          ]),
      );
    }
  }

  void _hourglass(SkinFrame f, double rot) {
    final kl = (f.meta(bezelName)?['klepsydra'] as List?)?.cast<num>(),
        i = f.img('pun_klepsydra');
    if (kl == null || i == null) return;
    final c = f.c, R = f.R, H = kl[2] * R, W = H * i.width / i.height;
    c.save();
    c.translate(f.cx + kl[0] * R, f.cy + kl[1] * R);
    c.rotate(rot);
    f.image(
      i,
      Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
      Rect.fromLTWH(-W / 2, -H / 2, W, H),
    );
    final up = math.cos(flipBase) > 0 ? 1.0 : -1.0,
        top = sand ?? .7,
        gx = W * .19,
        bulb = H * .3;
    final sandPaint = f.fill(rgba(214, 170, 80, .9));
    void tri(double dir, double fill) {
      if (fill <= 0) return;
      c.save();
      c.clipPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(-gx, dir * bulb)
          ..lineTo(gx, dir * bulb)
          ..close(),
      );
      if (dir == -up) {
        final yL = dir * bulb * fill;
        c.drawRect(
          Rect.fromLTWH(-gx, math.min(0, yL), 2 * gx, yL.abs()),
          sandPaint,
        );
      } else {
        final y0 = dir * bulb, yL = dir * bulb * (1 - fill);
        c.drawPath(
          Path()
            ..moveTo(-gx, y0)
            ..lineTo(gx, y0)
            ..lineTo(gx * .3, yL)
            ..lineTo(-gx * .3, yL)
            ..close(),
          sandPaint,
        );
      }
      c.restore();
    }

    tri(-up, math.sqrt(top));
    tri(up, math.sqrt(1 - top) * .9);
    if (top > .01 && math.sin(rot - flipBase).abs() < .05) {
      c.drawRect(
        Rect.fromLTWH(-R * .005, 0, R * .01, up * bulb * .85),
        sandPaint,
      );
    }
    c.restore();
  }

  void _crumbs(double x, double y, int k) {
    for (var i = 0; i < k; i++) {
      own.add(
        Part(
          'c',
          n: 'pun_okruszki',
          x: x + (rng.nextDouble() - .5) * .14,
          y: y,
          vx: (rng.nextDouble() - .5) * .7,
          vy: -.5 - rng.nextDouble() * .45,
          g: 3.2,
          h: .045 + rng.nextDouble() * .03,
          rot: (rng.nextDouble() - .5) * 8,
          life: .45 + rng.nextDouble() * .2,
        ),
      );
    }
  }

  void _stars(double x, double y) {
    for (var i = 0; i < 7; i++) {
      final an = -math.pi / 2 + (i - 3) * .35;
      own.add(
        Part(
          's',
          n: 'zdz_blysk',
          x: x,
          y: y,
          vx: math.cos(an) * .8,
          vy: math.sin(an) * .8,
          g: .8,
          h: .12,
          rot: 4,
          life: .8,
        ),
      );
    }
  }

  static ui.Image? _plateImg;
  static double _plateR = -1, _plateDpr = 0;

  /// The plate round its centre, in R: with its shadow and the blur.
  static const _plateBox = [-.72, -.26, .82, .38];

  /// The plate, a picture made once per size: drawn in code it was a
  /// blurred shadow and a gradient on every frame.
  void _plate(SkinFrame f, double x, double y) {
    final R = f.R;
    final dpr =
        ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;
    final b = Rect.fromLTRB(
      _plateBox[0] * R,
      _plateBox[1] * R,
      _plateBox[2] * R,
      _plateBox[3] * R,
    );
    var img = _plateImg;
    if (img == null || (_plateR - R).abs() > .25 || _plateDpr != dpr) {
      img?.dispose();
      final rec = ui.PictureRecorder();
      final c = Canvas(rec)
        ..scale(dpr)
        ..translate(-b.left, -b.top);
      _drawPlate(SkinFrame(c, 0, 0, R, f.now, f.v, f.assets), 0, 0);
      final pic = rec.endRecording();
      img = _plateImg = pic.toImageSync(
        (b.width * dpr).ceil(),
        (b.height * dpr).ceil(),
      );
      pic.dispose();
      _plateR = R;
      _plateDpr = dpr;
    }
    final X = f.cx + x * R, Y = f.cy + y * R;
    f.image(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH(X + b.left, Y + b.top, img.width / dpr, img.height / dpr),
    );
  }

  // A flat serving plate drawn in code: wide flat part, thin gold rim, the
  // slices' perspective (.66), shadow down-right (light from the top left).
  void _drawPlate(SkinFrame f, double x, double y) {
    final c = f.c,
        R = f.R,
        X = f.cx + x * R,
        Y = f.cy + y * R,
        rx = .68 * R,
        ry = .22 * R,
        lw = math.max(1.0, R * .011);
    Rect e(double k, [double dy = 0]) => Rect.fromCenter(
      center: Offset(X, Y + dy * R),
      width: rx * k * 2,
      height: ry * k * 2,
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(X + .06 * R, Y + .07 * R),
        width: rx * 2.02,
        height: ry * 2.02,
      ),
      f.fill(rgba(60, 35, 0, .25))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(1, R * .015)),
    );
    c.drawOval(e(1, .028), f.fill(hex('#C9C2B6')));
    c.drawOval(e(1, .028), f.stroke(hex('#4A3420'), lw));
    c.drawOval(
      e(1),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(X - rx, Y - ry),
          Offset(X + rx, Y + ry),
          [hex('#FFFFFF'), hex('#F4F1EC'), hex('#DDD7CD')],
          [0, .55, 1],
        ),
    );
    c.drawOval(e(1), f.stroke(hex('#4A3420'), lw));
    c.drawOval(e(.9), f.stroke(hex('#C9982E'), lw * 1.3));
    c.drawOval(e(.86), f.stroke(rgba(150, 135, 115, .25), lw));
    c.save();
    c.translate(X - rx * .45, Y - ry * .45);
    c.rotate(-.15);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * .44, height: ry * .24),
      f.fill(rgba(255, 255, 255, .7)),
    );
    c.restore();
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    final dt = _lastF < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _lastF));
    _lastF = now;
    final m = (view.mult + 1e-6).floor();
    var n = m >= 5 ? 4 : math.max(0, m - 1);
    if (eat != null && now - eat!.$1 > eat!.$2 * _eat + .3) eat = null;
    if (eat != null) n = eat!.$2;
    shown = eat != null
        ? math.max(0, eat!.$2 - math.max(0, ((now - eat!.$1) / _eat).ceil()))
        : n;
    final exK = ev == 'exact' ? t : 99.0;
    _plate(f, _plateX, _plateY + .02);
    final eq = eat != null ? now - eat!.$1 : null;
    if (eat == null) eatF.clear();
    var left = 0;
    const sy = .66, scl = .4, shx = .075, shy = .04;
    final order = [0, 1, 2, 3]
      ..sort((a, b) => _slices[a].$3.compareTo(_slices[b].$3));
    for (final i in order) {
      final (img, dx, dy, r, s) = _slices[i];
      final on = i < n;
      if (on != slOn[i]) {
        slOn[i] = on;
        if (on) slAt[i] = now + (n >= 4 && exK < .2 ? .5 + i * .15 : 0);
      }
      if (!on) continue;
      var pop = easeOutBack(clamp01((now - slAt[i]) / .3)), al = 1.0;
      var name = 'pun_kawalek$img';
      if (eq != null) {
        final q = eq - (n - 1 - i) * _eat;
        if (q >= 0) {
          name += '_ugryziony';
          if (eatF.add('${i}a')) _crumbs(_plateX + dx, _plateY - .12 + dy, 6);
          if (q > .22 && eatF.add('${i}b')) {
            _crumbs(_plateX + dx, _plateY - .12 + dy, 5);
          }
          if (q > .28) {
            final k = clamp01((q - .28) / (_eat - .28));
            pop *= 1 - .4 * k;
            al = 1 - k;
          }
          if (q >= _eat) continue;
        }
      }
      if (pop <= 0) continue;
      left++;
      f.part(
        name,
        _plateX + dx + shx,
        _plateY - .12 * sy + dy + shy + .05,
        scl * s * pop,
        rot: r,
        alpha: .42 * al,
        ay: .55,
        sx: 1.02,
        sy: sy * .62,
        tint: const Color(0xFF000000),
        blur: math.max(1, f.R * .012),
      );
      f.part(
        name,
        _plateX + dx,
        _plateY - .12 * sy + dy,
        scl * s * pop,
        rot: r,
        alpha: al,
        ay: .55,
        sy: sy,
      );
    }
    if (left == 0) f.part('pun_okruszki', _plateX, _plateY - .02, .15);
    if (exK > 1.5 && exK < 1.6 && !landed) {
      landed = true;
      _stars(_plateX, _plateY - .25);
    }
    if (exK > 1.6) landed = false;
    stepOwn(f, dt);
  }
}

// ------------------------------------------------------------------ pairs
/// Przedwieczny on two clocks: one head between the rings (the right ring
/// mirrored, so the painted tentacles grip both from outside); each ring
/// grows its own tentacles with the combo. The head minds either dial.
class ElderPair extends ElderSkin {
  ElderPair() : super(bezelName: 'prz_para_ramka');
  ElderPair? get _mate => mate as ElderPair?;

  /// The head, from the middle between the faces: big, up between the two
  /// rings (owner, 5.12.2026); its tentacles reach over both faces.
  static const _hx = 0.0, _hy = -1.45;

  @override
  double get headH => 2.3;

  @override
  XForm? xf(double now) => null;

  void _mirror(SkinFrame f) {
    f.c.translate(f.cx, 0);
    f.c.scale(-1, 1);
    f.c.translate(-f.cx, 0);
  }

  void _mirrored(SkinFrame f, void Function() draw) {
    if (side == 0) return draw();
    f.c.save();
    _mirror(f);
    draw();
    f.c.restore();
  }

  @override
  void bezel(SkinFrame f) => drawHalf(f, bezelName);

  @override
  void back(SkinFrame f) {
    _mirrored(f, () => tentBack(f));
    if (side != 1) return;
    final m = _mate;
    final latest = m != null && m.evAt > evAt ? m : this;
    headBack(f.moved(toMid), latest.ev, latest.evAt, _hx, _hy);
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    final dt = _last < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    _mirrored(f, () => tentFront(f));
    // The head's tentacles lie over both faces alike (owner, 13.12.2026:
    // they covered the left face but went under the right one); the
    // digits stay on top anyway.
    if (side == 1) headFront(f.moved(toMid), const []);
    _outer(f, () => restFront(f, t, dt));
  }

  /// The miss's blow, the ink and the bubbles from each dial's outer side:
  /// mirrored like the tentacles they met in the middle, the right dial's
  /// blow struck the head's face and the left one's hid under it (owner,
  /// 13.12.2026).
  void _outer(SkinFrame f, void Function() draw) {
    if (side == 1) return draw();
    f.c.save();
    _mirror(f);
    draw();
    f.c.restore();
  }
}

/// Punkt piąta on two clocks: two winged gold watches in one laurel
/// (pun_para_ramka, owner 5.12.2026), a big Chronos behind them between the
/// wings and one plate of cheesecake below; he and the slices answer
/// either dial.
class FivePair extends FiveOClockSkin {
  FivePair() : super(bezelName: 'pun_para_ramka');
  FivePair? get _mate => mate as FivePair?;
  FivePair get _keeper => side == 1 ? this : (_mate ?? this);

  /// Chronos and the plate, from the middle between the faces.
  static const _cx = 0.0, _cy = -1.3, _ch = 2.2, _px = 0.0, _py = 1.5;

  void _shared(String kind, double now) => super.result(kind, now);

  @override
  void result(String kind, double now) {
    final k = _keeper;
    if (identical(k, this)) return super.result(kind, now);
    // This watch's own flash; Chronos's mood and the slices are the right
    // dial's (kept in one place).
    ev = kind == 'early' ? 'miss' : kind;
    evAt = now;
    if (kind == 'exact') spinAt = now;
    if (kind == 'perfect') spinAt = now + .15;
    k._shared(kind, now);
  }

  @override
  XForm? xf(double now) => null;

  /// Chronos stands behind everything, his feet behind the laurel: drawn
  /// first, by the left dial, answering the latest of both.
  @override
  void back(SkinFrame f) {
    if (side != 0) return;
    final m = _mate;
    final latest = m != null && m.evAt > evAt ? m : this;
    chronos(f.moved(toMid), latest.ev, latest.evAt, _cx, _cy, h: _ch);
  }

  @override
  void bezel(SkinFrame f) {
    final t = ev != null ? f.now - evAt : 99.0;
    final flash = ev == 'exact' && t > .6 && t < 2.2
        ? math.sin((t - .6) / 1.6 * math.pi)
        : 0.0;
    drawHalf(
      f,
      bezelName,
      cf: flash > 0
          ? Fx.of(
              Fx.chain(
                Fx.brightness(1 + .35 * flash),
                Fx.saturate(1 + .4 * flash),
              ),
            )
          : null,
    );
  }

  @override
  void front(SkinFrame f) {
    if (side != 1) return;
    super.front(
      f.moved(
        toMid + _px - FiveOClockSkin._plateX,
        _py - FiveOClockSkin._plateY,
      ),
    );
  }
}
