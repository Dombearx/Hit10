import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'skin_assets.dart';
import 'skin_sound.dart';

// Art skins (docs/19 §5, docs/22): a painted bezel and parts around the code-
// drawn face, digits and progress ring. Ported from the test board
// (tools/grafika/plansza.html, skiny5.js, skiny6.js), which is their spec.
// Positions are in dial radii R from the dial's centre.

double clamp01(double q) => q.isNaN ? 0 : q.clamp(0.0, 1.0);
double easeOut(double q) => 1 - math.pow(1 - clamp01(q), 3).toDouble();
double easeIn(double q) => math.pow(clamp01(q), 3).toDouble();
double easeInOut(double q) {
  q = clamp01(q);
  return q < .5 ? 4 * q * q * q : 1 - math.pow(-2 * q + 2, 3) / 2;
}

double easeOutBack(double q, [double s = 1.7]) {
  q = clamp01(q) - 1;
  return 1 + (s + 1) * q * q * q + s * q * q;
}

/// A damped jolt after a hit: 1 at the start, dies out.
double wobble(double t, [double f = 14, double d = 6]) =>
    t < 0 ? 0 : math.exp(-d * t) * math.cos(f * t);

/// Idle window: every [per] s for [dur] s gives 0..1, otherwise -1.
double cyc(double now, double per, double dur, [double ph = 0]) {
  final e = ((now + ph) % per + per) % per;
  return e < dur ? e / dur : -1;
}

Color hex(String h, [double a = 1]) {
  final v = int.parse(h.substring(1), radix: 16);
  return Color.fromRGBO((v >> 16) & 255, (v >> 8) & 255, v & 255, a);
}

Color rgba(int r, int g, int b, double a) =>
    Color.fromRGBO(r, g, b, a.clamp(0.0, 1.0));

/// What the game says about the round, each frame.
class SkinView {
  /// The combo on the skins' own scale, 1 (none) to 5 (the streak at the
  /// top cap one can buy): the skins grow a piece, a tentacle or a slice at
  /// each whole step ([comboLevel]). Not the game's multiplier.
  double mult = 1;

  /// [streak] of [cap] on the skins' 1..5 scale: a step every quarter of
  /// [cap], the last one only at it. [cap] is the cap with the combo skill
  /// bought out (`comboCapTop` of the economy), so a higher cap bought brings the
  /// later pieces in (owner, 13.12.2026); a loop's rules may go past it.
  static double comboLevel(int streak, int cap) =>
      cap <= 0 ? 1 : 1 + 4 * streak.clamp(0, cap) / cap;
  bool golden = false;
  bool frenzy = false;
  bool blind = false;
  bool running = false;
  bool reduce = false;
  bool hid = false;
  bool sound = true;

  /// The round's time (s); after a result the time shown.
  double t = 0;
}

/// Movement of the whole skin after a result (with the digits).
class XForm {
  const XForm({
    this.dx = 0,
    this.dy = 0,
    this.rot = 0,
    this.sx = 1,
    this.sy = 1,
  });
  final double dx;
  final double dy;
  final double rot;
  final double sx;
  final double sy;
}

/// A particle of the board's shared effects (stars, smoke, notes …).
class Part {
  Part(
    this.type, {
    this.n = '',
    this.x = 0,
    this.y = 0,
    this.vx = 0,
    this.vy = 0,
    this.life = 1,
    this.age = 0,
    this.s = .05,
    this.rot = 0,
    this.color,
    this.k = 0,
    this.i = 0,
    this.big = false,
    this.a0 = 0,
    this.atTip = false,
    this.g = 0,
    this.h = .1,
    this.wob = 0,
    this.ph = 0,
    this.grow = false,
    this.alpha = 1,
  });
  final String type;
  String n;
  double x, y, vx, vy, life, age, s, rot;
  Color? color;
  int k, i;
  bool big;
  double a0;
  bool atTip;
  double g, h, wob, ph;
  bool grow;
  double alpha;
}

/// Colour matrices for the board's CSS filters.
class Fx {
  static List<double> brightness(double b) => [
    b,
    0,
    0,
    0,
    0,
    0,
    b,
    0,
    0,
    0,
    0,
    0,
    b,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
  static List<double> saturate(double s) {
    const r = .2126, g = .7152, b = .0722;
    return [
      r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
      r - r * s, g + (1 - g) * s, b - b * s, 0, 0,
      r - r * s, g - g * s, b + (1 - b) * s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> sepia(double k) {
    final a = 1 - k;
    return [
      .393 + .607 * a, .769 - .769 * a, .189 - .189 * a, 0, 0, //
      .349 - .349 * a, .686 + .314 * a, .168 - .168 * a, 0, 0,
      .272 - .272 * a, .534 - .534 * a, .131 + .869 * a, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> hue(double deg) {
    final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
    return [
      .213 + c * .787 - s * .213,
      .715 - c * .715 - s * .715,
      .072 - c * .072 + s * .928,
      0,
      0, //
      .213 - c * .213 + s * .143,
      .715 + c * .285 + s * .140,
      .072 - c * .072 - s * .283,
      0,
      0,
      .213 - c * .213 - s * .787,
      .715 - c * .715 + s * .715,
      .072 + c * .928 + s * .072,
      0,
      0,
      0, 0, 0, 1, 0,
    ];
  }

  /// [a] after [b] (CSS filters apply left to right: chain(f1, f2) = f2·f1).
  static List<double> chain(List<double> first, List<double> then) {
    final o = List<double>.filled(20, 0);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 5; c++) {
        var v = c == 4 ? then[r * 5 + 4] : 0.0;
        for (var k = 0; k < 4; k++) {
          v += then[r * 5 + k] * first[k * 5 + c];
        }
        o[r * 5 + c] = v;
      }
    }
    return o;
  }

  static ColorFilter of(List<double> m) => ColorFilter.matrix(m);
  static const black = ColorFilter.mode(Color(0xFF000000), BlendMode.srcIn);
}

/// One frame's drawing context for a skin.
class SkinFrame {
  SkinFrame(this.c, this.cx, this.cy, this.R, this.now, this.v, this.assets);
  final Canvas c;
  final double cx;
  final double cy;
  final double R;
  final double now;
  final SkinView v;
  final SkinAssets assets;

  /// Global alpha (the board's ctx.globalAlpha), applied by [part].
  double ga = 1;

  /// Draws the progress ring again at [alpha] (set by the dial).
  void Function(double alpha)? drawRing;

  bool get idle => !v.reduce && !v.hid;
  ui.Image? img(String n) => assets[n];
  Map<String, Object?>? meta(String n) => assets.metaOf(n);

  Offset at(double x, double y) => Offset(cx + x * R, cy + y * R);

  /// The same frame centred [dx], [dy] R away (a pair skin draws its shared
  /// picture from the middle between the two faces).
  SkinFrame moved(double dx, [double dy = 0]) =>
      SkinFrame(c, cx + dx * R, cy + dy * R, R, now, v, assets)
        ..ga = ga
        ..drawRing = drawRing;

  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  /// Draws [image] into [dst] with alpha and an optional colour filter.
  void image(
    ui.Image image,
    Rect src,
    Rect dst, {
    double alpha = 1,
    ColorFilter? cf,
    BlendMode? blend,
  }) {
    // No blur here: a blur per draw is an offscreen pass each frame
    // (tinted, blurred copies come from [blurred] / [part]'s tint).
    final p = _paint
      ..color = Color.fromRGBO(0, 0, 0, clamp01(alpha * ga))
      ..colorFilter = cf
      ..blendMode = blend ?? BlendMode.srcOver;
    c.drawImageRect(image, src, dst, p);
    p
      ..colorFilter = null
      ..blendMode = BlendMode.srcOver;
  }

  /// A part with its anchor ([ax], [ay] fractions of the picture) at (x, y)
  /// R from the centre, [h] R tall. [glow]: a blurred halo of that colour
  /// ([glowBlur] px); [shadow]: (colour, blur px, dx px, dy px). [tint]:
  /// only the part's silhouette in that colour, blurred by [blur] px from
  /// the cache (a shadow drawn on its own); never blur per draw.
  void part(
    String n,
    double x,
    double y,
    double h, {
    double rot = 0,
    double alpha = 1,
    double ax = .5,
    double ay = .5,
    double sx = 1,
    double sy = 1,
    ColorFilter? cf,
    Color? tint,
    double blur = 0,
    Color? glow,
    double glowBlur = 0,
    (Color, double, double, double)? shadow,
    BlendMode? blend,
  }) {
    assert(blur == 0 || tint != null, 'blur only a tinted silhouette');
    final i = img(n);
    if (i == null || alpha <= 0) return;
    final hh = h * R, ww = hh * i.width / i.height;
    c.save();
    c.translate(cx + x * R, cy + y * R);
    c.rotate(rot);
    c.scale(sx, sy);
    final src = Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble());
    final dst = Rect.fromLTWH(-ww * ax, -hh * ay, ww, hh);
    if (shadow != null) {
      final (col, b, dx, dy) = shadow;
      c.save();
      c.rotate(-rot);
      c.translate(dx, dy);
      c.rotate(rot);
      _blurredPart(n, i, dst, col.withValues(alpha: 1), b, alpha * col.a);
      c.restore();
    }
    if (glow != null && glowBlur > 0) {
      _blurredPart(n, i, dst, glow, glowBlur, math.min(1, alpha));
    }
    if (tint != null) {
      _blurredPart(n, i, dst, tint, blur, math.min(1, alpha));
    } else {
      image(i, src, dst, alpha: math.min(1, alpha), cf: cf, blend: blend);
    }
    c.restore();
  }

  /// Picture [n] as a blurred silhouette of [col] over [dst] (its own
  /// box), from the cache.
  void blurred(String n, Rect dst, Color col, double blur, double alpha) {
    final i = img(n);
    if (i != null) _blurredPart(n, i, dst, col, blur, alpha);
  }

  /// Pre-blurred, tinted copies of skin pictures (glows and shadows),
  /// small: a blur is smooth anyway. Blurring on every frame's draw was an
  /// offscreen pass each time, and weaker phones stuttered (6.12.2026).
  static final _blurred = <(String, int, int), (ui.Image, double)>{};
  static const _blurBase = 96.0;

  /// [i] tinted [col] and blurred by [blur] px, drawn over [dst] (the
  /// picture's own box) at [alpha].
  void _blurredPart(
    String n,
    ui.Image i,
    Rect dst,
    Color col,
    double blur,
    double alpha,
  ) {
    if (dst.width <= 0 || alpha <= 0) return;
    if (blur <= 0) {
      image(
        i,
        Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
        dst,
        alpha: alpha,
        cf: ColorFilter.mode(col, BlendMode.srcIn),
      );
      return;
    }
    // The blur as a part of the picture's width, in steps of 2.5%.
    final q = math.max(1, (blur / dst.width * 40).round());
    final key = (n, col.toARGB32(), q);
    var hit = _blurred[key];
    if (hit == null) {
      if (_blurred.length > 96) {
        for (final v in _blurred.values) {
          v.$1.dispose();
        }
        _blurred.clear();
      }
      final k = _blurBase / i.width;
      final sigma = q / 40 * _blurBase / 2;
      final pad = (sigma * 3).ceilToDouble();
      final w = (_blurBase + pad * 2).ceil(),
          h = (i.height * k + pad * 2).ceil();
      final rec = ui.PictureRecorder();
      // Shrunk through the destination box, not the canvas: the blur is
      // then in the small picture's own pixels.
      Canvas(rec).drawImageRect(
        i,
        Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
        Rect.fromLTWH(pad, pad, _blurBase, i.height * k),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(col, BlendMode.srcIn)
          ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      );
      final pic = rec.endRecording();
      hit = (pic.toImageSync(w, h), pad);
      pic.dispose();
      _blurred[key] = hit;
    }
    final (img, pad) = hit;
    final grow = pad * dst.width / _blurBase;
    image(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTRB(
        dst.left - grow,
        dst.top - grow,
        dst.left - grow + img.width * dst.width / _blurBase,
        dst.top - grow + img.height * dst.width / _blurBase,
      ),
      alpha: alpha,
    );
  }

  /// The board's drawImg: absolute position, anchored at [anchorY] of the
  /// height, horizontally centred.
  void drawImg(
    String n,
    double x,
    double y,
    double h, {
    double rot = 0,
    double alpha = 1,
    double anchorY = .5,
    Color? glowColor,
    double glow = 0,
    ColorFilter? cf,
  }) => part(
    n,
    (x - cx) / R,
    (y - cy) / R,
    h / R,
    rot: rot,
    alpha: alpha,
    ay: anchorY,
    glow: glowColor,
    glowBlur: glow,
    cf: cf,
  );

  /// The bezel picture placed so its dial circle is the face (meta.json).
  void drawBezel(String n, {ColorFilter? cf, double alpha = 1}) {
    final i = img(n), m = meta(n);
    if (i == null || m == null) return;
    final sc = R / ((m['r']! as num) * i.width);
    final w = i.width * sc, h = i.height * sc;
    image(
      i,
      Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
      Rect.fromLTWH(
        cx - (m['cx']! as num) * w,
        cy - (m['cy']! as num) * h,
        w,
        h,
      ),
      cf: cf,
      alpha: alpha,
    );
  }

  Paint fill(Color col) => Paint()..color = col.withValues(alpha: col.a * ga);
  Paint stroke(Color col, double w, {StrokeCap cap = StrokeCap.butt}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = cap
    ..strokeJoin = StrokeJoin.round
    ..color = col.withValues(alpha: col.a * ga);

  /// A disc of [col] whose edge looks blurred by [blur] (sigma, px): a
  /// radial gradient, without a blur pass (never blur per frame).
  void softDisc(Offset o, double r, double blur, Color col) {
    final out = r + blur * 2, k = col.withValues(alpha: col.a * ga);
    c.drawCircle(
      o,
      out,
      Paint()
        ..shader = ui.Gradient.radial(
          o,
          out,
          [k, k, k.withValues(alpha: 0)],
          [0, math.max(0.0, r - blur) / out, 1],
        ),
    );
  }

  /// Clip to everything except the circle of radius [r] R (evenodd).
  void clipOutsideCircle(double r) {
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromCircle(center: Offset(cx, cy), radius: R * 30))
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: R * r)),
    );
  }

  /// Clip to the ring between [r0] and [r1] R.
  void clipRing(double r0, double r1) {
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: R * r1))
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: R * r0)),
    );
  }

  void star(double x, double y, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5, rr = i.isOdd ? r * .45 : r;
      final pt = Offset(x + math.cos(a) * rr, y + math.sin(a) * rr);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    c.drawPath(path..close(), p);
  }
}

/// Two clocks with a pair version of the skin (owner, 2.12.2026): the two
/// dials' skins draw one picture across both and see each other here.
class SkinPair {
  SkinPair(this.id);
  final String id;
  final skins = List<ArtSkin?>.filled(2, null);
}

typedef SynthPlayer = void Function(
  String key,
  Uint8List Function() make,
  double gain,
);

/// A skin's behaviour: the hooks of the board (back, overFace, bezel, front,
/// result, xf, box), its own state and particles.
abstract class ArtSkin {
  ArtSkin({
    required this.bezelName,
    required this.face,
    required this.dig,
    this.box,
  });

  /// Bezel picture (`assets/skins/<name>.webp`, meta.json).
  final String bezelName;

  /// Face gradient (centre, edge) and the digit colour.
  final List<Color> face;
  final Color dig;

  /// What sticks out past the bezel picture, in R: [left, right, top, bottom].
  final List<double>? box;

  final rng = math.Random();
  final List<Part> parts = [];
  final List<(double, void Function())> _later = [];

  /// Set by the game: plays a synthesized sound.
  SynthPlayer? player;

  /// A pair version (two clocks): [side] 0 is the left dial, [pair] links
  /// the two skins, the faces sit [sep] R left and right of the middle.
  int side = 0;
  SkinPair? pair;
  double sep = 0;

  /// The pair picture's own face spacing (QA layout variants may move
  /// the faces closer; one-picture pairs then shift each half).
  double baseSep = 0;
  double get toPic => side == 0 ? baseSep : -baseSep;

  /// The other dial's skin of a pair.
  ArtSkin? get mate => pair?.skins[1 - side];

  /// The middle between the two faces, in R from this face.
  double get toMid => side == 0 ? sep : -sep;

  /// Clips to this dial's half of a pair (left or right of the middle).
  void clipHalf(SkinFrame f) {
    final m = f.cx + toMid * f.R, big = f.R * 40;
    f.c.clipRect(
      side == 0
          ? Rect.fromLTRB(m - big, f.cy - big, m, f.cy + big)
          : Rect.fromLTRB(m, f.cy - big, m + big, f.cy + big),
    );
  }

  SkinView view = SkinView();
  double now = 0;

  /// Bigger particle and effect layer (bomb fireworks) is drawn after front.
  /// A pair's one picture [name] across both dials: each half drawn by its
  /// own dial, cut at the middle, so the side drawn last never hides the
  /// other's reactions with an empty corner (owner, 5.12.2026).
  void drawHalf(SkinFrame f, String name, {ColorFilter? cf}) {
    f.c.save();
    clipHalf(f);
    f.moved(toPic).drawBezel(name, cf: cf);
    f.c.restore();
  }

  void back(SkinFrame f) {}
  void overFace(SkinFrame f) {}
  void bezel(SkinFrame f) => f.drawBezel(bezelName);
  void front(SkinFrame f) {}

  /// The faint second ticks on the face: the digit colour, see-through.
  Color get tickColor => dig.withValues(alpha: .28);

  /// Too tall for the arena (Klepsydra, 7.5 R): the game also draws the
  /// whole skin faintly behind the rest of the screen (owner, 2.12.2026).
  bool get backdrop => false;

  /// A layer drawn only behind the whole screen, faint (the pair
  /// Klepsydra's hourglass), never in the arena.
  bool get hasUnderlay => false;
  void underlay(SkinFrame f) {}

  /// kind: exact, perfect, great, good, miss, early.
  void result(String kind, double now) {}
  XForm? xf(double now) => null;
  void roundStart(double now) {}

  bool get reduce => view.reduce;
  bool get snd => view.sound;

  // ---------------------------------------------------------------- sound
  void tone(
    double f,
    double d, [
    String type = 'sine',
    double vol = .15,
    double slide = 0,
  ]) {
    if (!snd || slide < 0) return;
    final key =
        't${f.round()}_${(d * 1000).round()}_${type[0]}_${(vol * 1000).round()}_${slide.round()}';
    player?.call(key, () => SkinSynth.tone(f, d, type, vol, slide), 1);
  }

  void noise(double d, [double vol = .2, double lp = 800]) {
    if (!snd) return;
    final key = 'n${(d * 1000).round()}_${(vol * 1000).round()}_${lp.round()}';
    player?.call(key, () => SkinSynth.noise(d, vol, lp, key.hashCode), 1);
  }

  void click() => tone(2600, .025, 'square', .05);

  /// The board's setTimeout: runs [fn] [seconds] from now (in update).
  void later(double seconds, void Function() fn) =>
      _later.add((now + seconds, fn));

  /// Runs due callbacks; the game calls it each frame.
  void tick(double now) {
    this.now = now;
    if (_later.isEmpty) return;
    final due = _later.where((e) => e.$1 <= now).toList();
    _later.removeWhere((e) => e.$1 <= now);
    for (final e in due) {
      e.$2();
    }
  }

  // ------------------------------------------------------------ particles
  static const _confetti = [
    '#FF3D7F',
    '#FFC300',
    '#2EC4B6',
    '#6C7BFF',
    '#FFFFFF',
  ];

  void burst(String type, int n, [Object? color]) {
    if (reduce && type != 'smoke') n = math.min(n, 6);
    for (var i = 0; i < n; i++) {
      final a = rng.nextDouble() * math.pi * 2, v = .5 + rng.nextDouble() * .9;
      switch (type) {
        case 'smoke':
          parts.add(Part(type, y: -.15, vy: -.05, life: 1.1, s: .55));
        case 'spark':
          parts.add(
            Part(
              type,
              atTip: true,
              vx: math.cos(a) * v * .7,
              vy: math.sin(a) * v * .7 - .6,
              life: .5 + rng.nextDouble() * .5,
              s: .02 + rng.nextDouble() * .02,
            ),
          );
        case 'wisp':
          parts.add(Part(type, atTip: true, vy: -.2, life: 1.3, s: .2));
        case 'puff':
          final p = color! as List<double>;
          parts.add(
            Part(
              type,
              x: p[0],
              y: p[1],
              vx: p[0] * .35,
              vy: p[1] * .3 - .35,
              life: .9 + rng.nextDouble() * .4,
              s: .12 + rng.nextDouble() * .06,
              rot: rng.nextDouble() * 6,
            ),
          );
        default:
          parts.add(
            Part(
              type,
              x: math.cos(a) * .9,
              y: math.sin(a) * .9,
              vx: math.cos(a) * v * .6,
              vy: math.sin(a) * v * .6 - (type == 'confetti' ? .5 : 0),
              life: .9 + rng.nextDouble() * .5,
              s: .04 + rng.nextDouble() * .04,
              rot: rng.nextDouble() * 6,
              color: color is String ? hex(color) : hex(_confetti[i % 5]),
            ),
          );
      }
    }
  }

  double _lastParts = -1;

  /// Draws (and moves) the shared particles, after [front].
  void drawParts(SkinFrame f) {
    final dt = _lastParts < 0
        ? 0.0
        : math.min(.05, math.max(0, f.now - _lastParts));
    _lastParts = f.now;
    parts.removeWhere((p) => (p.age += dt) >= p.life);
    final R = f.R, C = f.cx, cy0 = f.cy;
    for (final p in parts) {
      if (p.atTip) continue;
      final k = p.age / p.life;
      switch (p.type) {
        case 'smoke':
          f.drawImg(
            'bomba_dym',
            C + R * .1,
            cy0 - R * 1.55 - p.age * R * .35,
            R * (.45 + k * .4),
            alpha: 1 - k,
          );
        case 'wisp':
          f.drawImg(
            'bomba_dym',
            C + p.x * R + math.sin(p.age * 5) * R * .03,
            cy0 + p.y * R - p.age * R * .3,
            R * (.16 + k * .18),
            alpha: .7 * (1 - k),
          );
        case 'puff':
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          f.drawImg(
            'bomba_dym',
            C + p.x * R,
            cy0 + p.y * R,
            R * (p.s * 1.6 + k * .22),
            rot: p.rot,
            alpha: .9 * (1 - k * k),
          );
        case 'note':
          if (p.age < 0) break;
          final q = p.age / p.life,
              a = -2.1 + (p.big ? p.i * .25 : p.i * .35),
              r = R * (1.35 + q * (p.big ? .6 : .45));
          f.drawImg(
            p.n,
            C + math.cos(a) * r,
            cy0 + math.sin(a) * r - q * R * .2,
            R * (p.big ? .24 : .2),
            rot: math.sin(p.age * 6) * .2,
            alpha: 1 - q * q,
          );
        case 'sour':
          f.drawImg(
            'poz_falsz',
            C + R * 1.15,
            cy0 - R * 1.25 - k * R * .15,
            R * .26,
            rot: math.sin(p.age * 18) * .3 * (1 - k),
            alpha: 1 - k * k,
          );
        case 'altsmoke':
          if (p.age < 0) break;
          final a = [-math.pi / 2, 0.0, math.pi / 2, math.pi][p.k],
              r = R * (1.55 + p.age * .3);
          f.drawImg(
            'olt_dym',
            C + math.cos(a) * r + math.sin(p.age * 3) * R * .04,
            cy0 + math.sin(a) * r - p.age * R * .1,
            R * (.22 + k * .15),
            alpha: .8 * (1 - k),
          );
        case 'petal':
          f.drawImg(
            p.n,
            C - R * 1.5 + math.sin(p.age * 3) * R * .08,
            cy0 + R * .55 + p.age * R * .6,
            R * .2,
            rot: p.age * 2,
            alpha: 1 - math.max(0, k - .7) / .3,
          );
        case 'orbit':
          if (p.age < 0) break;
          final a = p.a0 + p.age * 1.4,
              r = R * (1.55 + .08 * math.sin(p.age * 4 + p.a0));
          f.drawImg(
            p.n,
            C + math.cos(a) * r,
            cy0 + math.sin(a) * r,
            R * .12,
            rot: a * 2,
            alpha: math.min(1, (1 - k) * 2),
          );
        case 'fw':
          p.vx *= math.pow(.25, dt);
          p.vy = p.vy * math.pow(.25, dt) + .5 * dt;
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          final a = 1 - k * k;
          final x = C + p.x * R, y = cy0 + p.y * R;
          final tx = C + (p.x - p.vx * .12) * R,
              ty = cy0 + (p.y - p.vy * .12) * R;
          _line(_fwGlow, p.color!, a * .3, x, y, tx, ty);
          _line(_fwCore, p.color!, a, x, y, tx, ty);
        case 'spark':
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          p.vy += 1.6 * dt;
          final x = C + p.x * R, y = cy0 + p.y * R;
          final tx = C + (p.x - p.vx * .06) * R,
              ty = cy0 + (p.y - p.vy * .06) * R;
          _line(_sparkGlow, _sparkOrange, (1 - k) * .35, x, y, tx, ty);
          _line(
            _sparkCore,
            k < .4 ? _sparkPale : _sparkOrange,
            1 - k,
            x,
            y,
            tx,
            ty,
          );
        default:
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          if (p.type == 'confetti') p.vy += .9 * dt;
          final paint = f.fill(
            (p.color ?? hex('#FFC300')).withValues(alpha: 1 - k),
          );
          final x = C + p.x * R, y = cy0 + p.y * R;
          if (p.type == 'star') {
            f.star(x, y, p.s * R * 1.2, paint);
          } else {
            f.c.save();
            f.c.translate(x, y);
            f.c.rotate(p.rot + p.age * 8);
            f.c.drawRect(
              Rect.fromLTWH(
                -p.s * R * .6,
                -p.s * R * .3,
                p.s * R * 1.2,
                p.s * R * .6,
              ),
              paint,
            );
            f.c.restore();
          }
      }
    }
    // Firework and spark trails, one draw per colour and width (docs/22:
    // a blurred line each, 130 at a 5.00, stuttered on weaker phones; the
    // glow is a wide faint stroke now, no blur).
    _flush(f, _fwGlow, R * .065);
    _flush(f, _fwCore, R * .022);
    _flush(f, _sparkGlow, math.max(4, R * .045));
    _flush(f, _sparkCore, math.max(1.5, R * .02));
  }

  static final _sparkOrange = hex('#FFB020'), _sparkPale = hex('#FFF2B0');
  final _fwGlow = <int, List<double>>{}, _fwCore = <int, List<double>>{};
  final _sparkGlow = <int, List<double>>{}, _sparkCore = <int, List<double>>{};

  /// Queues a trail from (x, y) to (tx, ty) in [col] at [alpha], rounded to
  /// eighths so a burst shares a handful of draws.
  static void _line(
    Map<int, List<double>> into,
    Color col,
    double alpha,
    double x,
    double y,
    double tx,
    double ty,
  ) {
    final a = (clamp01(alpha) * 8).round();
    if (a == 0) return;
    final key = (col.toARGB32() & 0xFFFFFF) | (a << 24);
    (into[key] ??= []).addAll([x, y, tx, ty]);
  }

  static final _trail = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  void _flush(SkinFrame f, Map<int, List<double>> lines, double width) {
    if (lines.isEmpty) return;
    for (final e in lines.entries) {
      final a = (e.key >> 24) / 8;
      _trail
        ..strokeWidth = width
        ..color = Color(0xFF000000 | (e.key & 0xFFFFFF))
            .withValues(alpha: clamp01(a * f.ga));
      f.c.drawRawPoints(
        ui.PointMode.lines,
        Float32List.fromList(e.value),
        _trail,
      );
    }
    lines.clear();
  }
}
