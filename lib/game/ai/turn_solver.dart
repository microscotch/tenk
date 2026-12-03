import 'dart:typed_data';

import '../combination.dart';
import '../player.dart' show winningScore;

/// Résolution exacte d'un tour : la meilleure décision à chaque lancer
/// (combien de 5 décliner, s'arrêter ou relancer), par programmation
/// dynamique sur tous les lancers possibles, pour des valeurs de fin de tour
/// données (ce que vaut s'arrêter sur tel score, ce que coûte un craque).
///
/// Un tour se décrit, entre deux lancers, par trois nombres : les dés à
/// lancer `n`, les valeurs étendues `E` (règle d'extension, en masque de bits)
/// et le score du tour `s`. Chaque décision ne fait qu'augmenter `s` (un dé
/// gardé rapporte toujours), si bien que la récursion termine et qu'on peut
/// mémoriser chaque état une fois pour toutes. Les lancers sont énumérés en
/// multi-ensembles (252 pour 5 dés au lieu de 7776), pondérés par leur
/// probabilité exacte.
///
/// Le solveur ne connaît du reste de la partie que ce que lui disent
/// [TurnSolver.bankValue] et [TurnSolver.bustValue] : c'est l'appelant qui
/// décide de l'objectif (tours restants avant 10000, probabilité de réussir
/// pile 10000 au tour final, cadeau laissé au joueur suivant…).
class TurnSolver {
  /// Score déjà acquis par le joueur (sa ligne courante).
  final int total;

  /// Minimum à marquer dans le tour pour pouvoir s'arrêter (500 pour entrer,
  /// 200 ensuite).
  final int minimum;

  /// Tour final : s'arrêter n'est permis que pile sur 10000.
  final bool finalRound;

  /// Ce que vaut s'arrêter avec un score de tour [s], en laissant [diceLeft]
  /// dés et les valeurs étendues [extMask] au joueur suivant. Plus c'est
  /// grand, mieux c'est. Appelé aussi pour 10000 pile.
  final double Function(int s, int diceLeft, int extMask) bankValue;

  /// Ce que vaut un craque (quel que soit le score de tour perdu).
  final double bustValue;

  TurnSolver({
    required this.total,
    required this.minimum,
    required this.bankValue,
    required this.bustValue,
    this.finalRound = false,
  }) : _remaining = winningScore - total;

  final int _remaining;
  static const int _slots = winningScore ~/ 50 + 1;
  final Float64List _roll = Float64List(6 * 64 * _slots)..fillRange(0, 6 * 64 * _slots, double.nan);
  final Float64List _decide = Float64List(6 * 64 * _slots)..fillRange(0, 6 * 64 * _slots, double.nan);

  static int _key(int n, int mask, int s) => (n * 64 + mask) * _slots + s ~/ 50;

  /// Vrai si s'arrêter sur un score de tour [s] est permis (voir `tryBank`),
  /// une fois le lancer tranché et sans main pleine.
  bool canBank(int s) {
    final newTotal = total + s;
    if (newTotal == winningScore) return true;
    if (finalRound) return false;
    if (s < minimum || s % 100 == 50) return false;
    return newTotal <= winningScore - minimum;
  }

  /// Valeur espérée de lancer [n] dés depuis un score de tour [s] (lancer
  /// obligatoire : début de tour, main reprise ou main pleine).
  double rollValue(int n, int extMask, int s) {
    final k = _key(n, extMask, s);
    final cached = _roll[k];
    if (!cached.isNaN) return cached;
    var sum = 0.0;
    for (final outcome in _outcomes(n, extMask)) {
      sum += outcome.probability * _outcomeValue(outcome, n, s);
    }
    _roll[k] = sum;
    return sum;
  }

  /// Valeur de la position [n]/[extMask]/[s] juste après avoir tranché un
  /// lancer (hors main pleine) : le meilleur de s'arrêter et de relancer.
  double decisionValue(int n, int extMask, int s) {
    final k = _key(n, extMask, s);
    final cached = _decide[k];
    if (!cached.isNaN) return cached;
    final v = _decisionValueUncached(n, extMask, s);
    _decide[k] = v;
    return v;
  }

  double _decisionValueUncached(int n, int extMask, int s) {
    // Pile 10000 : la prise est imposée (voir winningDeclineFivesCount).
    if (total + s == winningScore) return bankValue(s, n, extMask);
    final roll = rollValue(n, extMask, s);
    if (!canBank(s)) return roll;
    final bank = bankValue(s, n, extMask);
    return bank >= roll ? bank : roll;
  }

  /// Vrai si, sur [n]/[extMask]/[s], le meilleur coup est de s'arrêter.
  bool prefersBank(int n, int extMask, int s) {
    if (!canBank(s)) return false;
    if (total + s == winningScore) return true;
    return bankValue(s, n, extMask) >= rollValue(n, extMask, s);
  }

  /// Valeur de chaque nombre de 5 gardés sur [analysis], tiré depuis
  /// [extMask]/[s] : clé = 5 gardés, seulement pour les choix permis.
  Map<int, double> keepValues(RollAnalysis analysis, int extMask, int s) {
    final o = _Outcome.of(analysis, 1, extMask);
    final n = analysis.totalDiceRolled;
    return {
      for (var keep = o.minKeep; keep <= o.fives; keep++)
        if (total + s + o.mandatoryPoints + keep * o.perFive <= winningScore) keep: _afterKeep(o, n, s, keep),
    };
  }

  double _outcomeValue(_Outcome o, int n, int s) {
    if (!o.scores) return bustValue;
    // Le moteur fait craquer dès le lancer si le gain minimal dépasse 10000.
    if (s + o.mandatoryPoints + o.minKeep * o.perFive > _remaining) return bustValue;
    var best = double.negativeInfinity;
    for (var keep = o.minKeep; keep <= o.fives; keep++) {
      if (s + o.mandatoryPoints + keep * o.perFive > _remaining) break;
      final v = _afterKeep(o, n, s, keep);
      if (v > best) best = v;
    }
    return best;
  }

  double _afterKeep(_Outcome o, int n, int s, int keep) {
    final s2 = s + o.mandatoryPoints + keep * o.perFive;
    final left = n - o.mandatoryDice - keep;
    if (left == 0) {
      // Main pleine : relance obligatoire de 5 dés neufs, extension effacée —
      // sauf pile sur 10000, où seule la quinte d'as gagne (les autres
      // relances dépasseraient forcément).
      if (total + s2 == winningScore) return o.aceQuint ? bankValue(s2, 0, 0) : bustValue;
      return rollValue(5, 0, s2);
    }
    return decisionValue(left, o.extMaskAfter, s2);
  }

  static final Map<int, List<_Outcome>> _outcomeCache = {};

  static List<_Outcome> _outcomes(int n, int extMask) =>
      _outcomeCache.putIfAbsent(n * 64 + extMask, () {
        final ext = {for (var v = 1; v <= 6; v++) if (extMask & (1 << (v - 1)) != 0) v};
        return [
          for (final (faces, p) in _multisets(n)) _Outcome.of(analyzeRoll(faces, extendedValues: ext), p, extMask),
        ];
      });

  static final Map<int, List<(List<int>, double)>> _multisetCache = {};

  static List<(List<int>, double)> _multisets(int n) => _multisetCache.putIfAbsent(n, () {
        final result = <(List<int>, double)>[];
        final factorial = [1, 1, 2, 6, 24, 120];
        var total = 1;
        for (var i = 0; i < n; i++) {
          total *= 6;
        }
        void build(List<int> prefix, int from) {
          if (prefix.length == n) {
            var ways = factorial[n];
            final counts = List<int>.filled(7, 0);
            for (final f in prefix) {
              counts[f]++;
            }
            for (final c in counts) {
              ways ~/= factorial[c];
            }
            result.add((List<int>.unmodifiable(prefix), ways / total));
            return;
          }
          for (var f = from; f <= 6; f++) {
            build([...prefix, f], f);
          }
        }

        build(const [], 1);
        return result;
      });
}

/// Masque de bits des valeurs étendues ([extendedValues] du tour).
int extensionMask(Set<int> extendedValues) {
  var mask = 0;
  for (final v in extendedValues) {
    mask |= 1 << (v - 1);
  }
  return mask;
}

/// Un lancer réduit à ce qui compte pour décider.
class _Outcome {
  final double probability;
  final bool scores;
  final int mandatoryPoints;
  final int mandatoryDice;
  final int fives;
  final int perFive;
  final int minKeep;
  final int extMaskAfter;
  final bool aceQuint;

  const _Outcome({
    required this.probability,
    required this.scores,
    required this.mandatoryPoints,
    required this.mandatoryDice,
    required this.fives,
    required this.perFive,
    required this.minKeep,
    required this.extMaskAfter,
    required this.aceQuint,
  });

  factory _Outcome.of(RollAnalysis a, double probability, [int extMask = 0]) {
    var points = 0;
    var dice = 0;
    var mask = extMask;
    var aceQuint = false;
    for (final g in a.mandatoryGroups) {
      points += g.points;
      dice += g.diceCount;
      if (!g.isSuite) mask |= 1 << (g.value - 1);
      if (g.value == 1 && g.diceCount == 5) aceQuint = true;
    }
    final fives = a.declinableFives;
    final minKeep = fives == null ? 0 : (!a.canDeclineFives ? fives.diceCount : (a.mandatoryGroups.isEmpty ? 1 : 0));
    return _Outcome(
      probability: probability,
      scores: a.hasAnyScore,
      mandatoryPoints: points,
      mandatoryDice: dice,
      fives: fives?.diceCount ?? 0,
      perFive: fives == null ? 0 : fives.points ~/ fives.diceCount,
      minKeep: minKeep,
      extMaskAfter: mask,
      aceQuint: aceQuint,
    );
  }
}
