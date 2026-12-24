import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ads/rewarded_ads.dart';
import '../arena/arena_game.dart';
import '../engine/ad_offers.dart';
import '../l10n/gen/app_localizations.dart';
import '../model/challenges.dart';
import '../model/grading.dart';
import 'diagnostics_panel.dart';
import 'format.dart';
import 'game_controller.dart';
import 'cloud_dialog.dart';
import 'prologue_dialog.dart';
import 'welcome_dialog.dart';
import 'widgets/story_scene.dart';
import 'season_dialog.dart';
import 'seasons_ui.dart';
import 'providers.dart';
import 'notifications.dart';
import 'qa_hook.dart';
import 'review.dart';
import 'shop/generator_list.dart';
import 'shop/skill_list.dart';
import 'app_updates.dart';
import 'catalog.dart';
import 'challenges_ui.dart';
import 'screens/loop_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/dials_screen.dart';
import 'screens/help_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/prestige_screen.dart';
import 'screens/stats_screen.dart';
import 'theme.dart';
import 'throttled.dart';
import 'widgets/animated_counter.dart';
import 'widgets/combo_meter.dart';
import 'widgets/ad_buttons.dart';
import 'widgets/res_text.dart';
import 'widgets/effect_chips.dart';
import 'widgets/mode_row.dart';
import 'widgets/pause_button.dart';
import 'widgets/skin_backdrop.dart';
import 'screens/sheet.dart';
import 'widgets/springs.dart';
import 'widgets/toasts.dart';
import 'widgets/frenzy_background.dart';
import 'widgets/alert_dot.dart';
import 'widgets/choice_dialog.dart';
import 'widgets/game_snack.dart';
import 'widgets/coach.dart';
import 'widgets/next_goal.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameController controller = ref.read(gameControllerProvider);
  late final ArenaGame arena = ArenaGame(controller, _labels());
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onHide: _onHide,
    onPause: _onHide,
    onShow: _onShow,
  );

  void _onHide() {
    controller.sfx.mute(true); // U-21
    arena.suspend();
    final l = AppLocalizations.of(context);
    controller.background(
      decimalSeparator: l.decimalSeparator,
      texts: ReminderTexts(
        offlineTitle: l.notificationTitle,
        offlineBody: l.notificationOfflineBody,
        dailyTitle: l.notificationDailyTitle,
        dailyBody: l.notificationDailyBody,
        reserveTitle: l.notificationReserveTitle,
        reserveBody: l.notificationReserveBody,
      ),
    );
    _installOnExit();
  }

  /// The shop and the upgrade strip repaint at 4 Hz, not at every tick.
  late final ThrottledListenable _slow = ThrottledListenable(
    controller,
    const Duration(milliseconds: 250),
  );

  bool _diagnostics = false;

  /// Pointers that landed on a widget over the arena (offer tiles): the
  /// arena's own listener must not take them as a round tap.
  final _uiPointers = <int>{};
  final _arenaKey = GlobalKey();

  Widget _ownTaps(Widget child) =>
      Listener(onPointerDown: (e) => _uiPointers.add(e.pointer), child: child);

  /// A touch at [p] (in the arena's coordinates, or just under its foot).
  void _arenaTap(PointerDownEvent e, Offset p) {
    arena.wake(); // T-21a: drawing again
    // A tap on the flying golden clock is not a round tap (R-ZLOTA-1).
    if (arena.isLoaded && arena.tapGolden(Vector2(p.dx, p.dy))) return;
    // With two clocks each half of the arena is one clock (R-DRUGI-1).
    final clock = controller.clocks.length > 1 && p.dx > arena.size.x / 2
        ? 1
        : 0;
    controller.onPointerDown(e.timeStamp, clock: clock);
  }

  bool _shopCollapsed = false;

  /// The shop swiped up over the goal and the arena (owner, 6.12.2026):
  /// a longer list to shop from; swiped down, the dials are back.
  bool _shopExpanded = false;
  late final AnimationController _expand = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  void _setExpanded(bool on) {
    _shopExpanded = on;
    on ? _expand.forward() : _expand.reverse();
  }

  /// The shop in its usual place: neither folded nor over the arena.
  void _shopNormal() {
    _shopCollapsed = false;
    if (_shopExpanded) _setExpanded(false);
  }

  /// Up: folded → usual → over the arena; down the other way (U-2).
  void _shopSwipe({required bool up}) => setState(() {
    if (up) {
      _shopCollapsed ? _shopCollapsed = false : _setExpanded(true);
    } else {
      _shopExpanded ? _setExpanded(false) : _shopCollapsed = true;
    }
  });

  double _pull = 0;

  /// Opened over the arena, the list pulled down past its top closes it,
  /// as a sheet does.
  bool _pullShopDown(ScrollNotification n) {
    if (!_shopExpanded || n.depth != 0) return false;
    if (n is ScrollStartNotification) _pull = 0;
    // Clamping lists (Android) report the pull as overscroll, bouncing
    // ones (iOS) as a scroll past zero.
    if (n is OverscrollNotification && n.overscroll < 0) _pull -= n.overscroll;
    if (n is ScrollUpdateNotification && n.metrics.pixels < 0) {
      _pull = -n.metrics.pixels;
    }
    if (_pull > 48 && n.metrics.pixels <= 0) {
      _pull = 0;
      setState(() => _setExpanded(false));
    }
    return false;
  }

  /// The handle: opens the shop over the arena and back.
  void _shopHandle() => setState(() {
    _shopCollapsed ? _shopCollapsed = false : _setExpanded(!_shopExpanded);
  });
  bool _offlineOpen = false;
  int _tab = 0;
  BuyAmount _amount = BuyAmount.one;
  int _secretTaps = 0;
  DateTime _lastSecretTap = DateTime(0);

  ArenaLabels _labels() {
    final l = AppLocalizations.of(context);
    return ArenaLabels(
      perfect: l.tierPerfect,
      great: l.tierGreat,
      good: l.tierGood,
      early: l.missEarly,
      late: l.missLate,
      close: l.missClose,
      tapToStart: l.tapToStart,
      decimalSeparator: l.decimalSeparator,
      goldenRound: l.goldenRound,
      goldenEscaped: l.goldenEscaped,
      frenzy: l.goldenFrenzy,
      lucky: l.goldenLucky,
      hotHand: l.goldenHotHand,
      luckyBump: l.luckyBump,
      shieldSaved: l.shieldSaved,
      springWound: l.springWound,
      springEmpty: l.springEmpty,
      justInTime: l.justInTime,
    );
  }

  @override
  void initState() {
    super.initState();
    if (qaEnabled) registerQaHook(controller);
    controller.addListener(_maybeShowOffline);
    _lastStep = controller.tutorialStep;
    controller.addListener(_followTutorial);
    _seasonSub = controller.seasonCompleted.listen(_onSeasonCompleted);
    _challengeSub = controller.challengeDone.listen(_onChallengeDone);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowOffline();
      if (controller.saveWasCorrupt && mounted) {
        showGameSnack(
          ScaffoldMessenger.of(context),
          text: AppLocalizations.of(context).saveCorrupt,
        );
      }
      // A newer version on Google Play: download in the background, then
      // offer a restart (no-op on web and outside Play installs).
      if (!qaEnabled) unawaited(checkForAppUpdate());
      _offerUpdateRestart(); // downloaded before this screen was built
    });
    appUpdateReady.addListener(_offerUpdateRestart);
  }

  /// The "new version is ready" message on screen or waiting in line.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _updateSnack;

  /// Offers the restart into the downloaded update. Queued behind any
  /// message on screen rather than replacing it, and back in line when
  /// another message pushes it off (playtest: the reward message after an
  /// ad took it away until the next launch). Gone for good only when the
  /// player swipes it away; then the dot on the settings icon stays, and
  /// it comes back on the next return to the game.
  void _offerUpdateRestart() {
    if (!mounted || !appUpdateReady.value || _updateSnack != null) return;
    final l = AppLocalizations.of(context);
    final snack = _updateSnack = ScaffoldMessenger.of(context).showSnackBar(
      gameSnack(
        key: const Key('update-ready'),
        text: l.updateReady,
        duration: const Duration(days: 1),
        actionLabel: l.updateRestart,
        // The save first: the install restarts the game.
        onAction: () =>
            unawaited(controller.save().then((_) => completeAppUpdate())),
      ),
    );
    unawaited(
      snack.closed.then((reason) {
        _updateSnack = null;
        if (reason == SnackBarClosedReason.hide ||
            reason == SnackBarClosedReason.remove) {
          _offerUpdateRestart();
        }
      }),
    );
  }

  /// A downloaded update the player did not install yet goes in when they
  /// leave the game: Android installs it silently while the game is
  /// hidden, and the next launch is the new version. Only from the bare
  /// game screen, never in the middle of something that sends the game to
  /// the background for a moment (an ad, Play's review card, a dialog or
  /// sheet such as the cloud sign-in or pasting a save).
  void _installOnExit() {
    if (!appUpdateReady.value || controller.timeHeld || _reviewOpen) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    // The save first: the install ends the process.
    unawaited(controller.save().then((_) => completeAppUpdate()));
  }

  /// Play's review card is up (it pauses the game like leaving it).
  bool _reviewOpen = false;

  void _onShow() {
    controller.sfx.mute(false);
    arena.wake();
    controller.resume();
    _maybeShowOffline();
    // Downloaded while the game was away, or offered again after the
    // player swiped the message off.
    if (!qaEnabled) unawaited(checkForAppUpdate(offer: false));
    _offerUpdateRestart();
  }

  /// Asked once per launch, after the tutorial: the ad network's consent
  /// form, if the law needs one here and it was never answered (T-33).
  bool _adConsentAsked = false;

  /// The paradox sheet: Chronons, the rewind and the perks.
  void _openPerks() {
    controller.tipActed('prestige');
    showPrestige(
      context,
      controller,
    ).then((_) => _maybeShowOffline(review: true));
  }

  /// Windows that wait for a quiet moment, one after another: the prologue
  /// (after a new player's first Tik), "welcome back" (offline income and
  /// the daily bonus together), a new season, the end of a loop, and the
  /// statistics question and consent form after the tutorial (docs/05
  /// T-33) — never in the first seconds of the game.
  Future<void> _maybeShowOffline({bool review = false}) async {
    if (_offlineOpen || !mounted) return;
    final c = controller;
    // The rating window comes only at a break the player made: after
    // the paradox screen, or with the other windows (R-OCENA-1).
    final askReview = review && c.reviewPending;
    final ads = ref.read(rewardedAdsProvider);
    final askConsent =
        !_adConsentAsked &&
        ads is AdPrivacy &&
        c.state.tutorialDone &&
        !c.replaying;
    if (c.cloudOffer == null &&
        !c.prologuePending &&
        c.storyScenePending == null &&
        c.pendingOffline == null &&
        c.pendingDaily == null &&
        !c.seasonIntroPending &&
        !c.loopEndPending &&
        !c.statsQuestionPending &&
        !askConsent &&
        !askReview) {
      _showChallengeCarry();
      return;
    }
    _offlineOpen = true;
    // The round stops only for a window that really shows (R-RUNDA-8):
    // a consent check with no form to show must not pause the game.
    final hold = c.pause;
    try {
      // More progress in the cloud (a new phone, a reinstall): first, and
      // only if the player says so (T-35).
      final offer = c.cloudOffer;
      if (offer != null) {
        hold();
        final restart = ref.read(restartProvider);
        final load = await showCloudOffer(context, c, offer);
        if (await c.answerCloudOffer(offer, load: load)) {
          await restart();
          return;
        }
      }
      if (mounted && c.prologuePending) {
        hold();
        c.prologueShown();
        await showPrologue(context, c);
      }
      // A rare scene of the first loop (docs/16-fabula.md §4).
      final scene = c.storyScenePending;
      if (mounted && scene != null) {
        hold();
        c.storySceneShown(scene);
        final (title, script) = storySceneTexts(
          AppLocalizations.of(context),
          scene,
        );
        await showStoryScene(
          context,
          title: title,
          script: script,
          key: Key('story-scene-$scene'),
        );
      }
      if (mounted && (c.pendingOffline != null || c.pendingDaily != null)) {
        hold();
        // A new season gets a line here rather than a window of its own.
        final season = await showWelcomeDialog(
          context,
          c,
          ads,
          withSeason: c.seasonIntroPending,
        );
        if (season) c.seasonIntroShown();
      }
      if (mounted && c.seasonIntroPending) {
        hold();
        c.seasonIntroShown();
        await showSeasonDialog(context, c);
      }
      // The loop's goal is reached: its ending (R-PETLA-2).
      if (mounted && c.loopEndPending) {
        hold();
        await showLoopEnd(context, c);
      }
      if (mounted && c.statsQuestionPending) {
        hold();
        await _askStats(c);
      }
      if (mounted && askConsent) {
        _adConsentAsked = true;
        final privacy = ads as AdPrivacy;
        // Where no consent is needed nothing shows: play on.
        if (await privacy.consentRequired() != false) hold();
        await privacy.askConsentIfNeeded();
      } else if (mounted && c.reviewPending) {
        // Never in the same break as a consent form.
        hold();
        c.reviewShown();
        _reviewOpen = true;
        try {
          await requestReview();
        } finally {
          _reviewOpen = false;
        }
      }
    } finally {
      _offlineOpen = false;
    }
    _showChallengeCarry();
  }

  /// "May we send game statistics?" where the law asks (T-33).
  Future<void> _askStats(GameController c) async {
    final l = AppLocalizations.of(context);
    final yes = await showChoiceDialog(
      context,
      art: const EmojiArt('icons/statystyki', Color(0xFFB4D8FF)),
      title: l.statsAskTitle,
      body: l.statsAskBody,
      yes: l.statsAskYes,
      no: l.statsAskNo,
      yesKey: const Key('stats-yes'),
      noKey: const Key('stats-no'),
    );
    c.answerStatsQuestion(yes: yes);
  }

  /// When the tutorial starts pointing at Grandpa, his card comes on
  /// screen (once per step: the player may still look elsewhere).
  void _followTutorial() {
    if (!mounted) return;
    final step = controller.tutorialStep;
    if (step == _lastStep) return;
    _lastStep = step;
    final shopStep =
        step == TutorialStep.earned || step == TutorialStep.buyGrandpa;
    if (shopStep && (_tab != 0 || _shopCollapsed)) {
      setState(() {
        _tab = 0;
        _shopCollapsed = false;
      });
    } else if (!shopStep && step != TutorialStep.done && _shopExpanded) {
      // The other steps point at the arena: it must be in sight.
      setState(() => _setExpanded(false));
    }
  }

  TutorialStep? _lastStep;

  bool get _alerts {
    return controller.tutorialStep == TutorialStep.done;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lifecycle; // start listening
    arena.labels = _labels();
  }

  StreamSubscription<double>? _seasonSub;
  StreamSubscription<Challenge>? _challengeSub;

  /// A challenge got done: say so, with its reward one tap away.
  void _onChallengeDone(Challenge ch) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, controller);
    showGameSnack(
      ScaffoldMessenger.of(context),
      key: const Key('challenge-done'),
      title: l.challengeDone,
      // What "Claim" pays, so the tap is worth something before it's made.
      text:
          '${challengeText(l, f, ch)} · ${challengeRewardText(l, f, controller, ch)}',
      art: challengeArt(ch),
      actionLabel: l.challengeOpen,
      onAction: () {
        if (mounted) claimFromToast(context, controller, ch);
      },
    );
  }

  /// Rewards for challenges finished but not claimed before a new day.
  void _showChallengeCarry() {
    final paid = controller.challengeCarry;
    if (paid == null || !mounted) return;
    controller.challengeCarry = null;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, controller);
    final parts = [
      if (paid.tiki + paid.bonus > 0)
        '+${f.n(paid.tiki + paid.bonus)} ${l.tikiLabel}',
      if (paid.springs > 0) l.challengeCarrySprings(paid.springs),
    ];
    showGameSnack(
      ScaffoldMessenger.of(context),
      text: l.challengeCarry(parts.join(' · ')),
      art: const EmojiArt('icons/osiagniecia', Color(0xFFFFE29A)),
    );
  }

  void _onSeasonCompleted(double amount) {
    final s = controller.season;
    if (!mounted || s == null) return;
    final l = AppLocalizations.of(context);
    showGameSnack(
      ScaffoldMessenger.of(context),
      text: l.seasonCompleted(
        seasonName(l, s.id),
        Fmt.of(context, controller).n(amount),
      ),
      art: seasonLooks[s.id]?.art,
    );
  }

  @override
  void dispose() {
    _expand.dispose();
    appUpdateReady.removeListener(_offerUpdateRestart);
    unawaited(_seasonSub?.cancel());
    unawaited(_challengeSub?.cancel());
    controller.removeListener(_maybeShowOffline);
    controller.removeListener(_followTutorial);
    _slow.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Seven quick taps on the balance toggle the diagnostics overlay (T-12).
  void _onSecretTap() {
    final now = DateTime.now();
    _secretTaps = now.difference(_lastSecretTap).inMilliseconds < 600
        ? _secretTaps + 1
        : 1;
    _lastSecretTap = now;
    if (_secretTaps >= 7) {
      _secretTaps = 0;
      setState(() => _diagnostics = !_diagnostics);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Back closes the shop opened over the arena first.
    return PopScope(
      canPop: !_shopExpanded,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _shopExpanded) setState(() => _setExpanded(false));
      },
      child: _screen(context),
    );
  }

  Widget _screen(BuildContext context) {
    return Scaffold(
      body: FrenzyBackground(
        controller: controller,
        child: SafeArea(
          // Landscape windows keep a phone's proportions, centred;
          // the background still fills the screen.
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Stack(
                children: [
                  // Klepsydra drawn whole and faint behind everything
                  // (ArtSkin.backdrop); nothing when another face is on.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: SkinBackdrop(game: arena, arenaKey: _arenaKey),
                    ),
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 6),
                      _Header(
                        controller: controller,
                        onSecretTap: _onSecretTap,
                        onAchievements: () =>
                            showAchievements(context, controller),
                        onPrestige: () {
                          // Only when up: opening it earlier must not
                          // use up the new-loop tip.
                          if (controller.pendingTip == 'loop') {
                            controller.tipActed('loop');
                          }
                          _openPerks();
                        },
                        onMenu: () => showMenuSheet(
                          context,
                          onStats: () => showStats(context, controller),
                          onHelp: () => showHelp(context, controller),
                          onSettings: () => showSettings(context, controller),
                        ),
                      ),
                      // The arena keeps a dial-sized minimum however many
                      // chips, goals and effects sit under it; the shop list
                      // gives way first (U-1a).
                      Expanded(
                        child: ArenaShopLayout(
                          arena: Listener(
                            key: const Key('arena'),
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (e) {
                              // A touch on an offer tile over the arena is not
                              // a round tap (it used to break the combo).
                              if (_uiPointers.remove(e.pointer)) return;
                              _arenaTap(e, e.localPosition);
                            },
                            child: Stack(
                              key: CoachTargets.arena,
                              children: [
                                Positioned.fill(
                                  // The dial is drawn by Flame: name it for
                                  // screen readers, whose double tap stops it.
                                  child: Semantics(
                                    button: true,
                                    label: AppLocalizations.of(context)
                                        .arenaLabel,
                                    onTap: () =>
                                        controller.onPointerDown(Duration.zero),
                                    child: RepaintBoundary(
                                      key: _arenaKey,
                                      child: GameWidget(game: arena),
                                    ),
                                  ),
                                ),
                                // Turbo ×2 in the arena's top left, the pause
                                // and the Golden second in its top right
                                // (owner, 3.12.2026); all swallow their own
                                // taps.
                                Positioned(
                                  left: 10,
                                  top: 8,
                                  child: _ownTaps(
                                    ListenableBuilder(
                                      listenable: _slow,
                                      builder: (context, _) => AdOfferButton(
                                        controller: controller,
                                        offer: AdOffer.turbo,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 10,
                                  top: 8,
                                  // One low row, the pause left of the
                                  // Golden second (owner, 3.12.2026): under
                                  // it, it stood on the corner of a pair
                                  // skin centred in the arena.
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: _ownTaps(
                                          ListenableBuilder(
                                            listenable: controller,
                                            builder: (context, _) =>
                                                PauseButton(
                                                  controller: controller,
                                                  size: 38,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _ownTaps(
                                        ListenableBuilder(
                                          listenable: _slow,
                                          builder: (context, _) =>
                                              AdOfferButton(
                                                controller: controller,
                                                offer: AdOffer.golden,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // A 5-second offer: floats over the arena's foot so
                                // the shop below doesn't jump.
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Center(
                                    child: _ownTaps(
                                      ListenableBuilder(
                                        listenable: controller,
                                        builder: (context, _) =>
                                            RescuePopup(controller: controller),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // A thumb a little low still stops its clock.
                          underArena: Listener(
                            key: const Key('under-arena'),
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (e) => _arenaTap(
                              e,
                              e.localPosition + Offset(0, arena.size.y),
                            ),
                          ),
                          // Read while playing, over the dials: the goal
                          // nearest the header, the combo nearest the dial.
                          info: Column(
                            key: const Key('info-strip'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Air under the header (the springs' badge
                              // reaches as low as the "/s" line).
                              const SizedBox(height: 6),
                              // The loop, the goal or the effects: one
                              // line of fixed height (StatusLine).
                              ListenableBuilder(
                                listenable: controller,
                                builder: (context, goal) => StatusLine(
                                  controller: controller,
                                  goal: goal!,
                                ),
                                child: ListenableBuilder(
                                  listenable: _slow,
                                  builder: (context, _) => NextGoalBar(
                                    controller: controller,
                                    onTap: (goal) {
                                      if (goal.kind == GoalKind.unlockClock) {
                                        _openPerks();
                                      } else if (goal.kind ==
                                          GoalKind.newLoop) {
                                        if (controller.pendingTip == 'loop') {
                                          controller.tipActed('loop');
                                        }
                                        showChronicle(context, controller);
                                      } else {
                                        setState(() {
                                          _tab = 0;
                                          _shopNormal();
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              ListenableBuilder(
                                key: CoachTargets.modeRow,
                                listenable: _slow,
                                builder: (context, _) =>
                                    ModeRow(controller: controller),
                              ),
                              ListenableBuilder(
                                key: CoachTargets.combo,
                                listenable: controller,
                                builder: (context, _) => ComboMeter(
                                  controller: controller,
                                  // What the next 5.00 pays, beside the streak
                                  // that multiplies it (variant A).
                                  trailing: controller.state.tutorialDone
                                      ? _PerfectPrice(
                                          controller: controller,
                                          f: Fmt.of(context, controller),
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          middle: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListenableBuilder(
                                listenable: _slow,
                                builder: (context, _) => _ShopHeader(
                                  tab: _tab,
                                  amount: _amount,
                                  collapsed: _shopCollapsed,
                                  expanded: _shopExpanded,
                                  // Red dots: something to buy behind the other tab
                                  // (or anywhere, with the shop folded away).
                                  // Not before the tutorial gets to the shop.
                                  clocksAlert:
                                      _alerts &&
                                      (_tab != 0 || _shopCollapsed) &&
                                      controller.generatorAffordable,
                                  skillsAlert:
                                      _alerts &&
                                      (_tab != 1 || _shopCollapsed) &&
                                      controller.skillAffordable,
                                  onTab: (t) {
                                    if (t == 1) controller.tipActed('skills');
                                    setState(() {
                                      _tab = t;
                                      _shopCollapsed = false;
                                    });
                                  },
                                  onAmount: (a) => setState(() => _amount = a),
                                  onHandle: _shopHandle,
                                  onSwipe: (up) => _shopSwipe(up: up),
                                ),
                              ),
                            ],
                          ),
                          expand: _expand,
                          // Under the shop swiped up over the arena: a
                          // sheet of paper hides (and blocks) what's below.
                          panel: AnimatedBuilder(
                            animation: _expand,
                            builder: (context, child) => IgnorePointer(
                              ignoring: _expand.value == 0,
                              child: Opacity(
                                opacity: Curves.easeOut.transform(
                                  _expand.value,
                                ),
                                child: child,
                              ),
                            ),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Palette.paper,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(22),
                                  ),
                                  border: Border.all(
                                    color: Palette.outline,
                                    width: 2.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x33000000),
                                      blurRadius: 12,
                                      offset: Offset(0, -2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          shop: _shopCollapsed
                              ? null
                              : NotificationListener<ScrollNotification>(
                                  onNotification: _pullShopDown,
                                  child: RepaintBoundary(
                                    child: ListenableBuilder(
                                      listenable: _slow,
                                      builder: (context, _) => _tab == 0
                                          ? GeneratorList(
                                              controller: controller,
                                              amount: _amount,
                                              onOpenPerks: _openPerks,
                                            )
                                          : SkillList(controller: controller),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  // Coach marks over everything but the toasts (R-TUT-1/2).
                  Positioned.fill(child: CoachOverlay(controller: controller)),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 8,
                    child: AchievementToasts(controller: controller),
                  ),
                  if (_diagnostics)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: DiagnosticsPanel(controller: controller),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.onSecretTap,
    required this.onAchievements,
    required this.onPrestige,
    required this.onMenu,
  });
  final GameController controller;
  final VoidCallback onSecretTap;
  final VoidCallback onAchievements;
  final VoidCallback onPrestige;
  final VoidCallback onMenu;

  Widget _icon(
    String emoji,
    String label,
    Key key,
    VoidCallback onTap, {
    bool glow = false,
  }) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: glow ? Palette.perfect : Colors.white.withValues(alpha: 0.6),
          shape: BoxShape.circle,
          border: Border.all(color: Palette.outline, width: 2),
        ),
        child: Image.asset(EmojiArt.path(emoji)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSecretTap,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final f = Fmt.of(context, controller);
          final ps = controller.engine.passive();
          final done = controller.state.tutorialDone;
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _icon(
                            'trophy',
                            l.achievementsTitle,
                            const Key('open-achievements'),
                            onAchievements,
                          ),
                          const SizedBox(width: 6),
                          // Stopwatch faces (docs/12 §3.3).
                          DialButton(
                            controller: controller,
                            onTap: () => showDialsSheet(context, controller),
                          ),
                        ],
                      ),
                      // Mainsprings right under the two buttons, as wide
                      // as both (owner, 3.12.2026); not in the tutorial.
                      if (done && controller.econ.springsUnlocked)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: SpringBadge(
                            controller: controller,
                            width: 38 + 6 + 38,
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        // Shrinks rather than overflows (large text, huge
                        // numbers in scientific notation; U-35).
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            key: CoachTargets.balance,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedCounter(
                                key: const Key('balance'),
                                value: controller.state.tiki,
                                decimalSeparator: l.decimalSeparator,
                                notation: controller.settings.notation,
                                whole: true,
                                bump: !controller.settings.reduceMotion,
                              ),
                              const SizedBox(width: 5),
                              ResText(
                                l.tikiLabel,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedOpacity(
                          key: CoachTargets.perSecond,
                          opacity: ps > 0 ? 1 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            '+${f.perSecond(ps)}',
                            style: TextStyle(
                              fontFamily: Fonts.display,
                              fontSize: 14,
                              height: 1.1,
                              color: Palette.outline.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Chronons and the menu; today's challenges right under
                  // them (owner, 3.12.2026: the left keeps the springs).
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          KeyedSubtree(
                            key: CoachTargets.prestige,
                            child: _icon(
                              'cyclone',
                              l.prestigeTitle,
                              const Key('open-prestige'),
                              onPrestige,
                              glow: controller.engine.canPrestige(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Stats, help and settings (a downloaded update
                          // shows a dot here and on the settings row inside).
                          ValueListenableBuilder<bool>(
                            valueListenable: appUpdateReady,
                            builder: (context, ready, child) =>
                                AlertDot(show: ready, child: child!),
                            child: Semantics(
                              button: true,
                              label: l.menuTitle,
                              excludeSemantics: true,
                              child: GestureDetector(
                                key: const Key('open-menu'),
                                onTap: onMenu,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Palette.outline,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.menu_rounded,
                                    color: Palette.outline,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (done)
                        Padding(
                          padding: EdgeInsets.only(
                            top:
                                controller.state.challenges.isEmpty &&
                                    controller.season == null
                                ? 0
                                : 5,
                          ),
                          child: KeyedSubtree(
                            key: CoachTargets.challenges,
                            child: ChallengeBadge(
                              controller: controller,
                              onTap: () => showChallenges(context, controller),
                              width: 38 + 6 + 38,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Stats, help and settings behind the ☰ button (variant A, 2.12.2026).
Future<void> showMenuSheet(
  BuildContext context, {
  required VoidCallback onStats,
  required VoidCallback onHelp,
  required VoidCallback onSettings,
}) {
  final l = AppLocalizations.of(context);
  Widget row(
    String icon,
    String text,
    Key key,
    VoidCallback go, {
    bool dot = false,
  }) => ListTile(
    key: key,
    leading: AlertDot(
      show: dot,
      child: Image.asset(EmojiArt.path(icon), width: 34, height: 34),
    ),
    title: Text(
      text,
      style: const TextStyle(fontFamily: Fonts.display, fontSize: 18),
    ),
    onTap: () {
      Navigator.of(context).pop();
      go();
    },
  );
  return showSmallSheet<void>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row('bar_chart', l.statsTitle, const Key('open-stats'), onStats),
        row('red_question_mark', l.helpTitle, const Key('open-help'), onHelp),
        row(
          'gear',
          l.settingsTitle,
          const Key('open-settings'),
          onSettings,
          dot: appUpdateReady.value,
        ),
      ],
    ),
  );
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader({
    required this.tab,
    required this.amount,
    required this.collapsed,
    required this.expanded,
    required this.clocksAlert,
    required this.skillsAlert,
    required this.onTab,
    required this.onAmount,
    required this.onHandle,
    required this.onSwipe,
  });

  final int tab;
  final BuyAmount amount;
  final bool collapsed;
  final bool expanded;
  final bool clocksAlert;
  final bool skillsAlert;
  final ValueChanged<int> onTab;
  final ValueChanged<BuyAmount> onAmount;
  final VoidCallback onHandle;

  /// A flick on the tabs: true up (open more), false down.
  final ValueChanged<bool> onSwipe;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget tabButton(int i, String text) => GestureDetector(
      key: Key('tab-$i'),
      onTap: () => onTab(i),
      child: AlertDot(
        key: i == 0 ? CoachTargets.clocksTab : CoachTargets.skillsTab,
        dotKey: Key('tab-$i-alert-${i == 0 ? clocksAlert : skillsAlert}'),
        show: i == 0 ? clocksAlert : skillsAlert,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: tab == i
                ? Palette.outline
                : Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Palette.outline, width: 2),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: Fonts.display,
              fontSize: 15,
              color: tab == i ? Colors.white : Palette.outline,
            ),
          ),
        ),
      ),
    );
    Widget amountButton(BuyAmount a, String text) => GestureDetector(
      key: Key('amount-${a.name}'),
      onTap: () => onAmount(a),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: amount == a ? Palette.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: Fonts.display,
            fontSize: 13,
            color: amount == a ? Colors.white : Palette.outline,
          ),
        ),
      ),
    );
    void swiped(DragEndDetails d) {
      final v = d.primaryVelocity ?? 0;
      if (v < -200) onSwipe(true);
      if (v > 200 && !collapsed) onSwipe(false);
    }

    return Column(
      children: [
        // Swipe up to open the shop over the arena, down to fold it away
        // (U-2); a tap on the handle opens it and back. Under the dials it
        // takes only the middle: beside it a touch falls through to the
        // clocks (ArenaShopLayout.underArena).
        FractionallySizedBox(
          widthFactor: expanded ? 1 : ArenaShopLayout.handleShare,
          child: GestureDetector(
            key: const Key('shop-toggle'),
            behavior: HitTestBehavior.opaque,
            onTap: onHandle,
            onVerticalDragEnd: swiped,
            child: SizedBox(
              height: ArenaShopLayout.handleHeight,
              child: Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Palette.outline.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragEnd: swiped,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 8, 6),
            child: Row(
              children: [
                // Scale down rather than overflow on narrow screens or with
                // large system text.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        tabButton(0, l.tabClocks),
                        const SizedBox(width: 6),
                        tabButton(1, l.tabSkills),
                      ],
                    ),
                  ),
                ),
                if (tab == 0 && !collapsed) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        children: [
                          amountButton(BuyAmount.one, '×1'),
                          amountButton(BuyAmount.ten, '×10'),
                          amountButton(BuyAmount.hundred, '×100'),
                          amountButton(BuyAmount.next, l.buyAmountNext),
                          amountButton(BuyAmount.max, l.buyAmountMax),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "10.00 = +5,4K": what the next 10.00 pays (PERFECT and the jackpot),
/// with the current combo and mode (docs/04 U-3a).
class _PerfectPrice extends StatelessWidget {
  const _PerfectPrice({required this.controller, required this.f});
  final GameController controller;
  final Fmt f;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pay = controller.engine.nextHitPayout(Tier.perfect);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.jackpotPrice(
            controller.balance.round.target.toStringAsFixed(2),
            f.n(pay),
          ),
          key: const Key('perfect-price'),
          style: const TextStyle(
            fontFamily: Fonts.display,
            fontSize: 16,
            color: Palette.perfectText,
          ),
        ),
        const SizedBox(width: 4),
        const ResIcon(Res.tiki, size: 18),
      ],
    );
  }
}

/// The game's screen under the header, top to bottom (owner, 3.12.2026):
/// [info] (goal, modes, combo), the arena, [middle] (the shop's tabs) and
/// the shop list (U-1, U-1a). The dials are tapped hundreds of times a
/// session, so they sit right over the shop, where a thumb reaches
/// without stretching; what is only read or seldom tapped goes over them,
/// the combo nearest, in sight while timing. The strips take their own
/// height; of the rest the arena gets [share], or all of it with the shop
/// folded, but never less than [Stage.minArenaHeight] while the shop list
/// can give way down to about one card.
class ArenaShopLayout extends StatelessWidget {
  const ArenaShopLayout({
    super.key,
    required this.info,
    required this.arena,
    required this.middle,
    this.underArena,
    this.shop,
    this.panel,
    this.expand,
  });

  /// Over the arena: what the player reads while playing.
  final Widget info;
  final Widget arena;

  /// Catches taps between the arena and the shop's tabs: [shopGap] and,
  /// beside the shop's handle, the handle's row (owner, 24.12.2026).
  final Widget? underArena;

  /// Under the arena: the shop's tabs and amounts.
  final Widget middle;

  /// The shop list; null when folded away.
  final Widget? shop;

  /// Behind the shop swiped up over the arena (see [expand]).
  final Widget? panel;

  /// 0: the shop under the arena; 1: its tabs at the top, the shop over
  /// the goal and the arena. The arena keeps its size under it (the
  /// dials don't resize while the shop moves).
  final Animation<double>? expand;

  /// The arena's share of the height left with the shop open. The same
  /// for every face (owner, 3.12.2026: it used to grow for a painted
  /// skin, so COMBO and the shop moved with the chosen skin); painted
  /// skins need the room around the face.
  static const share = 0.63;

  /// What the shop list keeps when the arena needs room: one card and a bit.
  static const minShopHeight = 96.0;

  /// Between the arena and the shop's tabs: a thumb that misses the dial
  /// low still stops the clock ([underArena]) rather than hit a shop button.
  static const shopGap = 8.0;

  /// The row of the shop's handle, and the middle part of the width that
  /// swipes the shop; the rest of the row belongs to the dials over it.
  /// A third: a plain dial of two is centred at 0.26 of the width, so the
  /// spot right under it stops the clock.
  static const handleHeight = 18.0;
  static const handleShare = 1 / 3;

  @override
  Widget build(BuildContext context) {
    // The arena and the shop each in a semantics container of their own:
    // laid out tight, they relayout on their own, and without a container
    // the framework lost the shop rows' semantics geometry when the list
    // changed (a null check in flushSemantics at a loop's end).
    Widget part(Widget child) =>
        Semantics(container: true, explicitChildNodes: true, child: child);
    return CustomMultiChildLayout(
      delegate: _ArenaShopDelegate(
        hasShop: shop != null,
        hasPanel: panel != null,
        hasUnderArena: underArena != null,
        expand: expand,
      ),
      children: [
        LayoutId(id: _Part.info, child: info),
        LayoutId(id: _Part.arena, child: part(arena)),
        // Under the panel and the tabs, which take their own taps first.
        if (underArena != null)
          LayoutId(id: _Part.underArena, child: underArena!),
        if (panel != null) LayoutId(id: _Part.panel, child: panel!),
        LayoutId(id: _Part.middle, child: middle),
        if (shop != null)
          LayoutId(
            id: _Part.shop,
            child: KeyedSubtree(
              key: const Key('shop-list'),
              child: part(shop!),
            ),
          ),
      ],
    );
  }
}

enum _Part { info, arena, underArena, panel, middle, shop }

class _ArenaShopDelegate extends MultiChildLayoutDelegate {
  _ArenaShopDelegate({
    required this.hasShop,
    required this.hasPanel,
    required this.hasUnderArena,
    this.expand,
  }) : super(relayout: expand);
  final bool hasShop;
  final bool hasPanel;
  final bool hasUnderArena;
  final Animation<double>? expand;

  @override
  void performLayout(Size size) {
    final w = size.width;
    BoxConstraints strip() =>
        BoxConstraints(maxWidth: w, minWidth: w, maxHeight: size.height);
    final info = layoutChild(_Part.info, strip());
    final mid = layoutChild(_Part.middle, strip());
    const gap = ArenaShopLayout.shopGap;
    final rest = (size.height - info.height - mid.height - gap).clamp(
      0.0,
      double.infinity,
    );
    var arena = rest;
    if (hasShop) {
      arena = math.max(
        rest * ArenaShopLayout.share,
        math.min(Stage.minArenaHeight, rest - ArenaShopLayout.minShopHeight),
      );
      arena = arena.clamp(0.0, rest);
    }
    // Whole pixels: the dials and the chips stay on round positions.
    arena = arena.floorToDouble();
    final top = info.height.ceilToDouble();
    positionChild(_Part.info, Offset.zero);
    layoutChild(_Part.arena, BoxConstraints.tight(Size(w, arena)));
    positionChild(_Part.arena, Offset(0, top));
    if (hasUnderArena) {
      layoutChild(
        _Part.underArena,
        BoxConstraints.tight(Size(w, gap + ArenaShopLayout.handleHeight)),
      );
      positionChild(_Part.underArena, Offset(0, top + arena));
    }
    // Swiped up, the tabs slide to the top (with a folded shop there is
    // nothing to open over the arena).
    final t = hasShop ? Curves.easeOutCubic.transform(expand?.value ?? 0) : 0.0;
    final midTop = ((top + arena + gap) * (1 - t)).roundToDouble();
    positionChild(_Part.middle, Offset(0, midTop));
    if (hasPanel) {
      layoutChild(
        _Part.panel,
        BoxConstraints.tight(Size(w, math.max(0, size.height - midTop))),
      );
      positionChild(_Part.panel, Offset(0, midTop));
    }
    if (hasShop) {
      final shopTop = midTop + mid.height;
      layoutChild(
        _Part.shop,
        BoxConstraints.tight(Size(w, math.max(0, size.height - shopTop))),
      );
      positionChild(_Part.shop, Offset(0, shopTop));
    }
  }

  @override
  bool shouldRelayout(_ArenaShopDelegate old) =>
      old.hasShop != hasShop ||
      old.hasPanel != hasPanel ||
      old.hasUnderArena != hasUnderArena ||
      old.expand != expand;
}
