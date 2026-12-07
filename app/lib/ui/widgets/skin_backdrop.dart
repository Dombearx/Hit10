import 'package:flutter/widgets.dart';

import '../../arena/arena_game.dart';

/// A painted skin too tall for the arena (Klepsydra) drawn whole behind the
/// screen, faint; only its face is drawn by the arena, in full colour
/// (owner, 2.12.2026: "let it be the background of everything else").
class SkinBackdrop extends StatelessWidget {
  const SkinBackdrop({super.key, required this.game, required this.arenaKey});
  final ArenaGame game;
  final GlobalKey arenaKey;

  /// How much of the skin shows behind the header and the shop.
  static const opacity = 0.6;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: game.backdrop,
    builder: (context, pics, _) => pics == null
        ? const SizedBox.expand()
        // Repainted every frame: on its own layer, so the header and
        // the shop over it aren't repainted with it.
        : RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _BackdropPainter(pics, arenaKey, context),
            ),
          ),
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.pics, this.arenaKey, this.context);
  final List<SkinBackdropPic> pics;
  final GlobalKey arenaKey;
  final BuildContext context;

  @override
  void paint(Canvas canvas, Size size) {
    final arena = arenaKey.currentContext?.findRenderObject() as RenderBox?;
    final me = context.findRenderObject() as RenderBox?;
    if (arena == null || me == null || !arena.attached || !me.attached) {
      return;
    }
    final at = me.globalToLocal(arena.localToGlobal(Offset.zero));
    final cut = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    for (final p in pics) {
      cut.addOval(p.face.shift(at));
    }
    // The layer only as big as the skins (it was the whole screen, every
    // frame).
    var bounds = Rect.zero;
    for (final p in pics) {
      bounds = bounds.isEmpty ? p.bounds : bounds.expandToInclude(p.bounds);
    }
    bounds = bounds.shift(at).intersect(Offset.zero & size);
    if (bounds.isEmpty) return;
    canvas.save();
    // The faces are the arena's, in full colour.
    canvas.clipPath(cut);
    canvas.saveLayer(
      bounds,
      Paint()
        ..color = const Color(0xFFFFFFFF)
            .withValues(alpha: SkinBackdrop.opacity),
    );
    canvas.translate(at.dx, at.dy);
    for (final p in pics) {
      canvas.drawPicture(p.pic);
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => !identical(old.pics, pics);
}
