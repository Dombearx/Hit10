import 'dart:math' as math;
import 'dart:typed_data';

/// Tones and noises of the art skins, made in code like on the test board
/// (tools/grafika/plansza.html, WebAudio): an oscillator with an exponential
/// fade and an optional pitch slide, or low-passed white noise.
///
/// Rendered once per distinct sound into a small WAV (22 kHz, 16 bit).
class SkinSynth {
  static const rate = 22050;

  /// [type]: sine, square, triangle, sawtooth. [slide]: the pitch at the end
  /// as a multiple of [f] (0 = none). A negative slide is silent, as on the
  /// board, where WebAudio refused it.
  static Uint8List tone(
    double f,
    double d,
    String type,
    double vol,
    double slide,
  ) {
    final n = math.max(1, (d * rate).round());
    final out = Float32List(n);
    var phase = 0.0;
    for (var i = 0; i < n; i++) {
      final k = i / n;
      final freq = slide > 0 ? f * math.pow(slide, k) : f;
      phase += freq / rate;
      final p = phase % 1;
      final w = switch (type) {
        'square' => p < 0.5 ? 1.0 : -1.0,
        'triangle' => 1 - 4 * (p - 0.5).abs(),
        'sawtooth' => 2 * p - 1,
        _ => math.sin(2 * math.pi * p),
      };
      // exponentialRampToValueAtTime(.001): vol · 0.001^(k / 1)
      final env = vol * math.pow(0.001 / vol.clamp(0.0011, 10), k);
      out[i] = w * env;
    }
    return _wav(out);
  }

  /// White noise fading out linearly, through a one-pole low-pass at [lp] Hz.
  static Uint8List noise(double d, double vol, double lp, int seed) {
    final n = math.max(1, (d * rate).round());
    final out = Float32List(n);
    final rng = math.Random(seed);
    final a = 1 - math.exp(-2 * math.pi * lp / rate);
    var y = 0.0;
    for (var i = 0; i < n; i++) {
      final x = (rng.nextDouble() * 2 - 1) * (1 - i / n);
      y += a * (x - y);
      // A one-pole filter is quieter than the board's biquad; lift it a bit.
      out[i] = y * vol * 1.6;
    }
    return _wav(out);
  }

  static Uint8List _wav(Float32List s) {
    final n = s.length;
    final b = ByteData(44 + n * 2);
    void str(int o, String t) {
      for (var i = 0; i < t.length; i++) {
        b.setUint8(o + i, t.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    b.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little);
    b.setUint16(22, 1, Endian.little);
    b.setUint32(24, rate, Endian.little);
    b.setUint32(28, rate * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    str(36, 'data');
    b.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      b.setInt16(
        44 + i * 2,
        (s[i].clamp(-1.0, 1.0) * 32767).round(),
        Endian.little,
      );
    }
    return b.buffer.asUint8List();
  }
}
