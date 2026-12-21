import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/game/dice_roll.dart';
import 'package:le10000/game/game_engine.dart';
import 'package:le10000/game/player.dart';
import 'package:le10000/game/turn_state.dart';
import 'package:le10000/l10n/generated/app_localizations.dart';
import 'package:le10000/ui/game_log.dart';

/// Les entrées d'historique d'un craque : un lancer qui marque mais fait craquer
/// est d'abord résumé, sans quoi rien ne dit ce qui a conduit au craque.
void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final at = DateTime(2026, 12, 21, 10);

  /// A à [score], tour neuf de 5 dés, lancé sur [faces].
  GameEngine rolled(int score, List<int> faces) {
    final engine = GameEngine.newGame(['A', 'B']).copyWith(
      players: [
        Player(name: 'A', totalScore: score, hasEntered: true),
        Player(name: 'B', totalScore: 3000, hasEntered: true),
      ],
    );
    return engine.startTurn(useFullHand: true).roll(random: ScriptedRandom(faces));
  }

  test('un lancer qui fait dépasser 10000 est résumé avant le craque', () {
    final engine = rolled(9500, [1, 1, 1, 2, 3]);
    final turn = engine.activeTurn!;
    expect(turn.bustReason, BustReason.exceedsTarget);

    final texts = bustLogEntries(engine, turn, l10n: l10n, at: at).map((e) => e.text).toList();
    expect(texts.first, "brelan d'as : 1000 => 1000 pts, soit 10500 au total");
    expect(texts.last, l10n.bustExceedsTarget, reason: 'l\'explication reste en dernier');
    expect(texts, hasLength(3));
  });

  test('une main pleine pile sur 10000 est résumée comme une main pleine', () {
    // 9500 + suite (500) = 10000 pile, sur une main pleine.
    final engine = rolled(9500, [1, 2, 3, 4, 5]);
    final turn = engine.activeTurn!;
    expect(turn.bustReason, BustReason.fullHandAtTarget);

    final texts = bustLogEntries(engine, turn, l10n: l10n, at: at).map((e) => e.text).toList();
    expect(texts.first, 'suite : 500, main pleine => 500 pts');
  });

  test('un craque ordinaire (aucun dé marquant) n\'a pas de résumé', () {
    final engine = rolled(3000, [2, 3, 4, 6, 6]);
    final turn = engine.activeTurn!;
    expect(turn.bustReason, BustReason.noScore);

    final entries = bustLogEntries(engine, turn, l10n: l10n, at: at);
    expect(entries, hasLength(1));
    expect(entries.single.text, contains('Craqué'));
  });
}
