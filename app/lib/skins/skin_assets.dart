import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Painted parts of the art skins (docs/19 §5, docs/22): `assets/skins/*.webp`
/// made by tools/art/eksport_gra.py, plus `meta.json` (where the dial sits in
/// each bezel, pivots, windows) and the data files of two skins.
///
/// Loaded once, in the background; a skin draws nothing for a part that is not
/// loaded yet, so the game never waits for pictures.
class SkinAssets {
  SkinAssets._();
  static final instance = SkinAssets._();

  final Map<String, ui.Image> _images = {};
  Map<String, Object?> meta = const {};

  /// Hourglass bulbs (distance map) and the fuse centre lines.
  Map<String, Object?>? bulbs;
  Map<String, Object?>? fuses;

  Future<void>? _loading;
  bool get ready => _ready;
  bool _ready = false;

  /// Bumped when more pictures arrive (previews repaint).
  final ValueNotifier<int> version = ValueNotifier(0);

  ui.Image? operator [](String name) => _images[name];

  Map<String, Object?>? metaOf(String name) =>
      meta[name] as Map<String, Object?>?;

  Future<void> load({AssetBundle? bundle}) =>
      _loading ??= _load(bundle ?? rootBundle);

  Future<void> _load(AssetBundle bundle) async {
    try {
      meta = jsonDecode(
        await bundle.loadString('assets/skins/meta.json'),
      ) as Map<String, Object?>;
      bulbs = jsonDecode(
        await bundle.loadString('assets/skins/kle_banki.json'),
      ) as Map<String, Object?>;
      fuses = jsonDecode(
        await bundle.loadString('assets/skins/bomba_lont_drogi.json'),
      ) as Map<String, Object?>;
      final sizes = (meta['_sizes'] as Map<String, Object?>?) ?? const {};
      // Bezels first: a skin with its bezel is already recognisable.
      final names = sizes.keys.toList()
        ..sort(
          (a, b) =>
              (b.contains('ramka') ? 1 : 0) - (a.contains('ramka') ? 1 : 0),
        );
      for (final n in names) {
        try {
          final data = await bundle.load('assets/skins/$n.webp');
          _images[n] = await _decode(data.buffer.asUint8List());
        } on Object catch (e) {
          debugPrint('skin part $n: $e');
        }
        if (_images.length % 12 == 0) version.value++;
      }
    } on Object catch (e) {
      debugPrint('skin assets: $e');
    }
    _ready = true;
    version.value++;
  }

  static Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
