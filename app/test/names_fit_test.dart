import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/engine/game_engine.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/persistence/memory_save_store.dart';
import 'package:hit10/ui/app.dart';
import 'package:hit10/ui/game_controller.dart';
import 'package:hit10/ui/providers.dart';
import 'package:hit10/ui/screens/achievements_screen.dart';
import 'package:hit10/ui/screens/dials_screen.dart';
import 'package:hit10/ui/widgets/game_card.dart';

import 'helpers.dart';

/// Names under icons are whole: no word broken in the middle, none cut
/// off (testers, 12.2026), and a tapped achievement says how far it is.
/// The style of the text inside a Text widget's own span, if it has one.
TextStyle? _innerStyle(InlineSpan span) =>
    span is TextSpan ? (span.children?.firstOrNull?.style) : null;

void main() {
  // The real fonts: the test font's letters are all as wide as they are
  // tall.
  setUpAll(() async {
    for (final (family, files) in [
      ('PaytoneOne', ['PaytoneOne-Regular']),
      ('Nunito', ['Nunito-400', 'Nunito-600', 'Nunito-700', 'Nunito-800']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync()),
          ),
        );
      }
      await loader.load();
    }
  });

  Future<GameController> pump(
    WidgetTester tester,
    double width,
    double scale,
    Locale locale,
  ) async {
    final now = DateTime.now();
    final s = GameState()
      ..tutorialDone = true
      ..tipsSeen.addAll(['prologue', 'notifyAsked', ...storyScenesSeen])
      ..dailyKey = dateKey(now)
      ..dailyStreak = 1
      ..loopsDone = 1
      ..lifetime.perfects = 40;
    for (final g in loadBalance().generators) {
      s.owned[g.id] = 1;
      s.achievements.add('owned_${g.id}_1');
    }
    final c = GameController(
      balance: loadBalance(),
      state: s,
      store: MemorySaveStore(),
    )..unlockAllDials();
    tester.view.physicalSize = Size(width * 3, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceProvider.overrideWithValue(c.balance),
          gameControllerProvider.overrideWithValue(c),
        ],
        child: Hit5App(locale: locale),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    return c;
  }

  void check(WidgetTester tester, Set<String> seen) {
    final labels = find.byType(FitLabel);
    for (final e in labels.evaluate()) {
      final label = e.widget as FitLabel;
      final p = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byWidget(label),
          matching: find.byType(RichText),
        ),
      );
      final why = '"${label.text}" in ${p.size}';
      expect(p.didExceedMaxLines, isFalse, reason: 'cut: $why');
      // Lines may break at a space or after a hyphen, never inside a word.
      for (final word in label.text.split(RegExp(r'\s+|(?<=-)'))) {
        final w = TextPainter(
          text: TextSpan(
            style: p.text.style,
            children: [TextSpan(text: word, style: _innerStyle(p.text))],
          ),
          textDirection: TextDirection.ltr,
          textScaler: p.textScaler,
        )..layout();
        expect(
          w.width,
          lessThanOrEqualTo(p.constraints.maxWidth + 0.01),
          reason: 'broken word "$word": $why',
        );
        w.dispose();
      }
      expect(
        p.size.height,
        lessThanOrEqualTo(p.constraints.maxHeight + 0.01),
        reason: 'too tall: $why',
      );
      seen.add(label.text);
    }
  }

  for (final (width, scale) in [(360.0, 1.0), (411.0, 1.0), (411.0, 1.3)]) {
    for (final lang in ['pl', 'en']) {
      testWidgets('$lang, $width px, text ×$scale', (tester) async {
        final c = await pump(tester, width, scale, Locale(lang));
        for (final show in [showDialsSheet, showAchievements]) {
          show(tester.element(find.byKey(const Key('arena'))), c).ignore();
          await tester.pumpAndSettle();
          final seen = <String>{};
          final list = find.byType(Scrollable).last;
          final at = tester.state<ScrollableState>(list).position;
          check(tester, seen);
          while (at.pixels < at.maxScrollExtent) {
            at.jumpTo(
              (at.pixels + at.viewportDimension * 0.8).clamp(
                0,
                at.maxScrollExtent,
              ),
            );
            await tester.pump();
            check(tester, seen);
          }
          expect(seen.length, greaterThan(15));
          await tester.tap(find.byKey(const Key('sheet-close')));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a tapped achievement says how far along it is', (tester) async {
    final c = await pump(tester, 411, 1, const Locale('pl'));
    final a = c.achievements.firstWhere(
      (a) =>
          a.id.startsWith('perfects_') &&
          a.goal > 40 &&
          !c.state.achievements.contains(a.id),
    );
    showAchievements(
      tester.element(find.byKey(const Key('arena'))),
      c,
    ).ignore();
    await tester.pumpAndSettle();
    final tile = find.byKey(Key('achievement-${a.id}'));
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('40/${a.goal.round()}'), findsOneWidget);
  });
}
