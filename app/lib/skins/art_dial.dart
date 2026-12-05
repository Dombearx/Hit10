import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'art_skin.dart';
import 'skin_assets.dart';
import 'skins_classic.dart';
import 'skins_pair.dart';
import 'skins_epic.dart';
import 'skins_legend.dart';
import 'skins_rare.dart';
import 'skins_wood.dart';

/// The painted skin of a game dial id, or null for a face drawn in code
/// (classic, wood). docs/19 §5 maps the game's ids to the chosen skins.
ArtSkin? createArtSkin(String id) => switch (id) {
  'wood' => WoodSkin(),
  'porcelain' => PorcelainSkin(),
  'brass' => BrassSkin(),
  'spring' => MusicBoxSkin(),
  'station' => AltarSkin(),
  'bouquet' => BouquetSkin(),
  'golden' => MovementSkin(),
  'cosmic' => BombSkin(),
  'grandmaster' => ChessSkin(),
  'swiss' => KnifeSkin(),
  'master' => PocketWatchSkin(),
  'atomic' => PiggySkin(),
  'quartz' => CrackedSkin(),
  'neon' => TeaSkin(),
  'hourglass' => HourglassSkin(),
  'calendar' => CalendarSkin(),
  'rift' => ElderSkin(),
  'finale' => FiveOClockSkin(),
  _ => null,
};

/// Two clocks: the pair version of [id]'s skin, one picture across both
/// dials (owner, 2.12.2026), or null: each dial gets a copy of the skin.
ArtSkin? createPairSkin(String id) => switch (id) {
  'atomic' => PiggyPair(),
  'station' => AltarPair(),
  'cosmic' => BombPair(),
  'master' => WatchPair(),
  'hourglass' => HourglassPair(),
  'grandmaster' => ChessPair(),
  'calendar' => CalendarPair(),
  'finale' => FivePair(),
  'rift' => ElderPair(),
  'bouquet' => BouquetPair(),
  'neon' => TeaPair(),
  'golden' => MechPair(),
  'swiss' => KnifePair(),
  'spring' => MusicBoxPair(),
  _ => null,
};

/// How the arena lays out a pair version: the faces [sep] R left and right
/// of the middle, [box] the part that must fit on screen in R from the
/// middle (left, right, top, bottom), the skin's pictures drawn [art] times
/// the face's size (below 1 the face covers the bezel's inner edge), and
/// [pic] the faces' spacing in a one-picture bezel (each half is moved when
/// the faces sit closer).
class PairLayout {
  const PairLayout(this.sep, this.box, {this.art = 1, this.pic});
  final double sep;
  final List<double> box;
  final double art;
  final double? pic;
  double get picSep => pic ?? sep;
}

/// Two clocks (owner, 5.12.2026): every face at least as big as Porcelana's
/// on two clocks, so whatever does not fit in 2.76 R either side of the
/// middle runs off the screen's edge (wings, tentacles, the outer candles)
/// or the faces sit closer.
const _half = 2.76;
const artPairLayouts = <String, PairLayout>{
  'atomic': PairLayout(1.153, [-2.67, 2.67, -2.23, 1.98], pic: 1.1534),
  'station': PairLayout(1.3, [-_half, _half, -2.15, 1.66], pic: 1.579),
  'cosmic': PairLayout(1.36, [-_half, _half, -2.0, 1.4], art: .97),
  'master': PairLayout(
    1.458,
    [-_half, _half, -1.85, 1.6],
    art: .9,
    pic: 1.6201,
  ),
  // Only the dials in their winged rings: the hourglass is behind the screen.
  'hourglass': PairLayout(1.35, [-_half, _half, -1.98, 1.98]),
  'grandmaster': PairLayout(1.3, [-_half, _half, -1.35, 1.65], art: .87),
  'calendar': PairLayout(
    1.341,
    [-_half, _half, -2.93, 1.5],
    art: .956,
    pic: 1.4032,
  ),
  'finale': PairLayout(
    1.473,
    [-_half, _half, -3.0, 1.9],
    art: .97,
    pic: 1.5183,
  ),
  'rift': PairLayout(1.281, [-_half, _half, -2.45, 1.9], art: .97, pic: 1.3203),
  'bouquet': PairLayout(1.3, [-_half, _half, -1.82, 1.78]),
  // One picture each (partia 11/12): drawn [art] times smaller where it is
  // wider than the arena, the faces where the picture has its holes.
  'neon': PairLayout(1.208, [-_half, _half, -2.55, 2.25], art: .9, pic: 1.3425),
  'golden': PairLayout(
    1.302,
    [-_half, _half, -2.54, 1.62],
    art: .98,
    pic: 1.3289,
  ),
  'swiss': PairLayout(1.24, [-_half, _half, -1.8, 1.53], art: .92, pic: 1.3475),
  'spring': PairLayout(1.19, [-2.56, 2.56, -1.85, 1.56], pic: 1.1897),
};

/// The asset name prefixes of each skin (single and pair versions), so the
/// skin on screen loads its parts first ([SkinAssets.prefer]).
const _assetPrefixes = <String, List<String>>{
  'wood': ['drewniak', 'drw_'],
  'porcelain': ['porcelana'],
  'brass': ['mosiadz'],
  'spring': ['pozytywka', 'poz_'],
  'station': ['oltarz', 'olt_'],
  'bouquet': ['bukiet', 'buk_'],
  'golden': ['mechanizm', 'mech_'],
  'cosmic': ['bomba'],
  'grandmaster': ['szachy', 'skoczek', 'krol', 'fig_'],
  'swiss': ['scyz'],
  'master': ['zdz_'],
  'atomic': ['swi_'],
  'quartz': ['sto_'],
  'neon': ['her_'],
  'hourglass': ['kle_'],
  'calendar': ['kalc', 'kalb'],
  'rift': ['prz_'],
  'finale': ['pun_'],
};

/// Every picture skin [id] draws.
Iterable<String> artAssetsOf(String id) {
  final p = _assetPrefixes[id] ?? const <String>[];
  return SkinAssets.instance.names.where((n) => p.any(n.startsWith));
}

/// Whether [id] has a painted skin (the arena then gets a bit more room).
bool hasArtSkin(String id) =>
    _probe.putIfAbsent(id, () => createArtSkin(id)) != null;

final Map<String, ArtSkin?> _probe = {};

/// What the skin of [id] takes up, in dial radii from the dial's centre:
/// the bezel picture's box with what sticks out past it. Null while the
/// bezel is not loaded (the dial is laid out like a code-drawn one).
List<double>? artBoxOf(String id) {
  final s = _probe.putIfAbsent(id, () => createArtSkin(id));
  if (s == null) return null;
  final a = SkinAssets.instance, i = a[s.bezelName], m = a.metaOf(s.bezelName);
  if (i == null || m == null) return null;
  final bb = (m['bbox']! as List).cast<num>();
  final cx = (m['cx']! as num).toDouble(),
      cy = (m['cy']! as num).toDouble(),
      r = (m['r']! as num).toDouble();
  final asp = i.height / i.width;
  var l = -(cx - bb[0]) / r,
      rr = (bb[2] - cx) / r,
      t = -(cy - bb[1]) * asp / r,
      b = (bb[3] - cy) * asp / r;
  final box = s.box;
  if (box != null) {
    l = math.min(l, box[0]);
    rr = math.max(rr, box[1]);
    t = math.min(t, box[2]);
    b = math.max(b, box[3]);
  }
  return [l, rr, t, b];
}

/// The space a skin takes at rest and while a round runs, in dial radii
/// from the face's centre: left, right, top, bottom. Measured from the
/// pixels (test/art_layout_test.dart keeps it honest); the reactions may
/// reach further for a moment and are cut at the arena's edge. The arena
/// lays dials out by it: the face in the middle, the whole skin on screen.
/// Klepsydra counts only its middle: its bulbs are drawn whole behind the
/// screen ([ArtSkin.backdrop]).
const artLayoutBoxes = <String, List<double>>{
  'wood': [-1.4, 1.4, -1.85, 1.4],
  'porcelain': [-1.38, 1.38, -1.53, 1.40],
  'brass': [-1.38, 1.40, -1.82, 1.42],
  'spring': [-1.38, 1.55, -1.53, 1.38],
  'station': [-1.55, 1.55, -1.75, 1.57],
  'bouquet': [-1.90, 1.88, -1.82, 1.78],
  'golden': [-1.73, 1.73, -2.23, 1.73],
  'cosmic': [-1.42, 1.43, -2.03, 1.42],
  'grandmaster': [-1.88, 1.88, -1.53, 1.83],
  'swiss': [-1.67, 1.67, -1.78, 1.65],
  'master': [-2.58, 2.13, -2.13, 1.38],
  'atomic': [-2.33, 2.40, -1.73, 1.77],
  'quartz': [-1.38, 1.38, -2.03, 1.38],
  'neon': [-1.70, 1.87, -1.82, 1.70],
  'hourglass': [-1.90, 1.92, -3.75, 3.78],
  'calendar': [-1.55, 1.45, -2.47, 1.47],
  'rift': [-1.85, 1.52, -1.58, 1.38],
  'finale': [-2.80, 2.80, -2.23, 1.87],
};

/// The box the arena fits: [artLayoutBoxes], Klepsydra cut to its middle.
List<double>? artLayoutBoxOf(String id) =>
    id == 'hourglass' ? const [-1.90, 1.92, -1.45, 1.45] : artLayoutBoxes[id];

/// One dial's painted skin: keeps the skin's state between frames and draws
/// its layers in the test board's order (docs/22 §3): back, face, progress
/// ring, overFace, bezel, front, particles. The digits come later, on top.
class ArtDial {
  ArtSkin? skin;
  String? _id;
  SkinPair? _pair;
  bool _preferred = false;

  /// The skin for [id] (made again when the player picks another face), or
  /// null when [id] has none or its bezel is not loaded yet. With [pair]
  /// (two clocks) the pair version for dial [side].
  ArtSkin? sync(String id, SynthPlayer player, {SkinPair? pair, int side = 0}) {
    if (id != _id || !identical(pair, _pair)) {
      if (id != _id) _preferred = false;
      _id = id;
      _pair = pair;
      final s = pair == null ? createArtSkin(id) : createPairSkin(id);
      skin = s?..player = player;
      if (s != null && pair != null) {
        s
          ..side = side
          ..pair = pair
          ..sep = artPairLayouts[id]!.sep
          ..baseSep = artPairLayouts[id]!.picSep;
        pair.skins[side] = s;
      }
    }
    // Once the asset list is known: this skin's parts load first.
    if (!_preferred && SkinAssets.instance.names.isNotEmpty) {
      _preferred = true;
      SkinAssets.instance.prefer(artAssetsOf(id));
    }
    final s = skin;
    if (s == null || SkinAssets.instance[s.bezelName] == null) return null;
    return s;
  }

  static const _teal = Color(0xFF2EC4B6);

  /// The progress ring as thick as on the plain dial, in the same place,
  /// inside the ticks' outer end (owner, 4.12.2026: it was thin on skins).
  static const ringWidth = 0.085, ringAt = 1 - ringWidth * 1.2;

  /// The progress ring's colour: gold in the golden round, else [normal]
  /// (the game's blue, or the grade's colour after a tap). It no longer
  /// cycles in Frenzy (owner, 4.12.2026: light greens were hard to read on
  /// some faces; the halo already shows the Frenzy).
  static Color ringColor(SkinView v, double now, Color normal) =>
      v.golden ? const Color(0xFFFFC300) : normal;

  /// Draws everything but the digits. [progress] is t / target (0..1).
  void paint(
    Canvas canvas,
    ArtSkin s,
    Offset c,
    double R,
    double now,
    double progress, {
    Color ring = _teal,
    Color? result,
    double art = 1,
  }) {
    final v = s.view,
        f = SkinFrame(canvas, c.dx, c.dy, R * art, now, v, SkinAssets.instance);
    if (s.pair != null && art != 1) s.sep = s.sep / art;
    final x = v.reduce ? null : s.xf(now);
    canvas.save();
    if (x != null) {
      canvas.translate(c.dx + x.dx * R, c.dy + x.dy * R);
      canvas.rotate(x.rot);
      canvas.scale(x.sx, x.sy);
      canvas.translate(-c.dx, -c.dy);
    }
    void drawRing(double alpha) {
      if (v.hid || progress <= 0) return;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: R * ringAt),
        -math.pi / 2,
        math.min(1, progress) * math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = R * ringWidth
          ..strokeCap = StrokeCap.round
          ..color = (result ?? ringColor(v, now, ring)).withValues(
            alpha: alpha,
          ),
      );
    }

    f.drawRing = drawRing;
    s.back(f);
    if (art < 1) s.bezel(f);
    canvas.drawCircle(
      c,
      R * 1.02,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          R,
          s.face,
          const [0, 1],
          TileMode.clamp,
          null,
          c.translate(0, -R * .3),
          R * .1,
        ),
    );
    // Ten second ticks like the plain face, faint, in the skin's own ink
    // (owner, 2.12.2026: keep them on every face).
    final tick = Paint()
      ..strokeWidth = R * .022
      ..strokeCap = StrokeCap.round
      ..color = s.tickColor;
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * (R * .79), c + d * (R * .85), tick);
    }
    if (!v.hid) {
      canvas.drawCircle(
        c,
        R * ringAt,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = R * ringWidth
          ..color = const Color(0x14000000),
      );
      drawRing(1);
    }
    if (art < 1) {
      canvas.drawCircle(
        c,
        R * 1.02,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = R * .05
          ..color = s.dig.withValues(alpha: .55),
      );
    }
    s.overFace(f);
    if (art >= 1) s.bezel(f);
    s.front(f);
    s.drawParts(f);
    canvas.restore();
  }

  /// The skin's [ArtSkin.underlay] (for the screen's backdrop).
  static void paintUnderlay(
    Canvas canvas,
    ArtSkin s,
    Offset c,
    double R,
    double now,
  ) => s.underlay(
    SkinFrame(canvas, c.dx, c.dy, R, now, s.view, SkinAssets.instance),
  );

  /// Applies the skin's whole-dial movement to the digits as well.
  static void withXf(
    Canvas canvas,
    ArtSkin s,
    Offset c,
    double R,
    double now,
    void Function() draw,
  ) {
    final x = s.view.reduce ? null : s.xf(now);
    if (x == null) return draw();
    canvas.save();
    canvas.translate(c.dx + x.dx * R, c.dy + x.dy * R);
    canvas.rotate(x.rot);
    canvas.scale(x.sx, x.sy);
    canvas.translate(-c.dx, -c.dy);
    draw();
    canvas.restore();
  }
}
