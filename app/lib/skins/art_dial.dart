import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'art_skin.dart';
import 'skin_assets.dart';
import 'skins_classic.dart';
import 'skins_epic.dart';
import 'skins_legend.dart';
import 'skins_rare.dart';

/// The painted skin of a game dial id, or null for a face drawn in code
/// (classic, wood). docs/19 §5 maps the game's ids to the chosen skins.
ArtSkin? createArtSkin(String id) => switch (id) {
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

/// One dial's painted skin: keeps the skin's state between frames and draws
/// its layers in the test board's order (docs/22 §3): back, face, progress
/// ring, overFace, bezel, front, particles. The digits come later, on top.
class ArtDial {
  ArtSkin? skin;
  String? _id;

  /// The skin for [id] (made again when the player picks another face), or
  /// null when [id] has none or its bezel is not loaded yet.
  ArtSkin? sync(String id, SynthPlayer player) {
    if (id != _id) {
      _id = id;
      skin = createArtSkin(id)?..player = player;
    }
    final s = skin;
    if (s == null || SkinAssets.instance[s.bezelName] == null) return null;
    return s;
  }

  static const _teal = Color(0xFF2EC4B6);

  /// The progress ring's colour: gold in the golden round, cycling in
  /// Frenzy, else [normal] (the game's blue-to-gold heat).
  static Color ringColor(SkinView v, double now, Color normal) => v.golden
      ? const Color(0xFFFFC300)
      : v.frenzy
      ? HSVColor.fromAHSV(1, (now * 200) % 360, .9, 1).toColor()
      : normal;

  /// Draws everything but the digits. [progress] is t / target (0..1).
  void paint(
    Canvas canvas,
    ArtSkin s,
    Offset c,
    double R,
    double now,
    double progress, {
    Color ring = _teal,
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
        Rect.fromCircle(center: c, radius: R * .93),
        -math.pi / 2,
        math.min(1, progress) * math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = R * .045
          ..strokeCap = StrokeCap.round
          ..color = ringColor(v, now, ring).withValues(alpha: alpha),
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
    if (!v.hid) {
      canvas.drawCircle(
        c,
        R * .93,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = R * .045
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
