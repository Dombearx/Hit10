import 'package:flutter_test/flutter_test.dart';
import 'package:hit10/model/economy.dart';
import 'package:hit10/model/game_state.dart';
import 'package:hit10/skins/art_skin.dart';
import 'package:hit10/skins/skins_classic.dart';

import 'helpers.dart';

/// The skins grow with the combo on their own 1..5 scale, up to the top
/// cap one can buy (owner, 13.12.2026: at full combo the chess tray held a
/// single pawn; a higher cap bought brings the later pieces in).
void main() {
  test('the combo reaches the skins\' top step only at the cap given', () {
    expect(SkinView.comboLevel(0, 35), 1);
    expect(SkinView.comboLevel(35, 35), 5);
    expect(SkinView.comboLevel(49, 35), 5); // a loop's rules go past it
    expect(SkinView.comboLevel(10, 20), 3);
    expect(SkinView.comboLevel(3, 0), 1);
  });

  test('the top cap is the combo skill bought out', () {
    final b = loadBalance();
    final s = GameState();
    final e = Economy(b, s);
    final max = b.skill('combo').maxLevel;
    expect(e.comboCapTop(), e.comboCap(max));
    s.skills['combo'] = 3; // what is bought does not move it
    expect(e.comboCapTop(), e.comboCap(max));
  });

  test('the chess tray fills as the cap is bought, up to the queen', () {
    final top = Economy(loadBalance(), GameState()).comboCapTop();
    int pieces(int streak) =>
        ChessSkin().captured(SkinView.comboLevel(streak, top), 1).length;
    expect(pieces(5), 0); // the base cap of 5: no piece yet
    expect(pieces(top ~/ 4 + 1), 1);
    expect(pieces(top ~/ 2 + 1), 2);
    expect(pieces(top * 3 ~/ 4 + 1), 3);
    expect(pieces(top - 1), 3);
    expect(pieces(top), 4);
  });

  test('a piece the combo adds slides in, one after another', () {
    final s = ChessSkin();
    s.captured(2, 10); // the pawn
    expect(s.capAge(0, 10, -9), 0);
    s.captured(4, 20); // bishop and rook together
    expect(s.capAge(1, 20, -9), 0);
    expect(s.capAge(2, 20, -9), closeTo(-.18, 1e-9));
    s.captured(1, 30); // the combo broke: an empty tray
    s.captured(2, 40); // and the pawn comes back sliding
    expect(s.capAge(0, 40, -9), 0);
  });
}
