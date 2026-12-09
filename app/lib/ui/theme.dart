import 'package:flutter/material.dart';

/// Colour and type tokens from docs/04-ekrany-i-oprawa.md §4. Every colour in
/// the UI comes from here so the look can be re-tuned in one place.
abstract final class Palette {
  static const bgTop = Color(0xFFFFD36E);
  static const bgBottom = Color(0xFFFF8A5B);
  static const dial = Color(0xFFFFFFFF);
  static const outline = Color(0xFF2B2D42);
  static const perfect = Color(0xFFFFC300);
  static const perfectDeep = Color(0xFFFF6F00);

  /// A pale gold behind what a 5.00 pays (the combo row's price pill).
  static const perfectSoft = Color(0xFFFFE7A8);

  /// [perfectDeep] for small text: 4.6:1 on the cards (the bright one is
  /// 2.7:1, fine for large numbers and fills only).
  static const perfectText = Color(0xFFB84C00);
  static const great = Color(0xFF2EC4B6);
  static const good = Color(0xFF6C9BFF);
  static const miss = Color(0xFF8D99AE);

  /// Darker grey for miss labels drawn over the white dial.
  static const missText = Color(0xFF5C6378);
  static const accent = Color(0xFFFF3D7F);
  static const neonCyan = Color(0xFF00F5FF);
  static const neonMagenta = Color(0xFFFF00E5);

  /// Warm paper behind dialogs and the Chronicle.
  static const paper = Color(0xFFFFF6E8);
}

abstract final class Fonts {
  /// Headings, stopwatch digits and numbers.
  static const display = 'PaytoneOne';

  /// Body text.
  static const body = 'Nunito';
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: Fonts.body,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.accent,
      primary: Palette.accent,
      surface: Palette.dial,
      onSurface: Palette.outline,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Palette.outline,
      displayColor: Palette.outline,
    ),
    // Every dialog in the game's look (playtest: the system-style confirm
    // windows looked foreign next to the cards).
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Palette.outline, width: 3),
      ),
      titleTextStyle: const TextStyle(
        fontFamily: Fonts.display,
        fontSize: 22,
        color: Palette.outline,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: Fonts.body,
        fontSize: 16,
        height: 1.35,
        color: Palette.outline,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.outline,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(
          fontFamily: Fonts.body,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    ),
  );
}

/// The warm gradient behind every screen.
const backgroundGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Palette.bgTop, Palette.bgBottom],
);
