import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ads/rewarded_ads.dart';
import '../../engine/ad_offers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../catalog.dart';
import '../format.dart';
import '../game_controller.dart';
import '../providers.dart';
import '../theme.dart';
import 'ad_offer_sheet.dart';
import 'burst.dart';
import 'buy_button.dart';

String clockText(double seconds) {
  final t = seconds.ceil();
  final h = t ~/ 3600;
  final m = (t % 3600) ~/ 60;
  final s = t % 60;
  return h > 0
      ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
      : '$m:${s.toString().padLeft(2, '0')}';
}

/// Turbo ×2 or the Golden second as one small round button over the arena
/// (owner, 3.12.2026: no names, small). A 📺 badge says an ad can be
/// watched now; Turbo running shows a ring that empties with its time and
/// the time under it; a cooldown shows its time instead. They sit outside
/// the tap area of the clock so nobody hits an ad by accident (U-22).
class AdOfferButton extends ConsumerWidget {
  const AdOfferButton({
    super.key,
    required this.controller,
    required this.offer,
  });
  final GameController controller;

  /// [AdOffer.turbo] or [AdOffer.golden].
  final AdOffer offer;

  /// As big as the round header buttons (owner, 3.12.2026).
  static const size = 38.0;
  static const _captionH = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = controller;
    if (!c.ads.unlocked || !c.state.tutorialDone) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    final ads = ref.watch(rewardedAdsProvider);
    final now = c.wallMs();
    final turbo = offer == AdOffer.turbo;
    final avail = c.ads.available(offer, now);
    if (avail) c.adOfferShown(offer);
    final can = avail && ads.isReady;
    final loading = avail && !ads.isReady && ads.isLoading;
    final cd = c.ads.cooldownLeftMs(offer, now);
    final left = turbo ? c.state.turboLeft : 0.0;
    final active = left > 0;
    // "Cloudy day": no golden second in this loop (R-PETLA-4).
    final cloudy = !turbo && c.engine.goldenBlocked;
    final caption = active
        ? clockText(left)
        : cd > 0
        ? clockText(cd / 1000)
        : cloudy
        ? '☁'
        : turbo
        ? '×2'
        : null;
    final ring = (left / c.balance.ads.turboMaxStock).clamp(0.0, 1.0);
    final button = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: active
                ? Palette.paper
                : can
                ? Palette.perfect
                : Colors.white.withValues(alpha: 0.6),
            shape: BoxShape.circle,
            border: Border.all(color: Palette.outline, width: 2),
          ),
          child: Image.asset(
            EmojiArt.path(turbo ? 'high_voltage' : 'glowing_star'),
          ),
        ),
        // Turbo's time left of the most it can stock.
        if (active)
          Positioned.fill(
            child: CircularProgressIndicator(
              key: Key('${offer.name}-ring'),
              value: ring,
              strokeWidth: 4,
              color: Palette.perfectDeep,
              backgroundColor: Palette.perfect.withValues(alpha: 0.35),
            ),
          ),
        if (can || loading)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              key: Key('${offer.name}-tv'),
              width: 19,
              height: 19,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Palette.outline, width: 1.5),
              ),
              child: can
                  ? Image.asset(EmojiArt.path('television'))
                  : const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Palette.outline,
                    ),
            ),
          ),
      ],
    );
    return Semantics(
      button: true,
      label: turbo ? l.adTurbo : l.adGolden,
      value: caption,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('ad-${offer.name}'),
        onTap: can ? () => unawaited(offerAd(context, c, offer, ads)) : null,
        child: Opacity(
          opacity: can || active ? 1 : 0.6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              button,
              // The caption's place is kept when there is none, so the
              // buttons beside never jump; it is as wide as the button and
              // the caption overflows it evenly, so the button stays put
              // while the time ticks (owner, 4.12.2026).
              SizedBox(
                width: size,
                height: _captionH + 2,
                child: caption == null
                    ? null
                    : OverflowBox(
                        maxWidth: 96,
                        alignment: Alignment.topCenter,
                        // Only as wide as its text, not the room it has.
                        child: Container(
                          height: _captionH,
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: active
                                ? Palette.perfectDeep
                                : Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Palette.outline,
                              width: 1.5,
                            ),
                          ),
                          child: Align(
                            widthFactor: 1,
                            child: Text(
                              caption,
                              style: TextStyle(
                                fontFamily: Fonts.display,
                                fontSize: 11,
                                height: 1,
                                // Digits of one width: the caption keeps its
                                // size from second to second.
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: active ? Colors.white : Palette.outline,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Streak 18 lost! 📺 Restore" with a 5 s fuse (U-24).
class RescuePopup extends ConsumerWidget {
  const RescuePopup({super.key, required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = controller;
    final r = c.ads.rescue;
    final adsProvider = ref.watch(rewardedAdsProvider);
    // No ad to show and none on its way: an offer that cannot be taken
    // only teases.
    if (r == null ||
        !c.ads.available(AdOffer.rescue, c.wallMs()) ||
        (!adsProvider.isReady && !adsProvider.isLoading)) {
      return const SizedBox.shrink();
    }
    final ready = adsProvider.isReady;
    c.adOfferShown(AdOffer.rescue);
    final l = AppLocalizations.of(context);
    final left = (r.expiresAtPlay - c.state.playSeconds).clamp(0.0, 9.0);
    return GestureDetector(
      key: const Key('ad-rescue'),
      // The 5 s offer says it all on the button: no second screen.
      onTap: !ready
          ? null
          : () => unawaited(() async {
              // The popup goes with the offer: say what happened from the screen
              // (playtest 25: "no streak back" and no word why).
              final messenger = ScaffoldMessenger.of(context);
              final ok = await watchAdWithReward(
                context,
                c,
                AdOffer.rescue,
                adsProvider,
              );
              confirmAdResultWith(messenger, l, c, AdOffer.rescue, ok);
            }()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Palette.accent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.outline, width: 2.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready)
              Image.asset(EmojiArt.path('television'), width: 22, height: 22)
            else
              const SizedBox(
                width: 22,
                height: 22,
                child: Padding(
                  padding: EdgeInsets.all(3),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            // Narrow phones: wraps rather than running off the screen.
            Flexible(
              child: Text(
                '${l.adRescue(Fmt.of(context, c).mult(c.engine.comboMultiplier(r.streak)))} · ${left.ceil()}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plays the ad and, once the reward lands, a full burst where the offer
/// was (U-25). The button itself may be gone by then (cooldown), so its
/// place is taken before the ad.
Future<bool> watchAdWithReward(
  BuildContext context,
  GameController c,
  AdOffer offer,
  RewardedAds ads,
) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final at = centerOf(context);
  final ok = await c.watchAd(offer, ads);
  if (ok && overlay != null && overlay.mounted && at != null) {
    showBurst(
      null,
      overlay: overlay,
      at: at,
      count: 28,
      spread: 1.3,
      reduceMotion: c.settings.reduceMotion,
    );
  }
  return ok;
}

/// A "watch an ad" button that follows the ad's loading: a spinner while
/// one is on its way, "Ad unavailable" when none is coming (playtest 24:
/// a grey button read as broken).
class AdWatchButton extends StatelessWidget {
  const AdWatchButton({
    super.key,
    required this.ads,
    required this.price,
    required this.onPressed,
    this.minWidth = 120,
  });

  final RewardedAds ads;
  final String price;
  final VoidCallback onPressed;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return StreamBuilder<bool>(
      stream: ads.readiness,
      builder: (context, _) {
        final ready = ads.isReady;
        final loading = !ready && ads.isLoading;
        return BuyButton(
          label: ready || loading ? '📺' : l.adUnavailable,
          price: price,
          enabled: ready,
          loading: loading,
          minWidth: minWidth,
          celebrate: false,
          onPressed: onPressed,
        );
      },
    );
  }
}
