import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/gen/app_localizations.dart';
import 'format.dart';
import 'game_controller.dart';
import 'seasons_ui.dart';
import 'catalog.dart';
import 'theme.dart';
import 'widgets/buy_button.dart';
import 'widgets/emoji_card.dart';
import 'widgets/game_card.dart';
import 'widgets/res_text.dart';

/// The running calendar event (docs/02 §14): what to do, how far along the
/// player is and what it pays. Also its intro when the season starts.
Future<void> showSeasonDialog(BuildContext context, GameController c) {
  final season = c.season;
  if (season == null) return Future.value();
  return showDialog<void>(
    context: context,
    builder: (context) => ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final f = Fmt.of(context, c);
        final cfg = c.balance.seasons;
        final look = seasonLooks[season.id]!;
        final name = seasonName(l, season.id);
        final done = c.engine.seasonDone;
        final until = DateFormat.MMMMd(l.localeName).format(season.to);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Color.lerp(look.tint, Colors.white, 0.3)!,
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Palette.outline, width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmojiCard(art: look.art, size: 72),
                const SizedBox(height: 10),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 24,
                  ),
                ),
                Text(l.seasonUntil(until), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(l.seasonHow, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                _Progress(
                  icon: look.item,
                  label: seasonItems(l, season.id),
                  value: c.state.seasonCatches,
                  goal: cfg.catches,
                  done: done,
                ),
                const SizedBox(height: 6),
                _Progress(
                  icon: 'bullseye',
                  label: l.seasonHits,
                  value: c.state.seasonHits,
                  goal: cfg.hits,
                  done: done,
                ),
                const SizedBox(height: 12),
                ResText(
                  done
                      ? l.seasonDone(name)
                      : l.seasonReward(f.n(c.engine.seasonReward()), name),
                  key: const Key('season-reward'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: done ? Palette.great : Palette.outline,
                  ),
                ),
                const SizedBox(height: 14),
                BuyButton(
                  key: const Key('season-ok'),
                  price: l.seasonStart,
                  enabled: true,
                  celebrate: false,
                  minWidth: 140,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.icon,
    required this.label,
    required this.value,
    required this.goal,
    required this.done,
  });
  final String icon;
  final String label;
  final int value;
  final int goal;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final v = done ? goal : value.clamp(0, goal);
    return Row(
      children: [
        Image.asset(EmojiArt.path(icon), width: 26, height: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text('$v/$goal'),
                ],
              ),
              const SizedBox(height: 3),
              GameProgressBar(
                value: v / goal,
                color: v >= goal ? Palette.great : Palette.perfect,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The running event at the top of the challenges (owner, 23.12.2026: its
/// own badge took a whole line of the game screen from the clocks).
class SeasonCard extends StatelessWidget {
  const SeasonCard({super.key, required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final season = c.season;
    if (season == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final cfg = c.balance.seasons;
    final look = seasonLooks[season.id]!;
    final name = seasonName(l, season.id);
    final done = c.engine.seasonDone;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GameCard(
        key: const Key('season-card'),
        color: look.tint,
        raised: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EmojiCard(art: look.art, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontFamily: Fonts.display,
                          fontSize: 19,
                          height: 1.15,
                        ),
                      ),
                      Text(
                        l.seasonUntil(
                          DateFormat.MMMMd(l.localeName).format(season.to),
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!done) ...[
              const SizedBox(height: 10),
              _Progress(
                icon: look.item,
                label: seasonItems(l, season.id),
                value: c.state.seasonCatches,
                goal: cfg.catches,
                done: done,
              ),
              const SizedBox(height: 8),
              _Progress(
                icon: 'bullseye',
                label: l.seasonHits,
                value: c.state.seasonHits,
                goal: cfg.hits,
                done: done,
              ),
            ],
            const SizedBox(height: 10),
            ResText(
              done
                  ? '✓ ${l.seasonDone(name)}'
                  : l.seasonReward(f.n(c.engine.seasonReward()), name),
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
