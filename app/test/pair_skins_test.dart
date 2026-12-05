import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/skins/art_dial.dart';
import 'package:hit10/skins/art_skin.dart';
import 'package:hit10/skins/skin_assets.dart';

/// Pair versions for two clocks (owner, 2.12.2026): both dials' skins draw
/// rounds and every result one after the other, through the shared link.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const kinds = ['exact', 'perfect', 'great', 'good', 'miss', 'early'];

  testWidgets('every pair version draws both dials and each result', (
    tester,
  ) async {
    await tester.runAsync(() => SkinAssets.instance.load());
    for (final id in artPairLayouts.keys) {
      final pair = SkinPair(id);
      final dials = [ArtDial(), ArtDial()];
      final skins = [
        for (var i = 0; i < 2; i++)
          dials[i].sync(id, (_, _, _) {}, pair: pair, side: i),
      ];
      expect(skins, everyElement(isNotNull), reason: id);
      expect(pair.skins[0]!.mate, same(pair.skins[1]), reason: id);
      const R = 60.0;
      final sep = artPairLayouts[id]!.sep;
      final cs = [Offset(300 - sep * R, 300), Offset(300 + sep * R, 300)];
      var now = 1.0;
      for (final kind in kinds) {
        for (var f = 0; f < 50; f++) {
          for (var i = 0; i < 2; i++) {
            final s = skins[i]!;
            s.view
              ..mult = 2.5
              ..running = f < 20
              ..t = f * .25;
            // The second dial a moment later: the ∞, the lid's swing and
            // the shared firework need both.
            if (f == 20 + i * 4) s.result(kind, now);
            s.tick(now);
            final rec = ui.PictureRecorder();
            final canvas = Canvas(rec);
            dials[i].paint(canvas, s, cs[i], R, now, s.view.t / 5);
            if (s.hasUnderlay) {
              ArtDial.paintUnderlay(canvas, s, cs[i], R, now);
            }
            rec.endRecording().dispose();
          }
          now += 1 / 15;
        }
      }
    }
  });

  test('a pair version only where it is laid out', () {
    for (final id in artPairLayouts.keys) {
      expect(createPairSkin(id), isNotNull, reason: id);
    }
    expect(createPairSkin('porcelain'), isNull);
  });

  test('the painted pairs\' holes match their layouts', () async {
    await SkinAssets.instance.load();
    for (final (id, n) in [
      ('atomic', 'swi_para_ramka'),
      ('station', 'olt_para_ramka'),
      ('neon', 'her_para_ramka'),
      ('golden', 'mech_para_ramka'),
      ('swiss', 'scyz_para_ramka'),
      ('spring', 'poz_para_ramka'),
      ('finale', 'pun_para_ramka'),
      ('calendar', 'kalc_para_ramka'),
      ('rift', 'prz_para_ramka'),
      ('master', 'zdz_etui_ramka'),
    ]) {
      final l = artPairLayouts[id]!;
      // One picture whole: the faces where its holes are, drawn [art]
      // times (the altar's slab is cut in the middle instead).
      if (id != 'station') {
        expect(l.sep, closeTo(l.picSep * l.art, .01), reason: id);
      }
      final m = SkinAssets.instance.metaOf(n)!;
      expect(
        (m['sep']! as num).toDouble(),
        closeTo(artPairLayouts[id]!.picSep, .01),
        reason: id,
      );
    }
  });
}
