import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'art_skin.dart';
import 'skins_classic.dart';
import 'skins_epic.dart';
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

  // Measured on swi_para_ramka (the short pig of partia 11), from the middle.
  static const _eye = Offset(-1.98, -1.47), _snout = Offset(-2.55, -1.17);
  static const _eyeH = .3;

  /// Coin slots, one above each face (from the middle).
  static const _slots = [Offset(-.49, -1.87), Offset(1.11, -1.73)];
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
  void bezel(SkinFrame f) => drawHalf(f, bezelName);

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
    if (eye != null) g.part(eye, _eye.dx, _eye.dy + .02, _eyeH);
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
  void bezel(SkinFrame f) => drawHalf(f, bezelName);

  Paint _chalk(SkinFrame f, double a, double w) =>
      f.stroke(rgba(255, 255, 255, a), f.R * w, cap: StrokeCap.round);

  /// The chalk's glow: wide faint strokes, no blur (a blurred stroke was
  /// an offscreen pass every frame for the 10 s a circle glows).
  void _glow(SkinFrame f, double a, double w, void Function(Paint) draw) {
    draw(_chalk(f, a * .2, w * 3.3));
    draw(_chalk(f, a * .33, w * 1.7));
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
      _glow(
        f,
        (su < 2 ? .6 : wait * pulse) * fa,
        .06,
        (p) => c.drawArc(rect, -math.pi / 2, k * math.pi * 2, false, p),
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
    _glow(g, .7 * fa, .08, (p) => g.c.drawPath(path, p));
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
/// Two separate bombs, each with its own fuse burning at its own round's
/// pace (owner, 5.12.2026: the dials run on their own, so the fuses are
/// not joined); the right one is the patched bomb. 5.00 on both one after
/// the other: a big firework over the two.
class BombPair extends BombSkin {
  static const _right = 'bomba_latana_ramka';
  double _exactAt = -9;

  BombPair? get _mate => mate as BombPair?;

  @override
  void bezel(SkinFrame f) {
    final n = side == 1 && f.img(_right) != null ? _right : bezelName;
    f.drawBezel(n);
  }

  @override
  void result(String kind, double now) {
    super.result(kind, now);
    if (kind != 'exact') return;
    _exactAt = now;
    final m = _mate;
    if (m != null && now - m._exactAt < 4) {
      final x = toMid, y = -2.6;
      for (var i = 0; i < 3; i++) {
        later(1.1 + i * .22, () {
          firework(x + (i - 1) * .6, y - i * .15);
          firework(x - (i - 1) * .35, y + .3);
        });
      }
    }
  }
}

// ------------------------------------------------------------------ Zegarek Dziadka
/// Grandpa's watches on two clocks: both in one leather case (owner's pick,
/// 5.12.2026), one flap standing in the middle. 5.00 drops the flap on that
/// dial (the time shows through its window) and lifts it again; 5.00 on the
/// other one while it is shut flings it across. A top hit makes the gold
/// sparkle; a miss rattles the flap.
class WatchPair extends ArtSkin {
  WatchPair()
    : super(
        bezelName: 'zdz_ramka',
        face: [hex('#FFF8E6'), hex('#EFDDB0')],
        dig: hex('#4A3508'),
      );

  static const _etui = 'zdz_etui_ramka', _etuiPic = 1.6201;
  static const _shutFor = 1.6;

  /// The leather flap: its height (R; strap to bottom, laid across), the
  /// window's centre and radius as fractions of it (zdz_klapka_przod).
  static const _flapH = 3.3, _flapWin = .511, _flapWinR = .258;

  /// The flap, shared (kept by the right dial): 0 standing edge-on in the
  /// middle, -1 shut over the left face, 1 over the right one.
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
    f.c.save();
    clipHalf(f);
    f.moved(side == 0 ? _etuiPic : -_etuiPic).drawBezel(_etui);
    f.c.restore();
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
    _drawFlap(f.moved(toMid), now, toMid.abs());
  }

  /// The leather flap hinged at [g]'s centre, its window [reach] R from the
  /// hinge once shut.
  void _drawFlap(SkinFrame g, double now, double reach) {
    final c = g.c, R = g.R, k = lid, ak = k.abs();
    if (ak < .07) {
      final sw = g.idle ? math.sin(now * 1.3) * .015 : 0.0;
      g.part('zdz_klapka_bok', 0, sw, _flapH * .9);
      return;
    }
    final sg = k.sign;
    // The strap at the hinge, the window over the face.
    final ay = (_flapWin * _flapH - reach) / _flapH;
    g.part(
      'zdz_klapka_przod',
      0,
      0,
      _flapH,
      rot: sg > 0 ? -math.pi / 2 : math.pi / 2,
      ay: ay,
      sy: ak,
      shadow: (rgba(30, 15, 5, .35), R * .06, R * .03 * sg, R * .05),
    );
    final wx = g.cx + sg * reach * ak * R, wr = _flapWinR * _flapH * R;
    c.save();
    c.translate(wx, g.cy);
    c.scale(ak, 1);
    c.drawCircle(Offset.zero, wr, g.fill(rgba(225, 238, 250, .14)));
    c.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: wr * .8),
      math.pi * 1.1,
      math.pi * .3,
      false,
      g.stroke(rgba(255, 255, 255, .4), R * .05, cap: StrokeCap.round),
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
  static const _trayTop = 1.18, _lip = 1.555, _trayBot = 1.87;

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
    // The middle first, reaching under both ends, so no hairline shows
    // where the slices meet. Stretched from a clean bit past the stand's
    // leg: with the leg's foot in it, the back edge had a step mid-tray.
    g.image(i, src(1.2, 1.4), dst(-sep - 1.3, sep + 1.3));
    g.image(i, src(-1.9, -1.0), dst(-sep - 1.9, -sep - 1.0));
    g.image(i, src(1.0, 1.9), dst(sep + 1.0, sep + 1.9));
    // Each end then fades into the stretched middle over [_fade] R, so the
    // rim's highlight does not break off at a line next to the pieces.
    const n = 8;
    for (var k = 0; k < n; k++) {
      final a = k * _fade / n, b = (k + 1) * _fade / n, al = 1 - (k + .5) / n;
      g.image(
        i,
        src(-1.0 + a, -1.0 + b),
        dst(-sep - 1.0 + a, -sep - 1.0 + b),
        alpha: al,
      );
      g.image(
        i,
        src(1.0 - b, 1.0 - a),
        dst(sep + 1.0 - b, sep + 1.0 - a),
        alpha: al,
      );
    }
  }

  static const _fade = .3;

  @override
  void bezel(SkinFrame f) {
    if (side == 0) _tray(f);
    // The ring and its stand, without the stand's own tray.
    final c = Offset(f.cx, f.cy), R = f.R;
    f.c.save();
    f.c.clipPath(
      Path.combine(
        PathOperation.union,
        // Just the ring (1.33 R): any wider takes the stand's own tray rim
        // under it, a step in the long tray's back edge.
        Path()..addOval(Rect.fromCircle(center: c, radius: R * 1.34)),
        Path()..addRect(
          Rect.fromLTRB(
            c.dx - R * 3,
            c.dy - R * 3,
            c.dx + R * 3,
            c.dy + R * _trayTop,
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
      // The right wreath has other flowers (owner, 5.12.2026): cornflowers,
      // buttercups and lilac, so the pair is not two copies.
      final other = f.img('bukiet_ramka_inne') != null;
      f.drawBezel(other ? 'bukiet_ramka_inne' : bezelName);
      final t = f.v.t;
      if (!f.v.hid && t > 0) f.drawRing?.call(.42);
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

// ------------------------------------------------------------------ Herbata
/// A tray with two cups and a teapot between them, one cloud over both. The
/// cloud drifts over the tray and hurries over the cup that was just hit:
/// the sun peeks out of it, 5.00 splits it, a miss rains into that cup.
class TeaPair extends TeaSkin {
  TeaPair() : super(bezelName: 'her_para_ramka');

  /// The cloud's place across, in R from the middle (kept by side 1).
  double cloudMid = 0;
  double _cloudLast = -1;

  TeaPair? get _mate => mate as TeaPair?;
  TeaPair get _owner => side == 1 ? this : (_mate ?? this);

  @override
  void bezel(SkinFrame f) => drawHalf(f, bezelName);

  @override
  void overFace(SkinFrame f) {
    cloudX = _owner.cloudMid + toMid;
    super.overFace(f);
  }

  @override
  void front(SkinFrame f) {
    steam(f);
    if (side == 0) return;
    // The latest of both dials' results moves the cloud.
    TeaPair? who;
    for (final p in [this, _mate]) {
      if (p == null || p.ev == null || f.now - p.evAt > 3.2) continue;
      if (who == null || p.evAt > who.evAt) who = p;
    }
    final over = who == null ? null : (who.side == 0 ? -sep : sep);
    final target = over ?? math.sin(ct * .3) * (sep + .3);
    final dt = _cloudLast < 0 ? 0.0 : math.min(.05, f.now - _cloudLast);
    _cloudLast = f.now;
    final k = 1 - math.exp(-dt * (over == null ? 1.5 : 9));
    cloudMid += (target - cloudMid) * (reduce ? 1 : k);
    final g = f.moved(toMid);
    cloud(
      g,
      cloudMid,
      who?.ev,
      who == null ? 99 : f.now - who.evAt,
      sunX: over ?? cloudMid,
      cy: -1.85,
    );
  }
}

// ------------------------------------------------------------------ Mechanizm
/// An open movement plate with both faces in it. Its painted wheels turn:
/// the outer ones with their own dial, the two in the middle with both.
/// Rubies light round the face that was hit; a jam stops that side.
class MechPair extends MovementSkin {
  MechPair() : super(bezelName: 'mech_para_ramka');

  MechPair? get _mate => mate as MechPair?;

  /// Wheels painted over the plate's own (R from the middle, mirrored for
  /// side 0): name, x, y, size, speed.
  static const _own = [
    ('mech_kolo_duze', 1.37, -1.43, .52, 1.0),
    ('mech_kolo_male', 1.9, -1.33, .3, -2.2),
  ];
  static const _mid = [
    ('mech_kolo_stal', 0.0, -1.83, .62, 1.0),
    ('mech_kolo_male', 0.0, .86, .5, -1.6),
  ];

  @override
  void back(SkinFrame f) => turn(f);

  @override
  void bezel(SkinFrame f) {
    drawHalf(f, bezelName);
    final g = f.moved(toMid), sg = side == 0 ? -1.0 : 1.0;
    for (final (n, x, y, sz, sp) in _own) {
      g.drawImg(
        n,
        g.cx + sg * x * g.R,
        g.cy + y * g.R,
        g.R * sz,
        rot: sg * mechA * sp + jit,
      );
    }
    if (side == 1) {
      final a = mechA + (_mate?.mechA ?? 0), j = jit + (_mate?.jit ?? 0);
      for (final (n, x, y, sz, sp) in _mid) {
        g.drawImg(n, g.cx + x * g.R, g.cy + y * g.R, g.R * sz, rot: a * sp + j);
      }
    }
    rubies(f);
  }
}

// ------------------------------------------------------------------ Scyzoryk
/// One red knife handle with both faces in it (no emblem: we have no right
/// to the Swiss one, owner 5.12.2026). Each dial's tools hinge at its end
/// of the handle and swing up out of it like the single skin's.
class KnifePair extends KnifeSkin {
  KnifePair() : super(bezelName: 'scyz_para_ramka');

  /// The tools, all at the top of this dial's end, shut along the handle:
  /// sprite, hinge (x from the middle outwards, y), how far it swings.
  static const _hinges = [
    ('ostrze', 2.35, -1.08, 1.05),
    ('nozyczki', 2.15, -1.18, .8),
    ('korkociag', 2.0, -1.12, 1.2),
    ('pila', 2.45, -1.0, .6),
    ('otwieracz', 2.25, -1.02, .95),
    ('pilnik', 2.5, -1.15, .45),
  ];

  @override
  void back(SkinFrame f) {
    final g = f.moved(toMid), out = side == 0 ? -1.0 : 1.0;
    for (var i = _hinges.length - 1; i >= 0; i--) {
      final (n, x, y, swing) = _hinges[i];
      final open = toolOpen(f, i) * swing;
      final i0 = g.img('scyz_$n');
      if (i0 == null) continue;
      const L = 1.38;
      // Shut it points at the middle; open it swings up over the hinge.
      g.part(
        'scyz_$n',
        out * x,
        y,
        L * i0.height / i0.width,
        ax: .07,
        rot: side == 0 ? -open : math.pi + open,
        sy: side == 0 ? 1 : -1,
      );
    }
    shine(f.now);
  }

  @override
  void bezel(SkinFrame f) => drawHalf(f, bezelName);
}

// ------------------------------------------------------------------ Pozytywka
/// One music box with both faces, its key in the socket on top in the
/// middle: either dial's top hit winds it, and it turns now and then.
class MusicBoxPair extends MusicBoxSkin {
  MusicBoxPair() : super(bezelName: 'poz_para_ramka');

  static const _socket = Offset(0, -1.33);

  @override
  void bezel(SkinFrame f) {
    drawHalf(f, bezelName);
    if (side == 0) return;
    final m = mate as MusicBoxPair?;
    final last = m != null && m.windAt > windAt ? m : this;
    drawKey(f.moved(toMid), _socket.dx, _socket.dy, last.windAt, last.windN);
  }
}
