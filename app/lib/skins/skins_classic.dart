import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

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
      f.softDisc(Offset(x, y), r * 2.4, R * .1, hex('#FF4060', .45 * k));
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
          // Around the fuse only (it ends about 2.2 R over the centre): a
          // clip the size of many screens cost every frame.
          ..addRect(Rect.fromLTRB(C - R * 1.5, cy0 - R * 3, C + R * 1.5, hy))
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
  //
  // It is a few thousand short lines (each step draws its outline and goes
  // back over the last bits of rope and twist), far past what a phone
  // draws smoothly every frame (6.12.2026: the whole game stuttered with
  // this skin on). So the steps are kept as pictures every [_Fuse.step]
  // steps, made once, and only the last few are drawn live: the result is
  // the same picture.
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
    final fu = _Fuse.of(d, w, h, from);
    final P = fu.P, L = fu.L;
    final end = L.last * keep;
    if (end <= 0) return P[0].translate(x0, y0);
    var n = 1;
    while (n < P.length - 1 && L[n] < end) {
      n++;
    }
    final fr = L[n] > L[n - 1]
        ? math.min(1.0, (end - L[n - 1]) / (L[n] - L[n - 1]))
        : 1.0;
    final Q = P.sublist(0, n)..add(P[n - 1] + (P[n] - P[n - 1]) * fr);
    final c = f.c;
    c.save();
    c.translate(x0, y0);
    // Steps up to n - 1 use only whole points: the same as the full fuse;
    // so does step n when the fuse is whole (not lit).
    final m = fu.shotUpTo(fr >= 1 && n == P.length - 1 ? n : n - 1);
    if (m > 0) fu.drawShot(c, m, f.ga);
    _Fuse.steps(c, Q, L, fu.r, fu.o, m + 1, n, from * L.last, f.ga);
    c.restore();
    return Q.last.translate(x0, y0);
  }
}

/// A fuse's shape at one size ([BombSkin._rope]), and pictures of its
/// first steps.
class _Fuse {
  _Fuse(Map<String, Object?> d, double w, double h, this.from) {
    final raw = (d['pts']! as List).cast<List<Object?>>();
    P = [for (final p in raw) Offset((p[0] as num) * w, (p[1] as num) * h)];
    r = (d['r']! as num) * w * .8;
    o = r * .32;
    L = [0.0];
    for (var i = 1; i < P.length; i++) {
      L.add(L[i - 1] + (P[i] - P[i - 1]).distance);
    }
    dpr = ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;
  }

  final double from;
  late final List<Offset> P;
  late final List<double> L;
  late final double r, o, dpr;

  /// Steps 1..k drawn, by k (a multiple of [step], the last step or one
  /// under [step]), each
  /// only as big as the fuse that far.
  final _shots = <int, (ui.Image, Rect)>{};

  /// Pictures this often: fewer steps drawn live, more memory (every 4 took
  /// 30 MB for the long fuse on one big clock; every 12 left two bombs
  /// slow).
  static const step = 8;

  static final _all = <(int, double, double, double), _Fuse>{};

  /// Shared by every bomb (a pair has two of the same fuse).
  static _Fuse of(Map<String, Object?> d, double w, double h, double from) {
    final id = identityHashCode(d);
    final wq = (w * 10).roundToDouble(), hq = (h * 10).roundToDouble();
    final key = (id, wq, hq, from);
    var fu = _all[key];
    if (fu == null) {
      // Another fuse (the multiplier moved) or size (layout, one or two
      // clocks): the pictures of the others go.
      _all.removeWhere((k, v) {
        final other = k.$1 != id || k.$2 != wq || k.$3 != hq;
        if (other) v._dispose();
        return other;
      });
      fu = _all[key] = _Fuse(d, w, h, from);
    }
    return fu;
  }

  void _dispose() {
    for (final i in _shots.values) {
      i.$1.dispose();
    }
    _shots.clear();
  }

  /// The box of steps 1..[k] with room for the rope's width, on the
  /// screen's pixel grid (a picture copied into the next one is then not
  /// resampled).
  Rect _boxUpTo(int k) {
    var b = Rect.fromCircle(center: P.first, radius: r * 2.5);
    for (var i = 1; i <= k; i++) {
      b = b.expandToInclude(Rect.fromCircle(center: P[i], radius: r * 2.5));
    }
    return Rect.fromLTRB(
      (b.left * dpr).floorToDouble() / dpr,
      (b.top * dpr).floorToDouble() / dpr,
      (b.right * dpr).ceilToDouble() / dpr,
      (b.bottom * dpr).ceilToDouble() / dpr,
    );
  }

  /// The latest picture at or before step [j]; one more is made on the
  /// way (one per frame, so the first round never pays for all of them).
  int shotUpTo(int j) {
    // The whole fuse is a picture of its own.
    final last = P.length - 1;
    if (j == last && _shots.containsKey(last)) return last;
    // A short piece (the bit in the bomb's socket, drawn on its own) is
    // a picture of its own too.
    if (j > 0 && j < step) {
      if (!_shots.containsKey(j)) _shoot(0, j);
      return j;
    }
    final want = j ~/ step * step;
    var have = want;
    while (have > 0 && !_shots.containsKey(have)) {
      have -= step;
    }
    if (have < want || (j == last && have == want)) {
      final next = have < want ? have + step : last;
      _shoot(have, next);
      have = next;
    }
    return have;
  }

  /// The picture of steps 1..[k], from that of steps 1..[have].
  void _shoot(int have, int k) {
    final box = _boxUpTo(k);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)
      ..scale(dpr)
      ..translate(-box.left, -box.top);
    if (have > 0) drawShot(c, have, 1);
    steps(c, P, L, r, o, have + 1, k, from * L.last, 1);
    final pic = rec.endRecording();
    _shots[k] = (
      pic.toImageSync((box.width * dpr).round(), (box.height * dpr).round()),
      box,
    );
    pic.dispose();
  }

  static final _img = Paint()..filterQuality = FilterQuality.medium;

  void drawShot(Canvas c, int k, double alpha) {
    final (i, box) = _shots[k]!;
    _img.color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0));
    c.drawImageRect(
      i,
      Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
      box,
      _img,
    );
  }

  static final _outline = hex('#3B2410'),
      _rope = hex('#C29B6C'),
      _shade = hex('#9E7650'),
      _shine = hex('#F0D9AA'),
      _twist = hex('#4A2C14');
  static final _p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Steps [j0]..[j1] of the fuse along [Q] (lengths [L] of the whole
  /// fuse), skipping those before [fromL]. Each step: its outline, then
  /// the rope, shade and shine of the last bits again over it, then their
  /// twist marks; each of those one draw (lines of one colour together).
  static void steps(
    Canvas c,
    List<Offset> Q,
    List<double> L,
    double r,
    double o,
    int j0,
    int j1,
    double fromL,
    double ga,
  ) {
    if (j0 > j1) return;
    final p = _p;
    final rope = <double>[], shade = <double>[], shine = <double>[];
    final twists = <double>[];
    void flush(List<double> pts, double wd, Color col) {
      if (pts.isEmpty) return;
      p
        ..strokeWidth = wd
        ..color = col.withValues(alpha: col.a * ga);
      c.drawRawPoints(ui.PointMode.lines, Float32List.fromList(pts), p);
      pts.clear();
    }

    void add(List<double> to, int j, double dx, double dy) => to.addAll([
      Q[j - 1].dx + dx,
      Q[j - 1].dy + dy,
      Q[j].dx + dx,
      Q[j].dy + dy,
    ]);

    final per = r * 1.7;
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
        twists.addAll([
          cx - ty * r * .97 + tx * r * .55,
          cy + tx * r * .97 + ty * r * .55,
          cx + ty * r * .97 - tx * r * .55,
          cy - tx * r * .97 - ty * r * .55,
        ]);
      }
    }

    var kb = 1, k0 = 1;
    for (var j = 1; j <= j1; j++) {
      while (L[kb] < L[j] - (r + o) * 1.15) {
        kb++;
      }
      while (L[k0] < L[j] - r * 2.4) {
        k0++;
      }
      if (j < j0 || L[j] < fromL) continue;
      p
        ..strokeWidth = r * 2 + o * 2
        ..color = _outline.withValues(alpha: ga);
      c.drawLine(Q[j - 1], Q[j], p);
      for (var k = kb; k <= j; k++) {
        add(rope, k, 0, 0);
        add(shade, k, r * .45, r * .45);
        add(shine, k, -r * .38, -r * .38);
      }
      for (var k = k0; k <= j; k++) {
        twist(k);
      }
      flush(rope, r * 2, _rope);
      flush(shade, r * .8, _shade);
      flush(shine, r * .55, _shine);
      flush(twists, r * .24, _twist);
    }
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

  /// When each captured piece last came into the tray, and how many lie
  /// there: a piece the growing combo adds slides in too, not only the
  /// whole row after a 5.00.
  final capIn = List.filled(4, -9.0);
  int _caps = 0;

  /// The captured pieces for [mult], one a combo step ([SkinView.mult]).
  List<String> captured(double mult, double now) {
    final n = math.max(0, (mult + 1e-6).floor() - 1).clamp(0, 4);
    for (var i = _caps; i < n; i++) {
      capIn[i] = now + (i - _caps) * .18;
    }
    _caps = n;
    return const [
      'fig_pionek',
      'fig_goniec',
      'fig_wieza',
      'fig_hetman',
    ].sublist(0, n);
  }

  /// Seconds since piece [i] started sliding in: after a 5.00 every piece
  /// again, one after another; else since the combo brought it.
  double capAge(int i, double now, double exactCaps) =>
      now - math.max(exactCaps + .2 + i * .18, capIn[i]);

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
          f.softDisc(Offset.zero, z * .85, R * .04, hex('#FFC83D', .5 * al));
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
    final caps = captured(view.mult, now);
    for (var i = 0; i < caps.length; i++) {
      var ddx = 0.0, ddy = 0.0, a = 1.0;
      final e = capAge(i, now, capsAt);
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
