import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'art_skin.dart';
import 'skins_classic.dart';
import 'skins_rare.dart';

// Pair versions for two clocks (owner, 2.12.2026): one picture across both
// dials instead of two copies squeezed into the halves. Each dial has its own
// skin object (side 0 left, 1 right); the two see each other through
// [ArtSkin.mate]. Side 0 draws first, so the shared things in the middle are
// drawn by side 1, on top. Positions are in R from the middle between the two
// faces unless said otherwise (`f.moved(toMid)`).

// ------------------------------------------------------------------ Świnka
/// One fat piggy bank lying on its side, the two faces as portholes and a
/// coin slot above each. A hit drops a coin into that dial's slot; the eye
/// smiles at either; 5.00 makes the whole pig jump; a miss sneezes a coin.
class PiggyPair extends ArtSkin {
  PiggyPair()
    : super(
        bezelName: 'swi_para_ramka',
        face: [hex('#FFF6F6'), hex('#F7DADF')],
        dig: hex('#7A2E45'),
      );

  static const _eye = Offset(-2.95, -.42), _snout = Offset(-3.56, .05);

  /// Coin slots, one above each face (from the middle).
  static const _slots = [Offset(-1.02, -1.38), Offset(1.95, -1.4)];
  String? ev;
  double evAt = -9;
  final Set<String> sndDone = {};

  PiggyPair? get _mate => mate as PiggyPair?;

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

  /// The jump of 5.00, either dial's: both halves move together.
  double _jump(double now) {
    double one(PiggyPair? p) {
      if (p == null || p.ev != 'party') return 0;
      final q = now - p.evAt - 1.0;
      if (q < 0 || q > 1.1) return 0;
      if (q < .15) return .05 * easeOut(q / .15);
      if (q < .5) return -.35 * math.sin((q - .15) / .35 * math.pi);
      return .03 * math.max(0, wobble(q - .5, 16, 6));
    }

    return one(this) + one(_mate);
  }

  @override
  XForm? xf(double now) {
    final dy = _jump(now);
    return dy == 0 ? null : XForm(dy: dy);
  }

  @override
  void bezel(SkinFrame f) {
    f.c.save();
    clipHalf(f);
    f.moved(toMid).drawBezel(bezelName);
    f.c.restore();
  }

  @override
  void front(SkinFrame f) {
    final g = f.moved(toMid), now = f.now;
    if (side == 0) _eyeOf(g, now);
    final t = ev != null ? now - evAt : 99.0, slot = _slots[side];
    void coin(double t0, bool gold, bool stay) {
      final q = t - t0;
      if (q < 0) return;
      const fall = .35;
      final y0 = slot.dy - 1.3;
      final y = q < fall ? y0 + (slot.dy - y0) * easeIn(q / fall) : slot.dy;
      var sink = 0.0;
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
      g.c.save();
      g.c.clipRect(
        Rect.fromLTRB(
          g.cx - g.R * 20,
          g.cy - g.R * 20,
          g.cx + g.R * 20,
          g.cy + (slot.dy + .02) * g.R,
        ),
      );
      g.part(
        'swi_moneta',
        slot.dx,
        y + sink * .35,
        .36,
        rot: .33,
        sx: q < fall ? math.max(.2, math.cos(q * 16).abs()) : 1,
      );
      g.c.restore();
      if (gold && q > fall && q < fall + 1) {
        g.part(
          'zdz_blysk',
          slot.dx + .25,
          slot.dy - .25,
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
        g.part(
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
        final x = slot.dx + q * .9, y = slot.dy - 1.7 * q + 2.2 * q * q;
        g.part(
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

  /// The one eye reacts to both dials.
  void _eyeOf(SkinFrame g, double now) {
    String? eye;
    if (g.idle && cyc(now, 3.7, .16, .4) >= 0) eye = 'swi_oko_zamkniete';
    for (final p in [this, _mate]) {
      if (p == null || p.ev == null) continue;
      final t = now - p.evAt;
      if ((p.ev == 'coin' || p.ev == 'coinS') &&
          t > .35 &&
          t < (p.ev == 'coin' ? 1.3 : .9)) {
        eye = 'swi_oko_wesole';
      }
      if (p.ev == 'blink' && t < .16) eye = 'swi_oko_zamkniete';
      if (p.ev == 'party' && t > .3 && t < 2.6) eye = 'swi_oko_wesole';
      if (p.ev == 'sneeze' && t > .2 && t < .55) eye = 'swi_oko_zamkniete';
    }
    if (eye != null) g.part(eye, _eye.dx, _eye.dy + .02, .44);
  }
}

// ------------------------------------------------------------------ Ołtarz
/// One long altar slab with both faces in it. Each dial has three candles
/// (above, outside, inside); a miss blows one out, a top hit lights one
/// again. 5.00 draws a chalk circle round its face that glows for a while;
/// 5.00 on the other dial while it glows closes the chalk into ∞.
class AltarPair extends ArtSkin {
  AltarPair()
    : super(
        bezelName: 'olt_para_ramka',
        face: [hex('#3A3F4A'), hex('#1E222B')],
        dig: hex('#F4EBD8'),
      );

  /// Seconds a chalk circle keeps glowing, waiting for the other 5.00.
  static const glowFor = 10.0;
  static const _r = 1.29;

  /// The candles' angles round this face: above, outside, inside.
  List<double> get _angles => side == 0
      ? const [-math.pi / 2, math.pi, 0]
      : const [-math.pi / 2, 0, math.pi];

  /// Index into the smoke particles' four directions (up, right, down, left).
  int _smokeDir(int i) => switch (_angles[i]) {
    0.0 => 1,
    math.pi => 3,
    _ => 0,
  };

  final List<int> candlesOut = [];
  final Map<int, double> relit = {};
  double flare = -9, summon = -9, infAt = -9;

  AltarPair? get _mate => mate as AltarPair?;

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
      final m = _mate;
      // The other face's circle still glows: the two close into ∞.
      if (m != null && now - m.summon < glowFor && m.infAt < m.summon) {
        infAt = now;
        m.infAt = now;
      }
      summon = now;
      for (var i = 0; i < 3; i++) {
        parts.add(Part('altsmoke', k: _smokeDir(i), age: -i * .15, life: 1.6));
      }
    } else if (top) {
      flare = now;
    }
    if (top) tone(1320, .2, 'sine', .1);
    if (infAt == now) later(.5, () => tone(1760, .5, 'sine', .08));
    if (kind == 'great') flare = now;
    if (kind == 'good') {
      parts.add(Part('altsmoke', k: _smokeDir(rng.nextInt(3)), life: 1));
      tone(660, .15, 'sine', .03);
    }
    if (top && candlesOut.isNotEmpty) relit[candlesOut.removeAt(0)] = now;
    if (bad && candlesOut.length < 2) {
      final left = [0, 1, 2].where((i) => !candlesOut.contains(i)).toList();
      candlesOut.add(left[rng.nextInt(left.length)]);
      noise(.3, .12, 600);
    }
  }

  @override
  void bezel(SkinFrame f) {
    f.c.save();
    clipHalf(f);
    f.moved(toMid).drawBezel(bezelName);
    f.c.restore();
  }

  Paint _chalk(SkinFrame f, double a, double w, {bool glow = false}) {
    final p = f.stroke(rgba(255, 255, 255, a), f.R * w, cap: StrokeCap.round);
    if (glow) p.maskFilter = MaskFilter.blur(BlurStyle.normal, f.R * .05);
    return p;
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R, C = f.cx, cy0 = f.cy, c = f.c;
    final fl = now - flare, su = now - summon;
    final inf = now - infAt;
    // My chalk circle: drawn in .9 s, then glowing faintly while it waits
    // for the other dial's 5.00 (not when it already closed into ∞).
    if (su < glowFor && !(infAt >= summon && inf >= 0)) {
      final k = su < .9 ? su / .9 : 1.0;
      final wait = su > 2 ? .35 * (1 - (su - 2) / (glowFor - 2)) : 0.0;
      final fa = su < 2 ? 1.0 : wait / .35;
      final rect = Rect.fromCircle(center: Offset(C, cy0), radius: R * 1.2);
      final pulse = reduce ? 1.0 : .8 + .2 * math.sin(now * 4);
      c.drawArc(
        rect,
        -math.pi / 2,
        k * math.pi * 2,
        false,
        _chalk(f, (su < 2 ? .6 : wait * pulse) * fa, .06, glow: true),
      );
      c.drawArc(
        rect,
        -math.pi / 2,
        k * math.pi * 2,
        false,
        _chalk(f, su < 2 ? .9 : wait * 1.6 * pulse, .02),
      );
      if (su > .9 && su < 2 && !reduce) {
        for (var i = 0; i < 8; i++) {
          final a = i / 8 * math.pi * 2;
          f.drawImg(
            'olt_kreda',
            C + math.cos(a) * R * 1.2,
            cy0 + math.sin(a) * R * 1.2,
            R * .16,
            alpha: su > 1.5 ? (2 - su) / .5 : 1,
          );
        }
      }
    }
    for (var i = 0; i < 3; i++) {
      final a = _angles[i];
      final x = C + math.cos(a) * R * _r,
          y = cy0 + math.sin(a) * R * _r + R * .02;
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
        continue;
      }
      final fz = reduce
          ? 0.0
          : math.sin(now * 9 + i * 2 + side) * .04 +
                (rng.nextDouble() - .5) * .03;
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
          sb = sq > 0 && sq < .7 ? 1 - sq / .7 : 0.0,
          sq2 = inf - i * .12,
          ib = sq2 > 0 && sq2 < 1 ? 1 - sq2 : 0.0;
      final k = math.max(big, math.max(sb, ib));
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
    // ∞ round both faces, drawn once (by the right dial, on top).
    if (side == 1 && infAt > 0 && inf < 4) _infinity(f.moved(toMid), inf);
  }

  /// A figure eight (Gerono's lemniscate) through the middle, round both
  /// faces, drawn in 1.2 s, then glowing and fading.
  void _infinity(SkinFrame g, double t) {
    const a = 2.95, b = 3.0, n = 120;
    final k = reduce ? 1.0 : clamp01(t / 1.2);
    final fa = t < 2.5 ? 1.0 : 1 - (t - 2.5) / 1.5;
    final path = Path();
    for (var i = 0; i <= (n * k).round(); i++) {
      // Start at the left lobe's top, so the line runs left then right.
      final s = math.pi * .5 + i / n * math.pi * 2;
      final p = g.at(-a * math.sin(s), b * math.sin(s) * math.cos(s));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    g.c.drawPath(path, _chalk(g, .7 * fa, .08, glow: true));
    g.c.drawPath(path, _chalk(g, .95 * fa, .025));
    if (k >= 1 && t < 2.2 && !reduce) {
      for (var i = 0; i < 12; i++) {
        final s = i / 12 * math.pi * 2;
        final p = g.at(-a * math.sin(s), b * math.sin(s) * math.cos(s));
        g.drawImg(
          'olt_kreda',
          p.dx,
          p.dy,
          g.R * .2,
          rot: t * 3 + i,
          alpha: 1 - clamp01((t - 1.2) / 1),
        );
      }
    }
  }
}

// ------------------------------------------------------------------ Bomba
/// Two bombs under one Y fuse: the spark of each dial runs from the fork in
/// the middle down its own branch, at its own round's pace. The fuse curls
/// more with a bigger combo; the plain one changes between rounds. 5.00 on
/// both bombs one after the other: a big firework over the fork.
class BombPair extends BombSkin {
  /// Shared by the pair: the plain fuse (1, 4 or 5) of these rounds.
  int plain = 1;

  /// Where the fork is and how high the stem goes, from the middle.
  static const _fork = Offset(.075, -2.45), _stemTop = -2.8, _rope = .068;
  double _exactAt = -9;

  BombPair? get _mate => mate as BombPair?;

  @override
  void roundStart(double now) {
    super.roundStart(now);
    final m = _mate;
    if (m == null || !m.view.running) {
      plain = const [1, 4, 5][rng.nextInt(3)];
      m?.plain = plain;
    }
  }

  @override
  void result(String kind, double now) {
    super.result(kind, now);
    if (kind != 'exact') return;
    _exactAt = now;
    final m = _mate;
    if (m != null && now - m._exactAt < 4) {
      // Both: one big firework over the fork, from the right dial's side.
      final x = toMid + _fork.dx, y = _fork.dy - .4;
      for (var i = 0; i < 3; i++) {
        later(1.1 + i * .22, () {
          firework(x + (i - 1) * .5, y - i * .15);
          firework(x - (i - 1) * .3, y + .3);
        });
      }
    }
  }

  /// How much of this dial's branch has burnt (0..1).
  double _burn(double now) => view.running
      ? fuseBurn(view.t)
      : res && now - resAt < 1.5
      ? burnAt
      : 0.0;

  int _variant() {
    final m = math.max(view.mult, _mate?.view.mult ?? 1);
    return m >= 3.5
        ? 3
        : m >= 2
        ? 2
        : plain;
  }

  /// The fuse's three pieces in R from the middle: stem, left and right
  /// branch (each from the fork outwards), mapped from the painted Y.
  List<List<Offset>>? _paths(SkinFrame f, int v) {
    final d = f.assets.fuses?['bomba_y$v'] as Map<String, Object?>?;
    if (d == null) return null;
    List<Offset> pts(String k) => [
      for (final p in (d[k]! as List).cast<List<Object?>>())
        Offset((p[0]! as num).toDouble(), (p[1]! as num).toDouble()),
    ];
    final stem = pts('stem'), left = pts('left'), right = pts('right');
    final fork = stem.first;
    // Each branch is stretched so it ends on its bomb's cap; the stem keeps
    // the left branch's scale.
    List<Offset> fit(List<Offset> b, Offset to) {
      final e = b.last - fork, want = to - _fork;
      final sx = want.dx / e.dx, sy = want.dy / e.dy;
      return [
        for (final p in b)
          Offset(
            _fork.dx + (p.dx - fork.dx) * sx,
            _fork.dy + (p.dy - fork.dy) * sy,
          ),
      ];
    }

    final cap = sep, capY = -1.6;
    final l = fit(left, Offset(-cap + .075, capY)),
        r = fit(right, Offset(cap + .075, capY));
    final top = stem.last.dy - fork.dy;
    final s = [
      for (final p in stem)
        Offset(
          _fork.dx + (p.dx - fork.dx) * 3,
          _fork.dy + (p.dy - fork.dy) / top * (_stemTop - _fork.dy),
        ),
    ];
    return [s, l, r];
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, g = f.moved(toMid), R = f.R;
    final v = _variant();
    final paths = _paths(f, v);
    var tipX = f.cx, tipY = f.cy - R * 1.66;
    if (paths != null) {
      final burn = _burn(now);
      List<Offset> px(List<Offset> p) => [for (final q in p) g.at(q.dx, q.dy)];
      final mine = px(paths[1 + side]).reversed.toList();
      // The left dial draws the stem (under), the right one the fork's knot
      // or clamp (over both branches).
      // The stem burns first, as soon as either round has started.
      if (side == 0) {
        final both = math.max(burn, _mate?._burn(now) ?? 0);
        drawRope(
          g,
          px(paths[0]).reversed.toList(),
          _rope * R,
          1 - clamp01(both / .12),
        );
      }
      final tip = drawRope(g, mine, _rope * R, 1 - burn);
      tipX = tip.dx;
      tipY = tip.dy;
      final stemLeft = math.max(burn, _mate?._burn(now) ?? 0) < .12;
      if (side == 1 && (v == 4 || v == 5) && stemLeft) {
        final d = f.assets.fuses?['bomba_y$v'] as Map<String, Object?>?;
        final deco = (d?['deco'] as List?)?.cast<num>();
        final r0 = (d?['r'] as num?)?.toDouble() ?? .055;
        if (deco != null) {
          // The painted rope's radius sets the knot's size.
          final k = _rope / r0;
          g.part(
            'bomba_y${v}_ozdoba',
            _fork.dx + deco[0] * k,
            _fork.dy + deco[1] * k,
            deco[2] * k,
          );
        }
      }
    }
    tip = Offset((tipX - f.cx) / R, (tipY - f.cy) / R);
    for (final p in parts) {
      if (p.atTip) {
        p.x += tip.dx;
        p.y += tip.dy;
        p.atTip = false;
      }
    }
    if (view.running) {
      final fz = reduce
          ? 1.0
          : 1 + math.sin(now * 30 + side) * .12 + rng.nextDouble() * .1;
      final big = view.frenzy ? 1.6 : 1.0;
      final cf = view.golden
          ? Fx.of(
              Fx.chain(
                Fx.chain(Fx.hue(-15), Fx.saturate(1.6)),
                Fx.brightness(1.2),
              ),
            )
          : null;
      f.drawImg(
        'bomba_iskra',
        tipX,
        tipY,
        R * .32 * fz * big,
        glowColor: hex(view.golden ? '#FFD34D' : '#FF9A2E'),
        glow: R * (.25 + .08 * math.sin(now * 20)),
        cf: cf,
      );
    }
  }
}

/// A rope fuse along [P] (pixels) from its base, [keep] of it (0..1), in
/// the painted fuses' style (outline, rope, shade, shine, twist); returns
/// where it ends (the spark's place).
Offset drawRope(SkinFrame f, List<Offset> P, double r, double keep) {
  if (P.length < 2) return P.isEmpty ? Offset.zero : P.first;
  final L = [0.0];
  for (var i = 1; i < P.length; i++) {
    L.add(L[i - 1] + (P[i] - P[i - 1]).distance);
  }
  final end = L.last * clamp01(keep);
  if (end <= 0) return P[0];
  var n = 1;
  while (n < P.length - 1 && L[n] < end) {
    n++;
  }
  final fr = L[n] > L[n - 1]
      ? math.min(1.0, (end - L[n - 1]) / (L[n] - L[n - 1]))
      : 1.0;
  final Q = P.sublist(0, n)..add(P[n - 1] + (P[n] - P[n - 1]) * fr);
  final c = f.c, o = r * .32, per = r * 1.7;
  void seg(int j, double wd, Color col, [double dx = 0, double dy = 0]) =>
      c.drawLine(
        Q[j - 1].translate(dx, dy),
        Q[j].translate(dx, dy),
        f.stroke(col, wd, cap: StrokeCap.round),
      );
  final twistPaint = f.stroke(hex('#4A2C14'), r * .24, cap: StrokeCap.round);
  void twist(int j) {
    final a = Q[j - 1],
        b = Q[j],
        len = math.max(1e-6, (b - a).distance),
        tx = (b.dx - a.dx) / len,
        ty = (b.dy - a.dy) / len;
    final s0 = L[j - 1], s1 = s0 + len;
    for (var s = (s0 / per).ceil() * per; s < s1; s += per) {
      final k = (s - s0) / len,
          cx = a.dx + (b.dx - a.dx) * k,
          cy = a.dy + (b.dy - a.dy) * k;
      c.drawLine(
        Offset(
          cx - ty * r * .97 + tx * r * .55,
          cy + tx * r * .97 + ty * r * .55,
        ),
        Offset(
          cx + ty * r * .97 - tx * r * .55,
          cy - tx * r * .97 - ty * r * .55,
        ),
        twistPaint,
      );
    }
  }

  // Piece by piece, so where the rope crosses itself the later part lies
  // on top with its outline.
  var kb = 1, k0 = 1;
  for (var j = 1; j < Q.length; j++) {
    seg(j, r * 2 + o * 2, hex('#3B2410'));
    while (L[kb] < L[j] - (r + o) * 1.15) {
      kb++;
    }
    while (L[k0] < L[j] - r * 2.4) {
      k0++;
    }
    for (var k = kb; k <= j; k++) {
      seg(k, r * 2, hex('#C29B6C'));
      seg(k, r * .8, hex('#9E7650'), r * .45, r * .45);
      seg(k, r * .55, hex('#F0D9AA'), -r * .38, -r * .38);
    }
    for (var k = k0; k <= j; k++) {
      twist(k);
    }
  }
  return Q.last;
}

// ------------------------------------------------------------------ Zegarek Dziadka
/// Two of Grandpa's pocket watches joined by one hinge, and one lid with a
/// glass window standing edge-on between them. 5.00 slams the lid over that
/// dial (the time shows through the glass); 5.00 on the other one while it
/// is shut flings it across like a pendulum. A miss rattles it.
class WatchPair extends ArtSkin {
  WatchPair()
    : super(
        bezelName: 'zdz_ramka',
        face: [hex('#FFF8E6'), hex('#EFDDB0')],
        dig: hex('#4A3508'),
      );

  static const _lidH = 2.95, _win = .97, _shutFor = 1.6;

  /// The lid, shared (kept by the right dial): -1 shut over the left face,
  /// 1 over the right one, 0 edge-on in the middle.
  double lid = 0, _vel = 0, _last = -1;
  double shutAt = -9;
  String? ev;
  double evAt = -9;
  bool _slammed = false;

  WatchPair? get _mate => mate as WatchPair?;
  WatchPair get _keeper => side == 1 ? this : (_mate ?? this);

  @override
  void result(String kind, double now) {
    evAt = now;
    final k = _keeper;
    switch (kind) {
      case 'exact':
        ev = 'close';
        shutAt = now;
        k._slammed = false;
      case 'perfect':
        ev = 'pop';
        for (var i = 0; i < 3; i++) {
          later(i * .12, () => tone(2200 + i * 400.0, .08, 'sine', .04));
        }
      case 'great':
        ev = 'star';
        tone(2600, .08, 'sine', .04);
      case 'good':
        ev = 'sway';
        k._vel += (side == 0 ? 1 : -1) * .6;
      default:
        ev = 'shake';
        k._vel += (rng.nextBool() ? 1 : -1) * 2.2;
        noise(.06, .2, 1200);
        later(.09, () => noise(.05, .15, 1600));
    }
  }

  /// Where the lid wants to be: over the face of the latest 5.00 for a
  /// while, else edge-on.
  double _target(double now) {
    final m = _mate;
    final a = shutAt, b = m?.shutAt ?? -9;
    final latest = a >= b ? this : m!;
    if (now - latest.shutAt > _shutFor) return 0;
    return latest.side == 0 ? -1 : 1;
  }

  void _step(double now) {
    final dt = _last < 0 ? 0.0 : math.min(.05, math.max(0, now - _last));
    _last = now;
    final to = _target(now);
    if (reduce) {
      lid = to;
      _vel = 0;
      return;
    }
    // A stiff spring: shuts fast, swings back with a little overshoot.
    final acc = 140 * (to - lid) - 13 * _vel;
    _vel += acc * dt;
    lid += _vel * dt;
    if (lid.abs() > 1) {
      lid = lid.sign;
      if (_vel.abs() > 1.5 && !_slammed) {
        _slammed = true;
        noise(.05, .3, 2500);
        tone(1900, .04, 'square', .05);
      }
      _vel = -_vel * .15;
    }
    if (to == 0 && lid.abs() < .5) _slammed = false;
  }

  @override
  void bezel(SkinFrame f) {
    // The left watch mirrored: both hinges meet in the middle.
    if (side == 0) {
      f.c.save();
      f.c.translate(f.cx, 0);
      f.c.scale(-1, 1);
      f.c.translate(-f.cx, 0);
      f.drawBezel(bezelName);
      f.c.restore();
    } else {
      f.drawBezel(bezelName);
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, t = now - evAt;
    if (ev == 'star' && t < .7) {
      f.part(
        'zdz_blysk',
        side == 0 ? -1.05 : 1.05,
        -.95,
        .38 * easeOutBack(t / .2),
        rot: t * 2.5,
        alpha: 1 - clamp01((t - .4) / .3),
      );
    }
    if (ev == 'pop' && t < 1.2) {
      final s = side == 0 ? -1.0 : 1.0;
      for (final (x, y, d) in [
        (1.05, -.95, 0.0),
        (-.2, -1.45, .15),
        (1.25, .55, .3),
      ]) {
        final q = t - d;
        if (q > 0 && q < .7) {
          f.part(
            'zdz_blysk',
            x * s,
            y,
            .42 * easeOutBack(q / .2),
            rot: q * 2.5,
            alpha: 1 - clamp01((q - .4) / .3),
          );
        }
      }
    }
    if (side != 1) return;
    _step(now);
    _drawLid(f.moved(toMid), now);
  }

  void _drawLid(SkinFrame g, double now) {
    final c = g.c, R = g.R;
    final k = lid, ak = k.abs();
    const lw = _lidH * 1.036;
    if (ak < .07) {
      final sw = g.idle ? math.sin(now * 1.3) * .015 : 0.0;
      g.part('zdz_wieczko_bok', sw, 0, _lidH * .95);
      return;
    }
    final sg = k.sign, wx = g.cx + sg * .48 * lw * ak * R, wy = g.cy;
    c.save();
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromCircle(center: Offset(g.cx, g.cy), radius: R * 20))
        ..addOval(
          Rect.fromCenter(
            center: Offset(wx, wy),
            width: _win * R * ak * 2,
            height: _win * R * 2,
          ),
        ),
    );
    g.part('zdz_wieczko', 0, 0, _lidH, ax: .98, sx: -sg * ak);
    c.restore();
    c.save();
    c.translate(wx, wy);
    c.scale(ak, 1);
    c.drawCircle(Offset.zero, _win * R, g.fill(rgba(225, 238, 250, .16)));
    final rr = Rect.fromCircle(center: Offset.zero, radius: _win * R * .8);
    c.drawArc(
      rr,
      math.pi * 1.1,
      math.pi * .3,
      false,
      g.stroke(rgba(255, 255, 255, .4), R * .05, cap: StrokeCap.round),
    );
    c.drawCircle(
      Offset.zero,
      _win * R + R * .02,
      g.stroke(hex('#4A2E10'), R * .11),
    );
    c.drawCircle(
      Offset.zero,
      _win * R + R * .02,
      g.stroke(hex('#D9A93E'), R * .07),
    );
    c.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: _win * R),
      math.pi * 1.05,
      math.pi * .55,
      false,
      g.stroke(hex('#F7DD8E'), R * .02),
    );
    c.restore();
  }
}

// ------------------------------------------------------------------ Szachy
/// Two chess-clock rings standing in one long tray: the knight at the left
/// end watches the left dial, the king at the right end the right one, the
/// captured pieces (the bigger multiplier of the two) lie in the middle.
class ChessPair extends ChessSkin {
  /// The tray in the bezel picture, in R from its face: its top edge, where
  /// its front lip starts, and the clean bit of rim stretched across.
  static const _trayTop = 1.27, _lip = 1.555, _trayBot = 1.87;

  ChessPair? get _mate => mate as ChessPair?;

  /// The tray in three slices: both ends as painted, a clean piece of the
  /// middle stretched between them. [from] cuts off what lies above (the
  /// front lip again over the pieces).
  void _tray(SkinFrame f, {double from = _trayTop}) {
    final i = f.img(bezelName), m = f.meta(bezelName);
    if (i == null || m == null) return;
    final w = i.width.toDouble(), h = i.height.toDouble();
    final cx = (m['cx']! as num) * w, cy = (m['cy']! as num) * h;
    final r = (m['r']! as num) * w, R = f.R;
    final g = f.moved(toMid);
    Rect src(double x0, double x1) => Rect.fromLTRB(
      cx + x0 * r,
      cy + from * r,
      cx + x1 * r,
      cy + _trayBot * r,
    );
    Rect dst(double x0, double x1) => Rect.fromLTRB(
      g.cx + x0 * R,
      g.cy + from * R,
      g.cx + x1 * R,
      g.cy + _trayBot * R,
    );
    g.image(i, src(-1.9, -1.0), dst(-sep - 1.9, -sep - 1.0));
    g.image(i, src(.65, 1.0), dst(-sep - 1.0, sep + 1.0));
    g.image(i, src(1.0, 1.9), dst(sep + 1.0, sep + 1.9));
  }

  @override
  void bezel(SkinFrame f) {
    if (side == 0) _tray(f);
    // The ring and its stand, without the stand's own tray.
    final c = Offset(f.cx, f.cy), R = f.R;
    f.c.save();
    f.c.clipPath(
      Path.combine(
        PathOperation.union,
        Path()..addOval(Rect.fromCircle(center: c, radius: R * 1.42)),
        Path()..addRect(
          Rect.fromLTRB(
            c.dx - R * 3,
            c.dy - R * 3,
            c.dx + R * 3,
            c.dy + R * 1.29,
          ),
        ),
      ),
    );
    super.bezel(f);
    f.c.restore();
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R, C = f.cx, cy0 = f.cy, hid = f.v.hid;
    const fl = 1.67;
    if (side == 0) {
      // the knight at the left end, for the left dial
      final kx = C - R * 1.25, ky = cy0 + R * (fl - .1);
      final hp = now - hop, sh = now - shame;
      var kn = 'skoczek_patrzy';
      var dx = 0.0, dy = 0.0;
      if (bigHop && hp < 1.6) {
        kn = 'skoczek_skacze';
        if (!reduce) {
          final p = hp / 1.6,
              q = p < .4
                  ? p / .4
                  : p < .6
                  ? 1.0
                  : (1 - p) / .4,
              e = q * q * (3 - 2 * q);
          dx = (C - kx) * e;
          dy = -math.sin(e * math.pi) * R * .3;
        }
      } else if (!bigHop && hp < .9) {
        kn = 'skoczek_skacze';
        if (!reduce) {
          final p = hp / .9;
          dy =
              -math.sin(math.min(1, p / .6) * math.pi) *
              R *
              .45 *
              (p < .6 ? 1 : 0);
          if (p >= .6) dx = math.sin((p - .6) / .4 * math.pi) * R * .12;
        }
      } else if (sh < 1.6) {
        kn = 'skoczek_wstyd';
      }
      var kr = 0.0;
      if (kn == 'skoczek_patrzy' && !reduce && !hid) {
        kr = math.sin(now * 2) * .05;
      }
      f.drawImg(kn, kx + dx, ky + dy, R * .82, rot: kr, anchorY: .88);
      return;
    }
    // the king at the right end, for the right dial
    final gx = C + R * 1.25, gy = cy0 + R * (fl - .07);
    var kg = 'krol_spokoj';
    var rot = 0.0;
    final wb = now - wob, nd = now - nod;
    if (!reduce && !hid) rot = math.sin(now * 2 + 1.7) * .045;
    final exK = now - exactAt < 2.4;
    if (view.golden || exK) {
      kg = 'krol_zloty';
      if (exK && !reduce) rot = math.sin((now - exactAt) * 9) * .06;
    } else if (wb < 1.6) {
      kg = 'krol_chwieje';
      rot = reduce ? 0 : math.sin(wb * 14) * .18 * (1 - wb / 1.6);
    } else if (nd < 1.2) {
      kg = 'krol_zadowolony';
      rot = reduce ? 0 : math.sin(nd * 9) * .06;
    }
    final glow = view.golden || exK
        ? R * (.18 + (reduce ? 0 : .06 * math.sin(now * 4)))
        : 0.0;
    f.drawImg(
      kg,
      gx,
      gy,
      R * .88,
      rot: rot,
      anchorY: .92,
      glowColor: hex('#FFC83D'),
      glow: glow,
    );
    if (view.frenzy) {
      f.drawImg(
        'krol_mat',
        C + R * 1.58,
        cy0 + R * (fl - .07),
        R * .32,
        anchorY: .9,
      );
    }
    // the captured pieces in the middle of the tray (either dial's combo)
    final m = _mate;
    final mult = math.max(view.mult, m?.view.mult ?? 1);
    final at = math.max(capsAt, m?.capsAt ?? -9);
    final caps = [
      'fig_pionek',
      'fig_goniec',
      'fig_wieza',
      'fig_hetman',
    ].take(math.max(0, mult.floor() - 1).clamp(0, 4)).toList();
    final mid = C + toMid * R;
    for (var i = 0; i < caps.length; i++) {
      var ddy = 0.0, a = 1.0;
      final e = now - at - .2 - i * .18;
      if (e < .4 && !reduce) {
        if (e < 0) {
          a = 0;
        } else {
          final p = e / .4;
          ddy = -math.sin(p * math.pi) * R * .25;
          a = math.min(1, p * 3);
        }
      }
      f.drawImg(
        caps[i],
        mid - (caps.length - 1) * R * .22 + i * R * .44,
        cy0 + R * 1.67 + ddy,
        R * .46,
        alpha: a,
        anchorY: .92,
      );
    }
    // the tray's front lip again over everything standing in it
    _tray(f, from: _lip);
  }
}

// ------------------------------------------------------------------ Bukiet
/// Two wreaths with their flowers on the outer sides (the left one
/// mirrored) and a garland of roses and daisies hanging between them.
class BouquetPair extends BouquetSkin {
  BouquetPair? get _mate => mate as BouquetPair?;

  void _mirror(SkinFrame f) {
    f.c.translate(f.cx, 0);
    f.c.scale(-1, 1);
    f.c.translate(-f.cx, 0);
  }

  @override
  void bezel(SkinFrame f) {
    if (side == 0) {
      f.c.save();
      _mirror(f);
      f.drawBezel(bezelName);
      f.c.restore();
      final t = f.v.t;
      if (!f.v.hid && t > 0) f.drawRing?.call(.42);
    } else {
      super.bezel(f);
    }
  }

  @override
  void front(SkinFrame f) {
    if (side == 0) {
      f.c.save();
      _mirror(f);
      super.front(f);
      f.c.restore();
    } else {
      super.front(f);
      _garland(f.moved(toMid), f.now);
    }
  }

  /// Flowers on a sagging ivy string between the wreaths; they bob when
  /// either dial hits well.
  void _garland(SkinFrame g, double now) {
    final m = _mate;
    final lastTop = math.max(topAt, m?.topAt ?? -9);
    final x0 = -sep + 1.12, x1 = sep - 1.12, y0 = .78, sag = .55;
    Offset at(double k) {
      final x = x0 + (x1 - x0) * k;
      return Offset(x, y0 + sag * 4 * k * (1 - k));
    }

    final path = Path();
    for (var i = 0; i <= 24; i++) {
      final p = g.at(at(i / 24).dx, at(i / 24).dy);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    g.c.drawPath(
      path,
      g.stroke(hex('#2F5A23'), g.R * .07, cap: StrokeCap.round),
    );
    g.c.drawPath(
      path,
      g.stroke(hex('#5E9A3C'), g.R * .035, cap: StrokeCap.round),
    );
    const n = 5;
    for (var i = 0; i < n; i++) {
      final k = (i + .5) / n, p = at(k);
      final hit = now - lastTop - i * .08;
      final bob = !reduce && hit > 0 && hit < .6
          ? -.12 * math.sin(hit / .6 * math.pi)
          : 0.0;
      final sway = g.idle ? math.sin(now * 1.4 + i * 1.3) * .05 : 0.0;
      g.part(
        i.isEven ? 'buk_roza' : 'buk_stokrotka',
        p.dx,
        p.dy + bob,
        i.isEven ? .3 : .26,
        rot: sway,
      );
    }
  }

  /// When this dial last hit PERFEKT or 5.00 (the garland bobs).
  double topAt = -9;

  @override
  void result(String kind, double now) {
    super.result(kind, now);
    if (kind == 'exact' || kind == 'perfect' || kind == 'great') topAt = now;
  }
}
