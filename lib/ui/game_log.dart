import 'package:flutter/material.dart';

import '../game/combination.dart';
import '../game/game_engine.dart';
import '../game/game_recording.dart';
import '../game/turn_state.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/game_save_store.dart';
import 'theme.dart';
import 'widgets/player_avatar.dart';

// Le journal (l'Historique) d'une partie : ses entrées, dérivées pas à pas de
// l'état du moteur (voir [logEntriesForStep]), et leur affichage. Partagé par
// l'écran de jeu, qui le tient à jour en direct, et l'écran de fin de partie,
// qui le reconstruit d'un coup depuis le journal enregistré
// (voir [gameLogFromRecord]).

/// Décrit en français un groupe scorant pour le journal de partie (ex.
/// "brelan de 3", "2 as", "suite"). Les 1 et 5 isolés se nomment "as"/"cinq" ;
/// un groupe isolé d'une autre valeur (2/3/4/6) ne peut exister que via la
/// règle d'extension — rare, décrit par sa valeur brute en repli.
String describeScoringGroup(ScoringGroup g) {
  if (g.isSuite) return 'suite';
  if (g.diceCount >= 3) {
    final name = switch (g.diceCount) {
      3 => 'brelan',
      4 => 'carré',
      _ => 'quinte',
    };
    return g.value == 1 ? "$name d'as" : '$name de ${g.value}';
  }
  final noun = switch (g.value) {
    1 => 'as',
    5 => 'cinq',
    _ => '${g.value}',
  };
  return '${g.diceCount} $noun';
}

/// Reconstruit l'énumération des dés effectivement gardés sur un lancer
/// résolu (ex. "2 as et brelan de 3") à partir de son analyse et des points
/// marqués — sans rejouer la décision de garde : le nombre de 5 gardés se
/// déduit par arithmétique (roundPoints moins les groupes obligatoires,
/// divisé par la valeur d'un 5), pas besoin de connaître
/// `declineFivesCount`. Fonctionne donc identiquement pour un humain, une
/// IA, et le mode rejeu.
String describeKeptDice(RollAnalysis analysis, int roundPoints) {
  final parts = [for (final g in analysis.mandatoryGroups) describeScoringGroup(g)];
  final fives = analysis.declinableFives;
  if (fives != null) {
    final mandatoryPoints = analysis.mandatoryGroups.fold<int>(
      0,
      (sum, g) => sum + g.points,
    );
    final perDie = fives.points ~/ fives.diceCount;
    final keptFives = (roundPoints - mandatoryPoints) ~/ perDie;
    if (keptFives > 0) {
      parts.add(
        describeScoringGroup(
          ScoringGroup(
            value: 5,
            diceCount: keptFives,
            points: keptFives * perDie,
          ),
        ),
      );
    }
  }
  return parts.join(' et ');
}

/// Une entrée horodatée du journal de partie (voir [_GameScreenState._log]),
/// rattachée au joueur concerné (pour sa pastille, voir [PlayerAvatarWidget]).
///
/// [barredScore] n'est renseigné que pour les entrées qui barrent une ligne
/// de grille — collision de score, ou craque qui barre la ligne courante :
/// ce score s'affiche alors biffé au milieu du message (voir
/// [_GameScreenState._buildLogWhatCell]), encadré par [text] devant et, selon
/// le cas, la pastille du joueur barré ([barredPlayerName]) ou le repli de
/// score ([textAfterBarredScore]) derrière.
class GameLogEntry {
  final DateTime timestamp;
  final String playerName;
  final String text;
  final int? barredScore;
  final String? barredPlayerName;
  final String? textAfterBarredScore;

  const GameLogEntry(this.timestamp, this.playerName, this.text)
    : barredScore = null,
      barredPlayerName = null,
      textAfterBarredScore = null;

  const GameLogEntry.scoreBarred(
    this.timestamp,
    this.playerName,
    this.text,
    this.barredPlayerName,
    this.barredScore,
  ) : textAfterBarredScore = null;

  const GameLogEntry.bustBarred(
    this.timestamp,
    this.playerName,
    this.text,
    this.barredScore,
    this.textAfterBarredScore,
  ) : barredPlayerName = null;
}

/// Résumé d'un lancer résolu tel qu'affiché dans le journal, à partir de son
/// analyse et de l'état de tour obtenu APRÈS la décision de garde. Partagé
/// entre les deux moments où ce résumé peut être produit (voir
/// [_GameScreenState._maybeLogGainEarly] et [logEntriesForStep]) : il doit
/// être écrit exactement pareil dans les deux cas.
String describeRollGain(
  AppLocalizations l10n,
  RollAnalysis analysis, {
  required int bankedScoreBefore,
  required TurnState afterKeep,
}) {
  final roundPoints = afterKeep.bankedScore - bankedScoreBefore;
  final kept = describeKeptDice(analysis, roundPoints);
  return afterKeep.mustContinue
      ? l10n.logRollGainHotDiceMessage(kept, roundPoints, afterKeep.bankedScore)
      : l10n.logRollGainMessage(
          kept,
          roundPoints,
          afterKeep.diceToRoll,
          afterKeep.bankedScore,
        );
}

/// Entrées de journal annonçant un craque — précédé des points qu'il fait
/// perdre — et sa conséquence réelle sur la grille : un petit trait sur la
/// ligne courante, son barrage avec repli sur le score précédent, ou rien du
/// tout à 0 (rien à sanctionner sous le plancher). [Player.applyBust] étant pure, cette conséquence se calcule
/// d'avance, avant même que le moteur ne l'applique — ce qu'il ne fait qu'une
/// fois le craque acquitté (voir [GameEngine.endBustedTurn]), bien après que
/// le message doive s'afficher.
List<GameLogEntry> bustLogEntries(
  GameEngine engine,
  TurnState turn, {
  required AppLocalizations l10n,
  required DateTime at,
}) {
  final before = engine.currentPlayer;
  final after = before.applyBust();
  // Les points perdus en tête, les mêmes que ceux de la popup de craque (voir
  // [bustedHandScore]) : l'historique dit ce que le craque a coûté.
  final lost = bustedHandScore(turn);
  final entries = <GameLogEntry>[
    // Un lancer qui marque mais fait craquer (dépassement de 10000, main pleine
    // pile sur 10000) : son résumé d'abord, sans quoi rien ne dit ce qui a
    // conduit au craque. Le craque ordinaire (aucun dé marquant) s'en passe.
    ?_bustingRollSummary(l10n, before.totalScore, turn, at: at, playerName: before.name),
    if (identical(after, before))
      GameLogEntry(at, before.name, l10n.logBustMessage(lost))
    else if (after.hasTiret && !before.hasTiret)
      GameLogEntry(at, before.name, l10n.logBustTiretMessage(lost, before.totalScore))
    else
      GameLogEntry.bustBarred(
        at,
        before.name,
        l10n.logBustBarredPrefix(lost),
        before.totalScore,
        l10n.logBustBarredReturnMessage(after.totalScore),
      ),
  ];
  final explanation = bustReasonExplanation(l10n, turn.bustReason);
  if (explanation != null) {
    entries.add(GameLogEntry(at, before.name, explanation));
  }
  return entries;
}

/// Le résumé du lancer qui a fait craquer un tour alors qu'il marquait (voir
/// [BustReason]) : les dés qu'il aurait fallu garder au minimum
/// ([minimumUnavoidableGain]), leurs points et le total de la main — puis, pour
/// un dépassement, le total qu'aurait eu le joueur. Nul pour un craque ordinaire.
GameLogEntry? _bustingRollSummary(
  AppLocalizations l10n,
  int playerScore,
  TurnState turn, {
  required DateTime at,
  required String playerName,
}) {
  final roll = turn.pendingRoll;
  if (roll == null) return null;
  final gain = minimumUnavoidableGain(roll);
  final kept = describeKeptDice(roll, gain);
  final handTotal = turn.bankedScore + gain;
  final text = switch (turn.bustReason) {
    BustReason.exceedsTarget => l10n.logRollOvershootMessage(kept, gain, handTotal, playerScore + handTotal),
    BustReason.fullHandAtTarget => l10n.logRollGainHotDiceMessage(kept, gain, handTotal),
    BustReason.noScore || null => null,
  };
  return text == null ? null : GameLogEntry(at, playerName, text);
}

/// Phrase expliquant pourquoi le tour a craqué, quand la cause n'est pas le
/// craque ordinaire (aucun dé marquant) qui se passe de commentaire.
String? bustReasonExplanation(AppLocalizations l10n, BustReason? reason) {
  return switch (reason) {
    BustReason.exceedsTarget => l10n.bustExceedsTarget,
    BustReason.fullHandAtTarget => l10n.bustFullHandAtTarget,
    BustReason.noScore || null => null,
  };
}

String formatLogTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

/// Dérive 0 à N entrées de journal pour la transition [previous] -> [next]
/// (un pas de la partie principale, humain, IA ou rejoué) : pure fonction
/// d'état, sans dépendance à comment cette transition a été obtenue — utilisée
/// aussi bien pour le suivi en direct (voir `ref.listen` dans `build()`) que
/// pour reconstruire tout l'historique d'une partie reprise (voir
/// `_seedLogFromHistory`, qui rejoue `GameNotifier.actions` depuis zéro).
///
/// [includeBust] contrôle si un craque fraîchement détecté génère lui-même
/// son entrée ici : en direct, le craque est plutôt logué au moment de sa
/// révélation visuelle (voir `_scheduleBustRevealIfNeeded`), pour rester
/// synchrone avec le suspense déjà à l'écran — mais lors d'une reconstruction
/// d'historique, il n'y a pas d'animation à attendre, donc `true`.
///
/// [includeGain] joue le même rôle pour le résumé du lancer : quand le joueur
/// n'avait aucune décision à prendre dessus, il a déjà été ajouté au journal
/// dès l'immobilisation des dés (voir
/// `_GameScreenState._maybeLogGainEarly`), bien avant la transition qui
/// applique enfin la garde — il ne faut alors pas l'ajouter une seconde fois.
List<GameLogEntry> logEntriesForStep(
  GameEngine? previous,
  GameEngine next, {
  required AppLocalizations l10n,
  required DateTime at,
  required bool includeBust,
  required bool includeGain,
}) {
  final entries = <GameLogEntry>[];

  // Prise de mise (banquage réussi) : GameEngine.activeTurn ne devient jamais
  // null en dehors d'un banquage réussi (bank(), ou l'exception de la quinte
  // d'as dans applyKeep(), qui banque dans la MÊME transition que la
  // décision de garde) ou d'endBustedTurn() — et `!prevActiveTurn.busted`
  // exclut ce dernier (il exige toujours un tour déjà craqué en entrée). Un
  // tour sain qui se termine ainsi ne peut donc être qu'une mise prise avec
  // succès. Détecté avant la collision de score ci-dessous, pour que le
  // message apparaisse en premier dans le journal (la collision en est une
  // conséquence directe).
  final prevActiveTurn = previous?.activeTurn;
  if (prevActiveTurn != null && !prevActiveTurn.busted && next.activeTurn == null) {
    entries.add(
      GameLogEntry(
        at,
        previous!.currentPlayer.name,
        l10n.logBankedMessage(
          // Différence de score plutôt que prevActiveTurn.bankedScore : dans
          // le cas normal (deux actions séparées, garde puis banque) les deux
          // valent pareil, mais l'exception de la quinte d'as applique la
          // garde ET banque dans la MÊME transition — prevActiveTurn est
          // alors encore la main EN ATTENTE de décision (bankedScore pas
          // encore mis à jour), et lire ce champ sous-évaluerait le gain.
          next.players[previous.currentPlayerIndex].totalScore -
              previous.players[previous.currentPlayerIndex].totalScore,
          // Grille déjà à jour dans `next` : le joueur qui vient de banquer
          // reste à son index (une fin de partie ne fait pas tourner la
          // main, voir GameEngine._advance).
          next.players[previous.currentPlayerIndex].totalScore,
        ),
      ),
    );
  }

  // Collision de score (voir GameEngine.bank()) : un autre joueur que celui
  // qui vient de banquer se retrouve barré si son score égalait exactement
  // le nouveau total. bank() ne fait rien d'autre à la grille des AUTRES
  // joueurs (aucune ligne ajoutée/retirée) : une ligne qui passe de
  // non-barrée à barrée au même indice ne peut être que cette collision.
  // Indépendant de l'état du tour suivant (nextTurn), donc détecté avant le
  // guard ci-dessous.
  if (previous != null) {
    for (var i = 0; i < next.players.length; i++) {
      final prevGrid = previous.players[i].grid;
      final nextGrid = next.players[i].grid;
      for (var idx = 0; idx < prevGrid.length && idx < nextGrid.length; idx++) {
        if (!prevGrid[idx].isBarred && nextGrid[idx].isBarred) {
          entries.add(
            GameLogEntry.scoreBarred(
              at,
              previous.currentPlayer.name,
              l10n.logScoreCollisionMessage,
              next.players[i].name,
              nextGrid[idx].value,
            ),
          );
        }
      }
    }
  }

  final nextTurn = next.activeTurn;
  if (nextTurn == null) return entries;
  final prevTurn = previous?.activeTurn;
  final playerName = next.currentPlayer.name;

  // Reprise de la main laissée par le joueur précédent : un tour qui démarre
  // avec un score déjà acquis ne peut venir que de là (voir
  // GameEngine.startTurn, où une main neuve part toujours de zéro, et bank(),
  // seule à transmettre un inheritedScore — toujours non nul, puisqu'il faut
  // au moins 200 pour banquer).
  if (previous != null && prevTurn == null && nextTurn.bankedScore > 0) {
    entries.add(
      GameLogEntry(at, playerName, l10n.logResumedHandMessage(nextTurn.bankedScore)),
    );
  }

  // Une décision de garde vient d'être appliquée sur le lancer précédent
  // (`prevTurn!.busted` exclut un `prevTurn` qui serait un craque déjà
  // révolu dont le `pendingRoll` traînerait encore — jamais un vrai choix).
  // Une seule entrée résume tout le lancer : dés gardés, points marqués, ce
  // qu'il reste à relancer (ou "main pleine"), et le total de la main — pas
  // d'entrée séparée pour le nombre de dés à lancer ni pour la main pleine,
  // qui feraient double emploi avec celle-ci.
  if (includeGain &&
      prevTurn?.pendingRoll != null &&
      !prevTurn!.busted &&
      nextTurn.pendingRoll == null &&
      !nextTurn.busted) {
    entries.add(
      GameLogEntry(
        at,
        playerName,
        describeRollGain(
          l10n,
          prevTurn.pendingRoll!,
          bankedScoreBefore: prevTurn.bankedScore,
          afterKeep: nextTurn,
        ),
      ),
    );
  }

  if (includeBust && nextTurn.busted && !(prevTurn?.busted ?? false)) {
    entries.addAll(bustLogEntries(next, nextTurn, l10n: l10n, at: at));
  }

  return entries;
}

/// Tout l'historique de la partie [record], reconstruit en rejouant son journal
/// d'actions, chaque entrée à l'heure de l'action qui l'a produite : le même que
/// celui que montrait l'écran de jeu (les émotions en ligne exceptées, qui ne
/// sont pas dans le journal).
List<GameLogEntry> gameLogFromRecord(SavedGame record, AppLocalizations l10n) {
  final entries = <GameLogEntry>[];
  replayGame(
    record.setup,
    record.seed,
    record.actions,
    onGameAction: (previous, next, action) {
      entries.addAll(
        logEntriesForStep(previous, next, l10n: l10n, at: action.at, includeBust: true, includeGain: true),
      );
    },
  );
  return entries;
}

/// Cellule "quoi" d'une ligne de journal : texte simple, sauf pour une entrée
/// qui barre une ligne de grille ([GameLogEntry.scoreBarred] /
/// [GameLogEntry.bustBarred]), qui affiche en plus le score barré (biffé)
/// suivi de la pastille du joueur concerné ou du repli de score.
/// [oneLine] : sur une seule ligne, coupée au besoin (l'aperçu de la barre
/// d'historique de l'écran de jeu).
class GameLogWhatCell extends StatelessWidget {
  final GameLogEntry entry;
  final AvatarSet avatars;
  final bool oneLine;

  const GameLogWhatCell({super.key, required this.entry, required this.avatars, this.oneLine = false});

  @override
  Widget build(BuildContext context) {
    final maxLines = oneLine ? 1 : null;
    final overflow = oneLine ? TextOverflow.ellipsis : null;
    if (entry.barredScore == null) {
      return Text(': ${entry.text}', style: const TextStyle(fontSize: 13), maxLines: maxLines, overflow: overflow);
    }
    return Text.rich(
      maxLines: maxLines,
      overflow: overflow,
      TextSpan(
        style: TextStyle(fontSize: 13, color: TableColors.of(context).plain),
        children: [
          TextSpan(text: ': ${entry.text} '),
          TextSpan(
            text: '${entry.barredScore}',
            style: const TextStyle(decoration: TextDecoration.lineThrough),
          ),
          if (entry.barredPlayerName != null) ...[
            const WidgetSpan(child: SizedBox(width: 4)),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: avatars.of(entry.barredPlayerName!, size: 16),
            ),
          ],
          if (entry.textAfterBarredScore != null) TextSpan(text: ' ${entry.textAfterBarredScore}'),
        ],
      ),
    );
  }
}

/// Le journal en trois colonnes "qui / quand / quoi", le plus récent en haut :
/// largeurs fixes pour "qui" (pastille) et "quand" (heure), le reste à "quoi"
/// (message, qui enchaîne sur plusieurs lignes si besoin plutôt que d'être
/// tronqué).
class GameLogView extends StatefulWidget {
  final List<GameLogEntry> entries;
  final AvatarSet avatars;

  const GameLogView({super.key, required this.entries, required this.avatars});

  static const _whoColumnWidth = 26.0;
  static const _whenColumnWidth = 52.0;

  @override
  State<GameLogView> createState() => _GameLogViewState();
}

class _GameLogViewState extends State<GameLogView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.entries;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: log.isEmpty
          ? Center(
              child: Text('—', style: TextStyle(color: TableColors.of(context).muted)),
            )
          : Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              thickness: 3,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Table(
                  defaultVerticalAlignment: TableCellVerticalAlignment.top,
                  columnWidths: const {
                    0: FixedColumnWidth(GameLogView._whoColumnWidth),
                    1: FixedColumnWidth(GameLogView._whenColumnWidth),
                    2: FlexColumnWidth(),
                  },
                  children: [
                    // Le plus récent en haut : on parcourt le journal à l'envers
                    // plutôt que de le retourner (pas de copie à chaque rebuild).
                    for (var i = log.length - 1; i >= 0; i--)
                      TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: widget.avatars.of(log[i].playerName, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(
                              formatLogTime(log[i].timestamp),
                              style: TextStyle(color: TableColors.of(context).muted, fontSize: 11),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: GameLogWhatCell(entry: log[i], avatars: widget.avatars),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// L'historique en panneau déroulé depuis le bas de l'écran. [view] le
/// construit : l'écran de jeu le tient à jour tant qu'il est ouvert.
Future<void> showGameLogSheet(BuildContext context, WidgetBuilder view) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.of(sheetContext).size.height * 0.6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: view(sheetContext),
      ),
    ),
  );
}
