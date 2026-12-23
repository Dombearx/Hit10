import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../balance/balance.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/master_texts.dart';
import '../dial_skins.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/game_card.dart';
import 'sheet.dart';

/// The stopwatch faces (docs/12 §3.3), opened from the dial button in the
/// top bar. They used to sit at the bottom of the settings, where players
/// did not look for them (playtest: "skins in settings are not intuitive").
Future<void> showDialsSheet(BuildContext context, GameController c) {
  return showGameSheet(
    context,
    c,
    title: (l) => l.help_dials_t,
    // The face in use stays on top while the tracks scroll under it
    // (testers, 12.2026: its line slid away at the lower faces).
    builder: (context) => Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: _CurrentDial(controller: c),
        ),
        Expanded(
          child: ListView(
            key: const Key('dials-sheet'),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
            children: [DialGallery(controller: c)],
          ),
        ),
      ],
    ),
  );
}

/// The top-bar button: the face in use, drawn small.
class DialButton extends StatelessWidget {
  const DialButton({super.key, required this.controller, required this.onTap});
  final GameController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.help_dials_t,
      excludeSemantics: true,
      child: GestureDetector(
        key: const Key('open-dials'),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            shape: BoxShape.circle,
            border: Border.all(color: Palette.outline, width: 2),
          ),
          child: DialPreview(skin: dialSkin(controller.econ.dialId), size: 28),
        ),
      ),
    );
  }
}

/// Every stopwatch face by track (docs/17 §5): unlocked ones to pick; on
/// each track the next one fills up and says what it takes, the rest are
/// "???". The feat stays a mystery until the first Chronos.
class DialGallery extends StatelessWidget {
  const DialGallery({super.key, required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final e = c.econ;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final current = e.dialId;
    String trackName(DialTrack t) => switch (t) {
      DialTrack.earned => l.dialTrack_earned,
      DialTrack.mastery => l.dialTrack_mastery,
      DialTrack.loops => l.dialTrack_loops,
      DialTrack.feat => l.dialTrack_feat,
      DialTrack.loyalty => l.dialTrack_loyalty,
    };
    // The feat is for staying on after Chronos: hidden before the first.
    bool hidden(DialConfig d) =>
        d.track == DialTrack.feat && c.state.loopsDone == 0;
    String need(DialConfig d) => switch (d.track) {
      DialTrack.earned => l.dialLocked(f.round(d.earned)),
      DialTrack.mastery => l.dialLockedTiers(d.tiers),
      DialTrack.loops => d.seal != null ? l.dialLockedSeal : l.dialLockedLoop,
      DialTrack.feat => l.dialLockedChronos(d.chronosInLoop),
      DialTrack.loyalty => l.dialLockedDays(d.dailyClaims),
    };
    String? progress(DialConfig d) {
      if (d.seal != null || hidden(d)) return null;
      final have = e.dialHave(d);
      return d.track == DialTrack.earned
          ? l.dialProgress(f.n(have), f.round(d.earned))
          : l.dialProgressCount('${have.toInt()}', '${d.need.toInt()}');
    }

    return Column(
      key: const Key('set-dial'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in e.dialTracks) ...[
          if (t != e.dialTracks.first) const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  trackName(t),
                  key: Key('dial-track-${t.name}'),
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 18,
                  ),
                ),
              ),
              if (e.nextDialOn(t) case final next? when progress(next) != null)
                Text(
                  progress(next)!,
                  key: Key(
                    t == DialTrack.earned
                        ? 'dial-progress'
                        : 'dial-progress-${t.name}',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Palette.perfectText,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _grid(
            (w) => [
              for (final d in c.balance.dials)
                if (d.track == t && e.dialUnlocked(d))
                  _DialTile(
                    width: w,
                    key: Key('dial-${d.id}'),
                    selected: d.id == current,
                    onTap: () => c.setDial(d.id),
                    preview: DialPreview(skin: dialSkin(d.id), size: _face),
                    label: dialTexts(l, d.id)?.$1 ?? d.id,
                  )
                else if (d.track == t)
                  _DialTile(
                    width: w,
                    key: Key('dial-${d.id}'),
                    selected: false,
                    locked: true,
                    preview: DialPreview(
                      skin: dialSkin(d.id),
                      size: _face,
                      locked: true,
                      progress: d == e.nextDialOn(t) && progress(d) != null
                          ? e.dialProgress(d)
                          : null,
                    ),
                    label: d == e.nextDialOn(t) && !hidden(d) ? need(d) : '???',
                  ),
            ],
          ),
        ],
      ],
    );
  }

  static const _face = 72.0;

  /// Three to a row on a phone, every tile of a row as tall as the tallest.
  static Widget _grid(List<Widget> Function(double width) build) =>
      LayoutBuilder(
        builder: (context, box) {
          final n = math.max(3, (box.maxWidth / 130).floor());
          final tiles = build((box.maxWidth - 8 * (n - 1)) / n);
          return Column(
            children: [
              for (var i = 0; i < tiles.length; i += n)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var k = i; k < i + n; k++) ...[
                          if (k > i) const SizedBox(width: 8),
                          Expanded(
                            child: k < tiles.length
                                ? tiles[k]
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

/// The face in use, large, with its name and joke.
class _CurrentDial extends StatelessWidget {
  const _CurrentDial({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final id = controller.econ.dialId;
    final texts = dialTexts(AppLocalizations.of(context), id);
    if (texts == null) return const SizedBox.shrink();
    final (name, line) = texts;
    return GameCard(
      key: const Key('dial-current'),
      color: const Color(0xFFFFE08A),
      raised: true,
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      child: Row(
        children: [
          DialPreview(skin: dialSkin(id), size: 84),
          const SizedBox(width: 14),
          Expanded(
            // Room for a long joke, so the list below does not jump from
            // face to face.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 88),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: Fonts.display,
                      fontSize: 18,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line,
                    key: const Key('dial-line'),
                    style: const TextStyle(fontSize: 14, height: 1.25),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A face to pick. The name never breaks inside a word: it gets smaller.
class _DialTile extends StatelessWidget {
  const _DialTile({
    super.key,
    required this.selected,
    required this.preview,
    required this.label,
    required this.width,
    this.locked = false,
    this.onTap,
  });
  final bool selected;
  final bool locked;
  final Widget preview;
  final String label;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFFFE08A)
              : locked
              ? Colors.transparent
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? Palette.outline
                : Palette.outline.withValues(alpha: locked ? 0.12 : 0.22),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            preview,
            const SizedBox(height: 6),
            FitLabel(
              label,
              // Less the padding and the line on both sides.
              width: width - 16,
              maxLines: 3,
              style: TextStyle(
                fontSize: 13,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: Palette.outline.withValues(alpha: locked ? 0.75 : 1),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
