import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'art_skin.dart';

// The first painted skins (partia 1): Mechanizm (epic), Bomba (epic),
// Zegar szachowy (legendary, version C: everything in the tray).
// Spec: tools/grafika/plansza.html.

// ------------------------------------------------------------------ Mechanizm
class MovementSkin extends ArtSkin {
  MovementSkin({super.bezelName = 'mechanizm_ramka'})
    : super(
        face: [hex('#F3F4F6'), hex('#C9CED6')],
        dig: hex('#2B2D42'),
        box: const [-1.75, 1.75, -1.75, 1.75],
      );
  double jam = -9, jamHard = 1, kick = -9, spin = -9, ruby = -9, mechA = 0;

  void _puff(int n) {
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + (rng.nextDouble() - .5) * 2.6;
      burst('puff', 1, [math.cos(a) * 1.18, math.sin(a) * 1.18]);
    }
  }

  void _perfectSound() {
    for (var i = 0; i < 4; i++) {
      later(i * .045, () => tone(1800, .03, 'square', .06));
    }
  }

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (exact) {
      kick = now;
      spin = now;
      later(.3, _perfectSound);
    } else if (top) {
      kick = now;
      ruby = now;
      burst('star', 8, '#E0B44A');
      _perfectSound();
    }
    // the "Swiss precision" seal: a GOOD does not count, so it grinds
    if (kind == 'good') {
      jam = now + .9;
      jamHard = .5;
      noise(.25, .25, 500);
    }
    if (kind == 'great') {
      kick = now;
      tone(1800, .03, 'square', .05);
    }
    if (bad) {
      jam = now + 1.6;
      jamHard = 1;
      noise(.18, .2, 300);
    }
    if (kind == 'good' || bad) _puff(bad ? 5 : 2);
  }

  /// The wheels' turn this frame; the jitter of a jam goes to [jit].
  double jit = 0;
  void turn(SkinFrame f) {
    final now = f.now;
    final jammed = now < jam, k = math.max(0.0, 1 - (now - kick) / .35);
    final frozen = reduce || f.v.hid || jammed;
    final sp = math.max(0.0, 1 - (now - spin) / 1.8);
    mechA += frozen ? 0 : .01 + k * .25 + (reduce ? 0 : sp * sp * .3);
    jit = jammed && !reduce ? (rng.nextDouble() - .5) * .09 * jamHard : 0.0;
    if (jammed && !reduce && rng.nextDouble() < .3 * jamHard) _puff(1);
  }

  @override
  void back(SkinFrame f) {
    final R = f.R;
    turn(f);
    f.c.drawCircle(Offset(f.cx, f.cy), R * 1.32, f.fill(hex('#3A2E22')));
    const g = [
      ('mech_kolo_duze', 0.0, .5, 1.0),
      ('mech_kolo_male', .8, .3, -2.2),
      ('mech_kolo_stal', 1.6, .42, 1.4),
      ('mech_wychwyt', 2.4, .38, -1.8),
      ('mech_kolo_duze', 3.15, .46, -1.0),
      ('mech_kolo_male', 3.9, .3, 2.4),
      ('mech_kolo_stal', 4.7, .44, 1.6),
      ('mech_wychwyt', 5.5, .36, -1.5),
    ];
    for (final (n, a, sz, s) in g) {
      final rr = R * 1.16;
      f.drawImg(
        n,
        f.cx + math.cos(a - math.pi / 2) * rr,
        f.cy + math.sin(a - math.pi / 2) * rr,
        R * sz,
        rot: mechA * s + jit,
      );
    }
  }

  @override
  void overFace(SkinFrame f) {
    final sw = reduce || f.v.hid || f.now < jam
        ? 0.0
        : math.sin(f.now * 5) * .5;
    f.drawImg(
      'mech_balans',
      f.cx,
      f.cy + f.R * .52,
      f.R * .42,
      rot: sw,
      alpha: .35,
    );
  }

  @override
  void bezel(SkinFrame f) {
    f.drawBezel(bezelName);
    rubies(f);
  }

  /// The rubies that light up round the face after a top hit.
  void rubies(SkinFrame f) {
    final now = f.now, R = f.R;
    void rubyAt(double x, double y, double r, double k) {
      f.c.drawCircle(
        Offset(x, y),
        r * 2.4,
        f.fill(hex('#FF4060', .45 * k))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, R * .1),
      );
      f.c.drawCircle(Offset(x, y), r, f.fill(hex('#FF4060', k)));
    }

    if (now - spin < 1.6) {
      final e = now - spin;
      final angles = [-math.pi / 2, 0.0, math.pi / 2, math.pi];
      for (var i = 0; i < 4; i++) {
        for (final lap in [0.0, .6]) {
          final k = 1 - (e - lap - i * .12).abs() / .18;
          if (k <= 0) continue;
          rubyAt(
            f.cx + math.cos(angles[i]) * R * 1.17,
            f.cy + math.sin(angles[i]) * R * 1.17,
            R * .06,
            k,
          );
        }
      }
    }
    if (now - ruby < .6) {
      final k = 1 - (now - ruby) / .6;
      rubyAt(f.cx, f.cy - R * 1.17, R * .05 * (1 + k), k);
    }
  }
}

// ------------------------------------------------------------------ Bomba
class BombSkin extends ArtSkin {
  BombSkin()
    : super(
        bezelName: 'bomba_ramka',
        face: [hex('#3A3A3A'), hex('#1A1A1A')],
        dig: hex('#FFF6E8'),
        box: const [-1.6, 1.6, -2.15, 1.45],
      );
  double soot = 0, burnAt = .9, resAt = -9;
  bool res = false;
  List<double>? fuseProfile;
  Offset tip = Offset.zero;

  /// How much fuse has burnt at round time [t]: 85% by 5.00, all by 5.9.
  /// Blind: random bursts and lulls, 35–90% by 5.00 (nothing to read).
  double fuseBurn(double t) {
    final p = fuseProfile;
    if (p != null) {
      final i = math.min(p.length - 2.0, math.max(0.0, t / .05)), j = i.floor();
      return p[j] + (p[j + 1] - p[j]) * (i - j);
    }
    return t <= 5 ? t / 5 * .85 : math.min(1, .85 + (t - 5) * .17);
  }

  @override
  void roundStart(double now) {
    res = false;
    fuseProfile = null;
    if (view.blind) {
      final prof = [0.0];
      const dt = .05;
      var v = .6 + rng.nextDouble(), next = 0.0, acc = 0.0;
      for (var i = 1; i <= 160; i++) {
        if (i * dt >= next) {
          v = .15 + rng.nextDouble() * 1.9;
          next = i * dt + .3 + rng.nextDouble() * .8;
        }
        acc += v * dt;
        prof.add(acc);
      }
      final goal = .35 + rng.nextDouble() * .55, k = goal / prof[100];
      fuseProfile = [for (final x in prof) math.min(.97, x * k)];
    }
  }

  void firework(double x, double y) {
    const cols = ['#FFC21A', '#FF4F73', '#2FB8F0', '#57C93A', '#B566FF'];
    final c = hex(cols[rng.nextInt(cols.length)]);
    final n = reduce ? 8 : 26;
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2, v = 1.1 + rng.nextDouble() * .25;
      parts.add(
        Part(
          'fw',
          x: x,
          y: y,
          vx: math.cos(a) * v,
          vy: math.sin(a) * v,
          life: .9 + rng.nextDouble() * .3,
          s: .02,
          color: c,
        ),
      );
    }
    noise(.12, .18, 2500);
  }

  void _perfectSound() {
    noise(.06, .25, 3000);
    later(.04, () => tone(1400, .25, 'sine', .07, .5));
  }

  @override
  void result(String kind, double now) {
    burnAt = view.running ? fuseBurn(view.t) : .9;
    res = true;
    resAt = now;
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (top) soot = 0;
    if (exact) {
      burst('wisp', 1);
      for (final (x, y, d) in [
        (-1.3, -1.4, 0.0),
        (1.3, -1.25, .28),
        (-1.45, .5, .55),
        (1.45, .6, .8),
        (0.0, 1.55, 1.0),
      ]) {
        later(d, () => firework(x, y));
      }
      later(.3, _perfectSound);
    } else if (top) {
      burst('spark', 22);
      burst('wisp', 1);
      _perfectSound();
    }
    if (bad) {
      soot = 1;
      burst('smoke', 1);
      noise(.45, .35, 400);
    }
    if (kind == 'great') {
      burst('spark', 9);
      noise(.04, .15, 3000);
    }
    if (kind == 'good') burst('spark', 3);
  }

  @override
  void overFace(SkinFrame f) {
    if (soot > 0) {
      f.drawImg(
        'bomba_sadza',
        f.cx + f.R * .66,
        f.cy + f.R * .62,
        f.R * .42,
        rot: .3,
        alpha: .6,
      );
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R, C = f.cx, cy0 = f.cy;
    final m = (view.mult * 4).round() / 4;
    final n = m < 2
        ? 'bomba_lont1'
        : m < 3.5
        ? 'bomba_lont2'
        : 'bomba_lont3';
    final capY = cy0 - R * 1.66;
    final fl = f.img(n);
    var tipX = C, tipY = capY;
    final since = now - resAt;
    final burn = view.running
        ? fuseBurn(view.t)
        : res && since < 1.5
        ? burnAt
        : 0.0;
    final d = (f.assets.fuses?[n]) as Map<String, Object?>?;
    if (fl != null && d != null) {
      final h =
              R *
              (n == 'bomba_lont1'
                  ? .45
                  : n == 'bomba_lont2'
                  ? .5
                  : .62),
          w = h * fl.width / fl.height;
      final hx = C + R * .075, hy = cy0 - R * 1.593;
      final x0 = C - w * .08 + R * .05, y0 = capY - h * .9 + R * .14;
      final r = (d['r']! as num).toDouble(),
          len = (d['len']! as num).toDouble();
      final base = math.min(1.0, r * 5 / len), keep = 1 - burn;
      f.c.save();
      f.c.clipPath(
        Path()
          ..addRect(Rect.fromLTRB(C - R * 20, cy0 - R * 20, C + R * 20, hy))
          ..addOval(
            Rect.fromCenter(
              center: Offset(hx, hy),
              width: R * .4,
              height: R * .08,
            ),
          ),
      );
      var e = _rope(f, d, x0, y0, w, h, math.min(keep, base + .02), 0);
      f.c.restore();
      if (keep > base) e = _rope(f, d, x0, y0, w, h, keep, base);
      tipX = e.dx;
      tipY = e.dy;
    }
    tip = Offset((tipX - C) / R, (tipY - cy0) / R);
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
          : 1 + math.sin(now * 30) * .12 + rng.nextDouble() * .1;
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

  // The fuse drawn in code along its centre line, in the painted fuse's
  // style (outline #3B2410, rope, shine, twist); the far part lies on top.
  Offset _rope(
    SkinFrame f,
    Map<String, Object?> d,
    double x0,
    double y0,
    double w,
    double h,
    double keep,
    double from,
  ) {
    final raw = (d['pts']! as List).cast<List<Object?>>();
    final P = [
      for (final p in raw)
        Offset(x0 + (p[0] as num) * w, y0 + (p[1] as num) * h),
    ];
    final r = (d['r']! as num) * w * .8, o = r * .32;
    final L = [0.0];
    for (var i = 1; i < P.length; i++) {
      L.add(L[i - 1] + (P[i] - P[i - 1]).distance);
    }
    final end = L.last * keep;
    if (end <= 0) return P[0];
    var n = 1;
    while (n < P.length - 1 && L[n] < end) {
      n++;
    }
    final fr = L[n] > L[n - 1]
        ? math.min(1.0, (end - L[n - 1]) / (L[n] - L[n - 1]))
        : 1.0;
    final Q = P.sublist(0, n)..add(P[n - 1] + (P[n] - P[n - 1]) * fr);
    final c = f.c;
    void seg(int j, double wd, Color col, [double dx = 0, double dy = 0]) =>
        c.drawLine(
          Q[j - 1].translate(dx, dy),
          Q[j].translate(dx, dy),
          f.stroke(col, wd, cap: StrokeCap.round),
        );
    final per = r * 1.7;
    void body(int j) {
      if (j < 1) return;
      seg(j, r * 2, hex('#C29B6C'));
      seg(j, r * .8, hex('#9E7650'), r * .45, r * .45);
      seg(j, r * .55, hex('#F0D9AA'), -r * .38, -r * .38);
    }

    final twistPaint = f.stroke(hex('#4A2C14'), r * .24, cap: StrokeCap.round);
    void twist(int j) {
      if (j < 1) return;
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

    var kb = 1, k0 = 1;
    final fromL = from * L.last;
    for (var j = 1; j < Q.length; j++) {
      if (L[j] < fromL) continue;
      seg(j, r * 2 + o * 2, hex('#3B2410'));
      while (L[kb] < L[j] - (r + o) * 1.15) {
        kb++;
      }
      while (L[k0] < L[j] - r * 2.4) {
        k0++;
      }
      for (var k = kb; k <= j; k++) {
        body(k);
      }
      for (var k = k0; k <= j; k++) {
        twist(k);
      }
    }
    return Q.last;
  }
}

// ------------------------------------------------------------------ Zegar szachowy
class ChessSkin extends ArtSkin {
  ChessSkin()
    : super(
        bezelName: 'szachy_ramka_tacka',
        face: [hex('#FBF6EA'), hex('#E9DFC8')],
        dig: hex('#3B2410'),
        box: const [-1.9, 1.9, -1.55, 1.9],
      );
  double hop = -9, nod = -9, shame = -9, wob = -9, exactAt = -9, capsAt = -9;
  bool bigHop = false;

  @override
  void result(String kind, double now) {
    final exact = kind == 'exact',
        top = exact || kind == 'perfect',
        bad = kind == 'miss' || kind == 'early';
    if (exact) {
      exactAt = now;
      hop = now;
      bigHop = true;
      nod = now + .6;
      capsAt = now;
      for (final d in [0.0, .14, .28]) {
        later(d, () => tone(900, .04, 'square', .08));
      }
    } else if (top) {
      hop = now;
      bigHop = false;
      nod = now;
      burst('star', 10, '#C08A2A');
    }
    if (top) {
      later(exact ? .3 : 0, () {
        tone(900, .04, 'square', .08);
        later(.12, () => tone(700, .05, 'square', .08));
      });
    }
    if (kind == 'great') nod = now;
    if (kind == 'good') tone(900, .03, 'square', .04);
    if (bad) {
      wob = now;
      shame = now;
      tone(180, .25, 'sawtooth', .06, .6);
    }
  }

  @override
  void bezel(SkinFrame f) {
    f.drawBezel(bezelName);
    final now = f.now, R = f.R;
    if (now - exactAt < 2) {
      final e = now - exactAt;
      const n = 32;
      for (var i = 0; i < n; i++) {
        var k = 0.0;
        for (final w in [0.0, .7]) {
          final x = (e - w) * 1.4 - i / n;
          if (x > 0 && x < .35) k = math.max(k, math.sin(x / .35 * math.pi));
        }
        if (reduce) k = e < 1.2 ? 1 : 0;
        if (k <= 0) continue;
        final a = -math.pi / 2 + i / n * math.pi * 2, z = R * .13;
        final al = k * (e > 1.6 ? (2 - e) / .4 : 1);
        f.c.save();
        f.c.translate(
          f.cx + math.cos(a) * R * 1.14,
          f.cy + math.sin(a) * R * 1.14,
        );
        f.c.rotate(a);
        final rect = Rect.fromCenter(center: Offset.zero, width: z, height: z);
        if (i.isOdd) {
          f.c.drawRect(
            rect.inflate(z * .3),
            f.fill(hex('#FFC83D', .5 * al))
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, R * .04),
          );
        }
        f.c.drawRect(rect, f.fill(hex(i.isOdd ? '#FFD34D' : '#3B2410', al)));
        f.c.restore();
      }
    }
  }

  @override
  void front(SkinFrame f) {
    final now = f.now, R = f.R, C = f.cx, cy0 = f.cy, hid = f.v.hid;
    const fl = 1.67; // feet hidden behind the tray's front edge
    final kx = C - R * 1.25,
        ky = cy0 + R * (fl - .1),
        gx = C + R * 1.25,
        gy = cy0 + R * (fl - .07);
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
        if (p >= .4 && p < .6) {
          dy -= math.sin((p - .4) / .2 * math.pi) * R * .08;
        }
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
    if (kn == 'skoczek_patrzy' && !reduce && !hid) kr = math.sin(now * 2) * .05;
    f.drawImg(kn, kx + dx, ky + dy, R * .82, rot: kr, anchorY: .88);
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
    // the multiplier: captured pieces in the tray, never on the digits
    final caps = [
      'fig_pionek',
      'fig_goniec',
      'fig_wieza',
      'fig_hetman',
    ].take(math.max(0, view.mult.floor() - 1).clamp(0, 4)).toList();
    for (var i = 0; i < caps.length; i++) {
      var ddx = 0.0, ddy = 0.0, a = 1.0;
      final e = now - capsAt - .2 - i * .18;
      if (e < .4 && !reduce) {
        if (e < 0) {
          a = 0;
        } else {
          final p = e / .4;
          ddx = (1 - p) * (1 - p) * R * 1.4;
          ddy = -math.sin(p * math.pi) * R * .12;
          a = math.min(1, p * 3);
        }
      }
      f.drawImg(
        caps[i],
        C - (caps.length - 1) * R * .2 + i * R * .4 + ddx,
        cy0 + R * 1.67 + ddy,
        R * .46,
        alpha: a,
        anchorY: .92,
      );
    }
    // the tray's front edge again on top: the pieces stand in the tray
    f.c.save();
    f.c.clipRect(
      Rect.fromLTRB(C - R * 20, cy0 + R * 1.555, C + R * 20, cy0 + R * 20),
    );
    f.drawBezel(bezelName);
    f.c.restore();
  }
}
