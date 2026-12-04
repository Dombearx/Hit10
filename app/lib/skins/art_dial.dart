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
  _ => null,
};

/// Pair versions laid out by the arena: the faces [sep] R left and right
/// of the middle, the whole picture's box in R from the middle (left,
/// right, top, bottom), with what the reactions need around it.
const artPairLayouts = <String, ({double sep, List<double> box})>{
  'atomic': (sep: 1.474, box: [-3.85, 3.65, -2.3, 1.8]),
  'station': (sep: 1.579, box: [-3.2, 3.2, -2.15, 1.66]),
  'cosmic': (sep: 1.55, box: [-2.97, 2.98, -2.92, 1.42]),
  'master': (sep: 1.62, box: [-3.0, 3.0, -2.2, 1.4]),
  // Only the dials in their winged rings: the hourglass is behind the screen.
  'hourglass': (sep: 1.62, box: [-3.0, 3.0, -1.98, 1.98]),
  'grandmaster': (sep: 1.45, box: [-3.35, 3.35, -1.55, 1.9]),
  'calendar': (sep: 1.5, box: [-2.97, 2.97, -2.5, 1.47]),
  'finale': (sep: 1.55, box: [-4.1, 4.1, -2.45, 1.8]),
  'rift': (sep: 1.5, box: [-3.0, 3.0, -2.0, 1.45]),
  'bouquet': (sep: 1.55, box: [-3.45, 3.45, -1.82, 1.78]),
};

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

  /// The skin for [id] (made again when the player picks another face), or
  /// null when [id] has none or its bezel is not loaded yet. With [pair]
  /// (two clocks) the pair version for dial [side].
  ArtSkin? sync(String id, SynthPlayer player, {SkinPair? pair, int side = 0}) {
    if (id != _id || !identical(pair, _pair)) {
      _id = id;
      _pair = pair;
      final s = pair == null ? createArtSkin(id) : createPairSkin(id);
      skin = s?..player = player;
      if (s != null && pair != null) {
        s
          ..side = side
          ..pair = pair
          ..sep = artPairLayouts[id]!.sep;
        pair.skins[side] = s;
      }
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
  }) {
    final v = s.view,
        f = SkinFrame(canvas, c.dx, c.dy, R, now, v, SkinAssets.instance);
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
    s.overFace(f);
    s.bezel(f);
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
