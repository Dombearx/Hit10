// Christmas event (docs/23): for players of different precision, how many
// wins each dish asks and how many minutes of play that takes.
//
//   dart run tool/event_report.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:hit10/balance/balance.dart';
import 'package:hit10/model/event_rounds.dart';
import 'package:hit10/model/grading.dart';

void main(List<String> args) {
  stdout.writeln(
    'Gifts every ${eventGiftEvery ~/ 60} min on average (event rate).',
  );
  final b = Balance.fromJsonString(
    File('assets/balance.json').readAsStringSync(),
  );
  final windows = Windows(
    perfect: b.tier('perfect').window,
    great: b.tier('great').window,
    good: b.tier('good').window,
  );
  const sigmas = [0.02, 0.04, 0.06, 0.08, 0.10, 0.15];
  final rng = math.Random(7);
  stdout.writeln(
    'Per round: chance to win one round (minute: one 12-round try)',
  );
  stdout.writeln(
    'dish        ${sigmas.map((s) => '${(s * 1000).round()} ms'.padLeft(9)).join()}',
  );
  for (final d in eventDishes) {
    if (d.rule == WinRule.gift) continue;
    final row = [
      for (final s in sigmas)
        () {
          final p = _player(s, windows, b.jackpot.window);
          var w = 0;
          const n = 4000;
          for (var i = 0; i < n; i++) {
            if (EventSim.attempt(d, p, rng).$1) w++;
          }
          return '${(100 * w / n).toStringAsFixed(1)}%'.padLeft(9);
        }(),
    ];
    stdout.writeln('${d.id.padRight(12)}${row.join()}');
  }
  stdout.writeln(
    '\nWins asked (N) · minutes of play: median / 90th percentile',
  );
  for (final d in eventDishes) {
    final row = [
      for (final s in sigmas)
        () {
          final p = _player(s, windows, b.jackpot.window);
          final n = EventPlanner.target(d, p, rng);
          final t = [
            for (var i = 0; i < 300; i++) EventSim.secondsTo(d, p, n, rng) / 60,
          ]..sort();
          return '$n·${t[150].toStringAsFixed(1)}/${t[270].toStringAsFixed(0)}'
              .padLeft(13);
        }(),
    ];
    stdout.writeln('${d.id.padRight(12)}${row.join()}');
  }
}

EventPlayer _player(double sigma, Windows w, double jackpot) {
  final r = math.Random((sigma * 1e4).round());
  return EventPlayer(
    recentErrors: [for (var i = 0; i < 2000; i++) gauss(r) * sigma],
    windows: w,
    jackpotWindow: jackpot,
    goldenEvery: eventGiftEvery,
  );
}
