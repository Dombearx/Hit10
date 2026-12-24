import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';

import '../ads/rewarded_ads.dart';
import '../engine/ad_offers.dart';
import '../engine/round_engine.dart';

import 'package:flutter/widgets.dart';

import '../arena/arena_game.dart';
import 'game_controller.dart';
import 'widgets/coach.dart';

/// `hit10Qa.tapAt(t)` taps when the current round's stopwatch shows `t`
/// (starting a round first if needed); `hit10Qa.state()` returns JSON.
void registerQaHook(GameController c) {
  final api = JSObject();
  api.setProperty(
    'tapAt'.toJS,
    ((JSNumber t, [JSNumber? offsetSeconds]) {
      final game = t.toDartDouble;
      // A human-like error in real seconds (playtest bots), 0 = exact.
      final off = offsetSeconds?.toDartDouble ?? 0;
      if (c.round.phase != RoundPhase.running) {
        c.onPointerDown(Duration.zero);
      }
      final dueReal = c.round.startedAt + c.round.timeMap.realAt(game) + off;
      // Timers fire late by a frame or more (slow headless rendering): wake
      // 250 ms early, then spin. QA builds only, so blocking is fine.
      final delayUs = ((dueReal - c.now() - 0.25) * 1e6).round();
      Timer(Duration(microseconds: delayUs < 0 ? 0 : delayUs), () {
        while (c.now() < dueReal) {}
        c.onPointerDown(Duration.zero);
      });
    }).toJS,
  );
  api.setProperty(
    'freeze'.toJS,
    ((JSBoolean on) {
      c.qaFrozen = on.toDart;
      // Slow every animation (Flame's too, it runs on a Ticker) so slow
      // high-DPR screenshots still catch the effects mid-flight.
      timeDilation = on.toDart ? 25 : 1;
    }).toJS,
  );
  // A skin reaction on one dial, without a round (skin previews).
  api.setProperty(
    'skinFx'.toJS,
    ((JSNumber clock, JSString kind) {
      final d = ArenaGame.current?.stage.dials;
      final i = clock.toDartInt;
      if (d != null && i < d.length) d[i].qaSkinResult(kind.toDart);
    }).toJS,
  );
  // The skins' cover map: which arena pixels a bubble would hide behind
  // ('1'), 4 px per character, row after row.
  api.setProperty(
    'cover'.toJS,
    (() {
      final s = ArenaGame.current?.stage;
      final m = s?.debugCoverMask;
      if (s == null || m == null) return '{}';
      return jsonEncode({
        'w': s.debugCoverW,
        'h': s.debugCoverH,
        'step': 4,
        'mask': m.join(),
      });
    }).toJS,
  );
  // Where the arena and its dials are (layout checks).
  api.setProperty(
    'layout'.toJS,
    (() {
      final g = ArenaGame.current;
      if (g == null || !g.isLoaded) return '{}';
      final s = g.stage;
      // Where the arena is on the page (taps, screenshot overlays).
      final box = g.buildContext?.findRenderObject();
      final at = box is RenderBox ? box.localToGlobal(ui.Offset.zero) : null;
      return jsonEncode({
        'size': [g.size.x, g.size.y],
        'top': [at?.dx, at?.dy],
        // How much of the arena the skins cover (the bubbles' cover map).
        'cover': s.coveredPart(ui.Rect.fromLTWH(0, 0, g.size.x, g.size.y)),
        'dials': [
          for (var i = 0; i < s.dials.length; i++)
            {
              'c': [s.centerOf(i).x, s.centerOf(i).y],
              'r': s.radiusOf(i),
            },
        ],
      });
    }).toJS,
  );
  // Part of a rectangle the skins cover (bubble placement checks).
  api.setProperty(
    'coverAt'.toJS,
    ((JSNumber x, JSNumber y, JSNumber w, JSNumber h) {
      final s = ArenaGame.current?.stage;
      return (s?.coveredPart(
                ui.Rect.fromLTWH(
                  x.toDartDouble,
                  y.toDartDouble,
                  w.toDartDouble,
                  h.toDartDouble,
                ),
              ) ??
              -1)
          .toJS;
    }).toJS,
  );
  api.setProperty('tapNow'.toJS, (() => c.onPointerDown(Duration.zero)).toJS);
  api.setProperty(
    'state'.toJS,
    (() {
      final s = c.state;
      return jsonEncode({
        'tiki': s.tiki,
        'phase': c.round.phase.name,
        // Identifies a round, skipped ones included (playtest bots).
        'roundStart': c.round.startedAt,
        'gameTime': c.round.gameTime(c.now()),
        'rounds': s.stats.rounds,
        'byTier': s.stats.byTier.map((k, v) => MapEntry(k.name, v)),
        'lastError': c.round.lastGrade?.error,
        'owned': s.owned,
        'milestones': {
          for (final g in c.balance.generators)
            if (c.econ.owned(g.id) > 0) g.id: c.econ.milestonesReached(g.id),
        },
        'passive': c.engine.passive(),
        'pendingOffline': c.pendingOffline?.amount,
        'skills': s.skills,
        'combo': s.comboStreak,
        'mult': c.engine.comboMultiplier(),
        'shield': s.shieldCharges,
        'frenzyLeft': c.engine.frenzyLeft,
        'hotHandLeft': c.engine.hotHandLeft,
        'frenzyLastRound': c.engine.frenzyLastRound,
        'hotHandLastRound': c.engine.hotHandLastRound,
        'goldenVisible': c.engine.goldenVisibleLeft,
        'goldenArmed': c.engine.goldenArmed,
        'goldenRound': c.engine.goldenRound,
        'goldenCaught': s.lifetime.goldenCaught,
        'achievements': s.achievements.length,
        'chronons': s.chronons,
        'shards': s.shards,
        'perks': s.perks.toList(),
        'tutorial': c.tutorialStep.name,
        'season': c.season?.key,
        'seasonCatches': s.seasonCatches,
        'seasonHits': s.seasonHits,
        'seasonsDone': s.seasonsDone.toList(),
        'clocks': c.clocks.length,
        'clockPhases': [for (final k in c.clocks) k.round.phase.name],
        'turboLeft': s.turboLeft,
        'tip': c.pendingTip,
      }).toJS;
    }).toJS,
  );
  // Playtest bots: what the shop shows right now, with prices.
  api.setProperty(
    'shop'.toJS,
    (() {
      final e = c.econ;
      final items = <Map<String, Object?>>[];
      for (final (i, g) in c.balance.generators.indexed) {
        if (!e.generatorUnlocked(g.id)) continue;
        final prevOwned = i == 0 || e.owned(c.balance.generators[i - 1].id) > 0;
        if (!prevOwned && e.owned(g.id) == 0) break;
        items.add({
          'kind': 'gen',
          'id': g.id,
          'cost': e.generatorCost(g.id),
          'owned': e.owned(g.id),
        });
      }
      for (final sk in c.balance.skills) {
        final cost = e.skillCost(sk.id);
        final shown =
            e.level(sk.id) > 0 ||
            c.state.peakTiki >= sk.baseCost * c.balance.ui.skillRevealFraction;
        if (cost != null && shown) {
          items.add({
            'kind': 'skill',
            'id': sk.id,
            'cost': cost,
            'level': e.level(sk.id),
          });
        }
      }
      return jsonEncode(items).toJS;
    }).toJS,
  );
  api.setProperty(
    'buyAny'.toJS,
    ((JSString kind, JSString id) {
      final r = switch (kind.toDart) {
        'gen' => c.buyGenerators(id.toDart, 1),
        _ => c.buySkill(id.toDart),
      };
      return r.name.toJS;
    }).toJS,
  );
  api.setProperty(
    'ads'.toJS,
    (() => jsonEncode([
      for (final o in AdOffer.values)
        if (c.ads.available(o, c.wallMs())) o.name,
    ]).toJS).toJS,
  );
  api.setProperty(
    'watchAd'.toJS,
    ((JSString offer) {
      final o = AdOffer.values.byName(offer.toDart);
      unawaited(c.watchAd(o, FakeRewardedAds(delay: Duration.zero)));
    }).toJS,
  );
  api.setProperty('catchGolden'.toJS, (() => c.claimGolden()).toJS);
  api.setProperty(
    'previewSeason'.toJS,
    ((JSString? id) => c.previewSeason(id?.toDart)).toJS,
  );
  api.setProperty('dismissTip'.toJS, (() => c.dismissTip()).toJS);
  api.setProperty('collectOffline'.toJS, (() => c.collectOffline()).toJS);
  api.setProperty(
    'grant'.toJS,
    // The next economy tick (≤ 0.1 s) repaints the counter.
    ((JSNumber amount) => c.state.earn(amount.toDartDouble)).toJS,
  );
  // Pretend the player left [seconds] ago, then came back.
  api.setProperty(
    'awayFor'.toJS,
    ((JSNumber seconds) {
      c.state.lastSeenMs -= (seconds.toDartDouble * 1000).round();
      c.resume();
    }).toJS,
  );
  api.setProperty(
    'buy'.toJS,
    ((
      JSString id,
      JSNumber count,
    ) => c.buyGenerators(id.toDart, count.toDartInt).name.toJS).toJS,
  );
  api.setProperty(
    'setSkill'.toJS,
    ((JSString id, JSNumber level) {
      c.state.skills[id.toDart] = level.toDartInt;
      if (id.toDart == 'shield') {
        c.state.shieldCharges = c.engine.maxShieldCharges();
      }
    }).toJS,
  );
  api.setProperty('summonGolden'.toJS, (() => c.engine.summonGolden()).toJS);
  api.setProperty(
    'effect'.toJS,
    ((JSString name, JSNumber seconds) {
      final v = seconds.toDartDouble;
      if (name.toDart == 'frenzy') c.engine.frenzyLeft = v;
      if (name.toDart == 'hotHand') c.engine.hotHandLeft = v;
    }).toJS,
  );
  api.setProperty(
    'setup'.toJS,
    ((JSString json) {
      final m = jsonDecode(json.toDart) as Map<String, dynamic>;
      if (m['perks'] case final List<dynamic> p) {
        c.state.perks.addAll(p.cast<String>());
      }
      if (m['shards'] case final num v) c.state.shards = v.toInt();
      if (m['owned'] case final Map<String, dynamic> o) {
        for (final e in o.entries) {
          c.state.owned[e.key] = (e.value as num).toInt();
        }
      }
      if (m['perfects'] case final num v) c.state.lifetime.perfects = v.toInt();
      if (m['earnedTotal'] case final num v) c.state.earnedTotal = v.toDouble();
      if (m['playSeconds'] case final num v) c.state.playSeconds = v.toDouble();
      // Lifetime play (challenges unlock a while after the tutorial).
      if (m['secondsPlayed'] case final num v) {
        c.state.lifetime.secondsPlayed = v.toDouble();
      }
      if (m['combo'] case final num v) c.state.comboStreak = v.toInt();
      if (m['turboLeft'] case final num v) c.state.turboLeft = v.toDouble();
      if (m['tipsSeen'] case final List<dynamic> t) {
        c.state.tipsSeen.addAll(t.cast<String>());
      }
      // Mainsprings and dial faces (docs/12).
      if (m['prestiges'] case final num v) c.state.prestiges = v.toInt();
      // The winding reserve as left by hits just now (R-SPR-3).
      if (m['springReserve'] case final num v) {
        c.state
          ..springReserve = v.toDouble()
          ..springReserveMs = c.wallMs();
      }
      if (m['chronons'] case final num v) c.state.chronons = v.toInt();
      // Time Loops (docs/13).
      if (m['loop'] case final num v) c.state.loop = v.toInt();
      if (m['loopStartMs'] case final num v) {
        c.state.loopStartMs = v.toInt();
      }
      if (m['loopsDone'] case final num v) c.state.loopsDone = v.toInt();
      if (m['loopRules'] case final List<dynamic> r) {
        c.state.loopRules
          ..clear()
          ..addAll(r.cast<String>());
      }
      if (m['seals'] case final List<dynamic> r) {
        c.state.seals.addAll(r.cast<String>());
      }
      if (m['springs'] case final num v) c.state.springs = v.toInt();
      // Two clocks side by side (layout previews).
      if (m['twoClocks'] case final bool on) {
        c.state.perks.add('secondClock');
        c.setMode(secondClock: on);
      }
      // A dial face by id, every face unlocked first (skin previews).
      if (m['dial'] case final String d) {
        c.unlockAllDials();
        c.setDial(d);
      }
      if (m['clockLevels'] case final Map<String, dynamic> o) {
        for (final e in o.entries) {
          c.state.clockLevels[e.key] = (e.value as num).toInt();
        }
      }
      // Clock traits (docs/18).
      if (m['everOwned'] case final List<dynamic> g) {
        c.state.everOwned.addAll(g.cast<String>());
      }
      if (m['warmUpHits'] case final num v) c.state.warmUpHits = v.toInt();
      if (m['warmUpMultiplier'] case final num v) {
        c.state.warmUpMultiplier = v.toDouble();
      }
      if (m['expressCount'] case final num v) c.state.expressCount = v.toInt();
      if (m['earnedEver'] case final num v) {
        c.state.lifetime.earnedEver = v.toDouble();
      }
      if (m['dial'] case final String d) c.setDial(d);
      if (m['tutorialDone'] == true) c.finishTutorial();
      // Everything on at once (UI checks with every strip full).
      if (m['skills'] case final Map<String, dynamic> o) {
        for (final e in o.entries) {
          c.state.skills[e.key] = (e.value as num).toInt();
        }
        c.state.shieldCharges = c.engine.maxShieldCharges();
      }
      if (m['modeBlind'] case final bool on) c.setMode(blind: on);
      if (m['autoBuyerOn'] case final bool on) c.setMode(autoBuyer: on);
      // Today's challenges now, not at the next round's start.
      if (m.containsKey('secondsPlayed')) c.syncChallenges();
    }).toJS,
  );
  // Coach marks (R-TUT-1/2): what is shown, where, pinned to what.
  api.setProperty(
    'coach'.toJS,
    (() {
      Map<String, double>? rect(GlobalKey k) {
        final b = k.currentContext?.findRenderObject();
        if (b is! RenderBox || !b.attached || !b.hasSize) return null;
        final o = b.localToGlobal(Offset.zero);
        return {'l': o.dx, 't': o.dy, 'w': b.size.width, 'h': b.size.height};
      }

      return jsonEncode({
        'step': c.tutorialStep.name,
        'tip': c.pendingTip,
        'bubble': rect(CoachTargets.bubble),
        'pinnedTo': CoachTargets.pinned?.toString(),
        'target': CoachTargets.pinned == null
            ? null
            : rect(CoachTargets.pinned!),
        'screen': {
          'w': WidgetsBinding
              .instance
              .platformDispatcher
              .views
              .first
              .physicalSize
              .width,
          'h': WidgetsBinding
              .instance
              .platformDispatcher
              .views
              .first
              .physicalSize
              .height,
          'dpr': WidgetsBinding
              .instance
              .platformDispatcher
              .views
              .first
              .devicePixelRatio,
        },
        'arena': rect(CoachTargets.arena),
        'combo': rect(CoachTargets.combo),
        'playSeconds': c.state.playSeconds,
      }).toJS;
    }).toJS,
  );
  api.setProperty('tutorialOk'.toJS, (() => c.nextTutorialStep()).toJS);
  api.setProperty('replayTutorial'.toJS, (() => c.replayTutorial()).toJS);
  api.setProperty('openSkills'.toJS, (() => c.tipActed('skills')).toJS);
  api.setProperty('save'.toJS, (() => c.save().toJS).toJS);
  api.setProperty(
    'wipe'.toJS,
    (() => (c.store?.clear() ?? Future<void>.value()).toJS).toJS,
  );
  globalContext.setProperty('hit10Qa'.toJS, api);
}
