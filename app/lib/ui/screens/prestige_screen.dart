import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/buy_button.dart';
import '../widgets/choice_dialog.dart';
import '../widgets/emoji_card.dart';
import '../widgets/game_card.dart';
import 'loop_screen.dart';
import 'sheet.dart';
import '../widgets/res_text.dart';

/// Time paradox (docs/02 §9): Chronons, the rewind button, the perks.
Future<void> showPrestige(BuildContext context, GameController c) {
  c.engine.settlePerks();
  return showGameSheet(
    context,
    c,
    title: (l) => l.prestigeTitle,
    builder: (context) => _Prestige(controller: c),
    // A Habit slot left empty costs levels: ask first (R-PRES-5c).
    holdClose: () => c.rewindPending && c.engine.habitForgotten.isNotEmpty,
    confirmClose: (context) => _startWithoutHabit(context, c),
    // Closing the sheet while choosing perks starts the new run too, and
    // from here on the perks are for keeps (R-PRES-7).
  ).whenComplete(() {
    c.engine.settlePerks();
    c.finishPrestige();
  });
}

/// "A Habit slot is free": what would be lost, and the way back to the
/// picker. True only for "start without one".
Future<bool> _startWithoutHabit(BuildContext context, GameController c) async {
  final l = AppLocalizations.of(context);
  final lost = c.engine.habitForgotten;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => ChoiceDialogFrame(
      key: const Key('habit-forgot'),
      art: perkArt['habit1'],
      title: l.habitForgotTitle,
      body: l.habitForgotBody,
      extra: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final id in lost.take(4))
            Semantics(
              label: skillName(l, id),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmojiCard(art: skillArt[id]!, size: 46),
                  const SizedBox(height: 5),
                  _LevelChange(
                    from: c.econ.level(id),
                    to: c.engine.keptLevels(id),
                  ),
                ],
              ),
            ),
        ],
      ),
      yes: l.habitForgotPick,
      no: l.habitForgotStart,
      yesKey: const Key('habit-forgot-pick'),
      noKey: const Key('habit-forgot-start'),
      onYes: () => Navigator.pop(context, false),
      onNo: () => Navigator.pop(context, true),
    ),
  );
  return go ?? false;
}

const _lilac = Color(0xFFE2D2FF);
const _mint = Color(0xFFDDF7EC);
const _soft = Color(0xB82B2D42);

/// "12 → 6": the levels before and after the paradox.
class _LevelChange extends StatelessWidget {
  const _LevelChange({required this.from, required this.to});
  final int from;
  final int to;

  @override
  Widget build(BuildContext context) => Text(
    '$from → $to',
    style: const TextStyle(
      fontFamily: Fonts.display,
      fontSize: 13,
      height: 1.1,
      color: Palette.perfectText,
    ),
  );
}

class _Prestige extends StatelessWidget {
  const _Prestige({required this.controller});
  final GameController controller;

  Future<void> _rewind(BuildContext context) async {
    final l = AppLocalizations.of(context);
    Future<bool> ask(String text) => showChoiceDialog(
      context,
      art: const EmojiArt('icons/chronony', _lilac),
      body: text,
      yes: l.yes,
      no: l.cancel,
      yesKey: const Key('confirm-yes'),
    );
    // R-PRES-6: two confirmations.
    if (!await ask(l.prestigeConfirm1)) return;
    if (!context.mounted || !await ask(l.prestigeConfirm2)) return;
    if (!context.mounted) return;
    controller.rewindEffects();
    await showRewindAnimation(
      context,
      reduceMotion: controller.settings.reduceMotion,
    );
    // Chronons and Shards now; the run resets when the player has spent
    // the Shards (R-PRES-6a).
    controller.beginPrestige();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final pending = c.rewindPending;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            children: [
              // Between the runs only the choices that shape the next one.
              if (!pending) LoopCard(controller: c),
              if (pending) _Rewound(controller: c) else _wallet(context),
              const SizedBox(height: 12),
              if (!pending) _offer(context),
              // Habits bought just now can be filled before the reset
              // (R-PRES-5b); otherwise they would wait a whole run.
              if (pending && c.engine.habitSlots() > 0)
                _HabitPicker(controller: c),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.perksTitle,
                      style: const TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  // The Watchmaker's trait: the prices are already lower.
                  if (c.econ.trait('watchmaker', 'perkCost') case final k?)
                    Text(
                      l.perkDiscount('${((1 - k) * 100).round()}%'),
                      key: const Key('perk-discount'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF137A70),
                      ),
                    ),
                ],
              ),
              // Always there, so buying does not push the list under a thumb.
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  l.perkUndoHint,
                  key: const Key('perk-undo-hint'),
                  style: const TextStyle(fontSize: 13, color: _soft),
                ),
              ),
              const SizedBox(height: 10),
              for (final f in _families(c)) _PerkTile(controller: c, ids: f),
            ],
          ),
        ),
        if (pending) _footer(context),
      ],
    );
  }

  /// The perks in the file's order, the tiers of one perk (I, II, III)
  /// together on one card.
  static List<List<String>> _families(GameController c) {
    final out = <String, List<String>>{};
    for (final p in c.balance.prestige.perks) {
      (out[p.id.replaceFirst(RegExp(r'\d+$'), '')] ??= []).add(p.id);
    }
    return [...out.values];
  }

  /// What the player has: Chronons with the income they give, and Shards.
  Widget _wallet(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Purse(
              key: const Key('prestige-chronons'),
              res: Res.chronon,
              count: c.state.chronons,
              label: l.chrononsLabel,
              note: l.prestigeIncome(f.mult(c.econ.chrononMultiplier())),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Purse(
              key: const Key('prestige-shards'),
              res: Res.shard,
              count: c.state.shards,
              label: l.shardsLabel,
            ),
          ),
        ],
      ),
    );
  }

  /// What rewinding pays now, and the way to the next Chronon.
  Widget _offer(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final s = c.state;
    final gain = c.econ.prestigeGain();
    final next = c.econ.chrononsTotalFor(s.earnedTotal) + 1;
    double tikiFor(int n) =>
        c.balance.prestige.divisor *
        math.pow(n, c.balance.prestige.root).toDouble();
    final from = tikiFor(next - 1), to = tikiFor(next);
    return GameCard(
      color: _lilac,
      raised: true,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        children: [
          if (gain > 0) ...[
            Text(
              l.prestigeGain(gain),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: Fonts.display,
                fontSize: 21,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Palette.perfectSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Palette.outline, width: 2),
              ),
              child: Text(
                l.prestigeGainMult(
                  f.mult(c.econ.chrononMultiplier()),
                  f.mult(c.econ.chrononMultiplier(s.chronons + gain)),
                ),
                key: const Key('prestige-gain-mult'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 16,
                  color: Palette.perfectText,
                ),
              ),
            ),
            if (c.econ.coinChance > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ResText(
                  l.coinChance(
                    '${(c.econ.coinChance * 100).round()}%',
                    '${(c.econ.coinBonus * 100).round()}%',
                  ),
                  key: const Key('prestige-coin-chance'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: 14),
          ],
          GameProgressBar(
            value: (s.earnedTotal - from) / (to - from),
            color: const Color(0xFF8E63F5),
          ),
          const SizedBox(height: 5),
          ResText(
            l.prestigeNext(f.n(to - s.earnedTotal)),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          BuyButton(
            key: const Key('prestige-go'),
            price: l.prestigeButton,
            enabled: gain > 0,
            minWidth: 200,
            onPressed: () => _rewind(context),
          ),
        ],
      ),
    );
  }

  /// Stays on screen while the perks scroll: the Shards left and the way
  /// into the new run.
  Widget _footer(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 13),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFBF2),
        border: Border(top: BorderSide(color: Palette.outline, width: 2.5)),
      ),
      child: Row(
        children: [
          const ResIcon(Res.shard, size: 28),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              label: l.shardsLabel,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${controller.state.shards}',
                  key: const Key('prestige-shards-left'),
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          BuyButton(
            key: const Key('prestige-start'),
            price: l.prestigeStartRun,
            enabled: true,
            celebrate: false,
            minWidth: 180,
            // Asks first when a Habit slot is left empty (R-PRES-5c).
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

/// One currency: its icon, how much, and what it does.
class _Purse extends StatelessWidget {
  const _Purse({
    super.key,
    required this.res,
    required this.count,
    required this.label,
    this.note,
  });
  final Res res;
  final int count;
  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) => GameCard(
    padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
    child: Row(
      children: [
        ResIcon(res, size: 38),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 24,
                    height: 1.1,
                  ),
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (note != null)
                Text(
                  note!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Palette.perfectText,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Between paying out and resetting: what the paradox gave.
class _Rewound extends StatelessWidget {
  const _Rewound({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GameCard(
      color: _lilac,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              const ResIcon(Res.chronon, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResText(
                      l.prestigePendingTitle(controller.lastPrestigeGain),
                      style: const TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: 19,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ResText(
                      l.prestigePendingBody,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Schrödinger's cat: the coin of this paradox (docs/18).
          if (controller.engine.lastCoin != null) ...[
            const SizedBox(height: 10),
            _CoinResult(controller: controller),
          ],
        ],
      ),
    );
  }
}

/// The cat's coin (docs/18): won or lost, with the cat.
class _CoinResult extends StatelessWidget {
  const _CoinResult({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final won = controller.engine.lastCoin ?? 0;
    return Container(
      key: const Key('prestige-coin'),
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: won > 0 ? const Color(0xFFFFF3C4) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.outline, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmojiCard(art: generatorArt['schrodinger']!, size: 34),
          const SizedBox(width: 8),
          Flexible(
            child: ResText(
              won > 0 ? l.coinWon(won) : l.coinLost,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Which skills keep every level through this paradox (R-PRES-5b): each
/// with its icon and what the paradox leaves of it.
class _HabitPicker extends StatelessWidget {
  const _HabitPicker({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final skills = [
      for (final s in c.balance.skills)
        if (c.econ.level(s.id) > 0) s.id,
    ]..sort((a, b) => c.econ.level(b).compareTo(c.econ.level(a)));
    return GameCard(
      color: const Color(0xFFFFF1C4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EmojiCard(art: perkArt['habit1']!, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.prestigeHabitTitle(
                        '${c.engine.activeHabits.length}',
                        '${c.engine.habitSlots()}',
                      ),
                      style: const TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: 18,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      l.prestigeHabitHint,
                      style: const TextStyle(fontSize: 13, height: 1.25),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 8.0;
              final n = math.max(2, (box.maxWidth / 104).floor());
              final w = (box.maxWidth - gap * (n - 1)) / n;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final id in skills)
                    SizedBox(
                      width: w,
                      child: _HabitTile(controller: c, id: id),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.controller, required this.id});
  final GameController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final on = c.engine.activeHabits.contains(id);
    final level = c.econ.level(id);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        key: Key('habit-$id'),
        behavior: HitTestBehavior.opaque,
        onTap: () => c.toggleHabit(id),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 7),
          decoration: BoxDecoration(
            color: on ? Palette.perfect : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: on
                  ? Palette.outline
                  : Palette.outline.withValues(alpha: .3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              EmojiCard(art: skillArt[id]!, size: 42),
              const SizedBox(height: 5),
              // Room for two lines, so the tiles of a row stay even.
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(12.5) * 2.4,
                child: Center(
                  child: FitLabel(
                    skillName(l, id),
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              if (on)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.push_pin_rounded,
                      size: 13,
                      color: Palette.outline,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$level',
                      style: const TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: 13,
                        height: 1.1,
                      ),
                    ),
                  ],
                )
              else
                _LevelChange(from: level, to: c.engine.keptLevels(id)),
            ],
          ),
        ),
      ),
    );
  }
}

/// One perk; its tiers (I, II, III) share a card that offers the next one.
class _PerkTile extends StatelessWidget {
  const _PerkTile({required this.controller, required this.ids});
  final GameController controller;
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final owned = [
      for (final p in ids)
        if (c.state.perks.contains(p)) p,
    ];
    final all = owned.length == ids.length;
    final id = all ? ids.last : ids.firstWhere((p) => !owned.contains(p));
    final cfg = c.balance.perk(id);
    // A perk behind another one stays a mystery until that one is bought
    // (the Altar of Chronos behind the cat box), like other locked things.
    final hidden = !all && !c.engine.perkAvailable(id);
    final undo = owned.where(c.engine.canUndoPerk).lastOrNull;
    final cost = c.econ.perkCost(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GameCard(
        color: all
            ? _mint
            : hidden
            ? const Color(0xFFF1EADD)
            : Colors.white,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            EmojiCard(art: perkArt[id]!, size: 48, locked: hidden),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hidden ? '???' : perkName(l, id),
                    style: const TextStyle(
                      fontFamily: Fonts.display,
                      fontSize: 16,
                      height: 1.2,
                    ),
                  ),
                  if (ids.length > 1) _pips(owned.length),
                  // The tier owned, then what the next one makes of it.
                  if (!all && owned.isNotEmpty)
                    ResText(
                      '✓ ${perkDescription(l, owned.last)}',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        color: _soft,
                      ),
                    ),
                  if (hidden)
                    Text(
                      l.perkRequires(perkName(l, cfg.requires!)),
                      style: const TextStyle(fontSize: 13, height: 1.25),
                    )
                  else
                    ResText(
                      perkDescription(l, id),
                      style: const TextStyle(fontSize: 13, height: 1.25),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                if (all)
                  Container(
                    key: Key('perk-$id'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: Color(0xFF137A70),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.perkOwned,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF137A70),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  BuyButton(
                    key: Key('perk-$id'),
                    price: '$cost',
                    res: Res.shard,
                    enabled: !hidden && c.state.shards >= cost,
                    minWidth: 76,
                    onPressed: () => c.buyPerk(id),
                  ),
                if (undo != null) _undo(l, undo),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// A dot per tier, filled for the ones owned.
  Widget _pips(int have) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        for (var i = 0; i < ids.length; i++)
          Container(
            width: 16,
            height: 8,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: i < have ? Palette.great : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Palette.outline, width: 1.5),
            ),
          ),
      ],
    ),
  );

  Widget _undo(AppLocalizations l, String id) => Semantics(
    button: true,
    child: GestureDetector(
      key: Key('perk-undo-$id'),
      behavior: HitTestBehavior.opaque,
      onTap: () => controller.undoPerk(id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 11, 6, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.undo_rounded, size: 17, color: Palette.outline),
            const SizedBox(width: 3),
            Text(
              l.perkUndo,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// R-PRES-6: the screen "rewinds": digits spin back to 0, then a white
/// flash.
Future<void> showRewindAnimation(
  BuildContext context, {
  bool reduceMotion = false,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => _Rewind(reduceMotion: reduceMotion),
  );
}

class _Rewind extends StatefulWidget {
  const _Rewind({required this.reduceMotion});
  final bool reduceMotion;

  @override
  State<_Rewind> createState() => _RewindState();
}

class _RewindState extends State<_Rewind> with SingleTickerProviderStateMixin {
  late final AnimationController _a =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1800),
        )
        ..forward().whenComplete(() {
          if (mounted) Navigator.of(context).pop();
        });

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final k = _a.value;
        final spin = Curves.easeIn.transform(math.min(1, k / 0.8));
        final shown = 99.99 * (1 - spin);
        final flash = widget.reduceMotion || k < 0.8
            ? 0.0
            : (k < 0.9 ? (k - 0.8) / 0.1 : (1 - k) / 0.1);
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Palette.outline.withValues(alpha: 0.85)),
            Center(
              child: Transform.rotate(
                // Calm mode: the digits run down without spinning.
                angle: widget.reduceMotion ? 0 : -spin * math.pi * 6,
                child: Text(
                  shown.toStringAsFixed(2).padLeft(5, '0'),
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 72,
                    color: Palette.neonCyan,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: ColoredBox(
                color: Colors.white.withValues(alpha: flash.clamp(0.0, 1.0)),
              ),
            ),
          ],
        );
      },
    );
  }
}
