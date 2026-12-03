import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/ui/catalog.dart';

/// Every icon the screens ask for exists, and the old emoji names that have
/// a painted counterpart resolve to it (docs/21: one picture per idea).
void main() {
  bool exists(String name) =>
      File('assets/${EmojiArt.file(name)}').existsSync();

  test('clocks, skills, perks and loop rules use painted icons', () {
    for (final art in [
      ...generatorArt.values,
      ...skillArt.values,
      ...perkArt.values,
      for (final id in [
        'blindfold',
        'inflation',
        'noGold',
        'shortFuse',
        'precision',
        'insomnia',
      ])
        ruleArt(id),
    ]) {
      expect(EmojiArt.file(art.main), startsWith('icons/'), reason: art.main);
      expect(exists(art.main), isTrue, reason: art.main);
    }
  });

  test('old emoji names resolve to existing painted icons', () {
    for (final n in [
      'coin', 'cyclone', 'gear', 'trophy', 'bar_chart', 'red_question_mark', //
      'shopping_cart', 'television', 'bullseye', 'keycap_5', 'fire',
      'glowing_star', 'see_no_evil_monkey', 'wrapped_gift', 'locked',
    ]) {
      expect(EmojiArt.file(n), startsWith('icons/'), reason: n);
      expect(exists(n), isTrue, reason: n);
    }
  });
}
