import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/main.dart';

void main() {
  testWidgets('the licence page has the fonts and the audio libraries', (
    tester,
  ) async {
    final entries = await tester.runAsync(() => assetLicenses().toList());
    expect(entries!.expand((e) => e.packages), [
      'Paytone One',
      'Nunito',
      'SoLoud',
      'FLAC',
      'Ogg',
      'Opus',
      'Vorbis',
      'Signalsmith Stretch',
      'Signalsmith Linear',
    ]);
    for (final e in entries) {
      expect(e.paragraphs, isNotEmpty);
    }
  });
}
