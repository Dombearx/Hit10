import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart' hide Timer;
import 'package:flame/game.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart' show ValueNotifier, WidgetsBinding;

import '../engine/game_engine.dart';
import '../engine/round_engine.dart';
import '../model/grading.dart';
import '../model/number_format.dart';
import '../model/showcase.dart';
import '../skins/art_dial.dart';
import '../skins/art_skin.dart';
import '../ui/game_controller.dart';
import '../ui/dial_skins.dart';
import '../ui/seasons_ui.dart';
import '../ui/theme.dart';
import '../ui/catalog.dart';
import 'baked.dart';
import 'generator_popup.dart';
import 'golden_clock.dart';
import 'particles.dart';
import 'pop_text.dart';

/// Localised strings the arena draws (it has no BuildContext).
class ArenaLabels {
  const ArenaLabels({
    required this.perfect,
    required this.great,
    required this.good,
    required this.early,
    required this.late,
    required this.close,
    required this.tapToStart,
    required this.decimalSeparator,
    required this.goldenRound,
    required this.goldenEscaped,
    required this.frenzy,
    required this.lucky,
    required this.hotHand,
    required this.luckyBump,
    required this.shieldSaved,
    this.springWound,
    this.springEmpty,
    this.justInTime,
  });
  final String perfect;
  final String great;
  final String good;
  final String early;
  final String late;
  final String close;
  final String tapToStart;

  final String decimalSeparator;
  final String goldenRound;
  final String goldenEscaped;
  final String Function(String mult) frenzy;
  final String Function(String amount) lucky;
  final String Function(String mult) hotHand;
  final String luckyBump;
  final String shieldSaved;

  /// "Mainspring +15 min" after an exact hit (docs/12 R-SPR-3).
  final String Function(String minutes)? springWound;

  /// "Winding reserve empty": the exact hit wound nothing (R-SPR-3).
  final String? springEmpty;

  /// "Just in time!": Frenzy or Hot hand ran out mid-round but the round
  /// still got it (R-ZLOTA-7).
  final String? justInTime;
}

/// The stopwatch arena (docs/04 §1, §3). Pure drawing: all game decisions
/// happen in [GameController]; this only reads it and reacts to feedback.
/// One dial's whole skin for the screen's backdrop and its face (arena
/// coordinates), which the arena draws itself.
/// [bounds]: where the picture draws, uncut (the backdrop's layer stays
/// that small rather than the whole screen).
typedef SkinBackdropPic = ({ui.Picture pic, Rect face, Rect bounds});

class ArenaGame extends FlameGame {
  ArenaGame(this.controller, this.labels);

  final GameController controller;
  ArenaLabels labels;

  late final Stage stage;
  StreamSubscription<HitFeedback>? _sub;

  /// Skins drawn whole behind the screen ([ArtSkin.backdrop]), one picture
  /// per dial in arena coordinates; null when none. Told to listeners in
  /// the next update, outside the paint phase.
  final backdrop = ValueNotifier<List<SkinBackdropPic>?>(null);
  final _backdropNext = <int, SkinBackdropPic>{};
  bool _backdropDirty = false;

  /// A dial hands over this frame's whole skin for [backdrop].
  void setBackdrop(int dial, SkinBackdropPic? pic) {
    if (pic == null) {
      if (_backdropNext.remove(dial) == null) return;
    } else {
      _backdropNext[dial] = pic;
    }
    _backdropDirty = true;
  }

  @override
  Color backgroundColor() => const Color(0x00000000);

  /// The arena on screen, for the QA hook's layout readout.
  static ArenaGame? current;

  @override
  Future<void> onLoad() async {
    current = this;
    Baked.devicePixelRatio =
        WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    images.prefix = 'assets/';
    for (final name in {
      for (final art in generatorArt.values) art.main,
      for (final look in seasonLooks.values) look.item,
    }) {
      try {
        _emoji[name] = await images.load(EmojiArt.file(name));
      } on Object {
        // A missing emoji just leaves the bubble without an icon.
      }
    }
    stage = Stage(this);
    await add(stage);
    _warmUp();
    _sub = controller.feedback.listen(stage.onFeedback);
    _starts = controller.roundStarts.listen((e) {
      wake(); // a round started from the pause button or a screen reader
      stage.onRoundStart(e.$2, clock: e.$1);
    });
  }

  /// Renders every effect label once, off screen, so the first PERFECT does
  /// not stall on font rasterisation and shader setup.
  void _warmUp() {
    final r = stage.radius;
    for (final (text, size) in [
      (labels.perfect, r * 0.24),
      (labels.great, r * 0.22),
      (labels.good, r * 0.2),
      (labels.early, r * 0.17),
      (labels.late, r * 0.17),
      (labels.close, r * 0.18),
      (labels.goldenRound, r * 0.2),
      ('+0123456789KMBT', r * 0.2),
    ]) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: Fonts.display,
            fontSize: size,
            color: Palette.perfect,
            shadows: const [
              Shadow(color: Palette.outline, offset: Offset(0, 3)),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      Baked(
        p.width + 8,
        p.height + 8,
        (c) => p.paint(c, Offset.zero),
      ).dispose();
    }
  }

  StreamSubscription<(int, bool)>? _starts;
  GoldenClock? _golden;
  bool _goldenFromLeft = true;

  /// The screen asks before treating a tap as a round tap (R-ZLOTA-1).
  bool tapGolden(Vector2 p) {
    final g = _golden;
    if (g == null || !g.hits(p)) return false;
    g.leave(caught: true);
    stage.particles.burst(
      origin: g.position,
      count: 40,
      colors: const [Palette.perfect, Color(0xFFFFF3B0), Palette.perfectDeep],
      speedMin: 200,
      speedMax: 700,
    );
    _golden = null;
    controller.claimGolden();
    return true;
  }

  void _updateGolden() {
    final visible = controller.engine.goldenVisibleLeft > 0;
    if (visible && _golden == null) {
      _goldenFromLeft = !_goldenFromLeft;
      final g = GoldenClock(
        arenaSize: size,
        dialTop: stage.center.y - stage.radius,
        radius: stage.radius * 0.2,
        life: controller.balance.golden.visibleFor,
        elapsed: math.max(
          0,
          controller.balance.golden.visibleFor -
              controller.engine.goldenVisibleLeft,
        ),
        fromLeft: _goldenFromLeft,
        calm: stage.reduceMotion,
        item: _emoji[seasonLooks[controller.season?.id]?.item],
        express: controller.engine.nextGoldenExpress,
      );
      _golden = g;
      stage.add(g);
    } else if (!visible && _golden != null) {
      _golden!.leave(caught: false);
      _golden = null;
    }
  }

  final Map<String, ui.Image> _emoji = {};
  final _rng = math.Random();
  bool _popupLeft = true;

  /// The bubble currently shown on each side (left, right).
  final _popups = <GeneratorPopup?>[null, null];

  // ---------------------------------------------- battery (docs/05 T-21a) --

  /// Seconds of stillness before the arena stops drawing: long enough for
  /// the last result's effects to finish.
  static const sleepAfter = 3.0;

  double _stillFor = 0;

  /// While asleep: the economy ticks at 10 Hz without frames.
  Timer? _sleepTick;
  int? _sleepLook;

  bool get asleep => _sleepTick != null;

  /// Nothing on the arena moves: every stopwatch waits (paused, or stopped
  /// after untapped rounds), no golden clock flies and no generator is
  /// owned (their bubbles keep flying through a pause, by design).
  bool get _still =>
      controller.clocks.every((c) => c.round.phase == RoundPhase.waiting) &&
      !controller.balance.generators.any(
        (g) => controller.econ.owned(g.id) > 0,
      ) &&
      controller.engine.goldenVisibleLeft <= 0 &&
      _golden == null;

  /// What a still arena shows; when it changes, one frame is drawn.
  int _look() => Object.hashAll([
    controller.state.dial,
    controller.engine.goldenRound,
    controller.season?.id,
    controller.state.tutorialDone,
    controller.coachTiming,
    controller.settings.reduceMotion,
    labels,
    size.x,
    size.y,
    for (final c in controller.clocks) c.round.gameTime(controller.now()),
  ]);

  void _sleep() {
    _sleepLook = _look();
    pauseEngine();
    _sleepTick = Timer.periodic(const Duration(milliseconds: 100), (_) {
      controller.tick();
      if (!_still) {
        wake();
      } else if (_look() != _sleepLook) {
        _sleepLook = _look();
        stepEngine(); // draw the change, stay asleep
      }
    });
  }

  /// Back to full frames: a touch on the arena, the app shown again, or
  /// something on it starts to move.
  void wake() {
    _sleepTick?.cancel();
    _sleepTick = null;
    _stillFor = 0;
    if (paused) resumeEngine();
  }

  /// The app is hidden: no ticking in the background (offline income
  /// covers that time, R-OFF-1); [wake] when it is shown again.
  void suspend() {
    _sleepTick?.cancel();
    _sleepTick = null;
  }

  @override
  void update(double dt) {
    if (_backdropDirty) {
      _backdropDirty = false;
      backdrop.value = _backdropNext.isEmpty
          ? null
          : _backdropNext.values.toList(growable: false);
    }
    controller.tick();
    if (!asleep) {
      if (_still) {
        _stillFor += dt;
        if (_stillFor >= sleepAfter) {
          _sleep();
          return;
        }
      } else {
        _stillFor = 0;
      }
    }
    _updateGolden();
    // Calm mode: a third of the bubbles beside the dial.
    controller.showcase.maxPerSecond =
        controller.balance.ui.generatorPopupsPerSecond *
        (stage.reduceMotion ? 1 / 3 : 1);
    for (final hit in controller.showcase.update(dt, controller.econ)) {
      _spawnPopup(hit);
    }
    super.update(dt);
  }

  void _spawnPopup(ShowcaseHit hit) {
    _popupLeft = !_popupLeft;
    final side = _popupLeft ? 0 : 1;
    final scale = (stage.radiusOf(0) / 150).clamp(0.7, 1.3);
    // Where the skins leave room, nearest the dial: over the dials, which
    // stand on the arena's foot (owner, 4.12.2026: under a pair they rose
    // straight behind it). Then a shorter flight, a smaller bubble, then
    // the clock's picture alone (owner, 5.12.2026: a skin that fills the
    // arena, the station board, left the bubbles almost wholly hidden). The
    // first that a skin hides little of wins, or else the least hidden.
    // Every one floats up at the usual bubble's speed (owner, 6.12.2026:
    // the small ones stood still); a tight spot gets a shorter flight.
    GeneratorPopup? best;
    Vector2? bestAt;
    var bestHidden = double.infinity, bestLifeK = 1.0;
    for (final (k, lifeK, compact) in [
      (1.0, 1.0, false),
      (1.0, 0.75, false),
      (0.8, 0.75, false),
      (1.0, 1.0, true),
      (1.0, 0.8, true),
      (1.0, 0.65, true),
    ]) {
      final popup = GeneratorPopup(
        emoji: _emoji[generatorArt[hit.generator]?.main],
        time: formatStopwatch(hit.gameTime),
        reward: hit.tier == Tier.miss
            ? '—'
            : '+${formatNumber(hit.reward, decimalSeparator: labels.decimalSeparator)}',
        tier: hit.tier,
        scale: scale * k,
        compact: compact,
      );
      final size = popup.bubbleSize, rise = popup.risePx * lifeK;
      var spot = _popupSpot(side, size, rise);
      if (spot == null) continue;
      // Hidden behind its skin on its own side (Przedwieczny's tentacles):
      // a clear place on the other side is better.
      if (spot.$2 > 0.03) {
        final alt = _popupSpot(side, size, rise, whole: true);
        if (alt != null && alt.$2 < spot.$2 - 0.03) spot = alt;
      }
      // A smaller one only when it really shows more.
      if (spot.$2 < bestHidden - 0.1) {
        best = popup;
        bestAt = spot.$1;
        bestHidden = spot.$2;
        bestLifeK = lifeK;
      }
      if (bestHidden <= mostlyClear) break;
    }
    final popup = best, at = bestAt;
    if (popup == null || at == null) return;
    {
      final size = popup.bubbleSize, rise = popup.risePx * bestLifeK;
      final path = Rect.fromLTRB(
        at.x - size.x / 2,
        at.y - size.y / 2 - rise,
        at.x + size.x / 2,
        at.y + size.y / 2,
      );
      // The older bubble on this side goes, and so does the other side's
      // when the new one would cover it (both in one gap between dials).
      for (final (i, old) in _popups.indexed) {
        if (old == null) continue;
        final o = Rect.fromCenter(
          center: old.position.toOffset(),
          width: old.bubbleSize.x,
          height: old.bubbleSize.y,
        );
        if (i == side || o.overlaps(path)) old.dismiss();
      }
      _popups[side] = popup..moveTo(at, lifeK: bestLifeK);
      stage.add(popup);
    }
  }

  /// The part of a bubble's flight before it starts to fade out
  /// ([GeneratorPopup.life]: the last 30%), which must stay in view.
  static const _clearPart = 0.6;

  /// A bubble a skin hides at most this part of is good enough.
  /// Skins hide pixels, not boxes, so a bubble is wanted whole in view
  /// (owner, 6.12.2026: a quarter hidden still looked tucked under).
  static const mostlyClear = 0.02;

  /// Where a bubble of [size] that floats [rise] px up may start on
  /// [side] (the left or right half of the arena, or the [whole] arena),
  /// and the part of it a skin hides there.
  ///
  /// Bubbles never cover a dial's face and ring (playtest: they distracted
  /// from the tap area) or the buttons in the arena's top corners. They
  /// stay behind the skins (owner, 3.12.2026: the skin comes first, the
  /// bubbles are extras), so they go where a skin hides the least of them.
  (Vector2, double)? _popupSpot(
    int side,
    Vector2 size,
    double rise, {
    bool whole = false,
  }) {
    final n = controller.clocks.length;
    final faces = [
      for (var i = 0; i < n; i++)
        (stage.centerOf(i), stage.radiusOf(i) * 1.12 + 3),
    ];
    final skins = [for (var i = 0; i < n; i++) stage.skinRectOf(i)];
    // The Turbo button top left; the pause and the Golden second in one
    // row top right.
    // Their real size (38 px buttons at 8 px from the top, an 18 px
    // caption under them, a badge on the corner) and a few px of air: a
    // taller guess hid the room under the station board's bracket.
    final corners = [
      const Rect.fromLTWH(0, 0, 64, 72),
      Rect.fromLTWH(this.size.x - 108, 0, 108, 72),
    ];
    final arena = Rect.fromLTWH(4, 4, this.size.x - 8, this.size.y - 8);
    final half = whole
        ? Rect.fromLTRB(0, 0, this.size.x, this.size.y)
        : side == 0
        ? Rect.fromLTRB(0, 0, this.size.x / 2, this.size.y)
        : Rect.fromLTRB(this.size.x / 2, 0, this.size.x, this.size.y);
    final home = faces[side == 0 ? 0 : n - 1].$1;
    bool hitsFace(Rect b) => faces.any((f) {
      final p = Offset(
        f.$1.x.clamp(b.left, b.right),
        f.$1.y.clamp(b.top, b.bottom),
      );
      return (p - Offset(f.$1.x, f.$1.y)).distance < f.$2;
    });
    // (where, distance from the dial, part of the path under a skin)
    final spots = <(Vector2, double, double)>[];
    const step = 6.0;
    for (var y = half.top + size.y / 2; y < half.bottom; y += step) {
      for (var x = half.left + size.x / 2; x < half.right; x += step) {
        // What it passes over while it floats up and is still clear: it
        // fades out over the last part of its flight, which may slip
        // behind a skin or a button.
        final path = Rect.fromLTRB(
          x - size.x / 2,
          y - size.y / 2 - rise * _clearPart,
          x + size.x / 2,
          y + size.y / 2,
        );
        if (!_contains(arena, path) ||
            corners.any(path.overlaps) ||
            hitsFace(path)) {
          continue;
        }
        // What the skins really hide there, measured from the drawn
        // pixels; their boxes until the first measurement.
        // The start counts on its own too: the bubble is clearest there.
        final start = Rect.fromCenter(
          center: Offset(x, y),
          width: size.x,
          height: size.y,
        );
        final p0 = stage.coveredPart(path), p1 = stage.coveredPart(start);
        var hidden = p0 == null || p1 == null ? null : math.max(p0, p1);
        if (hidden == null) {
          var a = 0.0;
          for (final s in skins) {
            if (s == null || !s.overlaps(path)) continue;
            final o = s.intersect(path);
            a += o.width * o.height;
          }
          hidden = a / (path.width * path.height);
        }
        spots.add((Vector2(x, y), (Vector2(x, y) - home).length, hidden));
      }
    }
    if (spots.isEmpty) return null;
    // As little under the skin as there is (clear background when there
    // is enough of it), then near the dial, in a random place among the
    // nearest.
    final least = spots.map((s) => s.$3).reduce(math.min);
    var pool = [
      for (final s in spots)
        if (s.$3 <= least + 0.04) s,
    ];
    final clear = [
      for (final s in spots)
        if (s.$3 == 0) s,
    ];
    if (clear.length >= 6) pool = clear;
    pool.sort((a, b) => a.$2.compareTo(b.$2));
    final pick = pool[_rng.nextInt(math.max(1, pool.length ~/ 3))];
    return (pick.$1, pick.$3);
  }

  static bool _contains(Rect outer, Rect inner) =>
      inner.left >= outer.left &&
      inner.top >= outer.top &&
      inner.right <= outer.right &&
      inner.bottom <= outer.bottom;

  @override
  void onRemove() {
    _sub?.cancel();
    _starts?.cancel();
    suspend();
    super.onRemove();
  }
}

/// Everything inside the arena, shaken as one (docs/04 §3).
class Stage extends Component {
  Stage(this.game);

  final ArenaGame game;
  final List<Dial> dials = [];
  final ParticleField particles = ParticleField();
  final _rng = math.Random();

  double _shake = 0; // remaining seconds
  double _shakeAmp = 0;
  double _shakeDur = 1;
  double _wobble = 0; // miss: horizontal dial wobble, seconds remaining
  int _wobbleClock = 0;

  Vector2 get size => game.size;
  int get _count => game.controller.clocks.length;

  /// A pair version's pictures are drawn [PairLayout.art] times; the
  /// faces [pairSep] R from the middle.
  double get pairArt => _pairLayout?.art ?? 1;
  double get pairSep => _pairLayout!.sep;

  /// A thin margin at the arena's top. The pause button and the Turbo /
  /// Golden tiles moved up into the header (owner, 2.12.2026), so nothing
  /// floats over the dial any more.
  static const adTilesInset = 6.0;
  double get _top => game.controller.state.tutorialDone ? adTilesInset : 0;

  /// One dial in the middle across, or two side by side (docs/02 §9.2),
  /// standing on the arena's foot, right over the shop (owner, 4.12.2026:
  /// a gap under the dials only made the thumb reach higher). With a
  /// painted skin (docs/22) the whole skin stands there, a pair skin too;
  /// what the arena has left over is above them, where the earning
  /// bubbles fly.
  Vector2 centerOf(int i) {
    final two = _count == 2;
    final pl = _pairLayout;
    if (pl != null) {
      // A pair version: one picture across the arena, the faces left and
      // right of its middle.
      final r = radiusOf(i);
      final lo = _top + r * 1.1, hi = size.y - r * 1.1;
      return Vector2(
        size.x / 2 + (i == 0 ? -pl.sep : pl.sep) * r,
        lo > hi ? (lo + hi) / 2 : _footY(i).clamp(lo, hi),
      );
    }
    final y = _footY(i);
    if (_artBox == null) {
      return Vector2(size.x * (!two ? 0.5 : (i == 0 ? 0.26 : 0.74)), y);
    }
    final rect = _slot(i), r = radiusOf(i);
    final top = rect.top + _top, bottom = rect.bottom;
    // The face and the ring around it (1.1 r) stay in the arena even
    // when the skin is too tall to fit.
    final lo = top + r * 1.1, hi = bottom - r * 1.1;
    return Vector2(
      rect.center.dx,
      lo > hi ? (lo + hi) / 2 : _footY(i).clamp(lo, hi),
    );
  }

  /// Under the dials: a few px over the arena's foot.
  static const footGap = 4.0;

  /// The face's centre when what is drawn under it (the skin, or the ring
  /// round a plain face) ends [footGap] over the arena's foot.
  double _footY(int i) {
    final r = radiusOf(i);
    final b = _pairLayout?.box ?? _artBox;
    return size.y - math.max(b == null ? 0 : b[3] * r, r * 1.1) - footGap;
  }

  /// The face's radius. A painted skin shrinks it until the whole skin
  /// fits (owner, 2.12.2026: a skin is never cut); the arena is roomy
  /// for every face (ArenaShopLayout.share), so the face stays about 60%
  /// of the plain one or more on a phone.
  double radiusOf(int i) {
    final h = size.y - _top;
    final classic = _count == 1
        ? math.min(size.x * 0.40, h * heightShare)
        : math.min(size.x * 0.23, h * heightShare);
    final pl = _pairLayout;
    if (pl != null) {
      final b = pl.box;
      return math.min(
        math.min(size.x * 0.25, h * heightShare),
        math.min(
          size.x * 0.96 / (2 * math.max(-b[0], b[1])),
          h * 0.96 / (b[3] - b[2]),
        ),
      );
    }
    final b = _artBox;
    if (b == null) return classic;
    final rect = _slot(i);
    // The face is centred across, so the wider side counts twice.
    final fit = math.min(
      rect.width * 0.96 / (2 * math.max(-b[0], b[1])),
      h * 0.96 / (b[3] - b[2]),
    );
    return math.min(classic, fit);
  }

  /// What dial [i]'s painted skin covers on screen, whole (Klepsydra's
  /// bulbs too), cut to its slot; null for a face drawn in code.
  Rect? skinRectOf(int i) {
    final box = skinBoxOf(i);
    if (box == null || _pairLayout != null) return box;
    return box.intersect(_slot(i));
  }

  /// Dial [i]'s painted skin's whole box, past the arena too; null for a
  /// face drawn in code.
  Rect? skinBoxOf(int i) {
    final id = game.controller.econ.dialId;
    final pl = _pairLayout;
    final c = centerOf(i), r = radiusOf(i);
    if (pl != null) {
      final b = pl.box, mid = size.x / 2;
      final cy = c.y;
      return Rect.fromLTRB(
        mid + b[0] * r,
        cy + b[2] * r,
        mid + b[1] * r,
        cy + b[3] * r,
      );
    }
    final b = artLayoutBoxes[id];
    if (b == null) return null;
    return Rect.fromLTRB(
      c.x + b[0] * r,
      c.y + b[2] * r,
      c.x + b[1] * r,
      c.y + b[3] * r,
    );
  }

  /// The space one dial gets: the whole arena, or its half with two clocks.
  /// Copies of a painted skin are centred in it.
  Rect slotOf(int i) => _slot(i);

  Rect _slot(int i) {
    if (_count == 1) return Rect.fromLTWH(0, 0, size.x, size.y);
    return Rect.fromLTWH(i == 0 ? 0 : size.x / 2, 0, size.x / 2, size.y);
  }

  /// The chosen face's painted box in dial radii, or null (drawn in code).
  List<double>? get _artBox => artLayoutBoxOf(game.controller.econ.dialId);

  /// Two clocks and a pair version of the chosen skin: its layout.
  PairLayout? get _pairLayout =>
      _count == 2 ? artPairLayouts[game.controller.econ.dialId] : null;

  SkinPair? _pair;

  /// The link between the two dials' skins of a pair version, or null.
  SkinPair? pairFor(String id) {
    if (_count != 2 || !artPairLayouts.containsKey(id)) return _pair = null;
    if (_pair?.id != id) _pair = SkinPair(id);
    return _pair;
  }

  /// Radius per height left under the ad tiles, one dial or two: two
  /// dials side by side are limited by the width, not by a smaller share
  /// of the height (they used to get 0.36 and looked tiny on short screens).
  static const heightShare = 0.42;

  /// The smallest dial radius the screen layout guarantees (U-1a): the
  /// digits (0.44 r) stay about 28 px high and the small print under them
  /// readable, with two clocks, Blind, a loop's rules, Frenzy and the goal
  /// bar all on screen at once.
  static const minRadius = 64.0;

  /// Arena height that gives at least [minRadius] (U-1a); the shop list
  /// gives way first.
  static const minArenaHeight = adTilesInset + minRadius / heightShare;

  Vector2 get center => centerOf(0);
  double get radius => radiusOf(0);

  @override
  Future<void> onLoad() async {
    _syncDials();
    await add(particles);
    await add(DigitsLayer(this));
  }

  void _syncDials() {
    while (dials.length < _count) {
      final d = Dial(this, dials.length);
      dials.add(d);
      add(d);
    }
    while (dials.length > _count) {
      dials.removeLast().removeFromParent();
    }
  }

  /// Calm mode (U-6): no shakes, flashes, shockwaves or pulsing; a third
  /// of the particles, slower; labels fade in without bouncing.
  bool get reduceMotion => game.controller.settings.reduceMotion;

  /// Adds a shockwave ring unless calm mode is on: a ring growing to over
  /// twice the dial is the arena's biggest moving area.
  void wave(Shockwave s) {
    if (!reduceMotion) add(s);
  }

  /// Adds a label; in calm mode it fades in place instead of bouncing.
  void pop(PopText p) => add(p..still = reduceMotion);

  void shake(double amplitude, double seconds) {
    if (reduceMotion) return;
    _shakeAmp = amplitude;
    _shake = seconds;
    _shakeDur = seconds;
  }

  /// A pair version (one picture across both dials) does not wobble: its
  /// halves would come apart.
  double wobbleOffset(int clock) =>
      _wobble <= 0 || clock != _wobbleClock || _pairLayout != null
      ? 0
      : math.sin(_wobble * 60) * 10 * (_wobble / 0.35);

  /// Seconds since the arena started: every dial's clock, so the two
  /// skins of a pair version compare their moments on one time line.
  double clock = 0;

  @override
  void update(double dt) {
    clock += dt;
    if (dials.length != _count) _syncDials();
    particles
      ..density = reduceMotion ? 1 / 3 : 1
      ..speed = reduceMotion ? 0.6 : 1;
    if (_shake > 0) _shake = math.max(0, _shake - dt);
    if (_wobble > 0) _wobble = math.max(0, _wobble - dt);
    _updateCover(dt);
  }

  // ------------------------------------------- what the skins cover --

  /// One pixel of the cover map per this many arena pixels.
  static const _coverStep = 4.0;

  /// Opaque cover-map pixels summed from the top left (a summed-area
  /// table, [_coverW] + 1 wide), or null before the first measurement.
  Int32List? _cover;
  int _coverW = 0, _coverH = 0;

  /// The cover map itself, one byte per [_coverStep] px (QA pictures).
  Uint8List? debugCoverMask;
  int get debugCoverW => _coverW;
  int get debugCoverH => _coverH;
  Object? _coverKey;
  double _measureIn = -1;
  int _measuresLeft = 0;
  bool _measureNow = false;

  /// The face, the clocks, the arena or a golden round changed: measure
  /// again a moment later, and once more when the skin's pictures have
  /// surely loaded.
  void _updateCover(double dt) {
    final key = Object.hash(
      game.controller.econ.dialId,
      _count,
      size.x.round(),
      size.y.round(),
      game.controller.engine.goldenRound,
    );
    if (key != _coverKey) {
      _coverKey = key;
      _cover = null;
      _measureIn = 0.5;
      _measuresLeft = 2;
    } else if (_measureIn > 0) {
      _measureIn -= dt;
      if (_measureIn <= 0) _measureNow = true;
    }
  }

  /// Part of [r] that the skins drawn now hide (0 = all clear), or null
  /// while not measured.
  double? coveredPart(Rect r) {
    final t = _cover;
    if (t == null) return null;
    int col(double x) => (x / _coverStep).round().clamp(0, _coverW);
    int row(double y) => (y / _coverStep).round().clamp(0, _coverH);
    final x0 = col(r.left), x1 = col(r.right);
    final y0 = row(r.top), y1 = row(r.bottom);
    final area = (x1 - x0) * (y1 - y0);
    if (area <= 0) return 0;
    final w = _coverW + 1;
    final n = t[y1 * w + x1] - t[y0 * w + x1] - t[y1 * w + x0] + t[y0 * w + x0];
    return n / area;
  }

  /// Draws the arena as usual, but the skins and effects go through a
  /// picture first, which is shrunk into the cover map: no part is drawn
  /// twice, so a skin's animation and sounds do not notice. Bubbles and
  /// the golden clock stay out of the map.
  void _renderMeasured(Canvas canvas) {
    _measureNow = false;
    final key = _coverKey;
    final w = (size.x / _coverStep).ceil(), h = (size.y / _coverStep).ceil();
    final small = ui.PictureRecorder();
    final sc = Canvas(small)..scale(1 / _coverStep);
    ui.PictureRecorder? seg;
    Canvas? segCanvas;
    void flush() {
      final s = seg;
      if (s == null) return;
      segCanvas = null;
      final pic = s.endRecording();
      canvas.drawPicture(pic);
      sc.drawPicture(pic);
      pic.dispose();
      seg = null;
    }

    for (final c in children) {
      if (c is GeneratorPopup || c is GoldenClock) {
        flush();
        c.renderTree(canvas);
      } else {
        c.renderTree(segCanvas ??= Canvas(seg = ui.PictureRecorder()));
      }
    }
    flush();
    final pic = small.endRecording();
    pic.toImage(w, h).then((img) async {
      final bytes = await img.toByteData();
      img.dispose();
      pic.dispose();
      if (bytes == null || key != _coverKey) return;
      // Grown by a few pixels: skins sway (Przedwieczny's tentacles), and
      // a bubble just touching one looks tucked under it.
      const grow = 1;
      final opaque = Uint8List(w * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (bytes.getUint8((y * w + x) * 4 + 3) <= 60) continue;
          for (
            var yy = math.max(0, y - grow);
            yy <= math.min(h - 1, y + grow);
            yy++
          ) {
            for (
              var xx = math.max(0, x - grow);
              xx <= math.min(w - 1, x + grow);
              xx++
            ) {
              opaque[yy * w + xx] = 1;
            }
          }
        }
      }
      final t = Int32List((w + 1) * (h + 1));
      for (var y = 0; y < h; y++) {
        var run = 0;
        for (var x = 0; x < w; x++) {
          if (opaque[y * w + x] == 1) run++;
          t[(y + 1) * (w + 1) + x + 1] = t[y * (w + 1) + x + 1] + run;
        }
      }
      _cover = t;
      debugCoverMask = opaque;
      _coverW = w;
      _coverH = h;
      if (--_measuresLeft > 0) _measureIn = 2;
    });
  }

  @override
  void renderTree(Canvas canvas) {
    if (_measureNow && _shake <= 0) {
      _renderMeasured(canvas);
    } else if (_shake > 0) {
      final k = _shake / _shakeDur;
      canvas.save();
      canvas.translate(
        (_rng.nextDouble() * 2 - 1) * _shakeAmp * k,
        (_rng.nextDouble() * 2 - 1) * _shakeAmp * k,
      );
      super.renderTree(canvas);
      canvas.restore();
    } else {
      super.renderTree(canvas);
    }
  }

  void onFeedback(HitFeedback f) {
    final c = centerOf(f.clock);
    final r = radiusOf(f.clock);
    final l = game.labels;
    final g = f.grade;
    if (f.clock < dials.length) dials[f.clock].flash(g.tier);
    // A painted skin shows the result itself (docs/22 §2): no generic
    // bursts, shockwaves or rim flash over it; labels and shakes stay.
    final art = f.clock < dials.length ? dials[f.clock].artResult(f) : false;
    _wobbleClock = f.clock;
    TextStyle label(Color color, double size) => TextStyle(
      fontFamily: Fonts.display,
      fontSize: size,
      color: color,
      shadows: const [Shadow(color: Palette.outline, offset: Offset(0, 3))],
    );
    final labelAt = Vector2(c.x, c.y - r * 0.52);
    // 10.00 on the dial: the jackpot gets the loudest show (docs/02 §2).
    final jackpot = f.outcome.jackpot > 0;
    if (jackpot && !art) {
      particles.burst(
        origin: c,
        count: 120,
        colors: const [Palette.perfect, Color(0xFFFFE066), Palette.perfectDeep],
        speedMin: 500,
        speedMax: 1600,
        sizeMin: 8,
        sizeMax: 20,
        life: 1.6,
      );
      wave(
        Shockwave(
          center: c,
          from: r * 0.6,
          to: r * 2.6,
          color: Palette.perfect,
        ),
      );
      shake(16, 0.45);
    }
    switch (g.tier) {
      case Tier.perfect when art:
        shake(8, 0.25);
        pop(
          PopText(
            text: jackpot
                ? '${game.controller.balance.round.target.toStringAsFixed(2)}!'
                : l.perfect,
            style: label(Palette.perfect, r * (jackpot ? 0.32 : 0.24)),
            at: labelAt,
            life: jackpot ? 1.4 : 0.85,
          ),
        );
        if (jackpot) shake(16, 0.45);
      case Tier.perfect:
        particles
          ..burst(
            origin: c,
            count: 60,
            colors: const [
              Palette.perfect,
              Palette.perfectDeep,
              Color(0xFFFFF3B0),
            ],
            speedMin: 350,
            speedMax: 1100,
            sizeMin: 6,
            sizeMax: 15,
            life: 1.1,
          )
          ..burst(
            origin: c,
            count: 30,
            colors: const [Color(0xFFFFFFFF), Palette.perfect],
            speedMin: 500,
            speedMax: 1300,
            sizeMin: 2,
            sizeMax: 4,
            life: 0.5,
            gravity: 0,
            shape: ParticleShape.spark,
          );
        wave(
          Shockwave(center: c, from: r, to: r * 1.9, color: Palette.perfect),
        );
        shake(8, 0.25);
        pop(
          PopText(
            text: jackpot
                ? '${game.controller.balance.round.target.toStringAsFixed(2)}!'
                : l.perfect,
            style: label(Palette.perfect, r * (jackpot ? 0.32 : 0.24)),
            at: labelAt,
            life: jackpot ? 1.4 : 0.85,
          ),
        );
      case Tier.great when art:
        shake(4, 0.18);
        pop(
          PopText(
            text: l.great,
            style: label(Palette.great, r * 0.22),
            at: labelAt,
            life: 0.85,
          ),
        );
      case Tier.great:
        particles.burst(
          origin: c,
          count: 25,
          colors: const [Palette.great, Color(0xFFB8F2EC)],
          speedMin: 250,
          speedMax: 750,
          sizeMin: 5,
          sizeMax: 11,
        );
        wave(Shockwave(center: c, from: r, to: r * 1.5, color: Palette.great));
        shake(4, 0.18);
        pop(
          PopText(
            text: l.great,
            style: label(Palette.great, r * 0.22),
            at: labelAt,
            life: 0.85,
          ),
        );
      case Tier.good when art:
        pop(
          PopText(
            text: l.good,
            style: label(Palette.good, r * 0.2),
            at: labelAt,
            life: 0.85,
          ),
        );
      case Tier.good:
        particles.burst(
          origin: c,
          count: 8,
          colors: const [Palette.good],
          speedMin: 200,
          speedMax: 450,
          shape: ParticleShape.circle,
          sizeMax: 7,
        );
        pop(
          PopText(
            text: l.good,
            style: label(Palette.good, r * 0.2),
            at: labelAt,
            life: 0.85,
          ),
        );
      case Tier.miss:
        if (!reduceMotion) _wobble = 0.35;
        // BLISKO pays a little: say so in a friendlier colour.
        final text = g.close
            ? l.close
            : g.missKind == MissKind.early
            ? l.early
            : l.late;
        pop(
          PopText(
            text: text,
            style: label(
              g.close ? Palette.good : Palette.missText,
              r * (g.close ? 0.18 : 0.17),
            ),
            at: labelAt,
            dropIn: true,
            life: 0.85,
          ),
        );
    }
    final o = f.outcome;
    final small = label(Palette.dial, r * 0.13);
    final inTime = game.labels.justInTime;
    if ((o.frenzyGrace || o.hotHandGrace) && inTime != null) {
      pop(
        PopText(
          text: inTime,
          style: label(Palette.perfect, r * 0.13),
          at: Vector2(c.x, c.y + r * 0.52),
          life: 1.2,
        ),
      );
    }
    if (o.bumpedByLuck) {
      pop(
        PopText(
          text: l.luckyBump,
          style: small,
          at: Vector2(c.x, c.y + r * 0.42),
          life: 0.8,
        ),
      );
    }
    if (o.shieldUsed) {
      pop(
        PopText(
          text: l.shieldSaved,
          style: label(Palette.good, r * 0.15),
          at: Vector2(c.x, c.y + r * 0.42),
          life: 0.9,
        ),
      );
    }
    final wound = l.springWound;
    final springText = f.springSeconds > 0 && wound != null
        ? wound('${(f.springSeconds / 60).round()}')
        : (f.springEmpty ? l.springEmpty : null);
    if (springText != null) {
      pop(
        PopText(
          text: springText,
          style: label(const Color(0xFFFFE9A8), r * 0.13),
          at: Vector2(c.x, c.y + r * 0.42),
          life: 1.3,
        ),
      );
    }
    final golden = o.golden;
    if (golden != null) {
      final gs = label(Palette.perfect, r * 0.2);
      final text = switch (golden.effect) {
        null => l.goldenEscaped,
        GoldenEffect.frenzy => l.frenzy(
          formatNumber(golden.multiplier, decimalSeparator: l.decimalSeparator),
        ),
        GoldenEffect.lucky => l.lucky(
          formatNumber(golden.amount, decimalSeparator: l.decimalSeparator),
        ),
        GoldenEffect.hotHand => l.hotHand(
          formatNumber(golden.multiplier, decimalSeparator: l.decimalSeparator),
        ),
      };
      pop(
        PopText(
          text: text,
          style: gs,
          // Over the lower dial: clear of the digits and the balance.
          at: Vector2(c.x, c.y + r * 0.62),
          life: 1.8,
          rise: r * 0.15,
        ),
      );
      if (golden.effect != null) {
        particles.burst(
          origin: c,
          count: 80,
          colors: const [
            Palette.perfect,
            Color(0xFFFFF3B0),
            Palette.neonMagenta,
          ],
          speedMin: 400,
          speedMax: 1300,
          sizeMin: 6,
          sizeMax: 16,
          life: 1.3,
        );
        shake(10, 0.35);
      }
    }
    if (f.reward > 0) {
      pop(
        PopText(
          text:
              '+${formatNumber(f.reward, decimalSeparator: l.decimalSeparator)}',
          style: jackpot
              ? label(Palette.perfect, r * 0.3)
              : label(Palette.dial, r * 0.2),
          // Flies up towards the balance counter (docs/04 §3) and fades
          // before reaching it.
          at: Vector2(c.x, c.y - r * 1.12),
          rise: r * 0.45,
          life: jackpot ? 1.6 : 0.8,
        ),
      );
    }
  }
}

/// Effects that start with a round: the golden-round banner.
extension on Stage {
  void onRoundStart(bool golden, {int clock = 0}) {
    if (clock < dials.length) dials[clock].artRoundStart();
    if (!golden) return;
    final c = centerOf(clock);
    final r = radiusOf(clock);
    pop(
      PopText(
        text: game.labels.goldenRound,
        style: TextStyle(
          fontFamily: Fonts.display,
          fontSize: r * 0.2,
          color: Palette.perfect,
          shadows: const [Shadow(color: Palette.outline, offset: Offset(0, 3))],
        ),
        at: Vector2(c.x, c.y - r * 0.55),
        life: 1.4,
      ),
    );
  }
}

/// The stopwatch face: ring, progress arc, ticks and fixed-width digits.
class Dial extends Component {
  Dial(this.stage, this.index);

  final Stage stage;

  @override
  void onRemove() {
    stage.game.setBackdrop(index, null);
    super.onRemove();
  }

  /// Which stopwatch this face shows (0, or 1 for the second clock).
  final int index;
  double _flash = 0;
  Color _flashColor = Palette.perfect;

  /// This frame's digits; [DigitsLayer] paints them over the particles.
  void Function(Canvas canvas)? digits;
  double _time = 0; // for idle pulsing
  double _zone = 0; // bullet-time overlay strength 0..1

  final _outline = Paint()
    ..color = Palette.outline
    ..style = PaintingStyle.stroke;
  final _track = Paint()
    ..color = const Color(0xFFEDE6DA)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _arc = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _tick = Paint()
    ..color = Palette.outline
    ..strokeCap = StrokeCap.round;
  // Hard cartoon shadow; a blur filter is costly to redraw every frame.
  final _shadow = Paint()..color = const Color(0x2E000000);

  TextPainter? _sub;
  String? _subText;
  double _subSize = 0;
  double _subAlpha = -1;

  /// The progress ring after a tap takes the grade label's colour, so the
  /// result reads even with the label under a finger (owner, 4.12.2026).
  static Color? resultRing(RoundEngine round) {
    final g = round.lastGrade;
    if (round.phase != RoundPhase.result || g == null) return null;
    return switch (g.tier) {
      Tier.perfect => Palette.perfect,
      Tier.great => Palette.great,
      Tier.good => Palette.good,
      Tier.miss => g.close ? Palette.good : Palette.missText,
    };
  }

  void flash(Tier tier) {
    _flash = tier == Tier.miss || stage.reduceMotion ? 0 : 0.35;
    _flashColor = switch (tier) {
      Tier.perfect => Palette.perfect,
      Tier.great => Palette.great,
      _ => Palette.good,
    };
  }

  @override
  void update(double dt) {
    _time = stage.clock;
    if (_flash > 0) _flash = math.max(0, _flash - dt);
    _art.skin?.tick(_time);
  }

  /// The painted skin of the chosen face (docs/22), if it has one.
  final _art = ArtDial();
  double _exactAt = -9;

  ArtSkin? get _artSkin {
    final ctrl = stage.game.controller;
    final id = ctrl.econ.dialId;
    return _art.sync(
      id,
      (key, make, gain) => ctrl.sfx.playSynth(key, make, gain: gain),
      pair: stage.pairFor(id),
      side: index,
    );
  }

  /// Tells the painted skin how the round went; false without one.
  bool artResult(HitFeedback f) {
    final s = _artSkin;
    if (s == null) return false;
    final g = f.grade;
    final kind = f.outcome.jackpot > 0
        ? 'exact'
        : switch (g.tier) {
            Tier.perfect => 'perfect',
            Tier.great => 'great',
            Tier.good => 'good',
            Tier.miss => g.missKind == MissKind.early ? 'early' : 'miss',
          };
    if (kind == 'exact') _exactAt = _time;
    s.result(kind, _time);
    return true;
  }

  void artRoundStart() => _artSkin?.roundStart(_time);

  /// QA previews: plays a skin reaction ([kind] as in [ArtSkin.result]).
  void qaSkinResult(String kind) {
    if (kind == 'exact') _exactAt = _time;
    _artSkin?.result(kind, _time);
  }

  /// Glyph painters per (size, colour); a handful of combinations exist
  /// (digit colours per tier, the fast-forward ghost), so layout happens
  /// once per combination, not per frame.
  final Map<(double, int), Map<String, TextPainter>> _glyphCache = {};

  TextPainter _glyph(String ch, double size, Color color) {
    final key = (size.roundToDouble(), color.toARGB32());
    if (_glyphCache.length > 24) _glyphCache.clear();
    final set = _glyphCache.putIfAbsent(key, () => {});
    return set.putIfAbsent(
      ch,
      () => TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            fontFamily: Fonts.display,
            fontSize: key.$1,
            color: color,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  /// Digits drawn one per fixed-width cell so they never jump (U-9);
  /// [scale] throbs them without re-laying out text.
  void _drawDigits(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color, {
    double scale = 1,
  }) {
    final cell = _glyph('0', size, color).width * 1.04;
    final dotCell = cell * 0.45;
    var width = 0.0;
    for (final ch in text.split('')) {
      width += ch == '.' ? dotCell : cell;
    }
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (scale != 1) canvas.scale(scale);
    var x = -width / 2;
    for (final ch in text.split('')) {
      final w = ch == '.' ? dotCell : cell;
      final p = _glyph(ch, size, color);
      p.paint(canvas, Offset(x + (w - p.width) / 2, -p.height / 2));
      x += w;
    }
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    final ctrl = stage.game.controller;
    digits = null;
    if (index >= ctrl.clocks.length) return;
    final slot = ctrl.clocks[index];
    final round = slot.round;
    final now = ctrl.now();
    final t = round.gameTime(now);
    final target = ctrl.balance.round.target;
    final r = stage.radiusOf(index);
    final c = stage
        .centerOf(index)
        .toOffset()
        .translate(stage.wobbleOffset(index), 0);
    final ring = r * 0.085;

    final engine = ctrl.engine;
    final calm = stage.reduceMotion;
    final running = round.phase == RoundPhase.running;
    final map = round.phase == RoundPhase.waiting ? null : round.timeMap;
    final hidden = ctrl.blindHidden(slot, t);
    final inZone =
        running &&
        !hidden &&
        map != null &&
        engine.econ.level('bulletTime') > 0 &&
        map.inFocusZone(t);
    // What this clock's round took at its start (R-ZLOTA-7): the golden
    // round is one clock's, and so is a Frenzy or Hot hand kept to the end.
    final ticket = engine.ticket(index);
    final golden = ticket.golden;
    // The chosen face (docs/12 §3.3); a golden round keeps its own look.
    final skin = golden ? dialSkins['classic']! : dialSkin(ctrl.econ.dialId);
    final art = _artSkin;
    if (art == null || (!art.backdrop && !art.hasUnderlay)) {
      stage.game.setBackdrop(index, null);
    }
    if (art != null) {
      final v = art.view
        ..mult = SkinView.comboLevel(
          ctrl.state.comboStreak,
          engine.econ.comboCapTop(),
        )
        ..golden = golden
        ..frenzy = engine.frenzy > 1 || ticket.frenzy
        ..blind = slot.blind
        ..hid = hidden
        ..running = running
        ..reduce = calm
        ..sound = ctrl.sfx.enabled
        ..t = t;
      _renderArt(canvas, art, v, c, r, t, target, inZone, running, hidden);
      return;
    }

    // Zimna krew: the arena cools and darkens at the edges (docs/04 §3).
    _zone = inZone ? math.min(1, _zone + 0.12) : math.max(0, _zone - 0.08);
    if (_zone > 0) {
      // A dark aura around the dial that fades out before the arena edges.
      final aura = r * 1.9;
      canvas.drawCircle(
        c,
        aura,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.fromRGBO(30, 40, 90, 0.5 * _zone),
              Color.fromRGBO(30, 40, 90, 0.28 * _zone),
              const Color(0x001E285A),
            ],
            stops: const [0.5, 0.72, 1],
          ).createShader(Rect.fromCircle(center: c, radius: aura)),
      );
    }

    // Frenzy: neon halo pulsing behind the dial; it stays on a round that
    // started inside the Frenzy until that round is graded.
    if (engine.frenzy > 1 || ticket.frenzy) {
      // Gradient halo: a blur filter would be redrawn every frame. Calm
      // mode: a still, fainter halo (no colour cycling, no throbbing).
      final p = calm ? 0.5 : 0.5 + 0.5 * math.sin(_time * 7);
      final halo = r * (1.22 + 0.06 * p);
      final col = Color.lerp(Palette.neonCyan, Palette.neonMagenta, p)!;
      canvas.drawCircle(
        c,
        halo,
        Paint()
          ..shader = RadialGradient(
            colors: [
              col.withValues(alpha: calm ? 0.35 : 0.75),
              col.withValues(alpha: 0),
            ],
            stops: const [0.78, 1],
          ).createShader(Rect.fromCircle(center: c, radius: halo)),
      );
    }

    if (skin.crown) paintCrown(canvas, c, r, skin.rim);
    canvas.drawCircle(c.translate(0, r * 0.07), r, _shadow);
    paintDialFace(
      canvas,
      c,
      r,
      skin,
      fill: golden
          ? const Color(0xFFFFF4C2)
          : _zone > 0
          ? skin.zoneTint(_zone)
          : null,
      // Calm mode: the face's decorations stand still.
      time: calm ? 0 : _time,
    );

    // Progress arc: one colour to the end (owner, 4.12.2026: turning gold
    // in the last second drew the eye off the digits).
    final innerR = r - ring * 1.2;
    _track
      ..strokeWidth = ring
      ..color = skin.track;
    canvas.drawCircle(c, innerR, _track);
    final frac = (t / target).clamp(0.0, 1.03);
    // Blind mode: the ring goes with the digits (playtest 22).
    if (frac > 0 && !hidden) {
      _arc
        ..strokeWidth = ring
        ..color = resultRing(round) ?? Palette.good;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: innerR),
        -math.pi / 2,
        frac * math.pi * 2,
        false,
        _arc,
      );
    }

    // Ten ticks, one per second.
    _tick
      ..strokeWidth = r * 0.02
      ..color = skin.tick;
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * (innerR - ring * 1.1),
        c + dir * (innerR - ring * 1.6),
        _tick,
      );
    }

    _outline
      ..strokeWidth = r * 0.045
      ..color = golden ? Palette.perfectDeep : skin.rim;
    canvas.drawCircle(c, r, _outline);

    if (_flash > 0) {
      canvas.drawCircle(
        c,
        r,
        Paint()..color = _flashColor.withValues(alpha: (_flash / 0.35) * 0.45),
      );
    }

    if (ctrl.coachTiming && !slot.blind) _drawCoach(canvas, c, r, t, running);

    // Digits; a perfect result snaps to 10.00 (R-RUNDA-9).
    final grade = round.lastGrade;
    final inResult = round.phase == RoundPhase.result && grade != null;
    // A hit in the 5.00 window reads 5.00 (R-RUNDA-9, the error is in
    // small print below); any other result shows the real time.
    final shown = inResult && ctrl.engine.isJackpot(grade)
        ? ctrl.balance.round.target
        : t;
    final digitColor = !inResult
        ? skin.digits
        : skin.result(switch (grade.tier) {
            Tier.perfect => 0,
            Tier.great => 1,
            Tier.good => 2,
            Tier.miss => 3,
          });
    // Zimna krew makes the digits throb near the target.
    final digitSize = r * 0.44;
    final throb = _zone > 0 && !calm
        ? 1 + 0.05 * _zone * math.sin(_time * 14)
        : 1.0;
    // Drawn later by the digits layer, above every particle (U-7).
    digits = (canvas) {
      _drawDigits(
        canvas,
        // Blind mode (docs/02 §7): from 4.00 a pulsing "?" replaces the time.
        hidden ? '??.??' : formatStopwatch(shown),
        c,
        digitSize,
        hidden ? Palette.miss : digitColor,
        scale: hidden && !calm ? 1 + 0.06 * math.sin(_time * 6) : throb,
      );
    };
    // Hot hand: an orange ring on a round that started inside it, kept
    // until that round is graded (R-ZLOTA-7).
    if (ticket.hotHand && running && !golden) {
      final p = calm ? 0.5 : 0.5 + 0.5 * math.sin(_time * 6);
      _outline.color = Palette.perfectDeep.withValues(alpha: 0.6 + 0.4 * p);
      canvas.drawCircle(c, r * 1.04, _outline);
      _outline.color = skin.rim;
    }
    if (golden && running) {
      final p = calm ? 0.5 : 0.5 + 0.5 * math.sin(_time * 6);
      _outline.color = Palette.perfect.withValues(alpha: 0.6 + 0.4 * p);
      canvas.drawCircle(c, r * 1.04, _outline);
      _outline.color = skin.rim;
    }

    String? line;
    var alpha = 1.0;
    if (round.phase == RoundPhase.waiting) {
      line = stage.game.labels.tapToStart;
      // Quantised so the cached painter is rebuilt a few times a second.
      alpha = calm
          ? 0.8
          : ((0.55 + 0.45 * (0.5 + 0.5 * math.sin(_time * 4))) * 20).round() /
                20;
    } else if (inResult && grade.missKind != MissKind.noTap) {
      line = formatError(grade.error);
    }
    if (line != null) {
      final size = r * 0.105;
      if (line != _subText || size != _subSize || alpha != _subAlpha) {
        _subText = line;
        _subSize = size;
        _subAlpha = alpha;
        _sub = TextPainter(
          text: TextSpan(
            text: line,
            style: TextStyle(
              fontFamily: Fonts.body,
              fontSize: size,
              fontWeight: FontWeight.w600,
              color: skin.digits.withValues(alpha: 0.75 * alpha),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: r * 1.7);
      }
      final p = _sub!;
      p.paint(canvas, c.translate(-p.width / 2, r * 0.3));
    }
  }
}

extension on Dial {
  /// A painted skin (docs/22): its own face, ring, bezel and parts in the
  /// test board's layer order; the golden round and Frenzy are shown by the
  /// skin itself. The digits (on top) follow the skin's movement.
  void _renderArt(
    Canvas canvas,
    ArtSkin art,
    SkinView v,
    Offset c,
    double r,
    double t,
    double target,
    bool inZone,
    bool running,
    bool hidden,
  ) {
    final ctrl = stage.game.controller;
    final round = ctrl.clocks[index].round;
    final calm = stage.reduceMotion;
    canvas.save();
    // A skin is never cut (owner, 5.12.2026: with two clocks the
    // Scyzoryk's scissors vanished at an invisible line in the air between
    // the dials). The right dial is drawn last, so what reaches over from
    // the left one goes under it.
    if (_zone > 0) {
      final aura = r * 1.9;
      canvas.drawCircle(
        c,
        aura,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.fromRGBO(30, 40, 90, 0.5 * _zone),
              const Color(0x001E285A),
            ],
            stops: const [0.5, 1],
          ).createShader(Rect.fromCircle(center: c, radius: aura)),
      );
    }
    if (v.frenzy) {
      final p = calm ? 0.5 : 0.5 + 0.5 * math.sin(_time * 7);
      final halo = r * (1.6 + 0.06 * p);
      final col = Color.lerp(Palette.neonCyan, Palette.neonMagenta, p)!;
      canvas.drawCircle(
        c,
        halo,
        Paint()
          ..shader = RadialGradient(
            colors: [
              col.withValues(alpha: calm ? 0.3 : 0.6),
              col.withValues(alpha: 0),
            ],
            stops: const [0.6, 1],
          ).createShader(Rect.fromCircle(center: c, radius: halo)),
      );
    }
    void paintSkin(Canvas to) {
      // ArtDial.paint scales sep by the pictures' size: from the layout
      // every frame.
      if (art.pair != null) art.sep = stage.pairSep;
      _art.paint(
        to,
        art,
        c,
        r,
        _time,
        target > 0 ? t / target : 0,
        ring: Palette.good,
        result: Dial.resultRing(round),
        art: stage.pairArt,
      );
    }

    if (art.backdrop) {
      // Drawn once, shown twice: here cut to the slot, and whole and faint
      // behind the screen (game_screen's backdrop layer).
      // The arena keeps the face in full colour; the rest of the skin is
      // all the faint backdrop, so it looks the same everywhere.
      final rec = ui.PictureRecorder();
      paintSkin(Canvas(rec));
      final pic = rec.endRecording();
      final face = Rect.fromCircle(center: c, radius: r * 1.12);
      canvas.save();
      canvas.clipPath(Path()..addOval(face));
      canvas.drawPicture(pic);
      canvas.restore();
      stage.game.setBackdrop(index, (
        pic: pic,
        face: face,
        bounds: _backdropBounds(c, r),
      ));
    } else {
      paintSkin(canvas);
    }
    if (art.hasUnderlay) {
      // Drawn only behind the screen, faint (the pair Klepsydra).
      final rec = ui.PictureRecorder();
      ArtDial.paintUnderlay(Canvas(rec), art, c, r, _time);
      stage.game.setBackdrop(index, (
        pic: rec.endRecording(),
        face: Rect.zero,
        bounds: _backdropBounds(c, r),
      ));
    }
    if (ctrl.coachTiming && !v.blind) _drawCoach(canvas, c, r, t, running);
    canvas.restore();

    final grade = round.lastGrade;
    final inResult = round.phase == RoundPhase.result && grade != null;
    final exact = inResult && ctrl.engine.isJackpot(grade);
    final shown = exact ? target : t;
    final ex = _time - _exactAt;
    final exactOn = exact && ex < 2.5;
    final pop = exactOn && !calm
        ? 1 +
              .14 *
                  math.max(0, 1 - ex / .35) *
                  math.sin(math.min(1, ex / .35) * math.pi)
        : 1.0;
    final size = r * 0.5;
    final text = hidden ? '??.??' : formatStopwatch(shown);
    final at = c.translate(0, -r * 0.04);
    digits = (canvas) => ArtDial.withXf(canvas, art, c, r, _time, () {
      if (exactOn) {
        // 5.00: golden digits outlined in the face's colour, a light sweep.
        _drawDigits(canvas, text, at, size, art.dig, scale: pop * 1.03);
        _drawDigits(
          canvas,
          text,
          at,
          size,
          const Color(0xFFF2B200),
          scale: pop,
        );
        if (!calm && ex < 1.2) {
          final x = c.dx - r * .9 + (ex / 1.2) * r * 1.8;
          canvas.saveLayer(Rect.fromCircle(center: c, radius: r), Paint());
          _drawDigits(
            canvas,
            text,
            at,
            size,
            const Color(0xFFFFFFFF),
            scale: pop,
          );
          canvas.drawRect(
            Rect.fromCircle(center: c, radius: r),
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = ui.Gradient.linear(
                Offset(x - r * .25, 0),
                Offset(x + r * .25, 0),
                const [Color(0x00FFFFFF), Color(0xD9FFFFFF), Color(0x00FFFFFF)],
                const [0, .5, 1],
              ),
          );
          canvas.restore();
        }
      } else {
        _drawDigits(
          canvas,
          text,
          at,
          size,
          hidden ? Palette.miss : art.dig,
          scale: hidden && !calm ? 1 + 0.06 * math.sin(_time * 6) : 1,
        );
      }
    });

    String? line;
    var alpha = 1.0;
    if (round.phase == RoundPhase.waiting) {
      line = stage.game.labels.tapToStart;
      alpha = calm
          ? 0.8
          : ((0.55 + 0.45 * (0.5 + 0.5 * math.sin(_time * 4))) * 20).round() /
                20;
    } else if (inResult && grade.missKind != MissKind.noTap) {
      line = formatError(grade.error);
    }
    if (line != null) {
      final size = r * 0.105;
      if (line != _subText || size != _subSize || alpha != _subAlpha) {
        _subText = line;
        _subSize = size;
        _subAlpha = alpha;
        _sub = TextPainter(
          text: TextSpan(
            text: line,
            style: TextStyle(
              fontFamily: Fonts.body,
              fontSize: size,
              fontWeight: FontWeight.w600,
              color: art.dig.withValues(alpha: 0.75 * alpha),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: r * 1.7);
      }
      final p = _sub!;
      p.paint(canvas, c.translate(-p.width / 2, r * 0.3));
    }
  }

  /// First rounds (R-TUT-1): a gold marker where the arc ends, and a ring
  /// that closes onto the dial exactly at the target — the timing is shown,
  /// not explained.
  /// Where a backdrop picture draws: the skin's box with room for its
  /// effects (falling grains, sparks).
  Rect _backdropBounds(Offset c, double r) =>
      stage.skinBoxOf(index)?.inflate(r * .6) ??
      Rect.fromCircle(center: c, radius: r * 4);

  void _drawCoach(Canvas canvas, Offset c, double r, double t, bool running) {
    final target = stage.game.controller.balance.round.target;
    // The marker: a gold notch at twelve o'clock, where the arc completes.
    final top = c.translate(0, -r);
    final w = r * 0.09;
    canvas.drawPath(
      Path()
        ..moveTo(top.dx - w, top.dy - w * 1.7)
        ..lineTo(top.dx + w, top.dy - w * 1.7)
        ..lineTo(top.dx, top.dy - w * 0.2)
        ..close(),
      Paint()..color = Palette.perfectDeep,
    );
    if (!running) return;
    const lead = 0.9; // s before the target the ring appears
    final left = target - t;
    if (left > lead || left < -0.08) return;
    final k = (left / lead).clamp(0.0, 1.0);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * (0.03 + 0.03 * (1 - k))
      ..color = Palette.perfect.withValues(alpha: 0.35 + 0.65 * (1 - k));
    canvas.drawCircle(c, r * (1 + 0.6 * k) + r * 0.02, ring);
    if (k < 0.12) {
      // "Now!": the ring lands and the rim glows.
      canvas.drawCircle(
        c,
        r * 1.06,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.1
          ..color = Palette.perfect.withValues(alpha: 0.6),
      );
    }
  }
}

/// Expanding ring on strong hits.
class Shockwave extends Component {
  Shockwave({
    required this.center,
    required this.from,
    required this.to,
    required this.color,
    this.life = 0.45,
  });

  final Vector2 center;
  final double from;
  final double to;
  final Color color;
  final double life;
  double _t = 0;
  final _paint = Paint()..style = PaintingStyle.stroke;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final k = (_t / life).clamp(0.0, 1.0);
    final e = Curves.easeOutCubic.transform(k);
    _paint
      ..strokeWidth = from * 0.12 * (1 - k) + 1
      ..color = color.withValues(alpha: (1 - k) * 0.9);
    canvas.drawCircle(center.toOffset(), from + (to - from) * e, _paint);
  }
}

/// The stopwatch digits of every dial, painted after (over) the particles:
/// effects never cover the time (docs/04 U-7).
class DigitsLayer extends Component {
  DigitsLayer(this.stage) : super(priority: 10);
  final Stage stage;

  @override
  void render(Canvas canvas) {
    for (final d in stage.dials) {
      d.digits?.call(canvas);
    }
  }
}
