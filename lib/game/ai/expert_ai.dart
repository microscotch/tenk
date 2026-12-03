import '../combination.dart';
import '../game_engine.dart';
import '../player.dart';
import '../turn_state.dart';
import 'ai_profiles.dart' show AggressiveAi, BalancedAi, CautiousAi;
import 'ai_strategy.dart';
import 'expert_tables.dart';
import 'turn_solver.dart';

/// Expert : joue la stratégie optimale calculée, au lieu d'un seuil de risque.
///
/// L'objectif est d'arriver à 10000 **en le moins de tours possible** (en
/// moyenne) : [turnsToFinish] donne, pour chaque score, le nombre moyen de
/// tours qu'il faut encore à un joueur qui joue au mieux, avec ou sans tiret
/// sur sa ligne (table calculée une fois pour toutes par
/// `tool/ai_tables.dart`). À chaque décision, [TurnSolver] parcourt tous les
/// lancers possibles du reste du tour et choisit le coup qui minimise les
/// tours restants espérés — ce qui règle d'un même calcul quand s'arrêter,
/// combien de 5 décliner, s'il faut reprendre une main héritée, et la fin de
/// partie (pile 10000, sans dépasser).
///
/// Par-dessus cet objectif personnel, deux effets sur les adversaires,
/// exprimés dans la même unité (des tours) :
/// - **le cadeau** : s'arrêter laisse ses dés restants et son score de tour au
///   joueur suivant, qui peut les reprendre. Ce qu'il y gagne est retranché
///   ([giftWeight]) ;
/// - **la collision** : s'arrêter pile sur le score d'un adversaire le barre et
///   le renvoie à sa ligne précédente. Ce qu'il y perd est ajouté
///   ([collisionWeight]).
///
/// Au tour final, l'objectif devient la seule probabilité de faire pile 10000
/// dans le tour.
///
/// Mesuré avec `tool/ai_tournament.dart` (parties complètes, sièges tirés au
/// sort) : en tête-à-tête, 57 % de victoires contre [CautiousAi], 95 % contre
/// [BalancedAi], 99 % contre [AggressiveAi] ; à trois, 41 % contre deux
/// prudents (un tiers ferait jeu égal).
class ExpertAi implements GameAwareAiStrategy {
  final double giftWeight;
  final double collisionWeight;

  const ExpertAi({this.giftWeight = 1, this.collisionWeight = 1});

  // --- Décisions sur la partie entière --------------------------------------

  @override
  bool acceptsInheritedHandIn(GameEngine engine) {
    final solver = _solverFor(engine);
    final inherited = solver.rollValue(
      engine.nextTurnDice,
      extensionMask(engine.inheritedExtendedValues),
      engine.inheritedScore,
    );
    return inherited > solver.rollValue(5, 0, 0);
  }

  @override
  int declineFivesIn(GameEngine engine, TurnState turn) {
    final analysis = turn.pendingRoll!;
    final fives = analysis.declinableFives?.diceCount ?? 0;
    final values = _solverFor(engine).keepValues(analysis, extensionMask(turn.extendedValues), turn.bankedScore);
    return values.isEmpty ? 0 : fives - _bestKeep(values);
  }

  /// Le nombre de 5 gardés le plus avantageux parmi [values] (voir
  /// [TurnSolver.keepValues]) ; à valeur égale, garder plus : des points sûrs
  /// plutôt qu'un pari.
  static int _bestKeep(Map<int, double> values) =>
      values.entries.reduce((a, b) => b.value > a.value || (b.value == a.value && b.key > a.key) ? b : a).key;

  @override
  bool continuesIn(GameEngine engine, TurnState turn) =>
      !_solverFor(engine).prefersBank(turn.diceToRoll, extensionMask(turn.extendedValues), turn.bankedScore);

  // --- Repli sans le moteur (AiStrategy) ------------------------------------
  //
  // Mêmes calculs, pour un joueur seul : sans adversaires, ni tour final. Ces
  // signatures ne disent pas tout de la grille : le score est inconnu pour les
  // 5 à décliner, et la ligne de repli d'un barrage est supposée sans tiret.

  @override
  bool decideAcceptInheritedHand({
    required int diceCount,
    required Set<int> extendedValues,
    required int inheritedScore,
    required int currentTotalScore,
  }) {
    final solver = _soloSolver(currentTotalScore, hasTiret: false, fallback: null);
    return solver.rollValue(diceCount, extensionMask(extendedValues), inheritedScore) > solver.rollValue(5, 0, 0);
  }

  @override
  bool decideContinue({
    required TurnState state,
    required int minimumRequired,
    required int currentTotalScore,
    required int barLossIfBusted,
  }) {
    final solver = _soloSolver(
      currentTotalScore,
      hasTiret: barLossIfBusted > 0,
      fallback: barLossIfBusted > 0 ? ScoreEntry(currentTotalScore - barLossIfBusted) : null,
    );
    return !solver.prefersBank(state.diceToRoll, extensionMask(state.extendedValues), state.bankedScore);
  }

  @override
  int decideDeclineFives(RollAnalysis analysis, TurnState state) {
    // Cette signature ne donne pas le score du joueur : calcul depuis 0.
    final solver = _soloSolver(0, hasTiret: false, fallback: null);
    final values = solver.keepValues(analysis, extensionMask(state.extendedValues), state.bankedScore);
    if (values.isEmpty) return 0;
    return (analysis.declinableFives?.diceCount ?? 0) - _bestKeep(values);
  }

  // --- Construction des solveurs --------------------------------------------

  TurnSolver _soloSolver(int total, {required bool hasTiret, required ScoreEntry? fallback}) => TurnSolver(
        total: total,
        minimum: total == 0 ? entryThreshold : normalThreshold,
        bankValue: (s, _, _) => -turnsToFinish(total + s),
        bustValue: -_turnsAfterBust(total, hasTiret, fallback),
      );

  /// Le solveur du joueur courant de [engine], gardé tant que la position
  /// entre deux tours ne change pas (un tour entier pose plusieurs questions
  /// sur la même position).
  TurnSolver _solverFor(GameEngine engine) {
    final key = _contextKey(engine);
    // Le plus récemment servi passe en dernier : on évince le moins récent.
    final cached = _cache.remove(key);
    if (cached != null) return _cache[key] = cached;
    final solver = _buildSolver(engine);
    if (_cache.length >= 4) _cache.remove(_cache.keys.first);
    _cache[key] = solver;
    return solver;
  }

  String _contextKey(GameEngine engine) {
    final b = StringBuffer('$giftWeight/$collisionWeight/${engine.currentPlayerIndex}/${engine.triggeringWinnerIndex}');
    for (final p in engine.players) {
      b.write('|${p.totalScore},${p.hasTiret ? 1 : 0},${p.lastUnbarredEntry?.value},${p.lastUnbarredEntry?.hasTiret}');
    }
    return b.toString();
  }

  static final Map<String, TurnSolver> _cache = {};

  TurnSolver _buildSolver(GameEngine engine) {
    final me = engine.currentPlayer;
    final total = me.totalScore;
    final minimum = engine.minimumForCurrentPlayer;
    if (engine.isInFinalRound) {
      // Plus qu'une chance : seul compte de finir pile sur 10000 dans ce tour.
      return TurnSolver(
        total: total,
        minimum: minimum,
        finalRound: true,
        bankValue: (s, _, _) => total + s == winningScore ? 1 : 0,
        bustValue: 0,
      );
    }
    // Le joueur qui jouera juste après : c'est lui qui pourra reprendre la main.
    final next = engine.players[(engine.currentPlayerIndex + 1) % engine.players.length];
    TurnSolver? nextSolver;
    double giftOf(int s, int diceLeft, int extMask) {
      if (giftWeight == 0 || total + s == winningScore) return 0;
      if (next.totalScore + s >= winningScore) return 0; // reprise impossible
      final solver = nextSolver ??= _soloSolver(
        next.totalScore,
        hasTiret: next.hasTiret,
        fallback: next.lastUnbarredEntry,
      );
      final gain = solver.rollValue(diceLeft, extMask, s) - solver.rollValue(5, 0, 0);
      return gain > 0 ? gain : 0;
    }

    double collisionOf(int newTotal) {
      if (collisionWeight == 0 || newTotal == 0) return 0;
      var loss = 0.0;
      for (var i = 0; i < engine.players.length; i++) {
        if (i == engine.currentPlayerIndex) continue;
        final p = engine.players[i];
        if (p.totalScore != newTotal) continue;
        final fallback = p.lastUnbarredEntry;
        final after = fallback == null ? turnsToFinish(0) : turnsToFinish(fallback.value, hasTiret: fallback.hasTiret);
        loss += after - turnsToFinish(p.totalScore, hasTiret: p.hasTiret);
      }
      return loss;
    }

    return TurnSolver(
      total: total,
      minimum: minimum,
      bankValue: (s, diceLeft, extMask) =>
          -turnsToFinish(total + s) - giftWeight * giftOf(s, diceLeft, extMask) + collisionWeight * collisionOf(total + s),
      bustValue: -_turnsAfterBust(total, me.hasTiret, me.lastUnbarredEntry),
    );
  }

  /// Tours restants après un craque : un tiret sur la ligne, ou la ligne
  /// barrée et le retour sur [fallback] si elle en portait déjà un.
  static double _turnsAfterBust(int total, bool hasTiret, ScoreEntry? fallback) {
    if (total == 0) return turnsToFinish(0);
    if (!hasTiret) return turnsToFinish(total, hasTiret: true);
    if (fallback == null) return turnsToFinish(0);
    return turnsToFinish(fallback.value, hasTiret: fallback.hasTiret);
  }
}

/// Nombre moyen de tours qu'il faut encore, en jouant au mieux, pour finir
/// pile sur 10000 depuis [score] (avec un tiret sur la ligne si [hasTiret]).
double turnsToFinish(int score, {bool hasTiret = false}) {
  if (score >= winningScore) return 0;
  final i = score ~/ 50;
  if (i < 0) return turnsToFinishFresh.first;
  return hasTiret ? turnsToFinishDashed[i] : turnsToFinishFresh[i];
}
