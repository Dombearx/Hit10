import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../dial_skins.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/res_text.dart';
import '../widgets/springs.dart';
import 'sheet.dart';

/// "How to play": how each system works, one card each (playtest: players
/// didn't know what the clocks, skills or the "0/5" badge meant). Systems
/// not met yet stay hidden behind "???" (playtest: reading about Chronons
/// in the first minute spoiled more than it helped).
Future<void> showHelp(BuildContext context, GameController c) {
  return showGameSheet(
    context,
    c,
    title: (l) => l.helpTitle,
    builder: (context) => _Help(controller: c),
  );
}

/// One card: its icon, title, body and whether the player has met it;
/// [child] shows the body its own way (the top icons, drawn).
typedef _Section = ({
  String emoji,
  String title,
  String body,
  bool open,
  Widget? child,
});

class _Help extends StatelessWidget {
  const _Help({required this.controller});
  final GameController controller;

  List<_Section> _sections(AppLocalizations l) {
    final c = controller;
    final s = c.state;
    final started = s.tutorialDone || s.prestiges > 0 || s.loopsDone > 0;
    final paradox = s.prestiges > 0 || s.loop > 1 || s.loopsDone > 0;
    final loop = s.loopGoal || s.loop > 1 || s.loopsDone > 0;
    final modes =
        c.engine.blindUnlocked() ||
        s.perks.contains('secondClock') ||
        s.perks.contains('autoBuyer') ||
        s.secondClockOn ||
        s.autoBuyerOn;
    _Section sec(
      String emoji,
      String title,
      String body,
      bool open, {
      Widget? child,
    }) => (emoji: emoji, title: title, body: body, open: open, child: child);
    final f = Fmt(l, c.settings.notation);
    final b = c.balance;
    final e = c.econ;
    final g = c.engine;
    // Grade windows as the player has them now ("0,015").
    String sec3(double x) =>
        x.toStringAsFixed(3).replaceAll('.', l.decimalSeparator);
    // Short times in seconds, longer ones in minutes and hours.
    String time(double x) => x < 120 ? '${x.round()} s' : f.duration(x);
    final w = e.playerWindows();
    final golden = b.golden;
    final strength = e.goldenStrengthFactor();
    final perfectStep = b.combo.ladder?.steps['perfect'] ?? 1;
    return [
      sec('chronos', l.help_goal_t, l.help_goal, true),
      sec(
        'stopwatch',
        l.help_round_t,
        l.help_round(
          sec3(w.perfect),
          sec3(w.great),
          sec3(w.good),
          sec3(w.close),
          sec3(b.jackpot.window),
        ),
        true,
      ),
      sec('coin', l.help_tiki_t, l.help_tiki, true),
      sec('money_bag', l.help_res_t, _resources(l), true),
      sec('shopping_cart', l.help_clocks_t, l.help_clocks, true),
      sec(
        'fire',
        l.help_combo_t,
        l.help_combo(
          f.mult(b.combo.multiplierPerStep * perfectStep).replaceFirst('×', ''),
          f.mult(g.comboMultiplier(e.comboCap())),
          '${g.shieldRechargeHits()}',
        ),
        true,
      ),
      sec(
        'sparkles',
        l.help_upgrades_t,
        l.help_upgrades('${b.synergies.first.requires}'),
        s.owned.isNotEmpty,
      ),
      sec(
        'flexed_biceps',
        l.help_skills_t,
        l.help_skills,
        started || s.skills.isNotEmpty,
      ),
      sec(
        'glowing_star',
        l.help_golden_t,
        l.help_golden(
          time(g.goldenIntervalAverage()),
          f.mult(
            e.goldenMultiplier(golden.effect('frenzy').multiplier, strength),
          ),
          time(golden.effect('frenzy').duration * e.frenzyDurationFactor()),
          time(golden.effect('lucky').productionSeconds * strength),
          time(golden.effect('hotHand').duration),
          f.mult(
            e.goldenMultiplier(golden.effect('hotHand').multiplier, strength),
          ),
        ),
        started,
      ),
      sec(
        'bullseye',
        l.help_challenges_t,
        l.help_challenges(
          '${b.challenges.dailyMinutes.round()}',
          b.challenges.weeklySprings + e.weeklyTraitSprings,
        ),
        s.challenges.isNotEmpty,
      ),
      sec(
        'see_no_evil_monkey',
        l.help_modes_t,
        l.help_modes(f.mult(g.blindMultiplier())),
        modes,
      ),
      sec(
        'wrapped_gift',
        l.help_season_t,
        l.help_season,
        c.season != null || c.unlockedThemes.isNotEmpty,
      ),
      sec(
        'cyclone',
        l.help_prestige_t,
        l.help_prestige,
        paradox || c.engine.canPrestige(),
      ),
      sec(
        'gear',
        l.help_springs_t,
        l.help_springs(
          f.duration(e.secondsPerSpring()),
          '${b.springs.maxStock}',
          f.duration(b.springs.hitSeconds),
        ),
        e.springsUnlocked,
      ),
      sec(
        'classical_building',
        l.help_loop_t,
        l.help_loop('${e.goalBonusSprings()}'),
        loop,
      ),
      sec(
        'sun_with_face',
        l.help_dials_t,
        l.help_dials,
        c.econ.unlockedDials.length > 1,
      ),
      sec(
        'red_question_mark',
        l.help_icons_t,
        l.help_icons,
        true,
        child: _icons(l),
      ),
    ];
  }

  /// "Icons at the top", each line after the icon it is about, drawn as on
  /// the bar (playtest: "it begs to show them"). The lines of
  /// help_icons go in this order; if a translation has another count, the
  /// plain text stays.
  Widget? _icons(AppLocalizations l) {
    final lines = l.help_icons
        .split('\n')
        .map((t) => t.replaceFirst(RegExp(r'^•\s*'), ''))
        .toList();
    Widget art(String name) => Image.asset(EmojiArt.path(name));
    final icons = <Widget>[
      art('trophy'),
      DialPreview(skin: dialSkin(controller.econ.dialId), size: 22),
      art('cyclone'),
      const Icon(Icons.menu_rounded, color: Palette.outline, size: 22),
      art('television'),
      const SpringIcon(size: 20),
    ];
    if (lines.length != icons.length) return null;
    return Column(
      key: const Key('help-icons'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, line) in lines.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                // A small copy of the round button on the bar.
                Container(
                  key: Key('help-icon-$i'),
                  width: 30,
                  height: 30,
                  padding: const EdgeInsets.all(4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.outline, width: 1.5),
                  ),
                  child: icons[i],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ResText(
                    line,
                    style: const TextStyle(fontSize: 14.5, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The resources met so far, one line each, every name with its icon.
  String _resources(AppLocalizations l) {
    final s = controller.state;
    final paradox = s.prestiges > 0 || s.loop > 1 || s.loopsDone > 0;
    return [
      if (paradox) l.help_res_chronon,
      if (paradox) l.help_res_shard,
      if (controller.econ.springsUnlocked) l.help_res_spring,
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sections = _sections(l);
    final open = [
      for (final s in sections)
        if (s.open) s,
    ];
    final locked = sections.length - open.length;
    // A plain column: a few cards, all built (no lazy list needed).
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Titles only; a tap opens one (a scannable list, not a wall of
          // text).
          for (final (i, sec) in open.indexed)
            _card(
              key: Key('help-${sec.emoji}'),
              child: ExpansionTile(
                initiallyExpanded: i == 0,
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                childrenPadding: const EdgeInsets.fromLTRB(56, 0, 14, 12),
                expandedAlignment: Alignment.centerLeft,
                leading: Image.asset(
                  EmojiArt.path(_helpIcons[sec.emoji] ?? sec.emoji),
                  width: 30,
                  height: 30,
                ),
                title: Text(
                  sec.title,
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 18,
                  ),
                ),
                iconColor: Palette.outline,
                collapsedIconColor: Palette.outline,
                children: [
                  sec.child ??
                      ResText(
                        sec.body,
                        style: const TextStyle(fontSize: 14.5, height: 1.4),
                      ),
                ],
              ),
            ),
          // What is still ahead: as many "???" as there are hidden systems,
          // and one line on how to get them.
          for (var i = 0; i < locked; i++)
            _card(
              key: Key('help-locked-$i'),
              color: Palette.paper,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                leading: Image.asset(
                  EmojiArt.path('icons/zablokowane'),
                  width: 30,
                  height: 30,
                  opacity: const AlwaysStoppedAnimation(0.55),
                ),
                title: Text(
                  '???',
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 18,
                    color: Palette.outline.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          if (locked > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
              child: Text(
                l.helpLocked,
                key: const Key('help-locked-hint'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Palette.outline.withValues(alpha: 0.7),
                ),
              ),
            ),
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              key: const Key('help-replay'),
              onPressed: () {
                controller.replayTutorial();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.replay, color: Palette.outline),
              label: Text(
                l.helpReplay,
                style: const TextStyle(
                  color: Palette.outline,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Key key,
    required Widget child,
    Color color = Colors.white,
  }) => Container(
    key: key,
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Palette.outline, width: 2),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Help sections keep their old keys (tests, deep links); the picture is
/// the painted icon of the idea (docs/21). The gear here is the Mainsprings.
const _helpIcons = <String, String>{
  'chronos': 'art/chronos',
  'stopwatch': 'icons/a_rounds',
  'money_bag': 'icons/a_earned',
  'gear': 'icons/sprezyny',
  'sun_with_face': 'icons/a_clocks',
};
