// Calcule la table des tours restants de l'IA Expert et l'écrit dans
// lib/game/ai/expert_tables.dart :
//
//   dart run tool/ai_tables.dart
//
// Pour chaque score (par pas de 50), le nombre moyen de tours qu'il faut
// encore à un joueur seul, jouant au mieux, pour finir pile sur 10000 — avec
// ou sans tiret sur sa ligne. Itération sur les valeurs : un tour se résout
// exactement (TurnSolver) à partir des valeurs des scores qu'il peut atteindre,
// et un craque sur une ligne tiretée ramène plus bas — d'où des passes
// répétées jusqu'à stabilité. La ligne sur laquelle retombe un joueur barré
// dépend de son historique : la table suppose qu'elle est [fallbackDrop]
// points plus bas (l'ordre de grandeur d'un tour encaissé) ; l'IA, elle,
// utilise la vraie ligne de la grille.
import 'dart:io';

import 'package:le10000/game/ai/turn_solver.dart';
import 'package:le10000/game/player.dart';

const fallbackDrop = 400;

void main() {
  const n = winningScore ~/ 50 + 1;
  final fresh = List<double>.generate(n, (i) => (n - 1 - i) / 6.0);
  // À 10000 pile, plus rien à jouer, tiret ou pas.
  final dashed = List<double>.generate(n, (i) => i == n - 1 ? 0 : (n - 1 - i) / 6.0 + 1);
  double solve(int total, double bust) =>
      1 -
      TurnSolver(
        total: total,
        minimum: total == 0 ? entryThreshold : normalThreshold,
        bankValue: (s, _, _) => -fresh[(total + s) ~/ 50],
        bustValue: -bust,
      ).rollValue(5, 0, 0);
  for (var sweep = 1;; sweep++) {
    var delta = 0.0;
    // Sens alternés : la descente propage les scores atteints en s'arrêtant
    // (plus hauts), la montée les retombées d'une ligne barrée (plus basses).
    for (var step = 0; step < n - 1; step++) {
      final i = sweep.isOdd ? n - 2 - step : step;
      final total = i * 50;
      final fallback = total - fallbackDrop < 0 ? 0 : (total - fallbackDrop) ~/ 50;
      final double d, f;
      if (i == 0) {
        // Un craque à 0 ne change rien : point fixe résolu sur place.
        var u = fresh[0];
        for (var k = 0; k < 500; k++) {
          final next = solve(0, u);
          if ((next - u).abs() < 1e-12) break;
          u = next;
        }
        d = f = u;
      } else {
        d = solve(total, fresh[fallback]);
        f = solve(total, d);
      }
      for (final x in [(f - fresh[i]).abs(), (d - dashed[i]).abs()]) {
        if (x > delta) delta = x;
      }
      fresh[i] = f;
      dashed[i] = i == 0 ? f : d;
    }
    stdout.writeln('passe $sweep : écart $delta');
    if (delta < 1e-6) break;
  }
  String list(List<double> v) {
    final b = StringBuffer();
    for (var i = 0; i < v.length; i += 8) {
      final end = i + 8 > v.length ? v.length : i + 8;
      b.writeln('  ${[for (final x in v.sublist(i, end)) '${x.toStringAsFixed(5)},'].join(' ')}');
    }
    return b.toString();
  }

  File('lib/game/ai/expert_tables.dart').writeAsStringSync('''
// Généré par `dart run tool/ai_tables.dart` — ne pas modifier à la main.

/// Nombre moyen de tours qu'il faut encore pour finir pile sur 10000, en
/// jouant au mieux, depuis chaque score (index = score / 50), sans tiret sur
/// la ligne.
const List<double> turnsToFinishFresh = [
${list(fresh)}];

/// Comme [turnsToFinishFresh], la ligne courante portant déjà un tiret (un
/// craque de plus la barrerait).
const List<double> turnsToFinishDashed = [
${list(dashed)}];
''');
  stdout.writeln('0 : ${fresh[0].toStringAsFixed(2)} tours, 5000 : ${fresh[100].toStringAsFixed(2)}, '
      '9000 : ${fresh[180].toStringAsFixed(2)}, 9800 : ${fresh[196].toStringAsFixed(2)}');
}
