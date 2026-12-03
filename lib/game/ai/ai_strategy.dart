import '../combination.dart';
import '../game_engine.dart';
import '../turn_state.dart';

/// Stratégie de décision pour un joueur contrôlé par l'IA.
abstract class AiStrategy {
  /// Décide combien de 5 isolés déclinables rejeter (0 = aucun rejet) à
  /// partir de l'analyse du lancer en attente de décision.
  int decideDeclineFives(RollAnalysis analysis, TurnState state);

  /// Décide si l'IA continue volontairement à lancer les dés alors qu'elle
  /// pourrait légalement s'arrêter (l'appelant ne pose la question que
  /// lorsque banquer est effectivement une option légale).
  ///
  /// [barLossIfBusted] : points déjà acquis (au-delà du score de ce tour,
  /// toujours perdu en cas de craque) que ce craque ferait perdre EN PLUS en
  /// barrant la ligne courante de la grille — c'est-à-dire `totalScore` moins le
  /// score de la dernière ligne non barrée, si la ligne courante porte déjà un tiret actif
  /// ([Player.hasTiret]), 0 sinon (un premier craque se contente d'un tiret,
  /// sans perte de score). Un craque sur une ligne déjà tiretée coûte donc
  /// bien plus qu'un simple tour perdu ; une stratégie sérieuse doit en tenir
  /// compte plutôt que d'évaluer chaque tour indépendamment du reste de la
  /// grille.
  bool decideContinue({
    required TurnState state,
    required int minimumRequired,
    required int currentTotalScore,
    required int barLossIfBusted,
  });

  /// Décide si l'IA accepte de reprendre la main héritée du tour précédent
  /// ([diceCount] dés à relancer, score de base [inheritedScore]) plutôt que
  /// de repartir avec 5 dés neufs. L'appelant garantit que continuer reste
  /// une option légale (ne dépasserait pas 10000 même sans marquer un seul
  /// point de plus).
  bool decideAcceptInheritedHand({
    required int diceCount,
    required Set<int> extendedValues,
    required int inheritedScore,
    required int currentTotalScore,
  });
}

/// Une stratégie qui raisonne sur toute la partie, pas seulement sur le tour
/// en cours : `nextAiMove` lui passe le moteur entier (scores et grilles de
/// tous les joueurs, tour final) plutôt que les seuls chiffres du tour.
abstract class GameAwareAiStrategy implements AiStrategy {
  /// Nombre de 5 à décliner sur le lancer en attente de [turn].
  int declineFivesIn(GameEngine engine, TurnState turn);

  /// Vrai pour relancer plutôt que s'arrêter sur [turn] (s'arrêter y est
  /// permis).
  bool continuesIn(GameEngine engine, TurnState turn);

  /// Vrai pour reprendre la main héritée en attente dans [engine].
  bool acceptsInheritedHandIn(GameEngine engine);
}
