import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/ad_offers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/upgrade_texts.dart';
import '../providers.dart';
import '../catalog.dart';
import '../format.dart';
import '../game_controller.dart';
import '../theme.dart';
import '../widgets/ad_offer_sheet.dart';
import 'gain_float.dart';
import '../widgets/buy_button.dart';
import '../widgets/emoji_card.dart';
import '../widgets/springs.dart';
import '../widgets/coach.dart';
import '../widgets/res_text.dart';

/// How many clocks one tap buys (R-GEN-2): 1, 10, 100, up to the next
/// free bonus (R-ULEP-1, like "Next" in other idle games), or as many as
/// the Tiki pay for.
enum BuyAmount { one, ten, hundred, next, max }

/// The "Clocks" tab: revealed generators, then one silhouette (R-GEN-4).
class GeneratorList extends StatefulWidget {
  const GeneratorList({
    super.key,
    required this.controller,
    required this.amount,
    this.onOpenPerks,
  });

  final GameController controller;
  final BuyAmount amount;

  /// Opens the paradox perks, where the key to a locked clock is.
  final VoidCallback? onOpenPerks;

  @override
  State<GeneratorList> createState() => _GeneratorListState();
}

class _GeneratorListState extends State<GeneratorList> {
  /// Generators already on show; one that joins later gets the reveal
  /// flash (docs/04 §3 "Nowy generator odkryty"). Null until first build,
  /// so nothing flashes at launch.
  Set<String>? _seen;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final amount = widget.amount;
    final ids = <String>[];
    String? silhouette;
    for (final g in c.balance.generators) {
      if (!c.econ.generatorUnlocked(g.id)) continue;
      final i = c.balance.generators.indexOf(g);
      final prevOwned =
          i == 0 || c.econ.owned(c.balance.generators[i - 1].id) > 0;
      if (prevOwned || c.econ.owned(g.id) > 0) {
        ids.add(g.id);
      } else {
        silhouette = g.id;
        break;
      }
    }
    final total = c.engine.passive();
    // One bag offer, on the newest clock the player is saving for.
    final bagId = ids.lastWhere(
      (id) => c.econ.generatorCost(id) > c.state.tiki,
      orElse: () => '',
    );
    final seen = _seen ??= ids.toSet();
    final fresh = ids.where((id) => !seen.contains(id)).toSet();
    seen.addAll(ids);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        for (final id in ids)
          _RevealFlash(
            key: ValueKey(id),
            active: fresh.contains(id),
            reduceMotion: c.settings.reduceMotion,
            child: _GeneratorTile(
              controller: c,
              id: id,
              amount: amount,
              totalIncome: total,
              offerBag: id == bagId,
            ),
          ),
        if (silhouette != null)
          _LockedTile(controller: c, id: silhouette)
        else if (c.lockedClock case final locked?)
          // Behind a perk: locked, and where its key is (R-PETLA-1).
          GestureDetector(
            key: Key('locked-${locked.id}'),
            onTap: widget.onOpenPerks,
            child: _LockedTile(controller: c, id: locked.id, keyed: true),
          ),
      ],
    );
  }
}

/// A white flash and a pop when a generator first appears.
class _RevealFlash extends StatefulWidget {
  const _RevealFlash({
    super.key,
    required this.active,
    required this.reduceMotion,
    required this.child,
  });
  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  State<_RevealFlash> createState() => _RevealFlashState();
}

class _RevealFlashState extends State<_RevealFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _a.forward(from: 0);
  }

  @override
  void didUpdateWidget(_RevealFlash old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _a.forward(from: 0);
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (context, child) {
        final k = _a.value;
        if (k >= 1) return child!;
        final pop = 1 + 0.06 * math.sin(k * math.pi);
        final flash = widget.reduceMotion ? 0.0 : (1 - k) * 0.85;
        return Transform.scale(
          scale: pop,
          child: Stack(
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: flash),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GeneratorTile extends StatelessWidget {
  const _GeneratorTile({
    required this.controller,
    required this.id,
    required this.amount,
    required this.totalIncome,
    required this.offerBag,
  });

  final GameController controller;
  final String id;
  final BuyAmount amount;
  final double totalIncome;
  final bool offerBag;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, c);
    final owned = c.econ.owned(id);
    final count = switch (amount) {
      BuyAmount.one => 1,
      BuyAmount.ten => 10,
      BuyAmount.hundred => 100,
      // All bonuses reached: one at a time.
      BuyAmount.next => (c.econ.nextMilestone(id) ?? owned + 1) - owned,
      BuyAmount.max => c.econ.maxAffordable(id, c.state.tiki).clamp(1, 1 << 30),
    };
    final price = c.econ.bulkCost(id, count);
    final affordable = price <= c.state.tiki;
    final unit = c.econ.unitRate(id) * c.econ.permanentMultiplier();
    final rate = unit * owned;
    final bag = offerBag ? _bagButton(context, c) : null;
    // Unowned: what it earns first, the joke second (playtest: "what does
    // buying Grandpa do?").
    final sub = owned == 0
        ? l.generatorEarnsEach(f.n(unit))
        : [
            l.unitRate(f.n(unit)),
            // All of this clock together (playtest: "% of income" and
            // "windows ×1.06" told the player nothing; the skills' gain is
            // already in the rate).
            l.generatorTotal(f.perSecond(rate)),
          ].join(' · ');
    final small = TextStyle(
      fontSize: 12.5,
      height: 1.2,
      color: Palette.outline.withValues(alpha: 0.7),
    );
    return _TileFrame(
      child: Row(
        children: [
          // Tap the clock for its full card (playtest 25: long
          // descriptions were cut off).
          GestureDetector(
            key: Key('gen-info-$id'),
            onTap: () => showGeneratorInfo(context, c, id),
            child: EmojiCard(
              art: generatorArt[id]!,
              size: 44,
              badge: owned > 0 ? f.n(owned.toDouble()) : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            // What a purchase added pops up here, between the picture and
            // the button (owner, 6.12.2026).
            child: GainFloat(
              controller: c,
              id: id,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showGeneratorInfo(context, c, id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Long names (EN, small screens) shrink rather than cut.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        generatorName(l, id),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    // One line on narrow screens too (shrinks, never wraps),
                    // so two clocks fit whole in the shop.
                    if (owned > 0)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(sub, maxLines: 1, style: small),
                      )
                    else
                      Text(sub, style: small),
                    // The joke on its own lines, never cut.
                    if (owned == 0)
                      ResText(
                        generatorDescription(l, id),
                        key: Key('gen-desc-$id'),
                        style: small.copyWith(fontStyle: FontStyle.italic),
                      ),
                    if (owned > 0) _MilestoneBar(controller: c, id: id),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (!affordable && bag != null) ...[bag, const SizedBox(width: 6)],
          KeyedSubtree(
            // The tutorial's "buy Grandpa" step points here (R-TUT-1).
            key: id == c.balance.generators.first.id
                ? CoachTargets.grandpaBuy
                : null,
            child: BuyButton(
              key: Key('buy-$id'),
              label: amount == BuyAmount.one ? null : '×$count',
              price: f.price(price),
              res: Res.tiki,
              enabled: affordable,
              onPressed: () => c.buyGenerators(id, count),
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress to the clock's next free ×2 (R-ULEP-1): "7/10 → ×2".
class _MilestoneBar extends StatelessWidget {
  const _MilestoneBar({required this.controller, required this.id});
  final GameController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final owned = c.econ.owned(id);
    final next = c.econ.nextMilestone(id);
    final last = c.econ.lastMilestone(id);
    final k = next == null ? 1.0 : (owned - last) / (next - last);
    final mult = Fmt.of(context, c).round(c.econ.milestoneMultiplier(id));
    return Padding(
      // The tutorial's bonus tip points at the first clock's bar.
      key: id == c.balance.generators.first.id
          ? CoachTargets.milestoneBar
          : null,
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: Key('milestone-$id'),
                value: k.clamp(0.0, 1.0),
                minHeight: 7,
                color: Palette.perfect,
                backgroundColor: Palette.outline.withValues(alpha: 0.12),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // The auto buyer is filling this bar (docs/02 §9.3).
          if (c.state.autoBuyerOn && c.state.autoTarget == id) ...[
            Image.asset(
              EmojiArt.path('icons/kupno'),
              key: Key('auto-target-$id'),
              width: 14,
              height: 14,
            ),
            const SizedBox(width: 3),
          ],
          // Shrinks rather than overflows on a narrow card.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                next == null
                    ? l.milestoneMax
                    : l.milestoneProgress('$owned', '$next', mult),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Palette.perfectText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedTile extends StatelessWidget {
  const _LockedTile({
    required this.controller,
    required this.id,
    this.keyed = false,
  });
  final GameController controller;
  final String id;

  /// Behind a perk rather than the previous clock.
  final bool keyed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Opacity(
      opacity: 0.75,
      child: _TileFrame(
        child: Row(
          children: [
            EmojiCard(art: generatorArt[id]!, size: 44, locked: true),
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
                  Text(
                    keyed ? l.lockedKeyHint : l.lockedHint,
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

class _TileFrame extends StatelessWidget {
  const _TileFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Compact so two clocks fit whole in the shop (owner, 4.12.2026).
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.outline, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }
}

/// adBag (U-23): "📺 +5 min" on a card the player cannot afford yet.
Widget? _bagButton(BuildContext context, GameController c) {
  if (!c.ads.available(AdOffer.bag, c.wallMs())) return null;
  c.adOfferShown(AdOffer.bag);
  final l = AppLocalizations.of(context);
  final ads = ProviderScope.containerOf(context).read(rewardedAdsProvider);
  return GestureDetector(
    key: const Key('ad-bag'),
    onTap: () => offerAd(context, c, AdOffer.bag, ads),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Palette.perfect,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Palette.outline, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(EmojiArt.path('icons/ad_tv'), width: 18, height: 18),
          Text(
            l.adBag((c.balance.ads.bagProductionSeconds / 60).round()),
            style: const TextStyle(fontFamily: Fonts.display, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

/// A clock's full card: name, the whole description, what it earns.
Future<void> showGeneratorInfo(
  BuildContext context,
  GameController c,
  String id,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      final l = AppLocalizations.of(context);
      final f = Fmt.of(context, c);
      final owned = c.econ.owned(id);
      final unit = c.econ.unitRate(id) * c.econ.permanentMultiplier();
      return Container(
        key: const Key('gen-info-sheet'),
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
                    art: generatorArt[id]!,
                    size: 64,
                    badge: owned > 0 ? f.n(owned.toDouble()) : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      generatorName(l, id),
                      style: const TextStyle(
                        fontFamily: Fonts.display,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ResText(
                generatorDescription(l, id),
                style: const TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l.generatorEarnsEach(f.n(unit)),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Palette.perfectText,
                ),
              ),
              if (owned > 0)
                Text(
                  l.generatorTotal(f.perSecond(unit * owned)),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 12),
              // Mainspring level and the clock's traits (docs/12 R-SPR-5,
              // docs/18), then every bonus with its name and joke
              // (R-ULEP-2, playtest 25): one scroll, so two traits with
              // their jokes never push the card off a small screen.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (clockLevelCard(context, c, id) case final lv?) ...[
                        lv,
                        const SizedBox(height: 12),
                      ],
                      _GeneratorBonuses(controller: c, id: id),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The milestones of one clock and the synergies it takes part in.
class _GeneratorBonuses extends StatelessWidget {
  const _GeneratorBonuses({required this.controller, required this.id});
  final GameController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final owned = c.econ.owned(id);
    final mult = Fmt.of(context, c).round(c.econ.milestoneMultiplier(id));
    final syns = [
      for (final s in c.balance.synergies)
        if (s.a == id || s.b == id) s,
    ];
    const header = TextStyle(fontFamily: Fonts.display, fontSize: 17);
    final dim = Palette.outline.withValues(alpha: 0.6);
    return Column(
      key: const Key('gen-bonuses'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.generatorBonuses, style: header),
        const SizedBox(height: 4),
        for (final (i, need) in c.econ.milestoneThresholds(id).indexed)
          Padding(
            key: Key('gen-bonus-$i'),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Opacity(
              opacity: owned >= need ? 1 : 0.55,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    owned >= need
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: owned >= need ? Palette.perfectText : dim,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Not reached yet: only what it takes; the name and
                        // the joke are the surprise (playtest 25).
                        Text(
                          l.generatorBonusLine(
                            '$need',
                            owned >= need
                                ? upgradeTexts(l, id, i + 1)?.$1 ?? roman(i)
                                : '???',
                            mult,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (owned >= need)
                          if (upgradeTexts(l, id, i + 1)?.$2 case final d?)
                            Text(
                              d,
                              style: const TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (syns.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(l.generatorSynergies, style: header),
          for (final s in syns)
            Padding(
              key: Key('gen-synergy-${s.id}'),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Builder(
                builder: (context) {
                  final other = s.a == id ? s.b : s.a;
                  final pct = (s.a == id ? s.aPerB : s.bPerA) * 100;
                  final on = c.econ.synergyActive(s);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // Named before it is on too: a "???" told the
                        // player nothing (playtest).
                        on
                            ? l.generatorSynergyOn(synergyName(l, s.id))
                            : synergyName(l, s.id),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l.generatorSynergyEffect(
                          pct >= 1
                              ? pct.toStringAsFixed(0)
                              : pct
                                    .toStringAsFixed(1)
                                    .replaceAll('.', l.decimalSeparator),
                          generatorName(l, other),
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (!on)
                        Text(
                          l.generatorSynergyNeeds(
                            '${s.requires}',
                            generatorName(l, s.a),
                            '${c.econ.owned(s.a)}',
                            generatorName(l, s.b),
                            '${c.econ.owned(s.b)}',
                          ),
                          style: TextStyle(fontSize: 12.5, color: dim),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ],
    );
  }
}
