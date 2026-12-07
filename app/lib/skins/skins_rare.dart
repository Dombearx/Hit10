import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'art_skin.dart';

// Rare skins (docs/19 §5): a painted bezel and one small moving detail.
// Spec: tools/grafika/plansza.html (porcelana, mosiadz, pozytywka, oltarz, bukiet).

// ------------------------------------------------------------------ Porcelana
class PorcelainSkin extends ArtSkin {
  PorcelainSkin()
    : super(
        bezelName: 'porcelana_ramka',
        face: [hex('#FFFFFF'), hex('#E6EEFB')],
        dig: hex('#1E3F7A'),
      );

  _Crack? _crack;
  _Kintsugi? _kintsugi;

  // the digits and the result line: a crack never enters them
  static bool _noCrack(double x, double y) =>
      (x.abs() < .74 && y.abs() < .36) ||
      (x.abs() < .5 && y > .28 && y < .58) ||
      x * x + y * y < .3;

  @override
  void roundStart(double now) => _crack = null;

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    _crack = null;
    if (exact) {
      _kintsugi = _makeKintsugi(now);
      later(.3, () {
        tone(2093, .5, 'sine', .12);
        tone(3136, .35, 'sine', .06);
      });
    } else if (top) {
      burst('star', 14, '#2E5FB0');
      tone(2093, .5, 'sine', .12);
      tone(3136, .35, 'sine', .06);
    }
    if (bad) {
      _crack = _makeCrack(now);
      tone(4200, .08, 'square', .03);
    }
    if (kind == 'great') {
      burst('star', 6, '#2E5FB0');
      tone(2093, .3, 'sine', .06);
    }
    if (kind == 'good') tone(2637, .12, 'sine', .035);
  }

  _Kintsugi _makeKintsugi(double now) {
    final veins = <(List<Offset>, double)>[];
    for (var i = 0; i < 7; i++) {
      var a = (i / 7) * math.pi * 2 + rng.nextDouble() * .5, r = 1.03;
      final pts = [Offset(math.cos(a) * r, math.sin(a) * r)];
      while (r < 1.24) {
        r += .04 + rng.nextDouble() * .03;
        a += (rng.nextDouble() - .5) * .12;
        pts.add(Offset(math.cos(a) * r, math.sin(a) * r));
      }
      veins.add((pts, i * .07));
    }
    return _Kintsugi(now, veins);
  }

  _Crack _makeCrack(double now) {
    double a0;
    var tries = 0;
    do {
      a0 = rng.nextDouble() * math.pi * 2;
    } while (math.sin(a0).abs() < .45 && ++tries < 20);
    final main = [Offset(math.cos(a0) * 1.01, math.sin(a0) * 1.01)];
    var x = main[0].dx, y = main[0].dy, dir = a0 + math.pi;
    for (var i = 0; i < 12; i++) {
      dir += (rng.nextDouble() - .5) * .9;
      final step = .06 + rng.nextDouble() * .05,
          nx = x + math.cos(dir) * step,
          ny = y + math.sin(dir) * step;
      if (_noCrack(nx, ny)) break;
      x = nx;
      y = ny;
      main.add(Offset(x, y));
      dir += ((a0 + math.pi) - dir) * .35;
    }
    final branches = <(double, List<Offset>)>[];
    for (var b = 0; b < 3 && main.length > 2; b++) {
      final k = 1 + rng.nextInt(main.length - 2);
      var d =
          math.atan2(main[k].dy - main[k - 1].dy, main[k].dx - main[k - 1].dx) +
          (rng.nextBool() ? -1 : 1) * (.6 + rng.nextDouble() * .5);
      final br = [main[k]];
      var px = main[k].dx, py = main[k].dy;
      final steps = 2 + rng.nextInt(2);
      for (var i = 0; i < steps; i++) {
        d += (rng.nextDouble() - .5) * .7;
        final nx = px + math.cos(d) * (.04 + rng.nextDouble() * .04),
            ny = py + math.sin(d) * (.04 + rng.nextDouble() * .04);
        if (_noCrack(nx, ny) || nx * nx + ny * ny > 1.02) break;
        px = nx;
        py = ny;
        br.add(Offset(px, py));
      }
      if (br.length > 1) branches.add((k / main.length, br));
    }
    return _Crack(now, main, branches, a0);
  }

  @override
  void overFace(SkinFrame f) {
    final cr = _crack;
    if (cr == null) return;
    final c = f.c,
        R = f.R,
        p = reduce ? 1.0 : math.min(1.0, (f.now - cr.at) / .28);
    void line(List<Offset> pts, double frac, double w) {
      if (frac <= 0) return;
      final n = math.max(1, ((pts.length - 1) * frac).ceil());
      for (final (col, lw, off) in [
        (rgba(255, 255, 255, .9), w * .7, w * .5),
        (rgba(28, 44, 92, .85), w, 0.0),
      ]) {
        final path = Path();
        for (var i = 0; i <= n && i < pts.length; i++) {
          final q = f.at(pts[i].dx, pts[i].dy).translate(off, off);
          i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
        }
        c.drawPath(path, f.stroke(col, lw, cap: StrokeCap.round));
      }
    }

    c.save();
    c.clipPath(
      Path()..addOval(
        Rect.fromCircle(center: Offset(f.cx, f.cy), radius: R * 1.02),
      ),
    );
    final a = cr.a0,
        ex = f.cx + math.cos(a) * R,
        ey = f.cy + math.sin(a) * R,
        t = a + math.pi / 2;
    final chip = Path()
      ..moveTo(ex + math.cos(t) * R * .07, ey + math.sin(t) * R * .07)
      ..lineTo(
        ex - math.cos(a) * R * .08 + math.cos(t) * R * .01,
        ey - math.sin(a) * R * .08 + math.sin(t) * R * .01,
      )
      ..lineTo(ex - math.cos(t) * R * .05, ey - math.sin(t) * R * .05)
      ..close();
    c.drawPath(chip, f.fill(rgba(255, 255, 255, .9)));
    c.drawPath(chip, f.stroke(rgba(28, 44, 92, .7), 1.5));
    line(cr.main, p, R * .022);
    for (final (at, pts) in cr.branches) {
      line(pts, math.max(0, (p - at) / (1 - at)), R * .013);
    }
    c.restore();
  }

  @override
  void bezel(SkinFrame f) {
    f.drawBezel(bezelName);
    final c = f.c, R = f.R, now = f.now;
    final k = _kintsugi;
    if (k != null && now - k.at < 3.2) {
      final e = now - k.at, fadeK = e > 2.4 ? 1 - (e - 2.4) / .8 : 1.0;
      for (final (pts, d) in k.veins) {
        final p = reduce ? 1.0 : clamp01((e - d) / .35);
        if (p == 0) continue;
        final n = math.max(1, ((pts.length - 1) * p).ceil());
        final path = Path();
        for (var i = 0; i <= n && i < pts.length; i++) {
          final q = f.at(pts[i].dx, pts[i].dy);
          i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
        }
        // The glow as wide faint strokes (no blur pass per frame).
        c.drawPath(
          path,
          f.stroke(hex('#FFD34D', .2 * fadeK), R * .11, cap: StrokeCap.round),
        );
        c.drawPath(
          path,
          f.stroke(hex('#FFD34D', .35 * fadeK), R * .07, cap: StrokeCap.round),
        );
        c.drawPath(
          path,
          f.stroke(hex('#8A5A00', fadeK), R * .03, cap: StrokeCap.round),
        );
        c.drawPath(
          path,
          f.stroke(hex('#FFD34D', fadeK), R * .018, cap: StrokeCap.round),
        );
      }
    }
    // shine sliding round the glaze every few seconds
    if (!reduce && !f.v.hid) {
      final p = (now % 4) / 1.2;
      if (p < 1) sweep(f, 1.02, 1.24, p, 1.4, rgba(255, 255, 255, .6));
    }
  }
}

/// A light band crossing the ring [r0]..[r1] R, position [p] 0..1.
void sweep(
  SkinFrame f,
  double r0,
  double r1,
  double p,
  double span,
  Color col, {
  bool atop = false,
}) {
  final c = f.c, R = f.R;
  c.save();
  f.clipRing(r0, r1);
  final x = f.cx - R * span + p * R * span * 2;
  final shader = LinearGradient(
    colors: [col.withValues(alpha: 0), col, col.withValues(alpha: 0)],
  ).createShader(Rect.fromLTRB(x - R * .2, 0, x + R * .2, 1));
  final paint = Paint()
    ..shader = shader
    ..blendMode = atop ? BlendMode.srcATop : BlendMode.srcOver;
  c.drawRect(
    Rect.fromLTRB(x - R * .2, f.cy - R * 2, x + R * .2, f.cy + R * 2),
    paint,
  );
  c.restore();
}

class _Crack {
  _Crack(this.at, this.main, this.branches, this.a0);
  final double at;
  final List<Offset> main;
  final List<(double, List<Offset>)> branches;
  final double a0;
}

class _Kintsugi {
  _Kintsugi(this.at, this.veins);
  final double at;
  final List<(List<Offset>, double)> veins;
}

// ------------------------------------------------------------------ Mosiądz
class BrassSkin extends ArtSkin {
  BrassSkin()
    : super(
        bezelName: 'mosiadz_ramka',
        face: [hex('#FFF8E6'), hex('#F1E2BC')],
        dig: hex('#4A3508'),
      );
  double matte = -9, flash = -9, polish = -9;

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (exact) {
      polish = now;
      later(.3, () => tone(1320, .2, 'sine', .1));
    } else if (top) {
      flash = now;
      burst('star', 10, '#E0B44A');
      tone(1320, .2, 'sine', .1);
    }
    if (bad) {
      matte = now;
      tone(200, .15, 'sine', .08);
    }
    if (kind == 'great') {
      flash = now;
      burst('star', 4, '#E0B44A');
    }
    if (kind == 'good') burst('star', 2, '#E0B44A');
  }

  @override
  void bezel(SkinFrame f) {
    final now = f.now, R = f.R;
    final mt = math.max(0.0, 1 - (now - matte) / 1.2),
        fl = math.max(0.0, 1 - (now - flash) / .5),
        po = math.max(0.0, 1 - (now - polish) / 1.4);
    ColorFilter? cf;
    if (mt > 0) {
      cf = Fx.of(
        Fx.chain(Fx.saturate(1 - .7 * mt), Fx.brightness(1 - .25 * mt)),
      );
    } else if (fl > 0 || po > 0) {
      cf = Fx.of(Fx.brightness(1 + .35 * math.max(fl, po)));
    }
    f.drawBezel(bezelName, cf: cf);
    final per = po > 0 ? .45 : 3.5,
        ph = ((reduce ? 0 : now) % per) / (per == 3.5 ? 1.1 : .45);
    if (!reduce && !f.v.hid && ph < 1) {
      sweep(f, 1.02, 1.42, ph, 1.5, rgba(255, 248, 220, .75));
    }
    if (po > 0 && !reduce) {
      for (var i = 0; i < 12; i++) {
        final k = 1 - ((1 - po) * 1.4 - i * .08).abs() / .12;
        if (k <= 0) continue;
        final a = -math.pi / 2 + i / 12 * math.pi * 2;
        final x = f.cx + math.cos(a) * R * 1.22,
            y = f.cy + math.sin(a) * R * 1.22;
        f.softDisc(Offset(x, y), R * .08, R * .04, hex('#FFD34D', .5 * k));
        f.star(x, y, R * .07, f.fill(hex('#FFE8A0', k)));
      }
    }
  }
}

// ------------------------------------------------------------------ Pozytywka
class MusicBoxSkin extends ArtSkin {
  MusicBoxSkin({super.bezelName = 'pozytywka_ramka'})
    : super(
        face: [hex('#FFF4F2'), hex('#F3D9D3')],
        dig: hex('#5A2440'),
        box: const [-1.45, 1.75, -1.6, 1.45],
      );
  double windAt = -9;
  int windN = 0;

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    final notes = exact
        ? 6
        : top
        ? 3
        : 0;
    for (var i = 0; i < notes; i++) {
      parts.add(
        Part(
          'note',
          n: ['poz_nuta1', 'poz_nuta2', 'poz_nuta3'][i % 3],
          age: -i * .16,
          life: 1.6,
          big: exact,
          i: i,
        ),
      );
    }
    if (top) {
      final fs = <double>[
        1047,
        1319,
        1568,
        1319,
        1760,
        2093,
      ].take(notes).toList();
      for (var i = 0; i < fs.length; i++) {
        later(i * .16 + (exact ? .3 : 0), () => tone(fs[i], .45, 'sine', .08));
      }
      windAt = now;
      windN = exact ? 4 : 2;
      tone(2400, .03, 'square', .04);
    }
    if (exact) burst('star', 12, '#E0B44A');
    if (bad) {
      parts.add(Part('sour', life: 1.4));
      tone(370, .5, 'sawtooth', .05, .94);
    }
    if (kind == 'great') {
      parts.add(Part('note', n: 'poz_nuta1', life: 1.4));
      tone(1319, .45, 'sine', .07);
      windAt = now;
      windN = 1;
    }
    if (kind == 'good') tone(2400, .03, 'square', .03);
  }

  @override
  void bezel(SkinFrame f) {
    f.drawBezel(bezelName);
    _drawKey(f);
  }

  // The key seen from above, along its shaft: a turn about the shaft is a
  // plain rotation about the hub (drawn in code, light fixed at top left).
  void _drawKey(SkinFrame f) {
    final g = f.meta('pozytywka_gniazdo');
    drawKey(
      f,
      (g?['x'] as num?)?.toDouble() ?? 1.18,
      (g?['y'] as num?)?.toDouble() ?? 0,
      windAt,
      windN,
    );
  }

  /// The key in its socket at ([gx], [gy]) R, wound [n] turns at [windAt].
  void drawKey(SkinFrame f, double gx, double gy, double windAt, int n) {
    final now = f.now, R = f.R, c = f.c;
    var turns = 0.0, settleAt = -9.0;
    if (!reduce) {
      final ws = now - windAt;
      if (ws < n * .2 + .25) {
        const tw = .2;
        turns = math.min(n.toDouble(), ws / tw);
        settleAt = windAt + n * tw;
      } else {
        const per = 2.6, tw = .32;
        final e = now % per;
        turns = math.min(1, e / tw);
        settleAt = now - e + tw;
      }
    }
    final whole = turns.floor(),
        frac = turns - whole,
        ease = 1 - math.pow(1 - frac, 3);
    final se = now - settleAt,
        settle = se > 0 && se < .25
            ? math.sin(se / .25 * math.pi) * math.exp(-se * 8) * .12
            : 0.0;
    final ang = (whole + ease) * math.pi + settle;
    final L = R * .36,
        t = R * .055,
        e = R * .085,
        ink = hex('#3B2410'),
        lw = math.max(1.5, R * .014);
    c.save();
    c.translate(f.cx + gx * R, f.cy + gy * R);
    c.save();
    c.translate(R * .012, R * .02);
    c.rotate(ang);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(-L, -t, L, t), Radius.circular(t)),
      f.fill(rgba(40, 20, 10, .28)),
    );
    c.restore();
    c.rotate(ang);
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(-L, -t, L, t),
          Radius.circular(t),
        ),
      );
    for (final sx in [-1, 1]) {
      body.addOval(
        Rect.fromCenter(
          center: Offset(sx * (L - e), 0),
          width: e * 2,
          height: e * 1.8,
        ),
      );
    }
    c.drawPath(body, f.fill(hex('#B07A3A')));
    final sgn = (.6 * math.sin(ang) - .8 * math.cos(ang)) > 0 ? 1 : -1;
    c.save();
    c.clipPath(body);
    c.drawRect(
      Rect.fromLTWH(
        -L - e,
        sgn > 0 ? -t * 2.2 : t * .25,
        2 * (L + e),
        t * 1.95,
      ),
      f.fill(rgba(255, 226, 160, .75)),
    );
    c.drawRect(
      Rect.fromLTWH(
        -L - e,
        sgn > 0 ? t * .35 : -t * 2.2,
        2 * (L + e),
        t * 1.85,
      ),
      f.fill(rgba(70, 40, 15, .35)),
    );
    c.restore();
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(-L, -t, L, t), Radius.circular(t)),
      f.stroke(ink, lw),
    );
    for (final sx in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(sx * (L - e), 0),
          width: e * 2,
          height: e * 1.8,
        ),
        f.stroke(ink, lw),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(sx * (L - e), 0),
          width: e * 1.1,
          height: t * .9,
        ),
        f.fill(rgba(40, 20, 10, .45)),
      );
    }
    c.rotate(-ang);
    final hub = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.27, -.27),
        radius: .9,
        colors: [hex('#FFE2A0'), hex('#C08A45'), hex('#7A4E22')],
        stops: const [0, .6, 1],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: R * .075));
    c.drawCircle(Offset.zero, R * .075, hub);
    c.drawCircle(Offset.zero, R * .075, f.stroke(ink, lw));
    c.restore();
  }
}

// ------------------------------------------------------------------ Ołtarz
class AltarSkin extends ArtSkin {
  AltarSkin()
    : super(
        bezelName: 'oltarz_ramka',
        face: [hex('#3A3F4A'), hex('#1E222B')],
        dig: hex('#F4EBD8'),
        box: const [-1.75, 1.75, -1.95, 1.65],
      );
  static const _cake = Offset(.834, .853);
  final List<int> candlesOut = [];
  final Map<int, double> relit = {};
  double flare = -9, summon = -9;
  static const _angles = [-math.pi / 2, 0.0, math.pi / 2, math.pi];

  @override
  void roundStart(double now) {
    final out = candlesOut.toList();
    for (var k = 0; k < out.length; k++) {
      final i = out[k];
      later(k * .18, () {
        candlesOut.remove(i);
        relit[i] = this.now;
      });
    }
  }

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (exact) {
      summon = now;
      for (var i = 0; i < 4; i++) {
        parts.add(Part('altsmoke', k: i, age: -i * .15, life: 1.6));
      }
    } else if (top) {
      flare = now;
    }
    if (top) tone(1320, .2, 'sine', .1);
    if (kind == 'great') flare = now;
    if (kind == 'good') {
      parts.add(Part('altsmoke', k: rng.nextInt(4), life: 1));
      tone(660, .15, 'sine', .03);
    }
    if (top && candlesOut.isNotEmpty) relit[candlesOut.removeAt(0)] = now;
    if (bad && candlesOut.length < 3) {
      final left = [0, 1, 2, 3].where((i) => !candlesOut.contains(i)).toList();
      candlesOut.add(left[rng.nextInt(left.length)]);
      noise(.3, .12, 600);
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R, C = f.cx, cy0 = f.cy, c = f.c;
    final fl = now - flare, su = now - summon;
    if (su < 2) {
      final k = su < .9 ? su / .9 : 1.0, fa = su > 1.5 ? (2 - su) / .5 : 1.0;
      final rect = Rect.fromCircle(center: Offset(C, cy0), radius: R * 1.2);
      c.drawArc(
        rect,
        -math.pi / 2,
        k * math.pi * 2,
        false,
        f.stroke(rgba(255, 255, 255, .2 * fa), R * .2),
      );
      c.drawArc(
        rect,
        -math.pi / 2,
        k * math.pi * 2,
        false,
        f.stroke(rgba(255, 255, 255, .33 * fa), R * .1),
      );
      c.drawArc(
        rect,
        -math.pi / 2,
        k * math.pi * 2,
        false,
        f.stroke(rgba(255, 255, 255, .9 * fa), R * .02),
      );
      if (su > .9 && !reduce) {
        for (var i = 0; i < 8; i++) {
          final a = i / 8 * math.pi * 2;
          f.drawImg(
            'olt_kreda',
            C + math.cos(a) * R * 1.2,
            cy0 + math.sin(a) * R * 1.2,
            R * .16,
            alpha: fa,
          );
        }
      }
      // the cake and the four brass saucers again, over the chalk line
      final i = f.img(bezelName), m = f.meta(bezelName);
      if (i != null && m != null) {
        c.save();
        final clip = Path()
          ..addOval(
            Rect.fromCircle(center: f.at(_cake.dx, _cake.dy), radius: R * .2),
          );
        for (final a in _angles) {
          clip.addOval(
            Rect.fromCircle(
              center: Offset(
                C + math.cos(a) * R * 1.33,
                cy0 + math.sin(a) * R * 1.33,
              ),
              radius: R * .19,
            ),
          );
        }
        c.clipPath(clip);
        f.drawBezel(bezelName);
        c.restore();
      }
    }
    for (var i = 0; i < 4; i++) {
      final a = _angles[i];
      final x = C + math.cos(a) * R * 1.33,
          y = cy0 + math.sin(a) * R * 1.33 + R * .02;
      if (candlesOut.contains(i)) {
        f.drawImg('olt_swieca_zgaszona', x, y, R * .46, anchorY: .92);
        continue;
      }
      final lit = now - (relit[i] ?? -9);
      if (lit < .5 && !reduce) {
        f.drawImg('olt_swieca_zgaszona', x, y, R * .46, anchorY: .92);
        final p = lit / .5,
            gs = p < .7 ? p / .7 * 1.25 : 1.25 - (p - .7) / .3 * .25;
        f.drawImg(
          'olt_plomien',
          x,
          y - R * .37,
          R * .22 * gs,
          anchorY: .9,
          glowColor: hex('#FFB347'),
          glow: R * .15 * gs,
        );
        if (lit < .15) {
          f.drawImg(
            'olt_kreda',
            x,
            y - R * .38,
            R * .2,
            rot: lit * 10,
            alpha: 1 - lit / .15,
          );
        }
        continue;
      }
      final fz = reduce
          ? 0.0
          : math.sin(now * 9 + i * 2) * .04 + (rng.nextDouble() - .5) * .03;
      f.drawImg(
        'olt_swieca',
        x,
        y,
        R * .46,
        rot: fz,
        anchorY: .92,
        glowColor: hex('#FFB347', .8),
        glow: R * (.12 + (reduce ? 0 : .04 * math.sin(now * 13 + i))),
      );
      final big = fl < .6 ? 1 - fl / .6 : 0.0,
          sq = su - i * .18,
          sb = sq > 0 && sq < .7 ? 1 - sq / .7 : 0.0;
      final k = math.max(big, sb);
      if (k > 0) {
        f.drawImg(
          'olt_plomien_duzy',
          x,
          y - R * .4,
          R * (.3 + .35 * k),
          alpha: k,
          anchorY: .95,
        );
      }
    }
    if (fl < .7) {
      for (final a in [-2.4, -.8, .7, 2.2]) {
        f.drawImg(
          'olt_kreda',
          C + math.cos(a) * R * 1.2,
          cy0 + math.sin(a) * R * 1.2,
          R * .3,
          alpha: 1 - fl / .7,
        );
      }
    }
  }
}

// ------------------------------------------------------------------ Bukiet
class BouquetSkin extends ArtSkin {
  BouquetSkin()
    : super(
        bezelName: 'bukiet_ramka',
        face: [hex('#FFF3F5'), hex('#F6D3DB')],
        dig: hex('#5A2440'),
        box: const [-1.75, 1.75, -1.75, 1.75],
      );
  static const _spots = [-2.3, -1.6, .55, 1.25, 1.9];
  List<(double, String, double, double)> grow = []; // angle, image, at, life
  int growI = -1;

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (exact) {
      grow = [
        for (var i = 0; i < _spots.length; i++)
          (
            _spots[i],
            i.isOdd ? 'buk_roza' : 'buk_stokrotka',
            now + i * .15,
            2.6,
          ),
      ];
      for (var i = 0; i < 16; i++) {
        parts.add(
          Part(
            'orbit',
            n: i.isOdd ? 'buk_platek_rozy' : 'buk_platek_stokrotki',
            a0: i / 16 * math.pi * 2,
            age: -i * .03,
            life: 2.4,
          ),
        );
      }
      later(.3, () => tone(1320, .2, 'sine', .1));
    } else if (top) {
      growI = (growI + 1) % _spots.length;
      grow = [(_spots[growI], 'buk_roza', now, 1.6)];
      tone(1320, .2, 'sine', .1);
    }
    if (bad) {
      parts.add(
        Part(
          'petal',
          n: rng.nextBool() ? 'buk_platek_rozy' : 'buk_platek_stokrotki',
          life: 2,
        ),
      );
      tone(200, .15, 'sine', .08);
    }
    if (kind == 'great') {
      growI = (growI + 1) % _spots.length;
      grow = [(_spots[growI], 'buk_stokrotka', now, 1.2)];
    }
    if (kind == 'good') {
      parts.add(
        Part(
          'orbit',
          n: 'buk_platek_stokrotki',
          a0: rng.nextDouble() * math.pi * 2,
          life: .9,
        ),
      );
    }
  }

  @override
  void bezel(SkinFrame f) {
    f.drawBezel(bezelName);
    // the ring runs under the ivy and shows faintly through it (docs/21)
    final t = f.v.t;
    if (!f.v.hid && t > 0) f.drawRing?.call(.42);
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R;
    for (final (a, n, at, life) in grow) {
      final e = now - at;
      if (e < 0 || e > life) continue;
      final pin = math.min(1.0, e / .35),
          pout = math.max(0.0, (e - (life - .4)) / .4);
      final sc = reduce
          ? 1 - pout
          : (pin < 1 ? pin + .18 * math.sin(pin * math.pi) : 1) * (1 - pout);
      f.drawImg(
        n,
        f.cx + math.cos(a) * R * 1.26,
        f.cy + math.sin(a) * R * 1.26,
        R * .3 * sc,
        rot: math.sin(now * 1.6 + a) * .06,
        alpha: 1 - pout * .3,
      );
    }
  }
}
