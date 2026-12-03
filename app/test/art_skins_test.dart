import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/skins/art_dial.dart';
import 'package:hit10/skins/art_skin.dart';
import 'package:hit10/skins/skin_assets.dart';
import 'package:hit10/ui/dial_skins.dart';

/// Every painted skin (docs/22) draws through a round and each result
/// without throwing. With `ART_SHOTS=<dir>` it also saves a picture of each
/// skin at rest and mid-reaction, for a look by eye.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ids = [
    'wood', 'porcelain', 'brass', 'spring', 'station', 'bouquet', 'golden', //
    'cosmic', 'grandmaster', 'swiss', 'master', 'atomic', 'quartz',
    'neon', 'hourglass', 'calendar', 'rift', 'finale',
  ];
  const kinds = ['exact', 'perfect', 'great', 'good', 'miss', 'early'];
  final shots = Platform.environment['ART_SHOTS'];

  testWidgets('every art skin draws a round and each result', (tester) async {
    await tester.runAsync(() => SkinAssets.instance.load());
    expect(SkinAssets.instance['porcelana_ramka'], isNotNull);
    for (final id in ids) {
      expect(dialSkins[id]?.bezel, isNotNull, reason: id);
      expect(artBoxOf(id), isNotNull, reason: id);
      for (final kind in kinds) {
        final dial = ArtDial();
        final s = dial.sync(id, (_, _, _) {})!;
        const R = 100.0, c = Offset(300, 300);
        var now = 1.0;
        s.roundStart(now);
        // a running round at ×3, then the result, then its reaction
        for (var f = 0; f < 40; f++) {
          s.view
            ..mult = 3
            ..running = f < 20
            ..t = f * 0.25;
          if (f == 20) s.result(kind, now);
          s.tick(now);
          final rec = ui.PictureRecorder();
          dial.paint(Canvas(rec), s, c, R, now, s.view.t / 5);
          final pic = rec.endRecording();
          if (shots != null && (f == 10 || f == 24) && kind == 'exact' ||
              shots != null && f == 24 && kind == 'miss') {
            final img = await tester.runAsync(() => pic.toImage(600, 600));
            final png = await tester.runAsync(
              () => img!.toByteData(format: ui.ImageByteFormat.png),
            );
            File('$shots/${id}_${kind}_$f.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
          }
          pic.dispose();
          now += 1 / 15;
        }
      }
    }
  });

  test('a skin made for an unknown id is none', () {
    expect(createArtSkin('classic'), isNull);
    expect(createArtSkin('plastic'), isNull);
    expect(hasArtSkin('neon'), isTrue);
  });

  test('the shared helpers', () {
    expect(easeOut(1), 1);
    expect(cyc(0.5, 2, 1), 0.5);
    expect(cyc(1.5, 2, 1), -1);
  });
}
