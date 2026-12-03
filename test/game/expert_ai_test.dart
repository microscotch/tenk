import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/game/ai/ai_profiles.dart';
import 'package:le10000/game/ai/ai_turn.dart';
import 'package:le10000/game/ai/expert_ai.dart';
import 'package:le10000/game/ai/expert_tables.dart';
import 'package:le10000/game/ai/turn_solver.dart';
import 'package:le10000/game/combination.dart';
import 'package:le10000/game/game_engine.dart';
import 'package:le10000/game/game_recording.dart';
import 'package:le10000/game/player.dart';
import 'package:le10000/game/turn_state.dart';

/// Solveur du tour final : 1 pour pile 10000, 0 pour un craque.
TurnSolver finalRound(int total) => TurnSolver(
      total: total,
      minimum: normalThreshold,
      finalRound: true,
      bankValue: (s, _, _) => total + s == winningScore ? 1 : 0,
      bustValue: 0,
    );

void main() {
  group('TurnSolver', () {
    test('tour final à 9900 avec 1 dé : le 1 craque (main pleine pile sur 10000), seul le 5 garde une chance', () {
      // 5 -> 9950 en main pleine : 5 dés neufs pour faire 50 pile.
      final p = finalRound(9900).rollValue(1, 0, 0);
      expect(p, greaterThan(0));
      expect(p, closeTo(finalRound(9950).rollValue(5, 0, 0) / 6, 1e-12));
    });

    test('tour final à 9900 avec 2 dés : seul « un 1 et un dé sans valeur » gagne (8/36)', () {
      expect(finalRound(9900).rollValue(2, 0, 0), closeTo(8 / 36, 1e-12));
    });

    test('espérance d’un tour qui maximise les points : de l’ordre de 300 une fois entré', () {
      final solver = TurnSolver(
        total: 5000,
        minimum: normalThreshold,
        bankValue: (s, _, _) => s.toDouble(),
        bustValue: 0,
      );
      expect(solver.rollValue(5, 0, 0), inInclusiveRange(250, 350));
    });

    test('s’arrêter sur un score en 50 est refusé, comme par le moteur', () {
      final solver = TurnSolver(total: 1000, minimum: normalThreshold, bankValue: (s, _, _) => 0, bustValue: 0);
      expect(solver.canBank(350), isFalse);
      expect(solver.canBank(400), isTrue);
      expect(solver.canBank(100), isFalse);
      expect(TurnSolver(total: 0, minimum: entryThreshold, bankValue: (s, _, _) => 0, bustValue: 0).canBank(400), isFalse);
      expect(TurnSolver(total: 9900, minimum: normalThreshold, bankValue: (s, _, _) => 0, bustValue: 0).canBank(100), isTrue);
    });
  });

  group('table des tours restants', () {
    test('décroît vers 0 à 10000, et un tiret coûte toujours', () {
      expect(turnsToFinish(winningScore), 0);
      expect(turnsToFinish(winningScore, hasTiret: true), 0);
      for (var score = 0; score < winningScore; score += 100) {
        expect(turnsToFinish(score, hasTiret: true), greaterThanOrEqualTo(turnsToFinish(score)), reason: '$score');
      }
      expect(turnsToFinish(9000), lessThan(turnsToFinish(5000)));
      expect(turnsToFinish(5000), lessThan(turnsToFinish(0)));
      expect(turnsToFinishFresh.length, winningScore ~/ 50 + 1);
    });
  });

  group('ExpertAi', () {
    const expert = ExpertAi();

    GameEngine pending(GameEngine engine, List<int> faces, {TurnState? turn}) {
      final t = turn ?? engine.activeTurn ?? TurnState.initial(faces.length);
      final analysis = analyzeRoll(faces, extendedValues: t.extendedValues);
      return engine.copyWith(activeTurn: t.copyWith(pendingRoll: analysis, hasRolledThisTurn: true));
    }

    test('s’arrête sur 400 avec un seul dé à relancer', () {
      final engine = GameEngine(
        players: [Player(name: 'A', totalScore: 3000, hasEntered: true), Player(name: 'B', totalScore: 3000, hasEntered: true)],
        currentPlayerIndex: 0,
        nextTurnDice: 5,
        activeTurn: const TurnState(diceToRoll: 1, bankedScore: 400, hasRolledThisTurn: true),
      );
      expect(nextAiMove(engine, expert).type, GameActionType.bank);
    });

    GameEngine midGame(int dice, int score) => GameEngine(
          players: [
            Player(name: 'A', totalScore: 3000, previousScore: 2600, hasEntered: true),
            Player(name: 'B', totalScore: 3000, previousScore: 2700, hasEntered: true),
          ],
          currentPlayerIndex: 0,
          nextTurnDice: 5,
          activeTurn: TurnState(diceToRoll: dice, bankedScore: score, hasRolledThisTurn: true),
        );

    test('avec 3 dés ou moins, s’arrête dès que c’est permis', () {
      for (var dice = 1; dice <= 3; dice++) {
        expect(nextAiMove(midGame(dice, 200), expert).type, GameActionType.bank, reason: '$dice dés');
      }
    });

    test('ne laisse jamais 4 dés au joueur suivant, même sur un gros score', () {
      expect(nextAiMove(midGame(4, 1500), expert).type, GameActionType.roll);
      // Sans compter ce cadeau, 600 suffirait.
      expect(nextAiMove(midGame(4, 600), const ExpertAi(giftWeight: 0)).type, GameActionType.bank);
    });

    test('décline un 5 isolé pour relancer 4 dés en début de tour', () {
      final engine = pending(
        GameEngine(
          players: [Player(name: 'A', totalScore: 3000, hasEntered: true), Player(name: 'B', totalScore: 2000, hasEntered: true)],
          currentPlayerIndex: 0,
          nextTurnDice: 5,
        ),
        [5, 1, 2, 3, 6],
      );
      // 1 obligatoire ; garder le 5 laisserait 3 dés pour 150, le décliner
      // 4 dés pour 100 : la relance à 4 dés vaut mieux.
      expect(aiDeclineFives(engine, engine.activeTurn!, expert), 1);
    });

    test('au tour final, cherche pile 10000 plutôt que de s’arrêter', () {
      final engine = GameEngine(
        players: [Player(name: 'A', totalScore: 9300, hasEntered: true), Player(name: 'B', totalScore: winningScore, hasEntered: true)],
        currentPlayerIndex: 0,
        nextTurnDice: 5,
        triggeringWinnerIndex: 1,
        remainingFinalTurns: 1,
        activeTurn: const TurnState(diceToRoll: 2, bankedScore: 500, hasRolledThisTurn: true),
      );
      expect(nextAiMove(engine, expert).type, GameActionType.roll);
    });

    test('préfère s’arrêter pile sur le score d’un adversaire (il est barré)', () {
      // 4 dés à relancer, 300 points : sans collision, l'expert relancerait
      // (il ne laisse pas 4 dés au suivant) ; pile sur les 3300 de B, il le
      // barre.
      final engine = GameEngine(
        players: [
          Player(name: 'A', totalScore: 3000, hasEntered: true),
          Player(name: 'B', totalScore: 3300, previousScore: 2000, hasEntered: true),
        ],
        currentPlayerIndex: 0,
        nextTurnDice: 5,
        activeTurn: const TurnState(diceToRoll: 4, bankedScore: 300, extendedValues: {1}, hasRolledThisTurn: true),
      );
      expect(nextAiMove(engine, expert).type, GameActionType.bank);
      expect(nextAiMove(engine, const ExpertAi(collisionWeight: 0)).type, GameActionType.roll);
    });

    test('des parties complètes contre les autres profils se jouent sans coup refusé', () {
      final random = Random(7);
      for (var g = 0; g < 6; g++) {
        final strategies = [const ExpertAi(), aiStrategyFor(AiDifficulty.values[g % 3]), const ExpertAi()];
        var engine = GameEngine.newGame(['A', 'B', 'C']);
        var actions = 0;
        while (!engine.gameOver) {
          engine = applyGameAction(engine, nextAiMove(engine, strategies[engine.currentPlayerIndex]), random);
          expect(++actions, lessThan(100000));
        }
      }
    });
  });
}
