import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/skins/art_dial.dart';
import 'package:hit10/skins/skin_assets.dart';

/// [artLayoutBoxes] match what the skins really draw at rest and during a
/// round (the arena centres and sizes dials by it). Some skins scatter
/// random bits (sparks, petals), so the check is loose: it catches a box
/// left behind after a new picture, not a few pixels.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const ids = [
    'wood', 'porcelain', 'brass', 'spring', 'station', 'bouquet', 'golden', //
    'cosmic', 'grandmaster', 'swiss', 'master', 'atomic', 'quartz',
    'neon', 'hourglass', 'calendar', 'rift', 'finale',
  ];
  testWidgets('layout boxes match the pixels', (tester) async {
    await tester.runAsync(() => SkinAssets.instance.load());
    const R = 60.0, S = 600, c = Offset(300, 300);
    for (final id in ids) {
      var l = 1e9, r = -1e9, t = 1e9, b = -1e9;
      final dial = ArtDial();
      final s = dial.sync(id, (_, _, _) {})!;
      var now = 1.0;
      for (var f = 0; f < 40; f++) {
        s.view
          ..mult = 3
          ..running = f >= 12
          ..t = f >= 12 ? (f - 12) * 0.18 : 0;
        s.tick(now);
        if (f % 4 == 3) {
          final rec = ui.PictureRecorder();
          dial.paint(Canvas(rec), s, c, R, now, 0);
          final img = await tester.runAsync(
            () => rec.endRecording().toImage(S, S),
          );
          final bd = (await tester.runAsync(() => img!.toByteData()))!;
          for (var y = 0; y < S; y++) {
            for (var x = 0; x < S; x++) {
              if (bd.getUint8((y * S + x) * 4 + 3) > 24) {
                if (x < l) l = x.toDouble();
                if (x > r) r = x.toDouble();
                if (y < t) t = y.toDouble();
                if (y > b) b = y.toDouble();
              }
            }
          }
        }
        now += 0.2;
      }
      final m = [
        (l - 300) / R,
        (r + 1 - 300) / R,
        (t - 300) / R,
        (b + 1 - 300) / R,
      ];
      final d = artLayoutBoxes[id]!;
      for (var k = 0; k < 4; k++) {
        expect((m[k] - d[k]).abs(), lessThan(0.2), reason: '$id $k: $m');
      }
    }
  });
}
