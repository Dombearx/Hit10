import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../model/economy.dart';
import '../../model/grading.dart';
import '../catalog.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/buy_button.dart';
import '../widgets/emoji_card.dart';
import '../widgets/res_text.dart';

/// The "Skills" tab (docs/02 §4): level, effect now → next, price.
class SkillList extends StatelessWidget {
  const SkillList({super.key, required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final skills = [...c.balance.skills]
      ..sort((a, b) => a.baseCost.compareTo(b.baseCost));
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        for (final sk in skills)
          c.skillRevealed(sk.id)
              ? _SkillTile(key: ValueKey(sk.id), controller: c, id: sk.id)
              : _LockedSkill(controller: c, id: sk.id),
      ],
    );
  }
}

/// "now → next" texts for each skill's effect.
(String, String) skillEffectValues(
  AppLocalizations l,
  Economy e,
  String id,
  int level,
) {
  String n(double v, int digits) =>
      v.toStringAsFixed(digits).replaceAll('.', l.decimalSeparator);
  // Values in the game's own units — Tiki, ms, s, ×, "in 100" — not
  // percentages of something the player never sees (playtest).
  String ms(double sec) => '±${(sec * 1000).round()} ms';
  String at(int lv) {
    final w = e.playerWindowsWith(id, lv);
    switch (id) {
      case 'power':
        return n(
          e.b.tier('perfect').reward *
              (1 + e.b.skill('power').perLevel * lv) *
              e.permanentMultiplier(),
          0,
        );
      case 'fastForward':
        // Where the stopwatch starts, not the round's length: the length
        // included the result pause, so it read "5.70 → … 4.90 s" next to
        // a 5.00 target (playtest).
        return '${n(e.laterStart(lv), 2)} s';
      case 'ticking':
        return lv > 0 ? l.on : l.off;
      case 'wideEye':
        return '${ms(w.great)} / ${ms(w.good).substring(1)}';
      case 'combo':
        return '×${n(1 + e.b.combo.multiplierPerStep * e.comboCap(lv), 2)}';
      case 'magnet':
        return ms(w.perfect);
      case 'echo':
        final sec =
            e.b.skill('echo').perLevel * lv * e.b.tier('perfect').echoShare;
        return '${n(sec, sec < 1 ? 2 : 1)} s';
      case 'bulletTime':
        return ms(w.good);
      case 'luck':
        return l.inHundred('${(e.luckChance(lv) * 100).round()}');
      case 'shield':
        return '$lv';
      case 'goldenTouch':
        final g = e.b.golden;
        final avg =
            (g.intervalMin + g.intervalMax) /
            2 *
            (1 - e.b.skill('goldenTouch').perLevel * lv);
        return '~${n(avg / 60, avg < 600 ? 1 : 0)} min';
    }
    return '$lv';
  }

  return (at(level), at(level + 1));
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({super.key, required this.controller, required this.id});
  final GameController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final cfg = c.balance.skill(id);
    final level = c.econ.level(id);
    final maxed = level >= cfg.maxLevel;
    final cost = c.econ.skillCost(id);
    final affordable = cost != null && cost <= c.state.tiki;
    final (now, next) = skillEffectValues(l, c.econ, id, level);
    final label = skillLabel(l, id);
    return Container(
      // Compact like the clocks' tiles: two skills fit whole in the shop
      // (owner, 6.12.2026); the full description is a tap away.
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: affordable ? Palette.accent : Palette.outline,
          width: affordable ? 3 : 2.5,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          // Everything but the buy button opens the details (playtest: the
          // descriptions were cut and the full text was nowhere).
          Expanded(
            child: GestureDetector(
              key: Key('skill-info-$id'),
              behavior: HitTestBehavior.opaque,
              onTap: () => showSkillInfo(context, c, id),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      EmojiCard(
                        art: skillArt[id]!,
                        size: 44,
                        badge: level > 0 ? '$level' : null,
                      ),
                      // 🔒 N: levels that survive the paradox (R-PRES-5a).
                      if (keptLevels(c, id) > 0)
                        Positioned(
                          left: -4,
                          bottom: -4,
                          child: _KeptBadge(
                            levels: keptLevels(c, id),
                            habit: c.engine.activeHabits.contains(id),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Long names shrink rather than wrap.
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  skillName(l, id),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Palette.outline.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                        _EffectLines(
                          effect: maxed
                              ? l.skillEffectMax(label, now)
                              : l.skillEffect(label, now, next),
                          blurb: skillDescription(l, id),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          BuyButton(
            key: Key('skill-$id'),
            // What the tap buys (playtest: a bare "Level 0/10" on the
            // button read as a score).
            label: maxed ? null : l.skillBuyLevel('${level + 1}'),
            price: maxed ? l.skillMaxed : f.price(cost!),
            res: maxed ? null : Res.tiki,
            enabled: affordable,
            onPressed: () => c.buySkill(id),
          ),
        ],
      ),
    );
  }
}

/// The effect "now → next" and one line of the description; a long effect
/// takes both lines instead (shrunk to one it was unreadable), so a tile
/// keeps its height and two fit whole in the shop. The full description
/// is a tap away.
class _EffectLines extends StatelessWidget {
  const _EffectLines({required this.effect, required this.blurb});
  final String effect;
  final String blurb;

  static const _effect = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Palette.perfectText,
  );

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Measured as ResText lays it out: the same spans, the icons as
        // placeholders of their size.
        final spans = resSpans(effect, iconSize: _effect.fontSize!);
        final icons = spans.whereType<WidgetSpan>().length;
        final iconW = scaler.scale(_effect.fontSize! * 1.25);
        final tp = TextPainter(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style.merge(_effect),
            children: [
              for (final sp in spans)
                sp is WidgetSpan ? const WidgetSpan(child: SizedBox()) : sp,
            ],
          ),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        );
        tp.setPlaceholderDimensions([
          for (var i = 0; i < icons; i++)
            PlaceholderDimensions(
              size: Size(iconW, iconW),
              alignment: PlaceholderAlignment.middle,
            ),
        ]);
        tp.layout(maxWidth: box.maxWidth);
        final long = tp.didExceedMaxLines;
        tp.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResText(
              effect,
              maxLines: long ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: _effect.copyWith(height: long ? 1.15 : null),
            ),
            if (!long)
              ResText(
                blurb,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  color: Palette.outline.withValues(alpha: 0.7),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LockedSkill extends StatelessWidget {
  const _LockedSkill({required this.controller, required this.id});
  final GameController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final reveal =
        c.balance.skill(id).baseCost * c.balance.ui.skillRevealFraction;
    return Opacity(
      opacity: 0.75,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.outline, width: 2.5),
        ),
        child: Row(
          children: [
            EmojiCard(art: skillArt[id]!, size: 44, locked: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.lockedName,
                    style: const TextStyle(
                      fontFamily: Fonts.display,
                      fontSize: 18,
                    ),
                  ),
                  ResText(
                    l.skillLockedHint(f.price(reveal)),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Palette.outline.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a PERFECT pays right now (without combo), and how many seconds of
/// the clocks' income that is: tells whether tapping is worth it.
String _perfectNow(GameController c, AppLocalizations l, Fmt f) {
  final pay = c.engine.hitPayout(const Grade(Tier.perfect, 0));
  final ps = c.engine.passive();
  if (ps <= 0) return l.perfectNow(f.n(pay));
  final secs = (pay / ps).toStringAsFixed(pay / ps < 10 ? 1 : 0);
  return l.perfectNowSeconds(
    f.n(pay),
    secs.replaceAll('.', l.decimalSeparator),
  );
}

/// Levels of [id] that survive the next paradox.
int keptLevels(GameController c, String id) => c.engine.keptLevels(id);

/// A small padlock with the levels kept through the paradox; a pin when
/// the skill is in a Habit slot and keeps them all (R-PRES-5b).
class _KeptBadge extends StatelessWidget {
  const _KeptBadge({required this.levels, this.habit = false});
  final int levels;
  final bool habit;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('skill-kept'),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.outline, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            habit ? Icons.push_pin_rounded : Icons.lock_rounded,
            size: 12,
            color: habit ? Palette.accent : Palette.outline,
          ),
          const SizedBox(width: 2),
          Text(
            '$levels',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// A skill's details: everything the card has to cut short (docs/04).
Future<void> showSkillInfo(BuildContext context, GameController c, String id) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final f = Fmt.of(context, c);
        final cfg = c.balance.skill(id);
        final level = c.econ.level(id);
        final maxed = level >= cfg.maxLevel;
        final cost = c.econ.skillCost(id);
        final (now, next) = skillEffectValues(l, c.econ, id, level);
        final label = skillLabel(l, id);
        final share = c.engine.keptSkillShare();
        final slots = c.engine.habitSlots();
        final habit = c.engine.activeHabits.contains(id);
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Palette.outline, width: 3),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EmojiCard(
                      art: skillArt[id]!,
                      size: 64,
                      badge: level > 0 ? '$level' : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skillName(l, id),
                            style: const TextStyle(
                              fontFamily: Fonts.display,
                              fontSize: 22,
                            ),
                          ),
                          Text(l.skillLevel(level, cfg.maxLevel)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ResText(
                  maxed
                      ? l.skillEffectMax(label, now)
                      : l.skillEffect(label, now, next),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Palette.perfectText,
                  ),
                ),
                if (id == 'power' || id == 'echo')
                  ResText(
                    _perfectNow(c, l, f),
                    key: Key('perfect-now-$id'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 6),
                // What survives the paradox (R-PRES-5a).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      habit
                          ? Icons.push_pin_rounded
                          : share > 0
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      size: 16,
                      color: habit ? Palette.accent : Palette.outline,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        habit
                            ? l.skillKeptHabit
                            : share > 0
                            ? l.skillKeptInfo(
                                '${keptLevels(c, id)}',
                                '${(share * 100).round()}',
                              )
                            : l.skillKeptNone,
                        key: const Key('skill-kept-info'),
                        style: const TextStyle(fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
                // Habit slots (R-PRES-5b): this skill keeps everything.
                if (slots > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: OutlinedButton.icon(
                      key: const Key('skill-habit'),
                      onPressed: () => c.toggleHabit(id),
                      icon: Icon(
                        habit
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        size: 18,
                      ),
                      label: Text(
                        habit
                            ? l.skillHabitRemove
                            : c.engine.activeHabits.length < slots
                            ? l.skillHabitAdd(
                                '${c.engine.activeHabits.length}',
                                '$slots',
                              )
                            : l.skillHabitMove(
                                skillName(l, c.engine.activeHabits.first),
                              ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                ResText(
                  skillInfo(l, id, shieldHits: c.engine.shieldRechargeHits()),
                  key: const Key('skill-info-text'),
                  style: const TextStyle(fontSize: 14.5, height: 1.35),
                ),
                const SizedBox(height: 16),
                Center(
                  child: BuyButton(
                    key: const Key('skill-info-buy'),
                    label: maxed ? null : l.skillBuyLevel('${level + 1}'),
                    price: maxed ? l.skillMaxed : f.price(cost!),
                    res: maxed ? null : Res.tiki,
                    enabled: cost != null && cost <= c.state.tiki,
                    minWidth: 160,
                    onPressed: () => c.buySkill(id),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
