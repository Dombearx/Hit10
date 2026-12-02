import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ads/rewarded_ads.dart';
import '../arena/arena_game.dart';
import '../l10n/gen/app_localizations.dart';
import '../model/challenges.dart';
import '../model/grading.dart';
import '../skins/art_dial.dart';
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

class _GameScreenState extends ConsumerState<GameScreen> {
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

  Widget _ownTaps(Widget child) =>
      Listener(onPointerDown: (e) => _uiPointers.add(e.pointer), child: child);

  bool _shopCollapsed = false;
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
    if ((step == TutorialStep.earned || step == TutorialStep.buyGrandpa) &&
        (_tab != 0 || _shopCollapsed)) {
      setState(() {
        _tab = 0;
        _shopCollapsed = false;
      });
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

  /// A challenge got done: say so, with the way to its reward.
  void _onChallengeDone(Challenge ch) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final f = Fmt.of(context, controller);
    showGameSnack(
      ScaffoldMessenger.of(context),
      key: const Key('challenge-done'),
      title: l.challengeDone,
      text: challengeText(l, f, ch),
      art: challengeArt(ch),
      actionLabel: l.challengeOpen,
      onAction: () => showChallenges(context, controller),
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
                  Column(
                    children: [
                      const SizedBox(height: 6),
                      _Header(
                        controller: controller,
                        onSecretTap: _onSecretTap,
                        onAchievements: () =>
                            showAchievements(context, controller),
                        onStats: () => showStats(context, controller),
                        onPrestige: () {
                          // Only when up: opening it earlier must not
                          // use up the new-loop tip.
                          if (controller.pendingTip == 'loop') {
                            controller.tipActed('loop');
                          }
                          _openPerks();
                        },
                        onSettings: () => showSettings(context, controller),
                        onHelp: () => showHelp(context, controller),
                      ),
                      // The arena keeps a dial-sized minimum however many
                      // chips, goals and effects sit under it; the shop list
                      // gives way first (U-1a).
                      Expanded(
                        child: ArenaShopLayout(
                          roomy: hasArtSkin(controller.econ.dialId),
                          arena: Listener(
                            key: const Key('arena'),
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (e) {
                              // A touch on an offer tile over the arena is not
                              // a round tap (it used to break the combo).
                              if (_uiPointers.remove(e.pointer)) return;
                              arena.wake(); // T-21a: drawing again
                              final p = e.localPosition;
                              // A tap on the flying golden clock is not a round
                              // tap (R-ZLOTA-1).
                              if (arena.isLoaded &&
                                  arena.tapGolden(Vector2(p.dx, p.dy))) {
                                return;
                              }
                              // With two clocks each half of the arena is one clock
                              // (R-DRUGI-1).
                              final clock =
                                  controller.clocks.length > 1 &&
                                      p.dx > arena.size.x / 2
                                  ? 1
                                  : 0;
                              controller.onPointerDown(
                                e.timeStamp,
                                clock: clock,
                              );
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
                                      child: GameWidget(game: arena),
                                    ),
                                  ),
                                ),
                                // Offer tiles float over the arena's top corners but
                                // swallow their own taps (U-22).
                                Positioned(
                                  left: 8,
                                  right: 8,
                                  top: 4,
                                  child: _ownTaps(
                                    ListenableBuilder(
                                      listenable: _slow,
                                      builder: (context, _) => AdCornerButtons(
                                        controller: controller,
                                      ),
                                    ),
                                  ),
                                ),
                                // The pause button (U-29): top middle, between the
                                // ad tiles, in the band the dial keeps free.
                                Positioned(
                                  top: 4,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: _ownTaps(
                                      ListenableBuilder(
                                        listenable: controller,
                                        builder: (context, _) =>
                                            PauseButton(controller: controller),
                                      ),
                                    ),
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
                          middle: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListenableBuilder(
                                key: CoachTargets.combo,
                                listenable: controller,
                                builder: (context, _) =>
                                    ComboMeter(controller: controller),
                              ),
                              ListenableBuilder(
                                key: CoachTargets.modeRow,
                                listenable: _slow,
                                builder: (context, _) =>
                                    ModeRow(controller: controller),
                              ),
                              ListenableBuilder(
                                listenable: _slow,
                                builder: (context, _) => NextGoalBar(
                                  controller: controller,
                                  onTap: (goal) {
                                    if (goal.kind == GoalKind.unlockClock) {
                                      _openPerks();
                                    } else if (goal.kind == GoalKind.newLoop) {
                                      if (controller.pendingTip == 'loop') {
                                        controller.tipActed('loop');
                                      }
                                      showChronicle(context, controller);
                                    } else {
                                      setState(() {
                                        _tab = 0;
                                        _shopCollapsed = false;
                                      });
                                    }
                                  },
                                ),
                              ),
                              ListenableBuilder(
                                listenable: _slow,
                                builder: (context, _) => _ShopHeader(
                                  tab: _tab,
                                  amount: _amount,
                                  collapsed: _shopCollapsed,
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
                                  onToggle: () => setState(
                                    () => _shopCollapsed = !_shopCollapsed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          shop: _shopCollapsed
                              ? null
                              : RepaintBoundary(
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
    required this.onStats,
    required this.onPrestige,
    required this.onSettings,
    required this.onHelp,
  });
  final GameController controller;
  final VoidCallback onSecretTap;
  final VoidCallback onAchievements;
  final VoidCallback onStats;
  final VoidCallback onPrestige;
  final VoidCallback onSettings;
  final VoidCallback onHelp;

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
          return Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 10),
                  _icon(
                    'trophy',
                    l.achievementsTitle,
                    const Key('open-achievements'),
                    onAchievements,
                  ),
                  const SizedBox(width: 6),
                  _icon(
                    'bar_chart',
                    l.statsTitle,
                    const Key('open-stats'),
                    onStats,
                  ),
                  const SizedBox(width: 6),
                  // Stopwatch faces (docs/12 §3.3): out of the settings,
                  // where players did not find them.
                  DialButton(
                    controller: controller,
                    onTap: () => showDialsSheet(context, controller),
                  ),
                  Expanded(
                    child: Align(
                      // Next to the records and stats, not floating
                      // off-centre between the two icon groups (playtest).
                      alignment: Alignment.centerLeft,
                      // Not during the tutorial: one new thing at a time
                      // (playtest: "what is 0/5 · 0/50?").
                      child: controller.state.tutorialDone
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Challenges (docs/02 §18).
                                    KeyedSubtree(
                                      key: CoachTargets.challenges,
                                      child: ChallengeBadge(
                                        controller: controller,
                                        onTap: () =>
                                            showChallenges(context, controller),
                                      ),
                                    ),
                                    if (controller.state.challenges.isNotEmpty)
                                      const SizedBox(width: 6),
                                    // Mainsprings (docs/12 §3.1).
                                    SpringBadge(controller: controller),
                                    if (controller.season != null &&
                                        controller.econ.springsUnlocked)
                                      const SizedBox(width: 6),
                                    SeasonBadge(
                                      controller: controller,
                                      onTap: () =>
                                          showSeasonDialog(context, controller),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                  _icon(
                    'red_question_mark',
                    l.helpTitle,
                    const Key('open-help'),
                    onHelp,
                  ),
                  const SizedBox(width: 6),
                  // A downloaded update waits in the settings (it outlives
                  // the message about it).
                  ValueListenableBuilder<bool>(
                    valueListenable: appUpdateReady,
                    builder: (context, ready, child) =>
                        AlertDot(show: ready, child: child!),
                    child: _icon(
                      'gear',
                      l.settingsTitle,
                      const Key('open-settings'),
                      onSettings,
                    ),
                  ),
                  const SizedBox(width: 6),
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
                  const SizedBox(width: 10),
                ],
              ),
              // Shrinks rather than overflows (large text, huge numbers in
              // scientific notation; U-35).
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  key: CoachTargets.balance,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    AnimatedCounter(
                      key: const Key('balance'),
                      value: controller.state.tiki,
                      decimalSeparator: l.decimalSeparator,
                      notation: controller.settings.notation,
                      whole: true,
                      bump: !controller.settings.reduceMotion,
                    ),
                    const SizedBox(width: 6),
                    ResText(
                      l.tikiLabel,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              EffectChips(controller: controller),
              AnimatedOpacity(
                key: CoachTargets.perSecond,
                opacity: ps > 0 ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: Text(
                  f.perSecond(ps),
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 16,
                    color: Palette.outline.withValues(alpha: 0.7),
                  ),
                ),
              ),
              // What the next hit pays, per tier (playtest: is tapping
              // worth it at high income?).
              if (controller.state.tutorialDone)
                _PerfectPrice(controller: controller, f: f),
            ],
          );
        },
      ),
    );
  }
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader({
    required this.tab,
    required this.amount,
    required this.collapsed,
    required this.clocksAlert,
    required this.skillsAlert,
    required this.onTab,
    required this.onAmount,
    required this.onToggle,
  });

  final int tab;
  final BuyAmount amount;
  final bool collapsed;
  final bool clocksAlert;
  final bool skillsAlert;
  final ValueChanged<int> onTab;
  final ValueChanged<BuyAmount> onAmount;
  final VoidCallback onToggle;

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
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if ((v > 200 && !collapsed) || (v < -200 && collapsed)) onToggle();
      },
      child: Column(
        children: [
          // Drag or tap the handle to fold the shop away (U-2).
          GestureDetector(
            key: const Key('shop-toggle'),
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: SizedBox(
              width: 120,
              height: 18,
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
          Padding(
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
        ],
      ),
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
    return Text(
      l.jackpotPrice(
        controller.balance.round.target.toStringAsFixed(2),
        f.n(pay),
      ),
      key: const Key('perfect-price'),
      style: TextStyle(
        fontFamily: Fonts.display,
        fontSize: 13,
        color: Palette.perfectText,
      ),
    );
  }
}

/// The arena, the strip under it (combo, modes, goal, shop tabs) and the
/// shop list (U-1, U-1a). The strip takes its own height; of the rest the
/// arena gets half, or all of it with the shop folded, but never less
/// than [Stage.minArenaHeight] while the shop list can give way down to
/// about one card. Chips, goals and effects used to shrink only the dials.
class ArenaShopLayout extends StatelessWidget {
  const ArenaShopLayout({
    super.key,
    required this.arena,
    required this.middle,
    this.shop,
    this.roomy = false,
  });
  final Widget arena;

  /// A painted skin is chosen (docs/22): its bezel and parts need room
  /// around the face, so the arena takes a bit more of the height.
  final bool roomy;

  /// The arena's share of the height left with the shop open.
  static const share = 0.5;
  static const roomyShare = 0.58;
  final Widget middle;

  /// The shop list; null when folded away.
  final Widget? shop;

  /// What the shop list keeps when the arena needs room: one card and a bit.
  static const minShopHeight = 96.0;

  @override
  Widget build(BuildContext context) {
    // The arena and the shop each in a semantics container of their own:
    // laid out tight, they relayout on their own, and without a container
    // the framework lost the shop rows' semantics geometry when the list
    // changed (a null check in flushSemantics at a loop's end).
    Widget part(Widget child) =>
        Semantics(container: true, explicitChildNodes: true, child: child);
    return CustomMultiChildLayout(
      delegate: _ArenaShopDelegate(hasShop: shop != null, roomy: roomy),
      children: [
        LayoutId(id: _Part.arena, child: part(arena)),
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

enum _Part { arena, middle, shop }

class _ArenaShopDelegate extends MultiChildLayoutDelegate {
  _ArenaShopDelegate({required this.hasShop, this.roomy = false});
  final bool hasShop;
  final bool roomy;

  @override
  void performLayout(Size size) {
    final w = size.width;
    final mid = layoutChild(
      _Part.middle,
      BoxConstraints(maxWidth: w, minWidth: w, maxHeight: size.height),
    );
    final rest = (size.height - mid.height).clamp(0.0, double.infinity);
    var arena = rest;
    if (hasShop) {
      arena = math.max(
        rest * (roomy ? ArenaShopLayout.roomyShare : ArenaShopLayout.share),
        math.min(Stage.minArenaHeight, rest - ArenaShopLayout.minShopHeight),
      );
      arena = arena.clamp(0.0, rest);
    }
    // Whole pixels: the chips below stay on round positions.
    arena = arena.floorToDouble();
    layoutChild(_Part.arena, BoxConstraints.tight(Size(w, arena)));
    positionChild(_Part.arena, Offset.zero);
    positionChild(_Part.middle, Offset(0, arena));
    if (hasShop) {
      final shopTop = arena + mid.height;
      layoutChild(
        _Part.shop,
        BoxConstraints.tight(Size(w, math.max(0, size.height - shopTop))),
      );
      positionChild(_Part.shop, Offset(0, shopTop));
    }
  }

  @override
  bool shouldRelayout(_ArenaShopDelegate old) =>
      old.hasShop != hasShop || old.roomy != roomy;
}
