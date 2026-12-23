import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../game_controller.dart';
import '../theme.dart';

/// A short sheet over the game (the ☰ menu, the bonuses): as tall as its
/// content, in the look of [showGameSheet].
Future<T?> showSmallSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context) builder,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: Colors.transparent,
  builder: (context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFFFFF6E8),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      border: Border.all(color: Palette.outline, width: 3),
    ),
    padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
    child: Material(
      type: MaterialType.transparency,
      child: SafeArea(top: false, child: builder(context)),
    ),
  ),
);

/// Full-height sheet over the game; opening it pauses the round
/// (R-RUNDA-8, U-4).
///
/// With [holdClose] and [confirmClose], every way out (the cross, back, a
/// tap beside, a swipe down) first asks while [holdClose] says so.
Future<void> showGameSheet(
  BuildContext context,
  GameController c, {
  required String Function(AppLocalizations l) title,
  required Widget Function(BuildContext context) builder,
  bool Function()? holdClose,
  Future<bool> Function(BuildContext context)? confirmClose,
}) {
  c.pause();
  final guarded = holdClose != null && confirmClose != null;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // The sheet's own swipe pops without asking; a guarded one listens for
    // the swipe on its header instead.
    enableDrag: !guarded,
    builder: (context) {
      final sheet = FractionallySizedBox(
        heightFactor: 0.92,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: Palette.outline, width: 3),
          ),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragEnd: !guarded
                    ? null
                    : (d) {
                        if ((d.primaryVelocity ?? 0) > 200) {
                          Navigator.of(context).maybePop();
                        }
                      },
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Palette.outline.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              // Built here, not at open time, so a language change
                              // in the settings sheet retitles it at once.
                              title(AppLocalizations.of(context)),
                              style: const TextStyle(
                                fontFamily: Fonts.display,
                                fontSize: 26,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('sheet-close'),
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.close,
                              color: Palette.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                // Clear of the system navigation bar: its buttons covered
                // the last row of a sheet (the help's "replay" button).
                child: SafeArea(
                  top: false,
                  child: ListenableBuilder(
                    listenable: c,
                    builder: (context, _) => builder(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      if (!guarded) return sheet;
      return ListenableBuilder(
        listenable: c,
        builder: (context, child) => PopScope(
          canPop: !holdClose(),
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final nav = Navigator.of(context);
            if (await confirmClose(context) && context.mounted) nav.pop();
          },
          child: child!,
        ),
        child: sheet,
      );
    },
  );
}
