import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'art_skin.dart';
import 'skin_assets.dart';

// Epic skins of partia 5 (docs/20). Spec: tools/grafika/skiny5.js, with the
// versions chosen on 2.12.2026 (Scyzoryk: bigger tools, Kalendarz: Dworcowy).

// ------------------------------------------------------------------ Scyzoryk
class KnifeSkin extends ArtSkin {
  KnifeSkin({super.bezelName = 'scyz_ramka'})
    : super(
        face: [hex('#F7F4EE'), hex('#DED7CB')],
        dig: hex('#3A1410'),
        box: const [-2.75, 2.75, -2.75, 2.8],
      );
  static const _r = 1.39;

  /// Sprite, angle, which way it bends, and the radius it lies on shut.
  /// The scissors lie further in: their finger loops (the tallest picture)
  /// stuck out past the bezel's edge at 1.65 R; the face hides the inside.
  static const _tools = [
    ('ostrze', 212.0, true, _r),
    ('nozyczki', 328.0, false, 1.22),
    ('korkociag', 30.0, false, _r),
    ('pila', 150.0, true, _r),
    ('otwieracz', 92.0, true, _r),
    ('pilnik', 88.0, false, _r),
  ];
  String? ev;
  double evAt = -9;
  List<int> evTools = const [];
  final Set<int> clicked = {};
  bool shone = false, idleClick = false;

  @override
  void result(String kind, double now) {
    evAt = now;
    switch (kind) {
      case 'exact':
        ev = 'exact';
        evTools = [0, 1, 2, 3, 4, 5];
      case 'perfect':
        ev = 'fan';
        evTools = [0, 2, 4];
      case 'great':
        ev = 'half';
        evTools = [1];
      case 'good':
        ev = 'twitch';
      default:
        ev = 'cork';
    }
    clicked.clear();
    shone = false;
  }

  // A tool bent along the bezel: cut into strips, each turned along the arc.
  void _bent(
    SkinFrame f,
    String name,
    double angDeg,
    bool cw,
    double open,
    double L, {
    double rc = _r,
  }) {
    final i = f.img(name);
    if (i == null) return;
    const u0 = .07;
    final iw = i.width.toDouble(), ih = i.height.toDouble(), h = L * ih / iw;
    final al = angDeg * math.pi / 180, sg = cw ? 1.0 : -1.0;
    final c = f.c, R = f.R;
    c.save();
    c.translate(f.cx + math.cos(al) * rc * R, f.cy + math.sin(al) * rc * R);
    c.rotate(al + sg * math.pi / 2 - sg * open);
    const n = 18;
    for (var k = 0; k < n; k++) {
      final ua = k / n,
          ub = (k + 1) / n,
          s = ((ua + ub) / 2 - u0) * L,
          ph = s / rc;
      c.save();
      c.translate(rc * math.sin(ph) * R, sg * rc * (1 - math.cos(ph)) * R);
      c.rotate(sg * ph);
      // Each strip reaches half a strip into both neighbours (picture and
      // all): turned along the arc, strips that only touch open wedges on
      // the outer edge, where the background showed through.
      final du = ub - ua, w = du * L * R;
      final a0 = math.max(0.0, ua - du / 2), a1 = math.min(1.0, ub + du / 2);
      f.image(
        i,
        Rect.fromLTRB(a0 * iw, 0, a1 * iw, ih),
        Rect.fromLTRB(
          -w / 2 - (ua - a0) * L * R,
          -h * R / 2,
          w / 2 + (a1 - ub) * L * R,
          h * R / 2,
        ),
      );
      c.restore();
    }
    c.restore();
  }

  @override
  void back(SkinFrame f) {
    for (var i = 0; i < _tools.length; i++) {
      final (n, ang, cw, r) = _tools[i];
      _bent(f, 'scyz_$n', ang, cw, toolOpen(f, i) * .85, 1.38, rc: r);
    }
    shine(f.now);
  }

  /// The stars of 5.00, once the tools are all back.
  void shine(double now) {
    if (ev == 'exact' && now - evAt > 1.95 && !shone) {
      shone = true;
      burst('star', 12, '#D9D9E0');
    }
  }

  /// How far tool [i] is open now (0 shut, about 1.5 the most), with the
  /// clicks as it snaps shut.
  double toolOpen(SkinFrame f, int i) {
    final now = f.now;
    var open = 0.0;
    if (i == 0 && f.idle) {
      final q = cyc(now, 4.2, .6);
      if (q >= 0) open = .32 * math.sin(q * math.pi);
      if (q > .95 && !idleClick) {
        idleClick = true;
        click();
      }
      if (q < .5) idleClick = false;
    }
    if (ev != null) {
      final t = now - evAt;
      if ((ev == 'fan' || ev == 'exact' || ev == 'half') &&
          evTools.contains(i)) {
        final k = evTools.indexOf(i), big = ev == 'exact', half = ev == 'half';
        final tOpen = t - k * (big ? .05 : .07),
            hold = big
                ? 1.1
                : half
                ? .3
                : .7,
            tClose = t - hold - k * (big ? .12 : .1);
        final amp = big
            ? 1.5
            : half
            ? .6
            : 1.15;
        if (tOpen > 0) open = amp * easeOutBack(tOpen / .22);
        if (tClose > 0) {
          open = amp * (1 - easeIn(tClose / .14));
          if (tClose >= .14 && clicked.add(i)) click();
        }
      }
      if (ev == 'twitch' && i == 0 && t < .32) {
        open = .2 * math.sin(t / .32 * math.pi);
        if (t > .28 && clicked.add(0)) click();
      }
      if (ev == 'cork' && i == 2) {
        if (t < .15) {
          open = 1.35 * easeOut(t / .15);
        } else if (t < 1) {
          open = 1.35 + .3 * wobble(t - .15, 16, 4);
        } else if (t < 1.18) {
          open = 1.35 * (1 - easeIn((t - 1) / .18));
        }
        if (t > 1.18 && clicked.add(i)) click();
      }
    }
    return math.max(0, open);
  }
}

// ------------------------------------------------------------------ Zegarek Dziadka
class PocketWatchSkin extends ArtSkin {
  PocketWatchSkin()
    : super(
        bezelName: 'zdz_ramka',
        face: [hex('#FFF8E6'), hex('#EFDDB0')],
        dig: hex('#4A3508'),
        box: const [-2.75, 2.5, -2.15, 1.5],
      );
  static const _hinge = Offset(-1.4, 0);
  static const _lidH = 2.8, _win = .97, _lidOpen = .42;
  String? ev;
  double evAt = -9;
  final Set<String> sndDone = {};

  @override
  void result(String kind, double now) {
    evAt = now;
    sndDone.clear();
    switch (kind) {
      case 'exact':
        ev = 'close';
      case 'perfect':
        ev = 'pop';
        for (var i = 0; i < 3; i++) {
          later(i * .12, () => tone(2200 + i * 400.0, .08, 'sine', .04));
        }
      case 'great':
        ev = 'star1';
        tone(2600, .08, 'sine', .04);
      case 'good':
        ev = 'sway';
      default:
        ev = 'shake';
        noise(.06, .2, 1200);
        later(.09, () => noise(.05, .15, 1600));
    }
  }

  double lid(double now) {
    final t = ev != null ? now - evAt : 99.0;
    if (ev == 'shake' && t < 1) return _lidOpen + .1 * wobble(t, 34, 5);
    if (ev == 'close' && t < 2.4) {
      if (t < .12) return _lidOpen + .14 * easeOut(t / .12);
      if (t < .42) {
        return _lidOpen + .14 - (_lidOpen + 1.14) * easeIn((t - .12) / .3);
      }
      if (t < 1.6) return -1 + .04 * math.max(0, wobble(t - .42, 30, 9));
      return -1 + (1 + _lidOpen) * easeOutBack((t - 1.6) / .45, 1.4);
    }
    return _lidOpen;
  }

  @override
  XForm? xf(double now) {
    if (ev == null) return null;
    final t = now - evAt;
    if (ev == 'shake' && t < 1) {
      return XForm(dx: .07 * wobble(t, 42, 5), rot: .05 * wobble(t, 36, 5));
    }
    if (ev == 'close' && t > .42 && t < .8) {
      return XForm(dy: .025 * wobble(t - .42, 30, 8));
    }
    return null;
  }

  // The chain (owner, 3.12.2026): painted parts cut from one generated
  // chain (tools/art/partia10_cut.py) and laid along a curve in code, so it
  // always hangs from the bow and sways. A spring-ring clasp hooks round the
  // bow: drawn whole behind the bezel, then its half on the bow's side again
  // in front, so the bow's band seems to pass through it. Links are tiles of
  // one period each (cut through the edge-on links, so they join); a T-bar
  // with its last ring ends the chain. In R from the face's centre; the
  // bow's band measured from the bezel's pixels.
  static const _bow = Offset(0, -1.693), _bowRx = .362, _bowRy = .289;

  /// One link tile's length along the chain, and the clasp's outer radius.
  static const _period = .39, _claspR = .25;

  /// Where the clasp sits on the band (upper right), the way out of the bow
  /// there, and the band's direction.
  static const _claspT = -.62;
  static final _claspAt = Offset(
        _bow.dx + _bowRx * math.cos(_claspT),
        _bow.dy + _bowRy * math.sin(_claspT),
      ),
      _claspDir = _unit(
        Offset(math.cos(_claspT) / _bowRx, math.sin(_claspT) / _bowRy),
      ),
      _bandDir = _unit(
        Offset(-_bowRx * math.sin(_claspT), _bowRy * math.cos(_claspT)),
      );
  static Offset _unit(Offset o) => o / o.distance;

  /// The chain's start, where it leaves the clasp.
  static final _chainStart = _claspAt + _claspDir * (_claspR * .85);

  double _sway(double now, bool idle) {
    var sw = idle
        ? math.sin(now * 1.7) * .06 + math.sin(now * 2.9 + 1) * .015
        : 0.0;
    if (ev == 'shake') sw += .25 * wobble(now - evAt, 8, 2);
    if (ev == 'sway') {
      sw += .1 * math.sin((now - evAt) * 8) * math.exp(-(now - evAt) * 2);
    }
    if (ev == 'close') sw += .25 * wobble(now - evAt - .42, 9, 2.5);
    return sw;
  }

  /// [img] with the point ([ax], [ay]) of it (fractions) at [p] (R), [w] R
  /// wide, its downward axis turned to [ang].
  void _piece(
    SkinFrame f,
    ui.Image img,
    Offset p,
    double ang,
    double w,
    double ax,
    double ay, [
    double stretch = 1,
  ]) {
    final c = f.c, R = f.R, W = w * R, H = W * img.height / img.width * stretch;
    c.save();
    c.translate(f.cx + p.dx * R, f.cy + p.dy * R);
    c.rotate(ang - math.pi / 2);
    f.image(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH(-W * ax, -H * ay, W, H),
    );
    c.restore();
  }

  /// The clasp round the bow's band: whole (behind the bezel), or with
  /// [front] only its half on the bow's top side, over the band.
  void _clasp(SkinFrame f, {required bool front}) {
    final img = f.img('zdz_lan_klamra');
    if (img == null) return;
    final m = f.meta('zdz_lan_klamra'),
        cc = (m?['c'] as List?)?.cast<num>() ?? const [.53, .55],
        ro = (m?['r_out'] as num?)?.toDouble() ?? .466,
        c = f.c,
        R = f.R;
    c.save();
    if (front) {
      // The half-plane on the bow's top side of the line across the band.
      final o = _claspAt, d = _bandDir, n = Offset(-d.dy, d.dx), big = 3.0;
      Offset px(Offset q) => Offset(f.cx + q.dx * R, f.cy + q.dy * R);
      c.clipPath(
        Path()
          ..moveTo(px(o + n * big).dx, px(o + n * big).dy)
          ..lineTo(px(o + n * big - d * big).dx, px(o + n * big - d * big).dy)
          ..lineTo(px(o - n * big - d * big).dx, px(o - n * big - d * big).dy)
          ..lineTo(px(o - n * big).dx, px(o - n * big).dy)
          ..close(),
      );
    }
    // The ring's chain side (lower right in the picture) faces the chain.
    final ang = math.atan2(_claspDir.dy, _claspDir.dx) - .87 + math.pi / 2;
    _piece(
      f,
      img,
      _claspAt,
      ang,
      _claspR / ro,
      cc[0].toDouble(),
      cc[1].toDouble(),
    );
    c.restore();
  }

  @override
  void back(SkinFrame f) {
    final tile = f.img('zdz_lan_ogniwo'), bar = f.img('zdz_lan_belka');
    if (tile == null || bar == null) return;
    final sw = _sway(f.now, f.idle), s0 = _chainStart;
    Offset turn(Offset p, double k) {
      final d = p - s0, a = sw * k;
      return s0 +
          Offset(
            d.dx * math.cos(a) - d.dy * math.sin(a),
            d.dx * math.sin(a) + d.dy * math.cos(a),
          );
    }

    final c1 = turn(s0 + const Offset(.45, -.1), .3),
        c2 = turn(const Offset(1.82, -1.55), .75),
        e = turn(const Offset(1.7, -.62), 1);
    Offset at(double t) {
      final u = 1 - t;
      return s0 * (u * u * u) +
          c1 * (3 * u * u * t) +
          c2 * (3 * u * t * t) +
          e * (t * t * t);
    }

    // Tile centres every period along the curve, each turned along it.
    const n = 160;
    final pts = <(Offset, double)>[];
    var prev = at(0), run = 0.0, next = _period * .5;
    Offset? end;
    for (var i = 1; i <= n; i++) {
      final q = at(i / n), d = (q - prev).distance;
      run += d;
      final a = math.atan2(q.dy - prev.dy, q.dx - prev.dx);
      while (run >= next) {
        final p = Offset.lerp(prev, q, 1 - (run - next) / d)!;
        pts.add((p, a));
        next += _period;
      }
      prev = q;
    }
    // The chain ends half a period past the last tile's centre.
    final tw = _period * tile.width / tile.height;
    for (final (p, a) in pts) {
      // A little longer than a period: neighbours overlap, no seam.
      _piece(f, tile, p, a, tw, .5, .5, 1.06);
    }
    if (pts.isNotEmpty) {
      final (p, a) = pts.last;
      end = p + Offset(math.cos(a), math.sin(a)) * (_period * .5);
    }
    final m = f.meta('zdz_lan_belka'),
        tx = (m?['top_x'] as num?)?.toDouble() ?? .509;
    // The T-bar's picture is as many px per R as the tiles.
    // It hangs level from its ring, swinging a little with the chain.
    _piece(
      f,
      bar,
      end ?? e,
      math.pi / 2 + sw * .4,
      tw * bar.width / tile.width,
      tx,
      0,
    );
    _clasp(f, front: false);
  }

  @override
  void front(SkinFrame f) {
    _clasp(f, front: true);
    final now = f.now, t = ev != null ? now - evAt : 99.0, c = f.c, R = f.R;
    final k = lid(now), ak = k.abs();
    const lw = _lidH * 1.036;
    if (ev == 'close' && t >= .42 && sndDone.add('shut')) {
      noise(.05, .3, 2500);
      tone(1900, .04, 'square', .05);
    }
    if (ev == 'close' && t >= 1.6 && sndDone.add('open')) click();
    if (ak < .07) {
      f.part(
        'zdz_wieczko_bok',
        _hinge.dx + (k < 0 ? .04 : -.04),
        _hinge.dy,
        _lidH * .95,
      );
    } else {
      final sg = k > 0 ? -1.0 : 1.0,
          wx = f.cx + (_hinge.dx + sg * .48 * lw * ak) * R,
          wy = f.cy + _hinge.dy * R;
      c.save();
      c.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R * 20))
          ..addOval(
            Rect.fromCenter(
              center: Offset(wx, wy),
              width: _win * R * ak * 2,
              height: _win * R * 2,
            ),
          ),
      );
      f.part('zdz_wieczko', _hinge.dx, _hinge.dy, _lidH, ax: .98, sx: -sg * ak);
      c.restore();
      c.save();
      c.translate(wx, wy);
      c.scale(ak, 1);
      c.drawCircle(Offset.zero, _win * R, f.fill(rgba(225, 238, 250, .16)));
      final rr = Rect.fromCircle(center: Offset.zero, radius: _win * R * .8);
      c.drawArc(
        rr,
        math.pi * 1.1,
        math.pi * .3,
        false,
        f.stroke(rgba(255, 255, 255, .4), R * .05, cap: StrokeCap.round),
      );
      c.drawArc(
        rr,
        math.pi * 1.47,
        math.pi * .08,
        false,
        f.stroke(rgba(255, 255, 255, .4), R * .025, cap: StrokeCap.round),
      );
      c.drawCircle(
        Offset.zero,
        _win * R + R * .02,
        f.stroke(hex('#4A2E10'), R * .11),
      );
      c.drawCircle(
        Offset.zero,
        _win * R + R * .02,
        f.stroke(hex('#D9A93E'), R * .07),
      );
      c.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: _win * R),
        math.pi * 1.05,
        math.pi * .55,
        false,
        f.stroke(hex('#F7DD8E'), R * .02),
      );
      if (k < 0 && ak > .9 && ev == 'close') {
        final q = clamp01((t - .55) / .7);
        if (q > 0 && q < 1) {
          c.clipPath(
            Path()..addOval(
              Rect.fromCircle(center: Offset.zero, radius: _win * R * .97),
            ),
          );
          final p = q * 1.4 - .2;
          final rect = Rect.fromLTRB(-_win * R, -_win * R, _win * R, _win * R);
          c.drawRect(
            rect,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: const [
                  Color(0x00FFFFFF),
                  Color(0x73FFFFFF),
                  Color(0x00FFFFFF),
                ],
                stops: [clamp01(p - .12), clamp01(p), clamp01(p + .12)],
              ).createShader(rect),
          );
        }
      }
      c.restore();
    }
    if (ev == 'star1' && t < .7) {
      f.part(
        'zdz_blysk',
        1.05,
        -.95,
        .38 * easeOutBack(t / .2),
        rot: t * 2.5,
        alpha: 1 - clamp01((t - .4) / .3),
      );
    }
    if (ev == 'pop' && t < 1.2) {
      for (final (x, y, d) in [
        (1.05, -.95, 0.0),
        (-.2, -1.45, .15),
        (1.25, .55, .3),
        (-2.3, -.7, .2),
      ]) {
        final q = t - d;
        if (q > 0 && q < .7) {
          f.part(
            'zdz_blysk',
            x,
            y,
            .42 * easeOutBack(q / .2),
            rot: q * 2.5,
            alpha: 1 - clamp01((q - .4) / .3),
          );
        }
      }
    }
    if (ev == 'close' && t > 1.6 && t < 2.3) {
      f.part(
        'zdz_blysk',
        -2.0,
        -.9,
        .45 * easeOutBack((t - 1.6) / .25),
        alpha: 1 - clamp01((t - 1.95) / .35),
      );
    }
  }
}

// ------------------------------------------------------------------ Świnka-skarbonka
class PiggySkin extends ArtSkin {
  PiggySkin()
    : super(
        bezelName: 'swi_ramka',
        face: [hex('#FFF6F6'), hex('#F7DADF')],
        dig: hex('#7A2E45'),
        box: const [-2.6, 2.4, -2.0, 1.75],
      );
  static const _eye = Offset(-1.47, -.47),
      _slot = Offset(.47, -1.42),
      _tail = Offset(1.8, -.02),
      _snout = Offset(-2.35, .02);
  String? ev;
  double evAt = -9;
  final Set<String> sndDone = {};

  @override
  void result(String kind, double now) {
    evAt = now;
    sndDone.clear();
    ev = switch (kind) {
      'exact' => 'party',
      'perfect' => 'coin',
      'great' => 'coinS',
      'good' => 'blink',
      _ => 'sneeze',
    };
  }

  @override
  XForm? xf(double now) {
    if (ev == null) return null;
    final t = now - evAt;
    if (ev == 'coin') {
      final q = t - .35;
      return q > 0 && q < .5
          ? XForm(
              sy: 1 - .04 * wobble(q, 22, 7),
              sx: 1 + .03 * wobble(q, 22, 7),
            )
          : null;
    }
    if (ev == 'sneeze') {
      if (t < .35) {
        final q = easeInOut(t / .35);
        return XForm(rot: .06 * q, sy: 1 + .04 * q, sx: 1 - .02 * q);
      }
      final q = t - .35;
      return q < 1
          ? XForm(
              rot: -.08 * wobble(q, 12, 5),
              dx: -.08 * math.max(0, wobble(q, 12, 8)),
              sy: 1 - .05 * math.max(0, wobble(q, 18, 8)),
            )
          : null;
    }
    if (ev == 'party') {
      final q = t - 1.0;
      if (q < 0 || q > 1.1) return null;
      if (q < .15) {
        final k = easeOut(q / .15);
        return XForm(sy: 1 - .1 * k, sx: 1 + .08 * k, dy: .05 * k);
      }
      if (q < .5) {
        final k = (q - .15) / .35;
        return XForm(
          dy: -.35 * math.sin(k * math.pi),
          sy: 1 + .06 * math.sin(k * math.pi),
          sx: 1 - .05 * math.sin(k * math.pi),
        );
      }
      final k = q - .5;
      return XForm(
        sy: 1 - .09 * wobble(k, 16, 6),
        sx: 1 + .07 * wobble(k, 16, 6),
        dy: .03 * math.max(0, wobble(k, 16, 6)),
      );
    }
    return null;
  }

  @override
  void back(SkinFrame f) {
    final q = f.idle ? cyc(f.now, 5.3, .5, 1.3) : -1.0;
    final flick = q >= 0 && (q < .25 || (q > .5 && q < .75));
    f.part(
      flick ? 'swi_ogonek2' : 'swi_ogonek1',
      _tail.dx,
      _tail.dy,
      .72,
      rot: q >= 0 ? math.sin(q * math.pi * 4) * .12 : 0,
      ax: .82,
      ay: .92,
      sx: -1,
    );
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    String? eye;
    if (f.idle && cyc(now, 3.7, .16, .4) >= 0) eye = 'swi_oko_zamkniete';
    if ((ev == 'coin' || ev == 'coinS') &&
        t > .35 &&
        t < (ev == 'coin' ? 1.3 : .9)) {
      eye = 'swi_oko_wesole';
    }
    if (ev == 'blink' && t < .16) eye = 'swi_oko_zamkniete';
    if (ev == 'party' && t > .3 && t < 2.6) eye = 'swi_oko_wesole';
    if (ev == 'sneeze' && t > .2 && t < .55) eye = 'swi_oko_zamkniete';
    if (eye != null) f.part(eye, _eye.dx, _eye.dy + .02, .44);
    void coin(double t0, bool gold, bool stay) {
      final q = t - t0;
      if (q < 0) return;
      const fall = .35, y0 = -1.42 - 1.3;
      var y = q < fall ? y0 + (_slot.dy - y0) * easeIn(q / fall) : _slot.dy,
          sink = 0.0;
      if (q >= fall) {
        sink = stay && q < fall + 1
            ? .25
            : clamp01((q - fall - (stay ? 1 : 0)) / .12);
        if (sink >= 1) return;
      }
      if (q >= fall && sndDone.add('c$t0')) {
        tone(1800, .12, 'triangle', .06);
        later(.05, () => tone(2500, .18, 'sine', .04));
      }
      f.c.save();
      f.c.clipRect(
        Rect.fromLTRB(
          f.cx - f.R * 20,
          f.cy - f.R * 20,
          f.cx + f.R * 20,
          f.cy + (_slot.dy + .02) * f.R,
        ),
      );
      f.part(
        'swi_moneta',
        _slot.dx,
        y + sink * .35,
        .36,
        rot: -.35,
        sx: q < fall ? math.max(.2, math.cos(q * 16).abs()) : 1,
      );
      f.c.restore();
      if (gold && q > fall && q < fall + 1) {
        f.part(
          'zdz_blysk',
          _slot.dx + .25,
          _slot.dy - .25,
          .35 * easeOutBack((q - fall) / .25),
          rot: q * 2,
          alpha: 1 - clamp01((q - fall - .7) / .3),
        );
      }
    }

    if (ev == 'coin' || ev == 'coinS') coin(0, false, false);
    if (ev == 'party') {
      for (var i = 0; i < 6; i++) {
        coin(i * .13, i == 5, i == 5);
      }
    }
    if (ev == 'sneeze') {
      final q = t - .35;
      if (q > 0 && q < .8) {
        f.part(
          'swi_kichniecie',
          _snout.dx - .2 - q * .5,
          _snout.dy,
          .55 * easeOutBack(q / .2),
          alpha: 1 - clamp01((q - .45) / .35),
          ax: .7,
          sx: -1,
        );
      }
      if (q > 0 && sndDone.add('sneeze')) noise(.18, .3, 2200);
      if (q > .02 && q < 1.4) {
        final x = _slot.dx + q * .9, y = _slot.dy - 1.7 * q + 2.2 * q * q;
        f.part(
          'swi_moneta',
          x,
          y,
          .32,
          rot: q * 9,
          alpha: 1 - clamp01((q - 1.1) / .3),
          sx: math.max(.2, math.cos(q * 18).abs()),
        );
      }
    }
  }
}

// ------------------------------------------------------------------ Stłuczony stoper
class CrackedSkin extends ArtSkin {
  CrackedSkin()
    : super(
        bezelName: 'sto_ramka',
        face: [hex('#FBFBFB'), hex('#E1E4E8')],
        dig: hex('#2B2D42'),
        box: const [-1.5, 1.5, -2.05, 1.45],
      );
  static const _ang = [2.3, .75, 3.9, 5.5, 1.6];
  static const _names = ['sto_rysa1', 'sto_rysa2', 'sto_rysa3'];
  List<(String, double, double)> cracks = [
    ('sto_rysa1', _ang[0], -9),
    ('sto_rysa2', _ang[1], -9),
  ];
  List<(String, double, double)> old = const [];
  List<(double, double, String, double)> shards = const [];
  String? ev;
  double evAt = -9;
  (double, double)? drop;

  @override
  XForm? xf(double now) {
    if (ev != 'tick') return null;
    final t = now - evAt;
    return t < .4 ? XForm(dy: .02 * math.sin(t * 40) * math.exp(-t * 9)) : null;
  }

  @override
  void result(String kind, double now) {
    if (kind == 'exact') {
      ev = 'shatter';
      evAt = now;
      old = cracks;
      cracks = [];
      shards = [
        for (var i = 0; i < 14; i++)
          (
            i / 14 * math.pi * 2 + rng.nextDouble() * .3,
            .45 + rng.nextDouble() * .45,
            i.isOdd ? 'sto_okruch1' : 'sto_okruch2',
            (rng.nextDouble() - .5) * 8,
          ),
      ];
      noise(.25, .3, 4000);
      later(.8, click);
    } else if (kind == 'perfect') {
      ev = 'swap';
      evAt = now;
      old = cracks;
      cracks = [];
      later(.9, click);
    } else if (kind == 'great') {
      ev = 'glint';
      evAt = now;
      tone(3000, .06, 'sine', .03);
    } else if (kind == 'good') {
      ev = 'tick';
      evAt = now;
      click();
    } else {
      if (cracks.length < 5) {
        cracks = [
          ...cracks,
          (_names[cracks.length % 3], _ang[cracks.length], now),
        ];
      }
      drop = (now, _ang[math.max(0, cracks.length - 1)]);
      noise(.08, .3, 5000);
      tone(3200, .04, 'square', .03);
    }
  }

  void _glass(
    SkinFrame f,
    List<(String, double, double)> cr,
    double dx,
    double dy,
    double rot,
    double alpha,
    bool gold, [
    double sc = 1,
  ]) {
    final c = f.c, R = f.R, now = f.now;
    if (sc > 1.001) {
      final lift = (sc - 1) / .1;
      f.softDisc(
        f.at(dx + .07 * lift, dy + .1 * lift),
        R,
        R * .025,
        rgba(40, 30, 20, .22 * lift * alpha),
      );
    }
    c.save();
    c.translate(f.cx + dx * R, f.cy + dy * R);
    c.rotate(rot);
    c.scale(sc, sc);
    c.translate(-f.cx, -f.cy);
    c.clipPath(
      Path()..addOval(
        Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R * 1.03),
      ),
    );
    final ga = f.ga;
    f.ga = ga * alpha;
    f.part(
      'sto_szybka',
      0,
      0,
      2.0,
      alpha: gold ? .35 : .5,
      cf: gold
          ? Fx.of(Fx.chain(Fx.chain(Fx.sepia(1), Fx.saturate(2)), Fx.hue(-12)))
          : null,
    );
    final sh = f.idle ? cyc(now, 3.1, .5) : -1.0;
    for (var i = 0; i < cr.length; i++) {
      final (n, ang, at) = cr[i];
      final grow = at > 0 ? easeOutBack((now - at) / .12) : 1.0;
      final x = math.cos(ang) * .84, y = math.sin(ang) * .84;
      f.part(n, x, y, .38 * grow, rot: ang + 1.2, alpha: .85);
      if (sh >= 0 && i % 2 == (now / 3.1).floor() % 2) {
        f.part(
          n,
          x,
          y,
          .38,
          rot: ang + 1.2,
          alpha: .5 * math.sin(sh * math.pi),
          blend: BlendMode.plus,
        );
      }
    }
    f.ga = ga;
    c.restore();
  }

  @override
  void overFace(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    if (ev == 'swap' && t < 1.1) {
      final up = easeOut(t / .18), qo = easeIn((t - .18) / .32);
      if (qo < 1) {
        _glass(
          f,
          old,
          -qo * 2.4,
          -qo * .3,
          -qo * .35,
          1 - qo * .5,
          false,
          1 + .1 * up,
        );
      }
      if (t > .4) {
        final qi = easeOut((t - .4) / .32),
            down = t < .72 ? 0.0 : easeOutBack((t - .72) / .18, 2.2);
        _glass(
          f,
          const [],
          (1 - qi) * 2.4,
          0,
          (1 - qi) * .3,
          math.min(1, qi * 2),
          false,
          1.1 - .1 * down,
        );
      }
      return;
    }
    if (ev == 'shatter' && t < 1.5) {
      if (t > .3) {
        final qi = easeOut((t - .3) / .32),
            down = t < .62 ? 0.0 : easeOutBack((t - .62) / .18, 2.2);
        _glass(
          f,
          const [],
          (1 - qi) * 2.4,
          0,
          (1 - qi) * .3,
          math.min(1, qi * 2),
          t < 1.4,
          1.1 - .1 * down,
        );
      }
      return;
    }
    _glass(f, cracks, 0, 0, 0, 1, false);
    if (ev == 'glint' && t < .7) {
      final R = f.R, q = easeInOut(t / .7), p = q * 1.6 - .3;
      f.c.save();
      f.c.clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R)),
      );
      final rect = Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R);
      f.c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [
              Color(0x00FFFFFF),
              Color(0x8CFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: [clamp01(p - .1), clamp01(p), clamp01(p + .1)],
          ).createShader(rect),
      );
      f.c.restore();
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    if (ev == 'shatter' && t < .9) {
      for (final (ang, r0, n, spin) in shards) {
        final r = r0 + easeOut(t / .9) * 1.6;
        f.part(
          n,
          math.cos(ang) * r,
          math.sin(ang) * r + t * t * .6,
          .22,
          rot: spin * t,
          alpha: 1 - clamp01((t - .6) / .3),
        );
      }
    }
    final d = drop;
    if (d != null && now - d.$1 < 1) {
      final q = now - d.$1,
          x = math.cos(d.$2) * .9,
          y = math.sin(d.$2) * .9 + 1.4 * q * q;
      f.part(
        'sto_okruch1',
        x,
        y,
        .16,
        rot: q * 6,
        alpha: 1 - clamp01((q - .6) / .4),
      );
    }
  }
}

// ------------------------------------------------------------------ Herbata w pochmurny dzień
class TeaSkin extends ArtSkin {
  TeaSkin({super.bezelName = 'her_ramka'})
    : super(
        face: [hex('#A26A32'), hex('#5C3714')],
        dig: hex('#FFF6E8'),
        box: const [-1.75, 1.75, -1.85, 1.65],
      );
  String? ev;
  double evAt = -9, ct = 0, cloudX = 0, _last = -1;

  @override
  void result(String kind, double now) {
    evAt = now;
    ev = switch (kind) {
      'exact' => 'sun',
      'perfect' => 'peek',
      'great' => 'peekS',
      'good' => 'swirl',
      _ => 'rain',
    };
    if (kind == 'perfect' || kind == 'exact') {
      later(kind == 'exact' ? .3 : 0, () => tone(1320, .2, 'sine', .1));
    }
    if (ev == 'rain') tone(200, .15, 'sine', .08);
  }

  @override
  void overFace(SkinFrame f) {
    final t = ev != null ? f.now - evAt : 99.0, c = f.c, R = f.R;
    if (ev == 'peek' && t < 1.1) {
      final q = easeInOut((t - .25) / .7);
      if (q > 0 && q < 1) {
        c.drawArc(
          Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R * .82),
          -2.6 + q * 2.2,
          .4,
          false,
          f.stroke(rgba(255, 214, 110, .75), R * .06, cap: StrokeCap.round),
        );
      }
    }
    if (ev == 'sun') {
      for (var i = 0; i < 2; i++) {
        final q = (t - .45 - i * .35) / 1.3;
        if (q <= 0 || q >= 1) continue;
        c.drawCircle(
          Offset(f.cx, f.cy),
          R * (.12 + .85 * easeOut(q)),
          f.stroke(rgba(255, 205, 90, .8 * (1 - q)), R * .05 * (1 - q * .5)),
        );
      }
    }
    if (ev == 'rain') {
      for (var i = 0; i < 3; i++) {
        final q = (t - .55 - i * .18) / .6;
        if (q <= 0 || q >= 1) continue;
        final x = cloudX - .25 + i * .25;
        c.drawOval(
          Rect.fromCenter(
            center: f.at(x, -.82),
            width: R * (.03 + q * .12) * 2,
            height: R * (.012 + q * .05) * 2,
          ),
          f.stroke(rgba(255, 240, 220, .6 * (1 - q)), R * .015),
        );
      }
    }
  }

  @override
  void front(SkinFrame f) {
    steam(f);
    cloudX = math.sin(ct * .35) * .75;
    cloud(f, cloudX, ev, ev != null ? f.now - evAt : 99.0);
  }

  /// The steam over the cup; also moves the idle clock [ct].
  void steam(SkinFrame f) {
    final now = f.now, t = ev != null ? now - evAt : 99.0;
    final dt = _last < 0 ? 0.016 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    ct +=
        (f.idle ? dt : 0) +
        (ev == 'swirl' && t < .8 ? .05 * (1 - t / .8) * dt * 60 : 0);
    final steam = [(-.5, 0.0), (.45, 1.4)];
    for (var i = 0; i < 2; i++) {
      final (x, ph) = steam[i];
      final q = ((ct * .4 + ph / 2.8) % 1 + 1) % 1;
      f.part(
        i == 1 ? 'her_para2' : 'her_para1',
        x + math.sin(q * 6 + i) * .06,
        -.72 - q * .45,
        .46,
        rot: math.sin(q * 4) * .1,
        alpha: math.sin(q * math.pi) * .75,
      );
    }
  }

  /// The cloud at [cx] (R from [f]'s centre) and what [ev] does to it [t] s
  /// after; the big sun of 5.00 comes up at [sunX].
  void cloud(
    SkinFrame f,
    double cx,
    String? ev,
    double t, {
    double sunX = 0,
    double cy = -1.35,
  }) {
    if ((ev == 'peek' || ev == 'peekS') && t < 1.4) {
      final up =
          (t < .35
              ? easeOutBack(t / .35)
              : t > 1
              ? 1 - easeIn((t - 1) / .4)
              : 1) *
          (ev == 'peekS' ? .5 : 1);
      f.part(
        'her_slonce',
        cx + .15,
        cy - .05 - up * .32,
        .42,
        alpha: math.min(1, up * 1.5),
      );
    }
    if (ev == 'sun' && t < 3.2) {
      final up = easeOutBack(t / .5),
          out = t > 2.6 ? easeIn((t - 2.6) / .6) : 0.0;
      f.part(
        'her_slonce',
        sunX,
        cy - up * .2 + out * .3,
        .7 * up,
        alpha: 1 - out,
      );
      final sp = easeOut((t - .1) / .8), fade = 1 - clamp01((t - .2) / .7);
      final x = f.cx + cx * f.R;
      if (fade > 0) {
        for (final sd in [-1.0, 1.0]) {
          f.c.save();
          f.c.clipRect(
            sd < 0
                ? Rect.fromLTRB(
                    x - f.R * 20,
                    f.cy - f.R * 20,
                    x,
                    f.cy + f.R * 20,
                  )
                : Rect.fromLTRB(
                    x,
                    f.cy - f.R * 20,
                    x + f.R * 20,
                    f.cy + f.R * 20,
                  ),
          );
          f.part('her_chmurka', cx + sd * sp * .9, cy, .58, alpha: fade);
          f.c.restore();
        }
      }
      if (t > 2.5) {
        f.part(
          'her_chmurka',
          cx,
          cy,
          .58 * (.92 + .08 * easeOut((t - 2.5) / .7)),
          alpha: easeInOut((t - 2.5) / .7),
        );
      }
      return;
    }
    final rain = ev == 'rain' && t < 1.5;
    f.part(
      rain ? 'her_chmura_deszcz' : 'her_chmurka',
      cx,
      cy + (rain && t < .2 ? .02 * math.sin(t * 30) : 0),
      .58,
    );
    if (rain) {
      for (var i = 0; i < 3; i++) {
        final q = (t - .2 - i * .18) / .35;
        if (q <= 0 || q >= 1) continue;
        f.part(
          'her_kropla',
          cx - .25 + i * .25,
          cy + .25 + easeIn(q) * .3,
          .14,
          alpha: 1 - clamp01((q - .8) / .2),
        );
      }
    }
  }
}

// ------------------------------------------------------------------ Klepsydra Chronosa
class _Grain {
  _Grain(this.x, this.y) : px = x, py = y;
  double x, y, px, py;
  int c = 0;
}

/// The grains sorted into cells of one grain's width, rebuilt each pass in
/// flat lists (a map of lists cost a phone a frame when the pile was full).
/// Cells line up with whole multiples of the width, as the map's keys did,
/// so the grains meet in the same order; a grain off the grid counts in
/// the edge cell.
class _Cells {
  static const nx = 68, ny = 184, ox = 34, oy = 92;
  final start = Int32List(nx * ny + 1);
  Int32List cell = Int32List(0), order = Int32List(0);

  void build(List<_Grain> p, double D) {
    if (cell.length != p.length) {
      cell = Int32List(p.length);
      order = Int32List(p.length);
    }
    start.fillRange(0, start.length, 0);
    for (var i = 0; i < p.length; i++) {
      final q = p[i];
      final k = at((q.x / D).floor(), (q.y / D).floor());
      cell[i] = k;
      start[k + 1]++;
    }
    for (var k = 0; k < nx * ny; k++) {
      start[k + 1] += start[k];
    }
    final fill = Int32List.fromList(start);
    for (var i = 0; i < p.length; i++) {
      order[fill[cell[i]]++] = i;
    }
  }

  /// The cell of whole-width coordinates (i, j), clamped to the grid.
  static int at(int i, int j) =>
      (i + ox).clamp(0, nx - 1) * ny + (j + oy).clamp(0, ny - 1);
}

class HourglassSkin extends ArtSkin {
  HourglassSkin()
    : super(
        bezelName: 'kle_ramka',
        face: [hex('#FFF6E2'), hex('#EEDDB4')],
        dig: hex('#4A3006'),
      );
  static const _n = 460, _g = .018, _rate = 26.0, _grav = 14.0, _over = .028;
  static final _sand = [hex('#D9B36A'), hex('#C79A52'), hex('#E8CB8C')],
      _gold = [hex('#FFD34D'), hex('#F0B12C'), hex('#FFE58F')];
  String? ev;
  double evAt = -9, orient = 0, goldAt = -99, _last = -1, tokens = 0;
  int turns = 0;
  bool done = true;
  List<_Grain>? _pts;
  _Bulbs? _b;

  @override
  bool get backdrop => true;

  _Bulbs? _bulbs(SkinAssets a) {
    if (_b != null) return _b;
    final o = a.bulbs;
    if (o == null) return null;
    return _b = _Bulbs(o);
  }

  @override
  void result(String kind, double now) {
    if (turns > 0 && !done) {
      orient += turns * math.pi;
      done = true;
    }
    evAt = now;
    turns = 0;
    switch (kind) {
      case 'exact':
        ev = 'spin';
        turns = 3;
        done = false;
        goldAt = now;
        later(.3, () => tone(1320, .2, 'sine', .1));
      case 'perfect':
        ev = 'flip';
        turns = 1;
        done = false;
        tone(1320, .2, 'sine', .1);
      case 'great':
        ev = 'rock';
      case 'good':
        ev = 'twitch';
      default:
        ev = 'tilt';
        tone(200, .15, 'sine', .08);
    }
  }

  double rot(double now) {
    if (turns == 0 || done) return orient;
    final t = now - evAt, T = turns * math.pi;
    double r;
    if (ev == 'flip') {
      if (t < .12) {
        r = -.08 * easeOut(t / .12);
      } else if (t < .62) {
        r = -.08 + (T + .08 + _over) * easeInOut((t - .12) / .5);
      } else if (t < .92) {
        r = T + _over * (1 - easeInOut((t - .62) / .3));
      } else {
        orient += T;
        done = true;
        return orient;
      }
    } else {
      if (t < .15) {
        r = -.1 * easeOut(t / .15);
      } else if (t < 1.75) {
        r = -.1 + (T + .1 + _over) * easeInOut((t - .15) / 1.6);
      } else if (t < 2.1) {
        r = T + _over * (1 - easeInOut((t - 1.75) / .35));
      } else {
        orient += T;
        done = true;
        return orient;
      }
    }
    return orient + r;
  }

  @override
  XForm? xf(double now) {
    if (ev == null) return null;
    final t = now - evAt;
    if (ev == 'rock') {
      return t < 1.6
          ? XForm(rot: .075 * math.sin(t * 7) * math.exp(-t * 2.2))
          : null;
    }
    if (ev == 'twitch') {
      return t < .5
          ? XForm(rot: .02 * math.sin(t * 24) * math.exp(-t * 7))
          : null;
    }
    if (ev != 'tilt') return null;
    if (t < .2) return XForm(rot: .3 * easeOut(t / .2));
    return t < 1.6 ? XForm(rot: .3 * wobble(t - .2, 6, 2.8)) : null;
  }

  List<_Grain> _init(_Bulbs o) {
    const g = _g;
    final out = <_Grain>[];
    final nTop = (_n * .4).round();
    void fill(int n, double yStart) {
      var row = 0;
      for (
        var y = yStart;
        out.length < n && y.abs() < 3.1;
        y -= g * 1.75, row++
      ) {
        for (
          var x = -1 + (row % 2) * g;
          x < 1 && out.length < n;
          x += g * 2.02
        ) {
          if (o.dist(x, y) > g) out.add(_Grain(x, y));
        }
      }
    }

    fill(nTop, o.wylotA - g);
    fill(_n, 2.9);
    for (var i = 0; i < out.length; i++) {
      out[i].c = i % 3;
    }
    return out;
  }

  /// Which way sand fell through the neck lately (1 down, -1 up) and for
  /// how much longer it shows as a stream (the pair version's open neck).
  int flowDir = 0;
  double flowLeft = 0;

  final _cells = _Cells();

  /// Steps in a row in which no grain moved (the sand has settled), and the
  /// pull it settled under: the sand sleeps until the pull changes.
  int _still = 0;
  double _sgx = 0, _sgy = 0, _scf = 0;
  bool _moved = false;

  /// [dt] of physics in steps of 1/120 s, at most 3 a frame: a slow frame
  /// slows the sand down instead of making the next frame slower still.
  /// Settled sand under the same pull is not stepped at all.
  void _simulate(_Bulbs o, double gx, double gy, double dt, [double cf = 0]) {
    if (_still >= _sleepAfter) {
      if ((gx - _sgx).abs() + (gy - _sgy).abs() + (cf - _scf).abs() < 1e-3) {
        return;
      }
      _still = 0;
    }
    final n = math.max(1, (dt * 120).round()), h = dt / n;
    for (var i = 0; i < math.min(n, 3); i++) {
      _step(o, gx, gy, h, cf);
      if (_moved || (gx - _sgx).abs() + (gy - _sgy).abs() > 1e-3) {
        _still = 0;
      } else if (++_still == _sleepAfter) {
        for (final q in _pts!) {
          q.px = q.x;
          q.py = q.y;
        }
      }
      _sgx = gx;
      _sgy = gy;
      _scf = cf;
    }
  }

  static const _sleepAfter = 60, _restMove = 4e-4;

  final _xy = [Float32List(0), Float32List(0), Float32List(0)];

  /// The grains as round points, one draw per colour (cheaper than a path
  /// of hundreds of ovals, here and again in the screen's backdrop).
  void _grains(Canvas c, double R, double rr, Paint Function(int) paint) {
    final p = _pts!, cnt = [0, 0, 0];
    for (final q in p) {
      cnt[q.c]++;
    }
    for (var k = 0; k < 3; k++) {
      if (_xy[k].length != cnt[k] * 2) _xy[k] = Float32List(cnt[k] * 2);
      cnt[k] = 0;
    }
    for (final q in p) {
      final xy = _xy[q.c], i = cnt[q.c]++ * 2;
      xy[i] = q.x * R;
      xy[i + 1] = q.y * R;
    }
    for (var k = 0; k < 3; k++) {
      c.drawRawPoints(
        ui.PointMode.points,
        _xy[k],
        paint(k)
          ..strokeWidth = rr * 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// One physics step; [cf] adds a pull away from the middle (a spin's
  /// centrifugal force, per R, in units of gravity).
  void _step(_Bulbs o, double gx, double gy, double dt, [double cf = 0]) {
    const g = _g, d2max = 4 * g * g, D = 2 * g;
    final p = _pts!, acc = _grav * dt * dt;
    _moved = false;
    for (final q in p) {
      final vx = (q.x - q.px) * .996, vy = (q.y - q.py) * .996;
      q.px = q.x;
      q.py = q.y;
      q.x += vx + (gx + q.x * cf) * acc;
      q.y += vy + (gy + q.y * cf) * acc;
    }
    final down = gy > .35
        ? 1
        : gy < -.35
        ? -1
        : 0;
    if (down != 0) {
      tokens = math.min(2, tokens + _rate * dt);
      final out = down > 0 ? o.wylotA : o.wylotB,
          inn = down > 0 ? o.wylotB : o.wylotA;
      for (final q in p) {
        if (tokens < 1) break;
        if (q.x.abs() < .09 && (q.y - out).abs() < .08 && q.y.sign == -down) {
          q.x = (rng.nextDouble() - .5) * g * .6;
          q.y = inn + down * g * 1.2;
          q.px = q.x;
          q.py = q.y - down * .012;
          tokens -= 1;
          flowDir = down;
          flowLeft = .25;
          _moved = true;
        }
      }
    }
    final cells = _cells, start = cells.start;
    for (var it = 0; it < 3; it++) {
      cells.build(p, D);
      final order = cells.order;
      for (final q in p) {
        final ci = ((q.x / D).floor() + _Cells.ox).clamp(0, _Cells.nx - 1),
            cj = ((q.y / D).floor() + _Cells.oy).clamp(0, _Cells.ny - 1);
        for (var di = -1; di <= 1; di++) {
          final i = ci + di;
          if (i < 0 || i >= _Cells.nx) continue;
          for (var dj = -1; dj <= 1; dj++) {
            final j = cj + dj;
            if (j < 0 || j >= _Cells.ny) continue;
            final k = i * _Cells.ny + j;
            for (var m = start[k], e = start[k + 1]; m < e; m++) {
              final r = p[order[m]];
              if (identical(r, q)) continue;
              final dx = r.x - q.x, dy = r.y - q.y, dd = dx * dx + dy * dy;
              if (dd >= d2max || dd < 1e-12) continue;
              final d = math.sqrt(dd),
                  push = (D - d) * .25,
                  nx = dx / d,
                  ny = dy / d;
              q.x -= nx * push;
              q.y -= ny * push;
              r.x += nx * push;
              r.y += ny * push;
            }
          }
        }
      }
      for (final q in p) {
        final w = o.dist(q.x, q.y);
        if (w < g) {
          final e = o.cell,
              gxd = o.dist(q.x + e, q.y) - o.dist(q.x - e, q.y),
              gyd = o.dist(q.x, q.y + e) - o.dist(q.x, q.y - e),
              l = math.sqrt(gxd * gxd + gyd * gyd);
          if (l > 1e-9) {
            q.x += gxd / l * (g - w);
            q.y += gyd / l * (g - w);
            q.px += (q.x - q.px) * .15;
            q.py += (q.y - q.py) * .15;
          } else {
            final cy = q.y < 0 ? -2.15 : 2.15;
            q.x *= .9;
            q.y += (cy - q.y) * .1;
            q.px = q.x;
            q.py = q.y;
          }
        }
      }
    }
    if (!_moved) {
      for (final q in p) {
        if ((q.x - q.px).abs() + (q.y - q.py).abs() > _restMove) {
          _moved = true;
          break;
        }
      }
    }
  }

  @override
  void back(SkinFrame f) {
    final o = _bulbs(f.assets);
    if (o == null) return;
    final now = f.now;
    _pts ??= _init(o);
    final r = rot(now), x = reduce ? null : xf(now), th = r + (x?.rot ?? 0);
    final dtF = _last < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    if (!f.v.hid && !reduce && dtF > 0) {
      _simulate(o, math.sin(th), math.cos(th), dtF);
    }
    final gold = now - goldAt < 3.5, c = f.c, R = f.R, rr = _g * 1.6 * R;
    c.save();
    c.translate(f.cx, f.cy);
    c.rotate(r);
    _grains(c, R, rr, (k) => f.fill((gold ? _gold : _sand)[k]));
    c.restore();
    if (gold && !reduce && rng.nextDouble() < .35) {
      final p = _pts![rng.nextInt(_pts!.length)],
          cs = math.cos(r),
          sn = math.sin(r);
      parts.add(
        Part(
          'star',
          x: p.x * cs - p.y * sn,
          y: p.x * sn + p.y * cs,
          vy: -.25,
          life: .6,
          s: .03,
          color: hex('#FFE27A'),
        ),
      );
    }
  }

  @override
  void bezel(SkinFrame f) {
    final r = rot(f.now);
    f.c.save();
    f.c.translate(f.cx, f.cy);
    f.c.rotate(r);
    f.c.translate(-f.cx, -f.cy);
    f.drawBezel(bezelName);
    f.c.restore();
  }
}

/// Klepsydra on two clocks (owner, 2.12.2026): one hourglass in the middle,
/// whole and faint behind the screen as with one clock, its glass neck in
/// view; the two dials sit beside it in the winged rings cut from it. Every
/// hit spins it: the left dial pushes its side up, the right one its side
/// down, so both turn it the same way and a quick run of hits from both
/// sets it whirling, sand flung to the ends; the spin dies out like a
/// top's. A miss brakes it. Calm mode: it stays upright.
class HourglassPair extends HourglassSkin {
  /// The hourglass's turn and spin (rad, rad/s), kept by the right dial.
  double th = 0, w = 0;

  HourglassPair get _keeper =>
      side == 1 ? this : (mate as HourglassPair?) ?? this;

  @override
  bool get backdrop => false;

  @override
  bool get hasUnderlay => side == 1;

  @override
  double rot(double now) => _keeper.th;

  @override
  XForm? xf(double now) => null;

  @override
  void result(String kind, double now) {
    final k = _keeper;
    evAt = now;
    switch (kind) {
      case 'exact':
        k.w += 12;
        k.goldAt = now;
        later(.3, () => tone(1320, .2, 'sine', .1));
      case 'perfect':
        k.w += 6.5;
        tone(1320, .2, 'sine', .1);
      case 'great':
        k.w += 3.5;
      case 'good':
        k.w += 1.5;
      default:
        // A miss brakes the spin, or jerks a still glass the wrong way.
        k.w = k.w.abs() > 2.5 ? k.w * .35 : k.w - 2;
        tone(200, .15, 'sine', .08);
    }
  }

  void _spin(double dt) {
    if (reduce) {
      th = 0;
      w = 0;
      return;
    }
    // Slow: it settles upright or upside down; fast: only friction.
    final slow = w.abs() < 2.5;
    w += -6 * math.sin(2 * th) * dt;
    w *= math.exp(-(slow ? 1.6 : .45) * dt);
    w = w.clamp(-22.0, 22.0);
    th += w * dt;
    if (th.abs() > math.pi * 2) th %= math.pi * 2;
  }

  @override
  void back(SkinFrame f) {}

  @override
  void bezel(SkinFrame f) => f.drawBezel('kle_medalion_ramka');

  /// Clip that leaves out the ring and the wings round the old face.
  static Path _middle(SkinFrame g) {
    final c = Offset(g.cx, g.cy), R = g.R;
    return Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: c, radius: R * 1.37)),
      Path()
        ..addRect(Rect.fromCenter(center: c, width: R * 2.4, height: R * 3.96)),
    );
  }

  @override
  void underlay(SkinFrame f) {
    final o = _bulbs(f.assets);
    if (o == null) return;
    final g = f.moved(toMid), now = f.now, c = g.c, R = g.R;
    _pts ??= _init(o);
    final dt = _last < 0 ? 0.0 : math.min(.05, math.max(0.0, now - _last));
    _last = now;
    _spin(dt);
    if (!f.v.hid && !reduce && dt > 0) {
      final cf = math.min(w * w, 150) * .15 / HourglassSkin._grav;
      _simulate(o, math.sin(th), math.cos(th), dt, cf);
    }
    flowLeft = math.max(0, flowLeft - dt);
    c.save();
    c.translate(g.cx, g.cy);
    c.rotate(th);
    c.translate(-g.cx, -g.cy);
    // The hourglass without its face ring: the neck is open now.
    c.save();
    c.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()
          ..addRect(Rect.fromCircle(center: Offset(g.cx, g.cy), radius: R * 9)),
        _middle(g),
      ),
    );
    g.drawBezel(bezelName);
    c.restore();
    _neck(g);
    // sand
    final gold = now - goldAt < 3.5, rr = HourglassSkin._g * 1.6 * R;
    c.translate(g.cx, g.cy);
    _grains(
      c,
      R,
      rr,
      (k) => g.fill((gold ? HourglassSkin._gold : HourglassSkin._sand)[k]),
    );
    // The stream through the neck while sand falls.
    if (flowLeft > 0 && flowDir != 0) {
      final top = flowDir > 0 ? o.wylotA : o.wylotB,
          bot = flowDir > 0 ? o.wylotB : o.wylotA;
      final col = (gold ? HourglassSkin._gold : HourglassSkin._sand)[0];
      for (var i = 0; i < 18; i++) {
        final q = ((i / 18) + now * 2.2) % 1;
        final y = top + (bot - top) * q;
        c.drawCircle(
          Offset(math.sin(i * 7.1) * .02 * R, y * R),
          rr * .9,
          g.fill(col.withValues(alpha: math.min(1, flowLeft * 6))),
        );
      }
    }
    c.restore();
  }

  /// The open glass neck: from the bulbs' ends to a thin tube, a brass
  /// collar in the middle.
  void _neck(SkinFrame g) {
    final c = g.c, R = g.R;
    Offset p(double x, double y) => g.at(x, y);
    Path side(double s) => Path()
      ..moveTo(p(s * 1.05, -1.98).dx, p(s * 1.05, -1.98).dy)
      ..quadraticBezierTo(
        p(s * .2, -1.93).dx,
        p(s * .2, -1.93).dy,
        p(s * .09, -1.7).dx,
        p(s * .09, -1.7).dy,
      )
      ..lineTo(p(s * .09, 1.7).dx, p(s * .09, 1.7).dy)
      ..quadraticBezierTo(
        p(s * .2, 1.93).dx,
        p(s * .2, 1.93).dy,
        p(s * 1.05, 1.98).dx,
        p(s * 1.05, 1.98).dy,
      );
    final right = side(1);
    final fill = Path()
      ..moveTo(p(-1.05, -1.98).dx, p(-1.05, -1.98).dy)
      ..addPath(side(-1), Offset.zero)
      ..close();
    c.drawPath(
      Path.combine(
        PathOperation.union,
        fill,
        Path()..addRect(
          Rect.fromLTRB(
            p(-.09, -1.7).dx,
            p(0, -1.7).dy,
            p(.09, 1.7).dx,
            p(0, 1.7).dy,
          ),
        ),
      ),
      g.fill(rgba(225, 220, 245, .22)),
    );
    final ink = g.stroke(hex('#4A2E10'), R * .045, cap: StrokeCap.round);
    c.drawPath(side(-1), ink);
    c.drawPath(right, ink);
    c.drawLine(
      p(-.035, -1.6),
      p(-.035, 1.6),
      g.stroke(rgba(255, 255, 255, .45), R * .025, cap: StrokeCap.round),
    );
    final collar = Rect.fromCenter(
      center: p(0, 0),
      width: R * .36,
      height: R * .16,
    );
    final rr = RRect.fromRectAndRadius(collar, Radius.circular(R * .06));
    c.drawRRect(rr, g.fill(hex('#C8963E')));
    c.drawRRect(rr, g.stroke(hex('#4A2E10'), R * .035));
    c.drawLine(
      p(-.13, -.03),
      p(.13, -.03),
      g.stroke(hex('#F2D58A'), R * .025, cap: StrokeCap.round),
    );
  }
}

/// The hourglass bulbs: a distance map (in R) from tools/art/klepsydra_banki.py.
class _Bulbs {
  _Bulbs(Map<String, Object?> o)
    : cell = (o['cell']! as num).toDouble(),
      x0 = (o['x0']! as num).toDouble(),
      y0 = (o['y0']! as num).toDouble(),
      nx = (o['nx']! as num).toInt(),
      ny = (o['ny']! as num).toInt(),
      wylotA = ((o['wylotA']! as List)[1] as num).toDouble(),
      wylotB = ((o['wylotB']! as List)[1] as num).toDouble(),
      d = (o['d']! as String).codeUnits
          .map((ch) => ch - 48)
          .toList(growable: false);
  final double cell, x0, y0, wylotA, wylotB;
  final int nx, ny;
  final List<int> d;

  double dist(double x, double y) {
    final fx = (x - x0) / cell - .5,
        fy = (y - y0) / cell - .5,
        ix = fx.floor(),
        iy = fy.floor();
    if (ix < 0 || iy < 0 || ix >= nx - 1 || iy >= ny - 1) return -1;
    final tx = fx - ix, ty = fy - iy, k = iy * nx + ix;
    final v =
        (d[k] * (1 - tx) + d[k + 1] * tx) * (1 - ty) +
        (d[k + nx] * (1 - tx) + d[k + nx + 1] * tx) * ty;
    return v * .5 * cell - .5 * cell;
  }
}

// ------------------------------------------------------------------ Kalendarz dworcowy
class CalendarSkin extends ArtSkin {
  CalendarSkin({super.bezelName = 'kalc_ramka'})
    : super(face: [hex('#FFFDF8'), hex('#F1E9DA')], dig: hex('#2B2D42'));
  static const _months = [
    'STY',
    'LUT',
    'MAR',
    'KWI',
    'MAJ',
    'CZE',
    'LIP',
    'SIE',
    'WRZ',
    'PAŹ',
    'LIS',
    'GRU',
  ];
  static const _monthsEn = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
  static const _bracketY = -2.6, _fd = .1;
  bool english = false;
  String? ev;
  double evAt = -9;
  int? day;
  List<List<_Flip>> _planned = [[], [], []];
  final Set<String> ticks = {};
  List<(double, double)> fl = const [
    (-1.061, -.646),
    (-.523, -.108),
    (.04, 1.065),
  ];
  double ft = -1.963, fh = -1.6245, fb = -1.28;
  final Map<String, TextPainter> _text = {};

  List<String> get _m => english ? _monthsEn : _months;
  String _flipText(int i, DateTime d) => i == 0
      ? '${d.day ~/ 10}'
      : i == 1
      ? '${d.day % 10}'
      : _m[d.month - 1];
  String _rand(int i) => i < 2 ? '${rng.nextInt(10)}' : _m[rng.nextInt(12)];

  void _plan(double now, String kind) {
    final d = DateTime.now();
    _planned = [[], [], []];
    for (var i = 0; i < 3; i++) {
      final cur = _flipText(i, d);
      if (kind == 'perfect') {
        var prev = cur, t = now + i * .06;
        for (var k = 0; k < 4; k++) {
          final to = k == 3 ? cur : _rand(i);
          _planned[i].add(_Flip(t, prev, to));
          prev = to;
          t += _fd;
        }
      } else if (kind == 'exact') {
        var prev = cur, t = now + i * .05;
        for (var k = 0; k < 7; k++) {
          final to = k == 6 ? '★' : _rand(i);
          _planned[i].add(_Flip(t, prev, to));
          prev = to;
          t += _fd * (k > 3 ? 1.5 : 1);
        }
        _planned[i].add(_Flip(now + 2.1 + i * .08, '★', cur));
      } else if (kind == 'great' && i == 1) {
        final nx = '${(int.parse(cur) + 1) % 10}';
        _planned[i]
          ..add(_Flip(now, cur, nx))
          ..add(_Flip(now + .45, nx, cur));
      } else if (kind == 'good' && i == 1) {
        _planned[i].add(_Flip(now, cur, cur, stuck: true, short: true));
      } else if (kind == 'miss' && i == 2) {
        _planned[i].add(_Flip(now + .05, cur, cur, stuck: true));
      } else if (kind == 'day') {
        _planned[i].add(_Flip(now + i * .08, cur, cur));
      }
    }
    ticks.clear();
  }

  void _ding([double f = 1760, double v = .06]) {
    tone(f, .9, 'sine', v);
    tone(f * 1.5, .5, 'sine', v * .4);
    tone(f * 2.76, .25, 'sine', v * .25);
  }

  @override
  void result(String kind, double now) {
    evAt = now;
    ev = switch (kind) {
      'exact' => 'tear',
      'perfect' => 'swing',
      'great' => 'flutterS',
      'good' => 'liftS',
      _ => 'fold',
    };
    _plan(now, kind == 'early' ? 'miss' : kind);
    if (kind == 'exact') {
      for (final d in [.25, .65, 1.05]) {
        later(d, _ding);
      }
    } else if (kind == 'perfect') {
      later(.3, () => _ding(1760, .045));
    } else if (kind == 'great') {
      later(.1, () => _ding(2093, .03));
    }
  }

  @override
  XForm? xf(double now) {
    if (ev != 'fold') return null;
    final t = now - evAt;
    if (t > 2) return null;
    final th = .07 * wobble(t, 5.5, 1.8) * math.min(1, t * 10);
    return XForm(
      rot: th,
      dx: _bracketY * math.sin(th),
      dy: _bracketY * (1 - math.cos(th)),
    );
  }

  TextPainter _tp(String s, double size) =>
      _text.putIfAbsent('$s@${size.round()}', () {
        if (_text.length > 80) _text.clear();
        return TextPainter(
          text: TextSpan(
            text: s,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: size.roundToDouble(),
              color: const Color(0xFF2B2D42),
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
      });

  void _flap(SkinFrame f, int i, String from, String to, double q) {
    final (x0, x1) = fl[i];
    final wide = i == 2,
        c = f.c,
        R = f.R,
        x = f.cx + x0 * R,
        wd = (x1 - x0) * R;
    final yT = f.cy + ft * R, yH = f.cy + fh * R, yB = f.cy + fb * R;
    void half(String txt, bool top, double sy) {
      if (sy <= .01) return;
      final gold = txt == '★';
      final img = f.img(
        'kalb_${top ? 'gora' : 'dol'}${gold
            ? '_zlota'
            : wide
            ? '_szeroka'
            : ''}',
      );
      final y0 = top ? yT : yH, h = top ? yH - yT : yB - yH;
      c.save();
      c.translate(0, yH);
      c.scale(1, sy);
      c.translate(0, -yH);
      if (img != null) {
        f.image(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          Rect.fromLTWH(x, y0, wd, h),
        );
      }
      if (!gold) {
        c.save();
        c.clipRect(Rect.fromLTWH(x, y0, wd, h));
        final tp = _tp(txt, (wide ? .3 : .42) * R);
        tp.paint(
          c,
          Offset(x + wd / 2 - tp.width / 2, yH + R * .02 - tp.height / 2),
        );
        c.restore();
      }
      if (sy < 1) {
        c.drawRect(
          Rect.fromLTWH(x, y0, wd, h),
          f.fill(rgba(0, 0, 0, (1 - sy) * .45)),
        );
      }
      c.restore();
    }

    void shade(bool top, double amt) {
      if (amt <= 0) return;
      final y0 = top ? yT : yH, h = top ? yH - yT : yB - yH;
      final rect = Rect.fromLTWH(x, y0, wd, h);
      c.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, yH),
            Offset(0, top ? yT : yB),
            [rgba(20, 15, 10, .35 * amt), rgba(20, 15, 10, 0)],
            [0, math.min(1, .2 + amt * .8)],
          ),
      );
    }

    c.save();
    c.clipRect(Rect.fromLTWH(x - 2, yT - 2, wd + 4, yB - yT + 4));
    if (q >= 1) {
      half(to, true, 1);
      half(to, false, 1);
    } else {
      half(to, true, 1);
      half(from, false, 1);
      if (q < .5) {
        final sy = 1 - q / .5;
        shade(false, 1 - sy);
        half(from, true, sy);
      } else {
        final sy = (q - .5) / .5;
        shade(false, (1 - sy) * .8);
        half(to, false, sy);
      }
    }
    c.drawRect(
      Rect.fromLTWH(x, yT, wd, yH - yT),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, yT),
          Offset(0, yH),
          [rgba(255, 255, 255, .12), rgba(0, 0, 0, 0), rgba(0, 0, 0, .18)],
          [0, .75, 1],
        ),
    );
    c.drawRect(
      Rect.fromLTWH(x, yH, wd, yB - yH),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, yH),
          Offset(0, yB),
          [rgba(0, 0, 0, .22), rgba(0, 0, 0, 0), rgba(0, 0, 0, .1)],
          [0, .3, 1],
        ),
    );
    c.drawRect(
      Rect.fromLTWH(x, yH - R * .008, wd, R * .016),
      f.fill(rgba(25, 20, 15, .85)),
    );
    c.restore();
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, d = DateTime.now();
    day ??= d.day;
    if (day != d.day) {
      day = d.day;
      ev = 'tear';
      evAt = now;
      _plan(now, 'day');
    }
    final m = f.meta(bezelName);
    if (m != null && m['okna'] != null) {
      final ok = (m['okna']! as List).cast<List<Object?>>();
      fl = [
        for (final o in ok)
          ((o[0] as num).toDouble(), (o[1] as num).toDouble()),
      ];
      final k = (m['klapki']! as List).cast<num>();
      ft = k[0].toDouble();
      fh = k[1].toDouble();
      fb = k[2].toDouble();
    }
    for (var i = 0; i < 3; i++) {
      final cur = _flipText(i, d), p = _planned[i];
      var from = cur, to = cur, q = 1.0;
      for (var k = 0; k < p.length; k++) {
        final fp = p[k];
        if (now < fp.at) break;
        from = fp.from;
        to = fp.to;
        final dur = fp.short
            ? .4
            : fp.stuck
            ? 1.25
            : _fd;
        q = clamp01((now - fp.at) / dur);
        final tt = now - fp.at;
        if (fp.short) {
          q = tt < .4 ? .1 * math.sin(tt * 30).abs() * math.exp(-tt * 6) : 1;
        } else if (fp.stuck) {
          q = tt < .06
              ? tt / .06 * .3
              : tt < 1.05
              ? .3 + .03 * math.sin(tt * 70) * math.exp(-tt * 1.5)
              : tt < 1.2
              ? .3 + .7 * easeIn((tt - 1.05) / .15)
              : 1;
        }
        if (ticks.add('$i:$k')) {
          tone(900 + rng.nextInt(5) * 100.0, .018, 'square', .035);
        }
      }
      if (q >= 1 && i == 1 && f.idle) {
        final z = cyc(now, 7.3, .25, 1);
        if (z >= 0) {
          _flap(f, i, cur, cur, .06 * math.sin(z * math.pi));
          continue;
        }
      }
      _flap(f, i, from, to, q);
    }
  }
}

/// Kalendarz dworcowy on two clocks: one station board on a bracket
/// (kalc_para_ramka, owner 5.12.2026), the date flaps on top in the middle
/// and both faces in the board; either dial's result flips the date.
class CalendarPair extends CalendarSkin {
  CalendarPair() : super(bezelName: 'kalc_para_ramka');
  CalendarPair get _keeper =>
      side == 1 ? this : (mate as CalendarPair?) ?? this;

  void _shared(String kind, double now) => super.result(kind, now);

  @override
  void result(String kind, double now) {
    final k = _keeper;
    identical(k, this) ? super.result(kind, now) : k._shared(kind, now);
  }

  @override
  XForm? xf(double now) => null;

  @override
  void bezel(SkinFrame f) => drawHalf(f, bezelName);

  /// The flaps are measured from the board's middle (partia11_eksport.py).
  @override
  void front(SkinFrame f) {
    if (side == 1) super.front(f.moved(toPic));
  }
}

class _Flip {
  _Flip(this.at, this.from, this.to, {this.stuck = false, this.short = false});
  final double at;
  final String from, to;
  final bool stuck, short;
}
