// Fait s'affronter des profils de bots sur des parties complètes, avec le vrai
// moteur et la même fonction de coup que les bots de l'app et du serveur
// (`nextAiMove`), et affiche le taux de victoire de chacun.
//
//   dart run tool/ai_tournament.dart [parties] [profil] [profil] ...
//   dart run tool/ai_tournament.dart 2000 expert prudent
//   dart run tool/ai_tournament.dart 1000 expert prudent prudent
//
// Profils : prudent, equilibre, agressif, expert, et des variantes d'expert
// `expert:<giftWeight>:<collisionWeight>` (ex. `expert:0:0`, sans cadeau ni
// collision). Chaque partie tire au sort l'ordre des sièges (le premier joueur
// a un avantage).
import 'dart:io';
import 'dart:math';

import 'package:le10000/game/ai/ai_profiles.dart';
import 'package:le10000/game/ai/ai_strategy.dart';
import 'package:le10000/game/ai/ai_turn.dart';
import 'package:le10000/game/ai/expert_ai.dart';
import 'package:le10000/game/game_engine.dart';
import 'package:le10000/game/game_recording.dart';

AiStrategy strategyNamed(String name) {
  final parts = name.split(':');
  switch (parts.first) {
    case 'prudent':
      return const CautiousAi();
    case 'equilibre':
      return const BalancedAi();
    case 'agressif':
      return const AggressiveAi();
    case 'expert':
      return ExpertAi(
        giftWeight: parts.length > 1 ? double.parse(parts[1]) : 1,
        collisionWeight: parts.length > 2 ? double.parse(parts[2]) : 1,
      );
  }
  throw ArgumentError('Profil inconnu : $name');
}

/// Joue une partie complète ; rend l'index (dans [strategies]) du gagnant et
/// le nombre de tours joués.
(int winner, int turns) playGame(List<AiStrategy> strategies, Random random) {
  var engine = GameEngine.newGame([for (var i = 0; i < strategies.length; i++) 'J$i']);
  var turns = 0;
  for (var actions = 0; !engine.gameOver; actions++) {
    if (actions > 200000) throw StateError('Partie sans fin');
    final move = nextAiMove(engine, strategies[engine.currentPlayerIndex]);
    if (move.type == GameActionType.startTurn) turns++;
    engine = applyGameAction(engine, move, random);
  }
  return (engine.winnerIndex!, turns);
}

void main(List<String> args) {
  final games = args.isEmpty ? 1000 : int.parse(args.first);
  final names = args.length > 2 ? args.sublist(1) : const ['expert', 'prudent'];
  final random = Random(args.length > 1 ? names.join().hashCode : 1);
  final wins = List<int>.filled(names.length, 0);
  final firstSeatWins = List<int>.filled(names.length, 0);
  final firstSeatGames = List<int>.filled(names.length, 0);
  var totalTurns = 0;
  final watch = Stopwatch()..start();
  for (var g = 0; g < games; g++) {
    // Ordre des sièges tiré au sort : seat -> profil.
    final order = [for (var i = 0; i < names.length; i++) i]..shuffle(random);
    final (winnerSeat, turns) = playGame([for (final i in order) strategyNamed(names[i])], random);
    final winner = order[winnerSeat];
    wins[winner]++;
    firstSeatGames[order.first]++;
    if (winnerSeat == 0) firstSeatWins[order.first]++;
    totalTurns += turns;
  }
  stdout.writeln('$games parties, ${(totalTurns / games).toStringAsFixed(1)} tours en moyenne, ${watch.elapsed}');
  for (var i = 0; i < names.length; i++) {
    final rate = wins[i] / games;
    final err = 1.96 * sqrt(rate * (1 - rate) / games);
    stdout.writeln('${names[i].padRight(16)} ${(100 * rate).toStringAsFixed(1).padLeft(5)} % ± ${(100 * err).toStringAsFixed(1)}'
        '   (1er à jouer : ${firstSeatGames[i]} parties, ${firstSeatWins[i]} gagnées)');
  }
}
