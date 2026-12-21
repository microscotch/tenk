import 'dart:async';
import '../theme.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderShiftedBox, BoxParentData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/avatar_catalog.dart' show avatarColorById;
import '../../game/ai/ai_profiles.dart';
import '../../game/combination.dart';
import '../../game/game_engine.dart';
import '../../game/game_recording.dart';
import '../../game/player.dart';
import '../../game/turn_result.dart';
import '../../game/turn_state.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/game_providers.dart';
import '../../state/online_providers.dart';
import '../../game/player_profile.dart';
import '../../state/player_providers.dart';
import '../../state/player_store.dart';
import '../../state/replay_pause_provider.dart';
import '../../state/replay_speed_provider.dart';
import '../../state/settings_providers.dart';
import '../dice_colors.dart';
import '../navigation.dart';
import '../shake_detector.dart';
import '../sound_effects.dart';
import '../widgets/emotes.dart';
import '../widgets/app_title.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/bordered_section.dart';
import '../widgets/dice3d/dice_face_texture.dart' show kExtensionLabelColor, pipColorFor;
import '../widgets/menu_die.dart' show ActionDie, ActionDieKind, DieMark;
import '../widgets/dice_classification.dart';
import '../widgets/die_widget.dart';
import '../widgets/player_avatar.dart';
import '../widgets/replay_controls.dart';
import '../widgets/tutorial_overlay.dart';
import '../../game/score_radar.dart';
import '../../game/tutorial.dart';
import '../widgets/score_sheet.dart';
import 'game_over_screen.dart';
import 'pass_device_screen.dart';
import 'game_statistics_screen.dart';
import 'score_chart_screen.dart';
import 'score_grid_screen.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';

/// Vrai s'il existe un choix réel sur le nombre de 5 à garder (plusieurs
/// valeurs possibles), pas juste une case techniquement "déclinable" dont la
/// seule valeur légale serait de tout garder.
/// Vrai s'il reste un vrai choix à faire sur les 5 : au moins deux nombres
/// de 5 gardables sont légaux, une fois retirés ceux qui feraient dépasser
/// 10000 (voir [maxKeepableFives]).
bool _hasRealChoice(TurnState turn, RollAnalysis analysis, {required int currentTotal}) {
  final fives = analysis.declinableFives;
  if (fives == null || !analysis.canDeclineFives) return false;
  return maxKeepableFives(turn, analysis, currentTotal: currentTotal) > minKeepableFives(analysis);
}

/// Détermine, parmi les choix légaux de nombre de 5 à garder, le meilleur
/// par défaut : le score de tour résultant le plus élevé, en évitant si
/// possible qu'il ne finisse par 50 (score sur lequel il est interdit de
/// s'arrêter volontairement) — le joueur reste libre d'ajuster ensuite via
/// les ChoiceChip (certains préfèrent délibérément garder moins de 5).
/// Repli sur le score le plus élevé si toutes les options finissent par 50
/// (possible seulement via la règle d'extension, où chaque 5 vaut 100 : le
/// dernier chiffre ne varie alors jamais avec le nombre gardé).
int _defaultKeepCount(TurnState turn, RollAnalysis analysis, {required int currentTotal}) =>
    defaultKeepCount(turn, analysis, currentTotal: currentTotal);

/// Voir [_defaultKeepCount] — exposé pour que les tests choisissent une
/// sélection réellement différente de celle par défaut.
@visibleForTesting
int defaultKeepCount(TurnState turn, RollAnalysis analysis, {required int currentTotal}) {
  final fives = analysis.declinableFives;
  if (fives == null) return 0;
  // Borne haute légale plutôt que "tous les 5" : garder au-delà ferait
  // dépasser 10000, ce qui n'est jamais proposé au joueur.
  final maxKeep = maxKeepableFives(turn, analysis, currentTotal: currentTotal);
  // Décliner un 5 n'est physiquement possible que s'il reste un dé "junk"
  // pour l'accompagner au relancer (voir RollAnalysis.canDeclineFives) :
  // sans ça, tout garder est la SEULE option légale, quel que soit le score
  // résultant (même s'il finit par 50) — tenter quand même un
  // declineFivesCount > 0 ferait planter applyKeepDecision plus bas (bug
  // vécu en jeu réel : un lancer de deux 5 sans aucun autre dé, où garder
  // les deux finissait sur un total en 50, faisait planter cette recherche
  // de repli en tentant d'en décliner un).
  if (!analysis.canDeclineFives) return maxKeep;
  final minKeep = minKeepableFives(analysis);
  for (var keep = maxKeep; keep >= minKeep; keep--) {
    final hypothetical = applyKeepDecision(
      turn,
      // Le nombre de 5 écartés sur ceux du lancer, pas sur ceux qui restent gardables :
      // près de 10000, `maxKeep` est sous le nombre de 5 et l'écart ne serait pas le même.
      declineFivesCount: fives.diceCount - keep,
    );
    if (hypothetical.bankedScore % 100 != 50) return keep;
  }
  return maxKeep;
}

/// Points que rapporterait ce lancer si le joueur valide sa sélection
/// actuelle (combien de 5 garder).
int _previewPoints(RollAnalysis analysis, int selectedKeepCount) {
  var points = analysis.mandatoryGroups.fold<int>(
    0,
    (sum, g) => sum + g.points,
  );
  final fives = analysis.declinableFives;
  if (fives != null) {
    final perDie = fives.points ~/ fives.diceCount;
    points += selectedKeepCount * perDie;
  }
  return points;
}

/// Libellé "icône dé + pourcentage" (ex. "76 %") pour un bouton "Lancer" :
/// remplace le nombre de dés ou un texte fixe par la probabilité réelle de
/// marquer au moins un point sur ce lancer, cf. [scoreProbabilityFraction].
String _scorePercentLabel(int diceCount, Set<int> extendedValues) {
  final (num, den) = scoreProbabilityFraction(diceCount, extendedValues);
  final p = den == 0 ? 0.0 : num / den;
  return '${(p * 100).round()} %';
}

/// Le côté des dés de la barre d'action : Lancer (ou le dé gris du tour d'un
/// autre), Stop et recyclage ont la même taille.
const double _actionDieSize = 48;

/// La couleur du dé Lancer (mauve), celle du dé Stop (or : il encaisse) et
/// celle du dé de recyclage (vert).
const Color _rollDieColor = Color(0xFF9B6BC9);
const Color _stopDieColor = Color(0xFFD4A017);
const Color _exchangeDieColor = Color(0xFF2E7D4F);

/// La couleur des dés gris du tour d'un autre joueur (voir
/// `_GameScreenState._observedDie`).
const Color _observedDieColor = Color(0xFF6B6F73);

/// Les chiffres du dé de l'icône de l'app (voir `paintAppIconDie`), repris sur
/// le dé "Lancer".
const TextStyle _iconNumerals = TextStyle(
  fontFamily: 'Fraunces',
  fontVariations: [FontVariation('wght', 900), FontVariation('opsz', 144)],
);

/// Le dé "Lancer" de la barre d'action : un dé mauve translucide comme ceux de
/// l'accueil, marqué comme le dé de l'icône de l'app — l'as dessus, « 10 » sur
/// le flanc gauche, « K » sur le flanc droit —, son libellé (chance de marquer, "Main pleine !")
/// écrit dessous.
/// [onPressed] null laisse le dé visible mais inerte (grisé), sans que la ligne
/// de contrôle change de forme pour autant.
Widget _rollButton({required VoidCallback? onPressed, required String label}) {
  return ActionDie(
    kind: ActionDieKind.roll,
    top: const DieMark.pips(1),
    left: const DieMark.text('10', _iconNumerals),
    right: const DieMark.text('K', _iconNumerals),
    color: _rollDieColor,
    ink: Colors.white,
    size: _actionDieSize,
    caption: label,
    onPressed: onPressed,
  );
}

/// Décrit en français un groupe scorant pour le journal de partie (ex.
/// "brelan de 3", "2 as", "suite"). Les 1 et 5 isolés se nomment "as"/"cinq" ;
/// un groupe isolé d'une autre valeur (2/3/4/6) ne peut exister que via la
/// règle d'extension — rare, décrit par sa valeur brute en repli.
String _describeGroup(ScoringGroup g) {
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
String _describeKeptDice(RollAnalysis analysis, int roundPoints) {
  final parts = [for (final g in analysis.mandatoryGroups) _describeGroup(g)];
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
        _describeGroup(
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
class _LogEntry {
  final DateTime timestamp;
  final String playerName;
  final String text;
  final int? barredScore;
  final String? barredPlayerName;
  final String? textAfterBarredScore;

  const _LogEntry(this.timestamp, this.playerName, this.text)
    : barredScore = null,
      barredPlayerName = null,
      textAfterBarredScore = null;

  const _LogEntry.scoreBarred(
    this.timestamp,
    this.playerName,
    this.text,
    this.barredPlayerName,
    this.barredScore,
  ) : textAfterBarredScore = null;

  const _LogEntry.bustBarred(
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
/// [_GameScreenState._maybeLogGainEarly] et [_logEntriesForStep]) : il doit
/// être écrit exactement pareil dans les deux cas.
String _describeRollGain(
  AppLocalizations l10n,
  RollAnalysis analysis, {
  required int bankedScoreBefore,
  required TurnState afterKeep,
}) {
  final roundPoints = afterKeep.bankedScore - bankedScoreBefore;
  final kept = _describeKeptDice(analysis, roundPoints);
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
List<_LogEntry> _bustLogEntries(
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
  final entries = <_LogEntry>[
    if (identical(after, before))
      _LogEntry(at, before.name, l10n.logBustMessage(lost))
    else if (after.hasTiret && !before.hasTiret)
      _LogEntry(at, before.name, l10n.logBustTiretMessage(lost, before.totalScore))
    else
      _LogEntry.bustBarred(
        at,
        before.name,
        l10n.logBustBarredPrefix(lost),
        before.totalScore,
        l10n.logBustBarredReturnMessage(after.totalScore),
      ),
  ];
  final explanation = _bustReasonExplanation(l10n, turn.bustReason);
  if (explanation != null) {
    entries.add(_LogEntry(at, before.name, explanation));
  }
  return entries;
}

/// Phrase expliquant pourquoi le tour a craqué, quand la cause n'est pas le
/// craque ordinaire (aucun dé marquant) qui se passe de commentaire.
String? _bustReasonExplanation(AppLocalizations l10n, BustReason? reason) {
  return switch (reason) {
    BustReason.exceedsTarget => l10n.bustExceedsTarget,
    BustReason.fullHandAtTarget => l10n.bustFullHandAtTarget,
    BustReason.noScore || null => null,
  };
}

String _formatLogTime(DateTime t) =>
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
List<_LogEntry> _logEntriesForStep(
  GameEngine? previous,
  GameEngine next, {
  required AppLocalizations l10n,
  required DateTime at,
  required bool includeBust,
  required bool includeGain,
}) {
  final entries = <_LogEntry>[];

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
      _LogEntry(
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
            _LogEntry.scoreBarred(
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
      _LogEntry(at, playerName, l10n.logResumedHandMessage(nextTurn.bankedScore)),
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
      _LogEntry(
        at,
        playerName,
        _describeRollGain(
          l10n,
          prevTurn.pendingRoll!,
          bankedScoreBefore: prevTurn.bankedScore,
          afterKeep: nextTurn,
        ),
      ),
    );
  }

  if (includeBust && nextTurn.busted && !(prevTurn?.busted ?? false)) {
    entries.addAll(_bustLogEntries(next, nextTurn, l10n: l10n, at: at));
  }

  return entries;
}

/// [replayMode] : rejeu spectateur d'un run archivé (voir
/// `GameNotifier.startGameReplay`) — écran entièrement inerte
/// (`AbsorbPointer`), avance seul (vitesse x1/x2/x4, [ReplaySpeedControl])
/// au lieu d'attendre une décision IA/humaine, jusqu'à l'écran de victoire.
/// Il montre les mêmes popups que la partie jouée (craque, reprise de main),
/// pour les tours humains seulement, mais inertes : elles se referment seules
/// quand le rejeu passe à l'étape suivante (voir [_closeReplayPopup]).
class GameScreen extends ConsumerStatefulWidget {
  final bool replayMode;

  /// Non nul quand l'écran est celui d'une leçon du tutoriel (voir
  /// `TutorialScreen`) : la vraie partie, sur des dés scénarisés, par-dessus
  /// laquelle des bulles montrent la commande à toucher — jusque dans les
  /// fenêtres de craque et de main héritée. Le bot ne joue que quand la leçon
  /// le prévoit ([TutorialGuide.botMayPlay]), la secousse et le menu sont
  /// coupés, et seule la commande de l'étape répond (voir [_tutorialAllows]).
  final TutorialGuide? tutorial;

  const GameScreen({super.key, this.replayMode = false, this.tutorial});

  /// Combien de temps reste affichée la bulle d'une émotion en ligne.
  static const bubbleDuration = Duration(milliseconds: 3500);

  /// Le message "Craqué !" ne doit apparaître qu'une fois TOUS les dés du lancer
  /// immobiles (résultat visible), pas dès que le craque est connu côté moteur :
  /// sinon le suspense du lancer est gâché. Chaque dé tire sa durée (voir
  /// [DieRollMotion]) : on attend donc la plus longue possible, plus une marge.
  static final bustRevealDelay = DieWidget.maxRollDuration + const Duration(milliseconds: 50);

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  /// Combien de 5 déclinables le joueur choisit de garder (par défaut, tous).
  int _selectedKeep = 0;

  /// Tutoriel : l'étape à montrer (voir [TutorialGuide.beatFor]).
  TutorialBeat? _tutorialBeat(GameEngine engine) => widget.tutorial?.beatFor(engine, selectedKeep: _selectedKeep);

  /// Tutoriel : un « Suivant » touché change l'étape — et peut laisser jouer le
  /// bot, qui attendait l'introduction.
  void _onTutorialChanged() {
    if (!mounted) return;
    setState(() {});
    _scheduleAiIfNeeded();
  }

  /// Tutoriel : le nombre de 5 que la leçon impose d'office à ce lancer (voir
  /// [TutorialLesson.defaultKeep]) ; nul hors tutoriel.
  int? _tutorialKeepFor(RollAnalysis roll) => widget.tutorial?.lesson.defaultKeep(roll.faces);

  /// Tutoriel : [target] peut-elle répondre à cette étape ? Seule la commande
  /// que la bulle montre le peut (le sélecteur reste libre à l'étape de l'arrêt
  /// qui le suit, pour qu'on puisse défaire son choix) ; hors tutoriel, toutes.
  bool _tutorialAllows(GameEngine engine, TutorialTarget target) {
    if (widget.tutorial == null) return true;
    final beat = _tutorialBeat(engine);
    if (beat == null || beat.needsAck) return false;
    if (target == TutorialTarget.exchange) {
      return beat.target == TutorialTarget.exchange || beat.target == TutorialTarget.stop;
    }
    return beat.target == target;
  }

  Timer? _pendingTimer;
  VoidCallback? _pendingAction;

  /// Le total potentiel du joueur courant au dernier affichage (voir `build`) :
  /// les grilles de score s'ouvrent depuis lui (voir [_gridScreen]).
  int? _gridPotential;

  /// Si cette main pouvait être encaissée à ce même affichage (voir `build`).
  bool _gridBankable = false;

  /// Les scores affichés dans les libellés (zone "Piste" et zone "Main
  /// courante") ne doivent se rafraîchir qu'une fois les dés du lancer en
  /// attente immobilisés (fin de l'animation de lancer, voir
  /// [DieWidget.maxRollDuration]), pas dès que le lancer est connu côté
  /// moteur — sinon le score apparaît avant que le joueur ait vu le résultat.
  /// `true` par défaut : un lancer déjà en attente au montage de l'écran
  /// (partie reprise) n'a pas d'animation à attendre.
  bool _rollSettled = true;
  Timer? _rollSettleTimer;

  /// Le bouton « Lancer » ne redevient actif que [_rollButtonDelay] après l'immobilisation
  /// du DERNIER dé du lancer, signalée par les dés eux-mêmes (`DieWidget.onRollEnd`) — et non
  /// à un délai fixe, que l'animation réelle (image de départ, charge de la scène 3D)
  /// pouvait dépasser. Vrai au repos ; faux dès qu'un lancer arrive.
  bool _rollButtonReady = true;
  int _diceStopped = 0;
  Timer? _rollButtonTimer;
  static const Duration _rollButtonDelay = Duration(milliseconds: 125);

  /// Une fois le lancer immobilisé, encore un délai avant que les dés
  /// retenus par défaut (groupes obligatoires + nombre de 5 par défaut, voir
  /// [_defaultKeepCount]) ne migrent en fondu de la zone "Piste" vers la zone
  /// "Main courante" — purement visuel : la décision réelle n'est appliquée
  /// qu'au clic sur Lancer/Arrêter, comme avant. `true` par défaut, même
  /// raison que [_rollSettled].
  bool _previewMoveRevealed = true;
  Timer? _previewMoveTimer;

  /// Le liseré du lancer en cours n'arrive qu'une fois ses dés immobilisés
  /// ET posés dans la "Main courante", soit encore le temps de leur fondu
  /// après [_previewMoveRevealed] : encadrer des dés en train d'apparaître
  /// n'aurait rien à encadrer.
  ///
  /// Contrairement aux dés, il n'est pas rendu du tout tant que c'est faux —
  /// un fondu de sortie l'aurait laissé traîner, à rétrécir sur place, au
  /// moment précis où le lancer suivant roule.
  bool _previewFrameShown = true;
  Timer? _previewFrameTimer;

  /// Journal de partie : horodaté, affiché du plus récent au plus ancien
  /// (voir [_buildGameLog]). Rempli au montage par rejeu de l'historique déjà
  /// persisté (voir [_seedLogFromHistory]), puis tenu à jour en direct par
  /// comparaison d'état (voir [_logEntriesForStep], appelée depuis
  /// `ref.listen` dans `build()`) — état local à l'écran, jamais écrit dans
  /// [GameNotifier] : dérivé du même journal d'actions que celui déjà
  /// persisté dans le `.run`, pas dupliqué.
  final List<_LogEntry> _log = [];

  /// Change à chaque modification de [_log] : l'Historique ouvert en panneau
  /// (partie en ligne, voir [_openHistory]) se redessine sur ce signal.
  final _logRevision = ValueNotifier<int>(0);

  /// Les bulles d'émotion affichées, par index de joueur, et le minuteur qui
  /// retire chacune (voir [_showEmote]).
  final Map<int, String> _bubbles = {};
  final Map<int, Timer> _bubbleTimers = {};

  /// La dernière émotion déjà montrée (voir `onlineEmotesProvider`) : celles
  /// d'avant l'ouverture de l'écran vont à l'Historique, pas en bulle.
  int _lastEmoteId = -1;
  final ScrollController _logScrollController = ScrollController();

  Object? _bustKeyBeingRevealed;
  bool _bustRevealed = false;
  Timer? _bustRevealTimer;

  /// Dernier [GameEngine] pour lequel la popup de main héritée a déjà été
  /// ouverte (voir [_maybeShowInheritedHandDialog]) : évite de la rouvrir à
  /// chaque rebuild tant que le joueur n'a pas encore décidé.
  Object? _inheritedHandDialogShownFor;

  /// Contexte de la popup actuellement ouverte en mode rejeu : personne n'y
  /// touche, c'est le rejeu qui la referme (voir [_closeReplayPopup]).
  BuildContext? _replayPopupContext;

  /// Vrai pour l'écran de la partie JOUÉE resté empilé sous un rejeu (lancé
  /// depuis l'écran de fin) : il écoute le même [gameProvider], dont l'état est
  /// alors celui du rejeu. Il doit s'en désintéresser — sinon il ouvrait ses
  /// propres popups par-dessus le rejeu, que rien ne refermait, et aurait pu
  /// jouer à sa place un tour IA ou auto.
  bool get _coveredByReplay =>
      !widget.replayMode && ref.read(gameProvider.notifier).isReplay;

  /// Lancer dont le résumé a déjà été ajouté au journal dès l'immobilisation
  /// des dés (voir [_maybeLogGainEarly]) : la transition qui appliquera
  /// vraiment la décision de garde ne doit alors plus le rajouter.
  RollAnalysis? _gainLoggedForRoll;

  /// Durée pendant laquelle les commandes restent inertes après chaque
  /// transition de l'écran (voir [_lockControlsBriefly]). Un tap déjà parti,
  /// ou le second d'un double tap, ne doit pas être encaissé par la commande
  /// qui vient d'apparaître au même endroit — c'est la cause des clics
  /// involontaires remontés par les joueurs. Valeur isolée ici exprès : elle
  /// est susceptible d'être réajustée selon leurs retours.
  static const Duration _controlLockAfterTransition = Duration(milliseconds: 300);

  bool _controlsLocked = false;
  Timer? _controlLockTimer;

  /// Déclencheur "secouer pour lancer" (réglage [AppSettings.shakeToRollEnabled]) :
  /// une seule instance pour toute la durée de l'écran, démarrée/arrêtée
  /// selon le réglage et le cycle de vie de l'app (voir [initState],
  /// `ref.listen` dans [build] et [didChangeAppLifecycleState]), jamais en
  /// mode rejeu (écran spectateur inerte).
  late final ShakeDetector _shakeDetector;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.tutorial?.addListener(_onTutorialChanged);
    _shakeDetector = ShakeDetector(onShake: _handleShake);
    if (!widget.replayMode && ref.read(settingsProvider).shakeToRollEnabled) {
      _shakeDetector.start();
    }
    final initialEngine = ref.read(gameProvider);
    final initialTurn = initialEngine?.activeTurn;
    final initialPendingRoll = initialTurn?.pendingRoll;
    _selectedKeep = initialPendingRoll != null
        ? _remoteSelectedKeep(initialEngine!) ??
            _tutorialKeepFor(initialPendingRoll) ??
            _defaultKeepCount(
              initialTurn!,
              initialPendingRoll,
              currentTotal: initialEngine.currentPlayer.totalScore,
            )
        : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _seedLogFromHistory();
      _seedEmotesIntoLog();
      // Partie reprise sur un lancer déjà affiché (donc déjà immobilisé, cf.
      // _rollSettled) : son résumé doit suivre la même règle que si les dés
      // venaient de s'arrêter sous les yeux du joueur.
      if (initialPendingRoll != null) _maybeLogGainEarly(initialPendingRoll);
      _scheduleAutoProgressIfNeeded();
      _scheduleBustRevealIfNeeded(initialEngine);
    });
  }

  /// (Re)programme l'avancement automatique du tour — IA, ou humain en mode
  /// auto — après un changement d'état, ou après un retour au premier plan
  /// (voir [didChangeAppLifecycleState]). Un seul point d'entrée pour ne pas
  /// dupliquer le dispatch rejeu/IA/humain entre `initState` et le retour de
  /// premier plan.
  void _scheduleAutoProgressIfNeeded() {
    if (widget.replayMode) {
      _scheduleReplayStep();
    } else {
      _scheduleAiIfNeeded();
      _scheduleAutoAdvanceIfNeeded();
    }
  }

  /// Le jeu ne doit pas continuer à avancer seul (IA, auto-jeu — et donc les
  /// sons qui vont avec) pendant que l'app est en arrière-plan (bouton
  /// d'accueil, autre app au premier plan...) : coupe la temporisation en
  /// cours dès que l'app quitte l'état "resumed", la reprogramme à son
  /// retour. La musique/les effets sonores se coupent séparément (voir
  /// `SoundEffects`, qui observe le cycle de vie indépendamment de cet
  /// écran).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleAutoProgressIfNeeded();
      if (!widget.replayMode && ref.read(settingsProvider).shakeToRollEnabled) {
        _shakeDetector.start();
      }
    } else {
      _cancelAutoAction();
      _shakeDetector.stop();
    }
  }

  /// Programme puis applique le pas suivant du rejeu spectateur (partie
  /// principale), et se reprogramme lui-même jusqu'à épuisement du journal
  /// (l'écran de victoire se déclenche alors normalement via le `ref.listen`
  /// existant dès que `gameOver` devient vrai). Délai = `aiMessageDelay`
  /// (réglages) divisé par [replaySpeedProvider] (x1/x2/x4).
  void _scheduleReplayStep() {
    final notifier = ref.read(gameProvider.notifier);
    final engine = ref.read(gameProvider);
    if (engine == null || engine.gameOver || !notifier.hasNextReplayAction) {
      return;
    }
    // En pause, le rejeu n'avance plus : la relance reprogramme le pas
    // suivant (voir le `ref.listen` de [replayPausedProvider] dans `build`).
    if (ref.read(replayPausedProvider)) return;
    final baseDelay = ref.read(settingsProvider).aiMessageDelay;
    final speed = ref.read(replaySpeedProvider);
    var delay = Duration(microseconds: baseDelay.inMicroseconds ~/ speed);
    // La popup de craque n'apparaît qu'une fois l'animation du lancer finie
    // (voir [_scheduleBustRevealIfNeeded]) : sans ce supplément, elle ne
    // resterait affichée que le reste du délai, à peine le temps de la lire.
    final turn = engine.activeTurn;
    if (turn != null &&
        turn.busted &&
        turn.pendingRoll != null &&
        !notifier.isObservedTurn(engine.currentPlayerIndex)) {
      delay += GameScreen.bustRevealDelay;
    }
    _pendingTimer?.cancel();
    _pendingTimer = Timer(delay, () {
      if (!mounted) return;
      _closeReplayPopup();
      ref.read(gameProvider.notifier).applyNextReplayAction();
      _scheduleReplayStep();
    });
  }

  /// Vrai le temps que le rejeu saute à un autre tour (voir [_seekReplay]) : le
  /// moteur change alors d'un coup, et ce que l'écran déduit d'ordinaire d'une
  /// transition (journal, sons, animations) n'a pas de sens sur un saut.
  bool _seeking = false;

  /// Amène le rejeu au début du tour [turn], avant ou après le tour actuel.
  ///
  /// Tout ce que l'écran avait bâti de la lecture en cours est écarté — la
  /// popup ouverte, le pas programmé, les animations de dés et le journal — et
  /// le journal est reconstruit depuis le début, comme si le rejeu était
  /// arrivé là de lui-même. La lecture reprend ensuite, sauf en pause.
  void _seekReplay(int turn) {
    _pendingTimer?.cancel();
    _closeReplayPopup();
    _seeking = true;
    final notifier = ref.read(gameProvider.notifier);
    try {
      notifier.seekReplay(turn);
    } finally {
      _seeking = false;
    }

    _bustRevealTimer?.cancel();
    _rollSettleTimer?.cancel();
    _rollButtonTimer?.cancel();
    _rollButtonReady = true;
    _previewMoveTimer?.cancel();
    _previewFrameTimer?.cancel();
    _bustKeyBeingRevealed = null;
    _bustRevealed = false;
    // Pas de popup sur l'état où l'on vient d'arriver : son fond couvrirait les
    // commandes, dont le spectateur se sert justement pour continuer. Les
    // popups des états suivants s'ouvrent normalement.
    _inheritedHandDialogShownFor = ref.read(gameProvider);
    _gainLoggedForRoll = null;
    _selectedKeep = 0;
    _rollSettled = true;
    _previewMoveRevealed = true;
    _previewFrameShown = true;

    final record = notifier.gameRecord;
    final l10n = AppLocalizations.of(context);
    final entries = <_LogEntry>[];
    if (record != null) {
      replayGame(
        record.setup,
        record.seed,
        notifier.replayAppliedActions,
        onGameAction: (previous, next, action) {
          entries.addAll(
            _logEntriesForStep(
              previous,
              next,
              l10n: l10n,
              at: DateTime.now(),
              includeBust: true,
              includeGain: true,
            ),
          );
        },
      );
    }
    setState(() {
      _log
        ..clear()
        ..addAll(entries);
    });
    _logRevision.value++;
    _lockControlsBriefly();
    _scheduleReplayStep();
  }

  /// Referme la popup du rejeu, si elle est encore là : le spectateur n'a
  /// aucun bouton pour le faire, c'est le passage à l'étape suivante qui la
  /// ferme. Il a pu la fermer avant (retour, tap à côté) : son contexte n'est
  /// alors plus monté, et il n'y a rien à faire.
  void _closeReplayPopup() {
    final popupContext = _replayPopupContext;
    _replayPopupContext = null;
    if (popupContext != null && popupContext.mounted) {
      Navigator.of(popupContext).pop();
    }
  }

  @override
  void dispose() {
    widget.tutorial?.removeListener(_onTutorialChanged);
    WidgetsBinding.instance.removeObserver(this);
    _shakeDetector.stop();
    _controlLockTimer?.cancel();
    _pendingTimer?.cancel();
    _bustRevealTimer?.cancel();
    _rollSettleTimer?.cancel();
    _rollButtonTimer?.cancel();
    _previewMoveTimer?.cancel();
    _previewFrameTimer?.cancel();
    for (final timer in _bubbleTimers.values) {
      timer.cancel();
    }
    _logRevision.dispose();
    _logScrollController.dispose();
    super.dispose();
  }

  /// Ajoute une entrée au journal (le plus récent apparaît en premier, voir
  /// [_buildGameLog] — pas d'auto-scroll nécessaire, une nouvelle entrée
  /// apparaît directement en haut, déjà visible).
  void _appendLog(_LogEntry entry) {
    setState(() => _log.add(entry));
    _logRevision.value++;
  }

  /// Rend les commandes inertes pendant [_controlLockAfterTransition], à
  /// appeler à chaque transition de l'écran de jeu : changement d'état du
  /// moteur, retour d'un écran de passation, révélation d'un craque. Les
  /// boutons restent affichés (la ligne de contrôle ne bouge pas), ils ne
  /// répondent simplement pas — voir [_guarded].
  void _lockControlsBriefly() {
    _controlLockTimer?.cancel();
    if (!_controlsLocked) {
      setState(() => _controlsLocked = true);
    }
    _controlLockTimer = Timer(_controlLockAfterTransition, () {
      if (!mounted) return;
      setState(() => _controlsLocked = false);
    });
  }

  /// [action], sauf pendant la fenêtre d'inertie qui suit une transition :
  /// null la désactive, ce qui la rend aussi visiblement inopérante plutôt
  /// que d'avaler le tap en silence.
  VoidCallback? _guarded(VoidCallback action) => _controlsLocked ? null : action;

  /// Reconstruit tout l'historique du journal en rejouant le journal
  /// d'actions déjà persisté par [GameNotifier] (même source que le `.run` —
  /// rien n'est dupliqué), au montage de l'écran : couvre aussi bien une
  /// partie qui vient de démarrer (un seul `startTurn` à rejouer) qu'une
  /// partie reprise (tout son historique). Sans effet si la partie n'est pas
  /// persistée (`debugLoadState` en test, ou mode rejeu — ce dernier peuple
  /// son propre journal en direct au fil de la lecture, voir `ref.listen`).
  void _seedLogFromHistory() {
    final notifier = ref.read(gameProvider.notifier);
    final seed = notifier.seed;
    final originalSetup = notifier.originalSetup;
    final actions = notifier.actions;
    if (seed == null || originalSetup == null || actions.isEmpty) return;

    final l10n = AppLocalizations.of(context);
    final entries = <_LogEntry>[];
    replayGame(
      originalSetup,
      seed,
      actions,
      onGameAction: (previous, next, action) {
        entries.addAll(
          _logEntriesForStep(
            previous,
            next,
            l10n: l10n,
            at: action.at,
            includeBust: true,
            includeGain: true,
          ),
        );
      },
    );
    if (entries.isEmpty) return;
    setState(() => _log.addAll(entries));
    _logRevision.value++;
  }

  /// Le journal d'une partie ne garde pas les émotions : à l'ouverture de
  /// l'écran (retour dans une partie en ligne), celles déjà reçues reprennent
  /// leur place dans l'Historique, à leur heure — sans bulle, elles sont passées.
  void _seedEmotesIntoLog() {
    final events = ref.read(onlineEmotesProvider);
    if (events.isEmpty) return;
    _lastEmoteId = events.last.id;
    final entries = [for (final event in events) ?_emoteLogEntry(event)];
    if (entries.isEmpty) return;
    setState(() {
      for (final entry in entries) {
        // Insertion à son heure, après les entrées du même instant : l'ordre
        // d'arrivée est gardé.
        var at = _log.length;
        while (at > 0 && _log[at - 1].timestamp.isAfter(entry.timestamp)) {
          at--;
        }
        _log.insert(at, entry);
      }
    });
    _logRevision.value++;
  }

  /// L'index de joueur de l'émotion [event] (son siège passé par l'ordre de
  /// jeu), ou null si ce siège n'est pas dans la partie à l'écran.
  int? _emotePlayerIndex(EmoteEvent event) {
    final link = ref.read(gameProvider.notifier).onlineLink;
    final index = link?.playOrder.indexOf(event.seat) ?? -1;
    final engine = ref.read(gameProvider);
    if (index < 0 || engine == null || index >= engine.players.length) return null;
    return index;
  }

  _LogEntry? _emoteLogEntry(EmoteEvent event) {
    final index = _emotePlayerIndex(event);
    if (index == null) return null;
    final l10n = AppLocalizations.of(context);
    return _LogEntry(event.at, ref.read(gameProvider)!.players[index].name, emoteText(l10n, event.emote, event.phrase));
  }

  /// Une émotion vient d'arriver : sa bulle sur la ligne du joueur, le temps
  /// de [GameScreen.bubbleDuration], et une ligne dans l'Historique.
  void _showEmote(EmoteEvent event) {
    final index = _emotePlayerIndex(event);
    if (index == null) return;
    final l10n = AppLocalizations.of(context);
    _bubbleTimers[index]?.cancel();
    setState(() => _bubbles[index] = emoteText(l10n, event.emote, event.phrase));
    _bubbleTimers[index] = Timer(GameScreen.bubbleDuration, () {
      if (!mounted) return;
      setState(() => _bubbles.remove(index));
      _bubbleTimers.remove(index);
    });
    final entry = _emoteLogEntry(event);
    if (entry != null) _appendLog(entry);
  }

  /// L'historique de la partie, en panneau déroulé depuis la barre du bas (voir
  /// [_historyBar]) : le journal, tenu à jour tant qu'il est ouvert.
  void _openHistory(AvatarSet avatars) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.6,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ValueListenableBuilder<int>(
            valueListenable: _logRevision,
            builder: (_, _, _) => _buildGameLog(avatars),
          ),
        ),
      ),
    );
  }

  /// Un dé du lancer [roll] vient de s'immobiliser : quand ils le sont tous, le bouton
  /// « Lancer » se réactive après [_rollButtonDelay].
  void _onDieStopped(RollAnalysis roll) {
    if (!mounted || ref.read(gameProvider)?.activeTurn?.pendingRoll != roll) return;
    if (++_diceStopped < roll.faces.length) return;
    _rollButtonTimer?.cancel();
    _rollButtonTimer = Timer(_rollButtonDelay, () {
      if (mounted) setState(() => _rollButtonReady = true);
    });
  }

  /// Programme, pour un [pendingRoll] fraîchement apparu (null = décision
  /// déjà appliquée, rien à programmer), la révélation du score dans les
  /// libellés une fois les dés immobilisés, puis — encore un peu plus tard —
  /// le fondu des dés retenus par défaut vers la zone "Main courante" (voir
  /// [_rollSettled]/[_previewMoveRevealed]). Appelé uniquement quand le
  /// lancer en attente change réellement (voir `ref.listen`).
  void _scheduleRollSettleAndPreviewMove(RollAnalysis? pendingRoll) {
    _rollSettleTimer?.cancel();
    _previewMoveTimer?.cancel();
    _previewFrameTimer?.cancel();
    _rollButtonTimer?.cancel();
    _diceStopped = 0;
    if (pendingRoll == null) {
      _rollButtonReady = true;
      _rollSettled = true;
      _previewMoveRevealed = true;
      _previewFrameShown = true;
      return;
    }
    _rollSettled = false;
    _rollButtonReady = false;
    _previewMoveRevealed = false;
    _previewFrameShown = false;
    // Garde-fou : si les dés ne signalaient jamais leur arrêt (non affichés), le bouton ne
    // restera pas inerte pour autant.
    _rollButtonTimer = Timer(DieWidget.maxRollDuration * 2 + _rollButtonDelay, () {
      if (mounted) setState(() => _rollButtonReady = true);
    });
    _rollSettleTimer = Timer(DieWidget.maxRollDuration, () {
      if (!mounted) return;
      setState(() => _rollSettled = true);
      _maybeLogGainEarly(pendingRoll);
      _previewMoveTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        // Le lancer a peut-être déjà été décidé (ou remplacé) entre-temps :
        // rien à révéler dans ce cas, la zone "Piste" ne l'affiche plus.
        if (ref.read(gameProvider)?.activeTurn?.pendingRoll != pendingRoll) {
          return;
        }
        setState(() => _previewMoveRevealed = true);
        _previewFrameTimer = Timer(_previewFadeDuration, () {
          if (!mounted) return;
          if (ref.read(gameProvider)?.activeTurn?.pendingRoll != pendingRoll) {
            return;
          }
          setState(() => _previewFrameShown = true);
        });
      });
    });
  }

  /// Ajoute le résumé du lancer au journal dès que les dés sont immobilisés,
  /// mais seulement quand le joueur n'a AUCUNE décision à prendre dessus :
  /// aucun choix de 5 à garder, et s'arrêter est de toute façon illégal, donc
  /// relancer est le seul geste possible. Le résumé est alors entièrement
  /// déterminé au moment où le résultat s'affiche : attendre le clic (ou le
  /// délai du mode auto) ne ferait que le retarder sans rien apprendre de
  /// plus. Dans le cas contraire, il reste ajouté au moment de l'action, une
  /// fois le choix tranché (voir [_logEntriesForStep]).
  void _maybeLogGainEarly(RollAnalysis pendingRoll) {
    final engine = ref.read(gameProvider);
    final turn = engine?.activeTurn;
    // Le lancer a pu être décidé (ou remplacé) pendant l'animation : son
    // résumé passe alors par le chemin normal, avec l'état réellement obtenu.
    if (engine == null || turn == null || turn.busted) return;
    if (!identical(turn.pendingRoll, pendingRoll)) return;

    final currentTotal = engine.currentPlayer.totalScore;
    if (_hasRealChoice(turn, pendingRoll, currentTotal: currentTotal)) return;
    final afterKeep = applyKeepDecision(turn, declineFivesCount: forcedDeclineFivesCount(turn, pendingRoll, currentTotal: currentTotal));
    final attempt = tryBank(
      afterKeep,
      minimumRequired: engine.minimumForCurrentPlayer,
      currentTotal: currentTotal,
      isFinalRound: engine.isInFinalRound,
    );
    if (attempt.success) return; // s'arrêter reste un choix ouvert

    _gainLoggedForRoll = pendingRoll;
    _appendLog(
      _LogEntry(
        DateTime.now(),
        engine.currentPlayer.name,
        _describeRollGain(
          AppLocalizations.of(context),
          pendingRoll,
          bankedScoreBefore: turn.bankedScore,
          afterKeep: afterKeep,
        ),
      ),
    );
  }

  /// Programme la révélation du message "Craqué !" une fois l'animation de
  /// lancer des dés terminée pour ce lancer précis. Cas particulier : un
  /// craque par dépassement de 10000 (déclenché dans [GameEngine.applyKeep]
  /// après une décision de garde déjà appliquée) n'a plus de lancer en
  /// attente à animer — rien à cacher, la révélation est immédiate.
  void _scheduleBustRevealIfNeeded(GameEngine? engine) {
    final turn = engine?.activeTurn;
    if (turn == null || !turn.busted) return;

    // Clé d'identité du craque en cours : le lancer en attente s'il y en a
    // un, sinon l'état de tour lui-même (craque par dépassement de 10000,
    // déclenché dans [GameEngine.applyKeep] après une décision de garde déjà
    // appliquée — pas de lancer à animer, donc rien à cacher).
    final key = turn.pendingRoll ?? turn;
    if (_bustKeyBeingRevealed == key) return;
    _bustKeyBeingRevealed = key;
    _bustRevealed = false;
    _bustRevealTimer?.cancel();

    if (turn.pendingRoll == null) {
      SoundEffects.instance.playBust();
      _logBust(engine!, turn);
      setState(() => _bustRevealed = true);
      _lockControlsBriefly();
      _showBustDialog(engine, turn);
      return;
    }

    _bustRevealTimer = Timer(GameScreen.bustRevealDelay, () {
      if (!mounted) return;
      SoundEffects.instance.playBust();
      _logBust(engine!, turn);
      setState(() => _bustRevealed = true);
      _lockControlsBriefly();
      _showBustDialog(engine, turn);
    });
  }

  /// Popup dédiée annonçant le craque au joueur humain, avec pour seule
  /// action de reconnaître et passer la main (voir [GameEngine.endBustedTurn]).
  /// Sans effet pour un tour IA (déjà géré tout seul par
  /// [GameNotifier.playAiTurnStep], sans attendre de clic) : [_buildBustedView]
  /// garde alors l'ancien bouton en ligne, purement informatif.
  ///
  /// En mode rejeu, la même popup s'affiche sans bouton : c'est le passage du
  /// rejeu à l'étape suivante qui la referme (voir [_closeReplayPopup]), et le
  /// spectateur peut aussi la refermer lui-même (retour, tap à côté).
  void _showBustDialog(GameEngine engine, TurnState turn) {
    if (!mounted || _coveredByReplay) return;
    if (ref.read(gameProvider.notifier).isObservedTurn(engine.currentPlayerIndex)) {
      return;
    }
    // Le craque a pu être acquitté avant que la popup ne s'ouvre : le rejeu
    // enchaîne ses étapes sans attendre, alors que la révélation attend la fin
    // de l'animation du lancer. La popup arriverait après coup, sans rien
    // pour la refermer.
    if (widget.replayMode && !identical(ref.read(gameProvider), engine)) return;
    final l10n = AppLocalizations.of(context);
    final rightHanded = ref.read(currentSeatRightHandedProvider);
    final explanation = _bustReasonExplanation(l10n, turn.bustReason);
    final bustDice = [
      for (final batch in _keptDiceByRoll(turn.keptDiceThisTurn)) _PopupDiceGroup.kept(batch),
      if (turn.pendingRoll case final rolled?)
        _PopupDiceGroup(values: rolled.faces, states: classifyDiceForDisplay(rolled, 0)),
    ];
    showDialog<void>(
      context: context,
      barrierDismissible: widget.replayMode,
      // `barrierDismissible: false` n'arrête que le tap à côté, pas le bouton
      // retour d'Android, qui dépile la route de la popup. Or celle-ci porte
      // la seule action capable de passer la main : la refermer laissait la
      // partie injouable (même raison dans [_showInheritedHandDialog]). En
      // rejeu elle ne porte aucune action : la refermer ne coûte rien.
      builder: (dialogContext) => _trackReplayPopup(
        dialogContext,
        PopScope(
          canPop: widget.replayMode,
          child: AlertDialog(
            title: Text(l10n.bustedTitle, textAlign: TextAlign.center),
            // L'icône de validation est dans le contenu et non dans `actions`,
            // qui l'aurait alignée à droite : toute la popup est centrée (même
            // disposition que [_showInheritedHandDialog]).
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Ce que le craque emporte, d'un seul tenant : la main
                // patiemment constituée, liseré par lancer, prolongée des dés
                // qui viennent de tout annuler. Les deux zones de l'écran sont
                // cachées par la popup au moment où le joueur voudrait
                // justement les regarder.
                if (bustDice.isNotEmpty) ...[
                  _PopupDiceRow(
                    groups: bustDice,
                    colorMode: ref.read(settingsProvider).diceColorMode,
                  ),
                  const SizedBox(height: 10),
                  _bustScoreLine(bustedHandScore(turn), engine.currentPlayer),
                ],
                // Mêmes icônes de consultation, à la même place, que la popup
                // de reprise de main. En rejeu, rien à consulter : la popup se
                // referme d'elle-même, et fermerait l'écran consulté à sa place.
                if (!widget.replayMode) ...[
                  const SizedBox(height: 4),
                  _popupConsultRow(dialogContext, engine, rightHanded: rightHanded),
                ],
                if (explanation != null) ...[
                  if (bustDice.isNotEmpty) const SizedBox(height: 12),
                  Text(explanation, textAlign: TextAlign.center),
                ],
                // Rien à valider pour le spectateur d'un rejeu : la popup se
                // referme d'elle-même.
                if (!widget.replayMode) ...[
                  const SizedBox(height: 14),
                  // Bouton minuteur : sa bordure se remplit pendant la durée réglée (options
                  // avancées), puis la popup se ferme toute seule, comme une validation. Pas
                  // de minuteur dans une leçon : la bulle du tutoriel attend le joueur.
                  _TimerRing(
                    duration: widget.tutorial == null
                        ? Duration(seconds: debugBustPopupTimerSeconds ?? ref.read(settingsProvider).bustPopupTimerSeconds)
                        : Duration.zero,
                    color: Theme.of(dialogContext).colorScheme.primary,
                    trackColor: Theme.of(dialogContext).colorScheme.outlineVariant,
                    onElapsed: () {
                      if (!dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop();
                      ref.read(gameProvider.notifier).endBustedTurn();
                    },
                    child: _popupDecisionIcon(
                      dialogContext,
                      key: widget.tutorial?.keyFor(TutorialTarget.bustOk),
                      icon: Icons.check,
                      onPressed: () {
                        if (_controlsLocked) return;
                        Navigator.of(dialogContext).pop();
                        ref.read(gameProvider.notifier).endBustedTurn();
                      },
                      background: Theme.of(dialogContext).colorScheme.primary,
                      foreground: Theme.of(dialogContext).colorScheme.onPrimary,
                      tooltip: l10n.bustContinueButton,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Retient le contexte de la popup ouverte en mode rejeu, pour que
  /// [_closeReplayPopup] puisse la refermer. Sans effet hors rejeu, où la
  /// popup se referme par ses propres boutons.
  Widget _trackReplayPopup(BuildContext dialogContext, Widget popup) {
    if (widget.replayMode) _replayPopupContext = dialogContext;
    // Dans une leçon, les bulles du tutoriel se posent aussi sur la fenêtre.
    if (widget.tutorial case final guide?) return TutorialDialogLayer(guide: guide, child: popup);
    return popup;
  }

  /// Ligne de bilan de la popup de craque : ce que la main valait (voir
  /// [bustedHandScore]), puis ce que le craque fait à la grille du joueur.
  ///
  /// Les deux issues possibles s'y lisent telles qu'elles apparaîtront dans la
  /// grille, plutôt qu'énoncées :
  /// - ligne encore vierge, le craque n'y pose qu'un tiret : le score suivi de
  ///   ce même tiret, "1106 : 900 –" ;
  /// - ligne déjà tiretée, le craque la barre : le score barré, ce qu'il en
  ///   coûte, et où le joueur retombe — "1106 : 1500, -600 => 900".
  ///
  /// La chute est projetée avec le [Player.applyBust] que
  /// [GameEngine.endBustedTurn] appliquera au clic, plutôt qu'avec une règle
  /// recopiée ici qui pourrait s'en écarter. Une ligne à 0 ne reçoit rien : ni
  /// tiret ni barre, le score est alors seul.
  Widget _bustScoreLine(int lost, Player player) {
    final before = player.totalScore;
    final after = player.applyBust().totalScore;
    final barred = before > 0 && player.hasTiret;
    final marked = before > 0 && !player.hasTiret;

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.error,
        ),
        children: [
          TextSpan(text: '$lost : '),
          TextSpan(
            text: '$before',
            style: barred
                ? const TextStyle(decoration: TextDecoration.lineThrough, decorationThickness: 2)
                : null,
          ),
          if (marked)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.remove, size: 14, color: TableColors.of(context).warning),
              ),
            ),
          if (barred) TextSpan(text: ', -${before - after} => $after'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Journalise un craque : le titre "Craqué !" toujours, suivi du détail
  /// "dépasserait 10000" quand c'est la cause précise (voir [BustReason]) —
  /// remplace l'ancien bandeau orange au-dessus des boutons (voir
  /// [_buildBustedView]), dont la présence changeait la forme de l'écran
  /// selon la raison du craque.
  void _logBust(GameEngine engine, TurnState turn) {
    for (final entry in _bustLogEntries(
      engine,
      turn,
      l10n: AppLocalizations.of(context),
      at: DateTime.now(),
    )) {
      _appendLog(entry);
    }
  }

  /// Programme [action] pour s'exécuter seule après [delay] (réglable dans
  /// les préférences ; 0 = quasi immédiat), sauf si l'utilisateur clique
  /// entre-temps n'importe où sur l'écran (voir [_skipPendingAction]),
  /// auquel cas elle s'exécute immédiatement.
  void _scheduleAutoAction(VoidCallback action, Duration delay) {
    _pendingTimer?.cancel();
    _pendingAction = action;
    _pendingTimer = Timer(delay, () {
      if (!mounted) return;
      _pendingAction = null;
      action();
    });
  }

  void _cancelAutoAction() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pendingAction = null;
  }

  /// Exécute immédiatement l'action automatique en attente, si il y en a
  /// une : appelé quand l'utilisateur clique sur l'écran pour sauter le
  /// délai de temporisation.
  void _skipPendingAction() {
    final action = _pendingAction;
    if (action == null) return;
    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pendingAction = null;
    action();
  }

  /// Programme (ou annule) l'auto-validation d'[action] selon le mode auto
  /// du joueur [playerIndex] et le délai [delay] réglé dans les préférences :
  /// un bouton explicite reste toujours affiché et cliquable (voir les
  /// méthodes `_build*View`), mais ne se déclenche seul que si les deux
  /// conditions sont réunies (délai > 0 requis, sinon "désactivé").
  void _scheduleIfAuto(int playerIndex, VoidCallback action, Duration delay) {
    if (_isAutoSeat(playerIndex) && delay > Duration.zero) {
      _scheduleAutoAction(action, delay);
    } else {
      _cancelAutoAction();
    }
  }

  /// Le mode auto du siège [index] : celui de la fiche du joueur quand le siège
  /// y est rattaché — lu à chaque action, pour que le réglage « AutoRoll » change en
  /// pleine partie (voir [PlayerProfile.autoRoll]) —, sinon celui de la config de la
  /// partie (un bot, une partie d'avant les fiches, une leçon du tutoriel).
  bool _isAutoSeat(int index) {
    final notifier = ref.read(gameProvider.notifier);
    final id = notifier.orderedSetup?.playerIdAt(index);
    if (id != null) {
      for (final player in ref.read(playersProvider).value ?? const <PlayerProfile>[]) {
        if (player.id == id) return player.autoRoll;
      }
    }
    return notifier.isAutoPlayer(index);
  }

  void _scheduleAiIfNeeded() {
    final engine = ref.read(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    if (engine == null || engine.gameOver) return;
    // Le bot d'une leçon ne joue que quand elle le prévoit.
    if (widget.tutorial case final guide? when !guide.botMayPlay(engine)) return;
    if (!notifier.isAiPlayer(engine.currentPlayerIndex)) return;
    var delay = ref.read(settingsProvider).aiMessageDelay;
    // « Craqué ! » n'apparaît qu'une fois les dés immobilisés (voir
    // [_scheduleBustRevealIfNeeded]) : la temporisation ne démarre qu'à ce
    // moment-là, pour que le craque reste lisible aussi longtemps que les
    // autres messages de l'IA.
    final turn = engine.activeTurn;
    if (turn != null && turn.busted && turn.pendingRoll != null) {
      delay += GameScreen.bustRevealDelay;
    }
    // Un bot joue toujours seul, quel que soit le mode auto de la partie : sa
    // ligne de contrôle n'a plus de bouton à presser (voir [_buildAiTurnView]).
    _scheduleAutoAction(() => ref.read(gameProvider.notifier).playAiTurnStep(), delay);
  }

  /// Programme l'auto-validation du tour d'un joueur humain (en mode auto)
  /// quand il n'y a aucune décision réelle à prendre : pas de choix possible
  /// sur les 5 à garder (on garde tout d'office), ou score insuffisant/50
  /// interdit/dés chauds obligeant de toute façon à relancer. Un bouton
  /// explicite est affiché dans tous les cas par les méthodes `_build*View`.
  void _scheduleAutoAdvanceIfNeeded() {
    final engine = ref.read(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    if (engine == null || engine.gameOver) return;
    if (notifier.isObservedTurn(engine.currentPlayerIndex)) {
      return; // géré par _scheduleAiIfNeeded (bot), ou par le serveur (en ligne)
    }
    final turn = engine.activeTurn;
    if (turn == null || turn.busted) {
      _cancelAutoAction();
      return;
    }

    if (turn.pendingRoll != null) {
      final analysis = turn.pendingRoll!;
      final winningDecline = winningDeclineFivesCount(turn, analysis, currentTotal: engine.currentPlayer.totalScore);
      if (winningDecline != null) {
        // Atteindre exactement 10000 est automatique, quel que soit le mode
        // auto du joueur : ce n'est pas une facilité d'auto-jeu, c'est la
        // seule prise sensée (voir winningDeclineFivesCount). On programme
        // donc l'action sans passer par _scheduleIfAuto (qui ne la
        // déclencherait que pour un joueur en mode auto). Le délai ne doit
        // jamais être plus court que l'animation des dés en cours
        // (`autoActionDelay` peut être réglé à 0) : sinon le tour banquerait
        // avant même que les dés soient immobilisés à l'écran.
        final autoActionDelay = ref.read(settingsProvider).autoActionDelay;
        final delay = autoActionDelay < DieWidget.maxRollDuration ? DieWidget.maxRollDuration : autoActionDelay;
        _scheduleAutoAction(() {
          if (ref.read(gameProvider)?.activeTurn?.pendingRoll != analysis) return;
          ref.read(gameProvider.notifier).stopTurn(declineFivesCount: winningDecline);
        }, delay);
        return;
      }
      if (_hasRealChoice(turn, analysis, currentTotal: engine.currentPlayer.totalScore)) {
        _cancelAutoAction();
        return;
      }
      _scheduleIfAuto(engine.currentPlayerIndex, () {
        if (ref.read(gameProvider)?.activeTurn?.pendingRoll != analysis) return;
        ref.read(gameProvider.notifier).applyKeep(
              declineFivesCount: forcedDeclineFivesCount(turn, analysis, currentTotal: engine.currentPlayer.totalScore),
            );
      }, ref.read(settingsProvider).autoActionDelay);
      return;
    }

    final attempt = tryBank(
      turn,
      minimumRequired: engine.minimumForCurrentPlayer,
      currentTotal: engine.currentPlayer.totalScore,
      isFinalRound: engine.isInFinalRound,
    );
    if (attempt.success) {
      // Pile sur 10000 (garde déjà appliquée, bank restant à faire — reprise
      // d'une partie à cet instant précis, ou écho en ligne reçu entre les
      // deux) : automatique là aussi, jamais une question d'arrêt volontaire.
      if (engine.currentPlayer.totalScore + turn.bankedScore == winningScore) {
        _scheduleAutoAction(() {
          final currentTurn = ref.read(gameProvider)?.activeTurn;
          if (currentTurn != turn) return;
          ref.read(gameProvider.notifier).bank();
        }, ref.read(settingsProvider).autoActionDelay);
        return;
      }
      _cancelAutoAction();
      return;
    }
    _scheduleIfAuto(engine.currentPlayerIndex, () {
      final currentTurn = ref.read(gameProvider)?.activeTurn;
      if (currentTurn != turn) return;
      ref.read(gameProvider.notifier).roll();
    }, ref.read(settingsProvider).autoActionDelay);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(settingsProvider.select((s) => s.shakeToRollEnabled), (previous, enabled) {
      if (widget.replayMode) return;
      if (enabled) {
        _shakeDetector.start();
      } else {
        _shakeDetector.stop();
      }
    });
    if (widget.replayMode) {
      ref.listen<bool>(replayPausedProvider, (previous, paused) {
        if (paused) {
          _pendingTimer?.cancel();
        } else {
          _scheduleReplayStep();
        }
      });
    }
    // Le réglage « AutoRoll » d'une fiche change en cours de partie (depuis les
    // réglages) : l'action en attente s'arme ou se désarme aussitôt.
    ref.listen<AsyncValue<List<PlayerProfile>>>(playersProvider, (previous, next) {
      if (widget.replayMode || _coveredByReplay || _seeking) return;
      final before = previous?.value, after = next.value;
      if (before == null || after == null) return;
      final changed = after.any((p) => before.any((q) => q.id == p.id && q.autoRoll != p.autoRoll));
      if (changed) _scheduleAutoAdvanceIfNeeded();
    });
    // L'autre joueur en ligne change sa sélection de 5 : mon écran la suit.
    ref.listen<OnlineKeepSelection?>(onlineKeepSelectionProvider, (previous, next) {
      final engine = ref.read(gameProvider);
      final keep = engine == null ? null : _remoteSelectedKeep(engine);
      if (keep != null && keep != _selectedKeep) setState(() => _selectedKeep = keep);
    });
    // Un joueur en ligne est parti, un bot du serveur le remplace : l'historique
    // le dit (son icône apparaît sur sa ligne, voir [_botIndices]).
    ref.listen<List<SeatInfo>>(onlineSessionProvider.select((s) => s.seats), (previous, next) {
      if (!ref.read(gameProvider.notifier).isOnline || widget.replayMode) return;
      for (var i = 0; i < next.length; i++) {
        final was = previous != null && i < previous.length && previous[i].bot;
        if (next[i].bot && !was) {
          _appendLog(_LogEntry(DateTime.now(), next[i].name, AppLocalizations.of(context).logPlayerReplacedByBot));
        }
      }
    });
    // La partie que je regardais s'est arrêtée, tous ses joueurs partis : retour à
    // l'accueil, avec un mot pour le dire (la session, elle, est déjà fermée).
    ref.listen(onlineNoticeProvider, (previous, next) {
      if (widget.replayMode || next == null || next.serial == previous?.serial) return;
      if (next.notice != OnlineNotice.spectatedGameClosed) return;
      final messenger = ScaffoldMessenger.of(context);
      final text = AppLocalizations.of(context).onlineSpectatedGameClosedNotice;
      popToHome(context);
      messenger.showSnackBar(SnackBar(content: Text(text)));
    });
    // Une émotion d'un joueur en ligne (moi compris, une fois relayée) : sa
    // bulle, et sa ligne d'Historique.
    ref.listen<List<EmoteEvent>>(onlineEmotesProvider, (previous, next) {
      for (final event in next) {
        if (event.id <= _lastEmoteId) continue;
        _lastEmoteId = event.id;
        _showEmote(event);
      }
    });
    ref.listen<GameEngine?>(gameProvider, (previous, next) {
      if (next == null || _coveredByReplay || _seeking) return;
      // Toute transition du moteur redessine la ligne de contrôle : on la
      // rend inerte le temps qu'un tap en cours de route retombe.
      _lockControlsBriefly();
      if (next.gameOver) {
        // Une popup de rejeu ne doit pas survivre à la dernière étape : elle
        // resterait par-dessus l'écran de fin.
        _closeReplayPopup();
        SoundEffects.instance.playVictory();
        // Lu ICI, une fois, et non dans le `builder` : celui-ci se rejoue à
        // chaque reconstruction de la route, et un rejeu lancé depuis l'écran de
        // fin vide entre-temps les champs de la partie (voir
        // `GameNotifier.startGameReplay`) — l'écran resté dessous aurait alors
        // changé de journal.
        final record = ref.read(gameProvider.notifier).gameRecord;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => GameOverScreen(
              players: next.players,
              winnerIndex: next.winnerIndex!,
              // Sans lui, ni courbe, ni statistiques, ni rejeu : le journal de
              // la partie (jouée, reprise ou rejouée) vient du notifier.
              record: record,
            ),
          ),
        );
        return;
      }
      if (!widget.replayMode &&
          previous != null &&
          next.currentPlayerIndex != previous.currentPlayerIndex &&
          ref
              .read(gameProvider.notifier)
              .shouldShowPassDevice(next.currentPlayerIndex)) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) =>
                    PassDeviceScreen(
                      nextPlayerName: displayNameOf(
                        ref.read(displayNamesProvider),
                        next.currentPlayer.name,
                      ),
                    ),
              ),
            )
            .then((_) {
              // L'écran de passation vient de se dépiler : la ligne de
              // contrôle réapparaît sous le doigt du joueur suivant.
              _lockControlsBriefly();
              _scheduleAiIfNeeded();
              _maybeShowInheritedHandDialog();
            });
      }
      // Le résumé de ce lancer a-t-il déjà été ajouté au journal dès
      // l'immobilisation des dés (voir _maybeLogGainEarly) ? Comparaison
      // d'identité : deux lancers successifs peuvent très bien tomber sur les
      // mêmes faces sans être le même lancer.
      final gainAlreadyLogged =
          _gainLoggedForRoll != null &&
          identical(previous?.activeTurn?.pendingRoll, _gainLoggedForRoll);
      for (final entry in _logEntriesForStep(
        previous,
        next,
        l10n: AppLocalizations.of(context),
        at: DateTime.now(),
        includeBust: false,
        includeGain: !gainAlreadyLogged,
      )) {
        _appendLog(entry);
      }
      if (gainAlreadyLogged) _gainLoggedForRoll = null;
      final newPendingRoll = next.activeTurn?.pendingRoll;
      final previousRoll = previous?.activeTurn?.pendingRoll;
      final nextTurn = next.activeTurn;
      final previousTurn = previous?.activeTurn;
      // La suite du MÊME tour, garde appliquée : ni un craque (le tour suivant
      // repart de zéro), ni un saut dans le rejeu ou un instantané en ligne.
      if (previousTurn != null &&
          previousRoll != null &&
          !previousTurn.busted &&
          newPendingRoll == null &&
          nextTurn != null &&
          !nextTurn.busted &&
          nextTurn.hasRolledThisTurn &&
          next.currentPlayerIndex == previous!.currentPlayerIndex &&
          nextTurn.keptDiceThisTurn.length >= previousTurn.keptDiceThisTurn.length) {
        _leftover = _leftoverAfterKeep(previousTurn, previousRoll, nextTurn);
      }
      if (previous?.activeTurn?.pendingRoll != newPendingRoll) {
        if (newPendingRoll != null) {
          SoundEffects.instance.playDiceRoll(newPendingRoll.faces.length);
          _rollSalts[_pendingRollIndex(next.activeTurn!.keptDiceThisTurn)] = _saltRandom.nextInt(1 << 30);
        }
        // Par défaut, on tend vers le score optimal (voir _defaultKeepCount) —
        // sauf si l'autre joueur en ligne a déjà fait voir sa sélection.
        _selectedKeep = newPendingRoll != null
            ? _remoteSelectedKeep(next) ??
                _tutorialKeepFor(newPendingRoll) ??
                _defaultKeepCount(
                  next.activeTurn!,
                  newPendingRoll,
                  currentTotal: next.currentPlayer.totalScore,
                )
            : 0;
        _scheduleRollSettleAndPreviewMove(newPendingRoll);
      }
      // En mode rejeu, _scheduleReplayStep s'auto-reprogramme lui-même
      // (voir initState) : pas besoin de le redéclencher ici, et surtout pas
      // la logique de décision IA/auto normale, qui ne s'applique pas.
      if (!widget.replayMode) {
        _scheduleAiIfNeeded();
        _scheduleAutoAdvanceIfNeeded();
      }
      _scheduleBustRevealIfNeeded(next);
    });

    final engine = ref.watch(gameProvider);
    if (engine == null || engine.gameOver) {
      // Partie terminée : l'écran de fin de partie est poussé par le
      // ref.listen ci-dessus, activeTurn est déjà nettoyé côté moteur.
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final notifier = ref.read(gameProvider.notifier);
    // Un tour qui se joue sans moi : un bot, ou un autre joueur en ligne.
    final isAiTurn = notifier.isObservedTurn(engine.currentPlayerIndex);
    final isRemoteTurn = notifier.isRemotePlayer(engine.currentPlayerIndex);
    // L'aperçu de la garde (score de la main, dés qui migrent) suit une
    // sélection : la mienne, ou celle que l'autre joueur en ligne fait en ce
    // moment (voir onlineKeepSelectionProvider). Seul un bot, qui ne sélectionne
    // rien à l'écran, garde l'affichage par défaut.
    final followsSelection = !notifier.isAiPlayer(engine.currentPlayerIndex);

    // Dés hérités d'un tour précédent, en attente du choix du joueur (les
    // garder ou repartir avec une main pleine) : pas encore de vrai
    // TurnState côté moteur. Un TurnState de substitution (jamais commité)
    // permet de réutiliser tel quel tout le reste de cet écran (zones
    // "Piste"/"Main courante", ScoreSheet) au lieu d'un écran séparé — seul
    // le widget de contrôle en bas change (voir plus bas).
    final isInheritedChoice = engine.activeTurn == null;
    if (isInheritedChoice && !isAiTurn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowInheritedHandDialog());
    }
    final turn =
        engine.activeTurn ??
        TurnState(
          diceToRoll: engine.nextTurnDice,
          bankedScore: engine.inheritedScore,
          extendedValues: engine.inheritedExtendedValues,
          keptDiceThisTurn: engine.inheritedKeptDice,
        );
    final l10n = AppLocalizations.of(context);

    // Score "live" : score du tour déjà banqué + aperçu de la sélection de 5
    // en cours si un choix humain est en attente ET que les dés du lancer sont
    // immobilisés puis posés dans la main courante (voir _previewFrameShown,
    // qui suit _rollSettled et _previewMoveRevealed) — pas avant, sinon le
    // score apparaît avant que le joueur ait vu le résultat du lancer.
    final showRollPreview =
        followsSelection && turn.pendingRoll != null && _previewFrameShown;
    final liveScore = showRollPreview
        ? turn.bankedScore + _previewPoints(turn.pendingRoll!, _selectedKeep)
        : turn.bankedScore;
    final minimum = engine.minimumForCurrentPlayer;
    final belowMinimum = liveScore < minimum;
    final scoreColor = belowMinimum
        ? TableColors.of(context).negative
        : (liveScore % 100 == 50 ? TableColors.of(context).warning : TableColors.of(context).positive);
    // Au-delà du minimum, le libellé montre le total qu'aurait le joueur en
    // gardant cette main (son score + la main), même quand s'arrêter n'est pas
    // permis (main pleine) : rouge s'il finit par 50, vert s'il barre un
    // autre joueur et que la main peut être encaissée, blanc sinon.
    final potentialTotal = engine.currentPlayer.totalScore + liveScore;
    // Le radar et les grilles se lisent depuis le joueur de référence : le joueur
    // courant en partie locale, moi en ligne (voir [_referenceIndex]). Quand ce
    // n'est pas son tour, il n'a pas de main : son total potentiel est son score,
    // et rien ne se barre.
    final referenceIndex = _referenceIndex(engine);
    final referenceTurn = referenceIndex == engine.currentPlayerIndex;
    final referencePotential =
        referenceTurn ? potentialTotal : engine.players[referenceIndex].totalScore;
    _gridPotential = referencePotential;
    _gridBankable = referenceTurn && _handBankable(engine, turn, showRollPreview);
    final Color potentialColor;
    if (potentialTotal % 100 == 50) {
      potentialColor = TableColors.of(context).negative;
    } else if (barsAnotherPlayer(engine.players, engine.currentPlayerIndex, potentialTotal) &&
        _handBankable(engine, turn, showRollPreview)) {
      potentialColor = TableColors.of(context).positive;
    } else {
      potentialColor = TableColors.of(context).plain;
    }
    // Aperçu (ChoiceChip) seulement pertinent pour un lancer humain en
    // attente de décision ; sinon (IA, craque, idle) les dés du lancer, s'il
    // y en a un à afficher, sont montrés "tels quels" (rien n'est encore
    // décidé côté joueur).
    final rollZoneSelectedKeep =
        (!turn.busted && followsSelection && turn.pendingRoll != null)
        ? _selectedKeep
        : 0;

    // Dés à faire migrer en fondu de "Piste" vers "Main courante" une fois
    // _previewMoveRevealed : pour un choix humain interactif, suit
    // _selectedKeep EN DIRECT (se recalcule à chaque tap sur les boutons
    // radio, voir _buildHumanControlRow) ; pour l'IA ou un craque (aucune
    // sélection modifiable), reste sur le choix par défaut. Recalculé à
    // chaque build (pur), seule la temporisation de la révélation est un
    // vrai état (voir _scheduleRollSettleAndPreviewMove).
    final pendingAnalysis = turn.pendingRoll;
    var previewIndices = const <int>{};
    List<DieVisualState>? previewStates;
    // Valeurs que la règle d'extension fait monter à 100, telles qu'il faut
    // les AFFICHER. `turn.extendedValues` n'est mis à jour qu'à `applyKeep` :
    // s'en contenter annoncerait l'extension un lancer trop tard, alors que
    // le brelan/carré qui l'ouvre est déjà montré dans la main courante par
    // l'aperçu de migration. On prend donc l'état hypothétique de la garde en
    // cours, dès que cet aperçu est révélé — ce qui règle du même coup la
    // main pleine, qui remet ces valeurs à zéro (une quinte n'annonce donc
    // rien : elle vide la main au lieu de l'étendre).
    var extendedValuesShown = turn.extendedValues;
    if (pendingAnalysis != null) {
      final currentTotal = engine.currentPlayer.totalScore;
      final previewKeep = (!turn.busted && followsSelection)
          ? _selectedKeep
          : _defaultKeepCount(turn, pendingAnalysis, currentTotal: currentTotal);
      previewStates = classifyDiceForDisplay(pendingAnalysis, previewKeep);
      previewIndices = {
        for (var i = 0; i < previewStates.length; i++)
          if (previewStates[i] == DieVisualState.kept ||
              previewStates[i] == DieVisualState.extended)
            i,
      };
      if (_previewMoveRevealed && !turn.busted) {
        // Mêmes bornes que la ligne de contrôle (voir
        // [_buildHumanControlRow]) : une sélection hors bornes ferait échouer
        // applyKeepDecision.
        final minKeep = minKeepableFives(pendingAnalysis);
        final maxKeep = maxKeepableFives(turn, pendingAnalysis, currentTotal: currentTotal);
        final keep = previewKeep.clamp(minKeep, maxKeep < minKeep ? minKeep : maxKeep);
        final declineCount = (pendingAnalysis.declinableFives?.diceCount ?? 0) - keep;
        extendedValuesShown =
            applyKeepDecision(turn, declineFivesCount: declineCount).extendedValues;
      }
    }

    final scaffold = Scaffold(
      appBar: AppTopBar(
        title: widget.tutorial == null
            ? const AppTitle()
            : Text(
                AppLocalizations.of(context).tutorialLessonCounter(
                  widget.tutorial!.number,
                  widget.tutorial!.total,
                  tutorialLessonTitle(AppLocalizations.of(context), widget.tutorial!.lesson.id),
                ),
              ),
        // Une partie en cours a pour sortie la flèche de retour, qui ramène à l'accueil
        // comme le retour système (voir le PopScope en fin de méthode) — après
        // confirmation en ligne (voir [_exitGame]) : elle ne dépile pas la route, que ce
        // PopScope refuse de quitter. Elle est là sur toutes les plateformes : iOS n'a pas de
        // retour système et son glissement depuis le bord est neutralisé par ce PopScope
        // (`ModalRoute.popGestureEnabled` est faux dès que la route refuse de se dépiler) ;
        // Android est en plein écran, sans barre de navigation (voir `applyFullScreen`).
        // En rejeu, la sortie du mode spectateur est le retour standard : la flèche
        // automatique de [AppTopBar]. Le tutoriel n'en a pas : il a son « passer ».
        automaticallyImplyLeading: widget.replayMode,
        leading: (!widget.replayMode && widget.tutorial == null) ? BackButton(onPressed: _exitGame) : null,
        actions: widget.tutorial != null ? const [] : _scoreGridAction(engine.players),
      ),
      // En bas de l'écran : la barre d'historique, qui déroule le journal de
      // la partie, puis en rejeu les commandes du rejeu. Hors du corps de
      // l'écran, que l'`AbsorbPointer` ci-dessous rend inerte en rejeu — elles
      // seules répondent alors au doigt du spectateur.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _historyBar(AvatarSet.resolve(engine.players.map((p) => p.name), ref.watch(avatarLooksProvider))),
              if (widget.replayMode) ReplayControls(onSeek: _seekReplay),
            ],
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: widget.replayMode,
        child: GestureDetector(
          onTap: _skipPendingAction,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              // Le contenu (liste des joueurs + 2 zones bordurées + boutons +
              // émotions) peut dépasser la hauteur disponible sur un petit
              // écran (ou un choix de 5 avec beaucoup de ChoiceChip) : tout
              // défile alors ensemble. Le journal, lui, est hors du corps,
              // replié dans la barre du bas (voir [_historyBar]).
              //
              // La liste des joueurs reste en haut ; dans la hauteur qui reste,
              // la piste, la main courante et la barre d'action sont réparties à
              // écarts égaux, et la barre d'émotions est posée en bas, juste
              // au-dessus de la barre d'historique. Tout défile avec le reste
              // quand il n'y a plus de place.
              child: _FillAvailableHeight(
                // Au moins la hauteur de l'écran : ce qui reste est réparti
                // entre les éléments ci-dessous (`spaceBetween`), sans calcul
                // de hauteur intrinsèque (la piste et la main en sont
                // incapables : elles contiennent des `LayoutBuilder`).
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // En haut : la liste des joueurs.
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (ref.watch(gameProvider.notifier).isOnline) _onlineBanner(),
                        ScoreSheet(
                          players: engine.players,
                          currentPlayerIndex: engine.currentPlayerIndex,
                          referenceIndex: referenceIndex,
                          onTapPlayer: _openPlayerGrid,
                          displayNames: ref.watch(displayNamesProvider),
                          looks: ref.watch(avatarLooksProvider),
                          bubbles: _bubbles,
                          botIndices: _botIndices(engine),
                          // Les écarts des autres joueurs suivent la main en direct,
                          // sélection de 5 comprise ; le rouge attend les dés posés.
                          potentialTotal: referenceTurn ? engine.currentPlayer.totalScore + liveScore : referencePotential,
                          // En ligne, la ligne de celui qui joue suit sa main en direct sur tous
                          // les écrans, le mien compris.
                          currentPotentialTotal: referenceTurn ? null : potentialTotal,
                          handRevealed: referenceTurn && _previewFrameShown && liveScore > 0,
                          // Une main qui ne peut pas s'encaisser telle quelle (reprise à
                          // relancer, main pleine, sous le minimum...) n'atteindra pas une
                          // ligne égale à son total : le radar ne la vise pas.
                          canStop: !referenceTurn || _gridBankable,
                          rowKeys: {if (widget.tutorial case final guide?) 1: guide.keyFor(TutorialTarget.opponentRow)},
                        ),
                        const SizedBox(height: 12),
                        if (engine.isInFinalRound)
                          Padding(
                            key: widget.tutorial?.keyFor(TutorialTarget.finalBanner),
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              l10n.finalRoundBanner,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: TableColors.of(context).warning,
                              ),
                            ),
                          ),
                      ],
                    ),
                    // La piste, la main courante et la barre d'action, à écarts
                    // égaux qui suivent la hauteur de l'écran ; 6 de marge
                    // chacune pour qu'elles ne se touchent jamais.
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: _buildRollZone(
                        turn,
                        rollZoneSelectedKeep,
                        showScore: pendingAnalysis != null && _rollSettled,
                        previewIndices: previewIndices,
                        previewRevealed: _previewMoveRevealed,
                        isAiTurn: isAiTurn,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: _buildHandZone(
                        turn,
                        liveScore: liveScore,
                        minimum: minimum,
                        scoreColor: scoreColor,
                        potentialTotal: potentialTotal,
                        potentialColor: potentialColor,
                        pendingAnalysis: pendingAnalysis,
                        previewIndices: previewIndices,
                        previewStates: previewStates,
                        previewRevealed: _previewMoveRevealed,
                        frameShown: _previewFrameShown,
                        isAiTurn: isAiTurn,
                        extendedValues: extendedValuesShown,
                      ),
                    ),
                    // La barre d'action ne rétrécit jamais ([_StableHeight]) et
                    // réserve toujours la ligne de son message ([_messageLine]) :
                    // sa hauteur ne varie pas d'un état à l'autre, et la piste et
                    // la main, réparties autour d'elle, ne bougent pas.
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: _StableHeight(
                        child: Center(
                          child: turn.busted
                              ? _withMessageLine(
                                  _buildBustedView(turn, isAiTurn: isAiTurn),
                                )
                              : (isRemoteTurn
                                    ? _withMessageLine(_buildRemoteTurnView(engine))
                                    : isAiTurn
                                    ? _withMessageLine(_buildAiTurnView(engine))
                                    : (isInheritedChoice
                                          // Popup dédiée (voir
                                          // _maybeShowInheritedHandDialog, en
                                          // rejeu aussi) : rien à montrer ici en
                                          // attendant — [_StableHeight] garde la
                                          // place de la barre.
                                          ? const SizedBox.shrink()
                                          : _buildHumanControlRow(engine, turn))),
                        ),
                      ),
                    ),
                    // En bas, juste au-dessus de la barre d'historique (voir
                    // [_historyBar]) : en ligne, quand le serveur relaie les
                    // émotions, leurs boutons. Sinon une place vide, pour que
                    // la barre d'action garde un écart sous elle.
                    if (_emotesShown)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: EmoteBar(
                          v2: ref.watch(onlineSessionProvider.select((s) => s.emotes2Enabled)),
                          onSend: (emote, phrase) =>
                              ref.read(onlineSessionProvider.notifier).sendEmote(emote, phrase: phrase),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Le retour système ne dépile pas une partie en cours : il ramène droit à
    // l'accueil. Rien à confirmer ni à sauvegarder au passage — la partie est
    // déjà persistée après chaque transition (voir [GameNotifier]).
    //
    // En rejeu, le retour garde son comportement standard : ce mode
    // spectateur est empilé sur l'écran d'où on l'a lancé, et c'est là qu'il
    // doit ramener, pas à l'accueil.
    final guide = widget.tutorial;
    return PopScope(
      canPop: widget.replayMode,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Le retour système passe le tutoriel : il n'y a pas d'accueil dessous
        // au premier lancement.
        if (guide != null) {
          guide.onExit();
          return;
        }
        _exitGame();
      },
      child: guide == null
          ? scaffold
          : Stack(
              children: [
                scaffold,
                Positioned.fill(
                  child: TutorialOverlay(guide: guide, beat: _tutorialBeat(engine), visible: _rollSettled),
                ),
              ],
            ),
    );
  }

  /// Les joueurs menés par un bot : ceux choisis au départ d'une partie locale,
  /// ou, en ligne, les joueurs repris par un bot du serveur — dont la ligne prend
  /// son icône dès que le serveur annonce les sièges du salon.
  Set<int> _botIndices(GameEngine engine) {
    final notifier = ref.watch(gameProvider.notifier);
    if (!notifier.isOnline) {
      return {for (var i = 0; i < engine.players.length; i++) if (notifier.isAiPlayer(i)) i};
    }
    ref.watch(onlineSessionProvider.select((s) => s.seats));
    return {for (var i = 0; i < engine.players.length; i++) if (notifier.isOnlineBot(i)) i};
  }

  /// Vrai dès qu'une sortie de l'écran est lancée (voir [_exitGame]).
  var _exiting = false;

  /// Quitte l'écran de jeu pour l'accueil. En ligne, c'est quitter le salon :
  /// après confirmation, pour de bon — un bot du serveur reprend ma place (voir
  /// `OnlineSession.leaveGame`). Une partie locale, déjà sauvegardée après
  /// chaque coup, se quitte sans rien demander.
  Future<void> _exitGame() async {
    // Un second appui sur la flèche, pendant que la confirmation est ouverte ou que la
    // sortie s'achève, n'empile pas une deuxième confirmation ni un deuxième départ.
    if (_exiting) return;
    final online = ref.read(gameProvider.notifier).isOnline;
    final over = ref.read(gameProvider)?.gameOver ?? true;
    if (!online || widget.replayMode || over) {
      _exiting = true;
      popToHome(context);
      return;
    }
    // Un spectateur n'a pas de place à garder ni à céder : il s'en va, sans rien demander.
    if (ref.read(onlineSessionProvider).spectating) {
      _exiting = true;
      popToHome(context);
      await ref.read(onlineSessionProvider.notifier).leave();
      return;
    }
    _exiting = true;
    final l10n = AppLocalizations.of(context);
    final session = ref.read(onlineSessionProvider);
    // Trois issues : annuler, mettre en pause (garder sa place et y revenir plus tard),
    // ou quitter pour de bon.
    final choice = await showDialog<_OnlineExit>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.onlineLeaveConfirmTitle),
        content: Text(session.seatBotsEnabled ? l10n.onlineLeaveGameBody : l10n.onlineLeaveConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.cancelButton)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(_OnlineExit.pause),
            child: Text(l10n.onlinePauseButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(_OnlineExit.leave),
            child: Text(l10n.onlineLeaveButton),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) {
      _exiting = false;
      return;
    }
    // L'écran part d'abord : la session vide ensuite la partie qu'il montrait.
    popToHome(context);
    final notifier = ref.read(onlineSessionProvider.notifier);
    // En pause, la place est gardée (le jeton reste) : la partie attend le retour du joueur,
    // qui la retrouve depuis l'accueil ou l'écran des parties en ligne.
    await (choice == _OnlineExit.pause ? notifier.disconnect() : notifier.leaveGame());
  }

  /// Vrai quand l'écran montre les boutons d'émotion : une partie en ligne jouée
  /// (pas un rejeu, ni regardée en spectateur — il voit les bulles sans en
  /// envoyer), sur un serveur qui relaie les émotions.
  bool get _emotesShown =>
      !widget.replayMode &&
      ref.watch(gameProvider.notifier).isOnline &&
      !ref.watch(onlineSessionProvider.select((s) => s.spectating)) &&
      ref.watch(onlineSessionProvider.select((s) => s.emotesEnabled));

  /// L'historique replié, en bas de l'écran : rien qu'une petite encoche
  /// centrée, qui dit qu'il y a là quelque chose à déployer. Un tap, ou un
  /// glissement vers le haut, déroule tout le journal (voir [_openHistory]).
  Widget _historyBar(AvatarSet avatars) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.gameHistoryBar,
      child: GestureDetector(
        key: const ValueKey('history-bar'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _openHistory(avatars),
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < 0) _openHistory(avatars);
        },
        child: SizedBox(
          height: 28,
          width: double.infinity,
          child: Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Le haut d'une partie en ligne : la ligne des spectateurs (voir
  /// [_spectatorLine]), puis le bandeau d'état (voir [_onlineStatusBanner]).
  Widget _onlineBanner() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_spectatorLine(), _onlineStatusBanner()],
    );
  }

  /// Qui regarde la partie : « Vous regardez cette partie. » quand c'est mon cas, et
  /// le compteur « 👁 N » des spectateurs, qui en ouvre la liste. Rien quand
  /// personne ne regarde.
  Widget _spectatorLine() {
    final l10n = AppLocalizations.of(context);
    final spectating = ref.watch(onlineSessionProvider.select((s) => s.spectating));
    final spectators = ref.watch(onlineSessionProvider.select((s) => s.spectators));
    if (!spectating && spectators.isEmpty) return const SizedBox.shrink();
    final muted = TableColors.of(context).muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: spectating
                ? Text(l10n.onlineSpectatingBanner, style: TextStyle(color: muted, fontStyle: FontStyle.italic))
                : const SizedBox.shrink(),
          ),
          if (spectators.isNotEmpty)
            Tooltip(
              message: l10n.onlineSpectatorsCount(spectators.length),
              child: InkWell(
                key: const ValueKey('spectators-count'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showSpectators(spectators),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility, size: 18, color: muted),
                      const SizedBox(width: 4),
                      Text('${spectators.length}', style: TextStyle(color: muted)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// La liste des spectateurs : leur pastille, puis leur pseudo.
  void _showSpectators(List<SpectatorInfo> spectators) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.onlineSpectatorsTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final spectator in spectators)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      PlayerAvatarWidget(
                        name: spectator.name,
                        size: 32,
                        color: switch (avatarColorById(spectator.color)) {
                          final choice? => Color(choice.argb),
                          null => null,
                        },
                        animal: spectator.animal,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(spectator.name, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(dialogContext).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  /// Le bandeau d'état d'une partie en ligne : connexion perdue, ou partie
  /// suspendue parce qu'un joueur manque depuis trop longtemps. Rien quand tout va bien.
  Widget _onlineStatusBanner() {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(onlineSessionProvider);
    final text = online.status != OnlineStatus.online
        ? l10n.onlineReconnecting
        : (online.phase == RoomPhase.suspended ? l10n.onlineSuspended : null);
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
          ),
        ),
      ),
    );
  }

  /// Le menu de la barre du haut (☰) : grille des scores, évolution des
  /// scores, bilan de la partie, règles du jeu et paramètres — trop d'icônes pour les aligner
  /// une à une dans la barre.
  List<Widget> _scoreGridAction(List<Player> players) {
    // En mode rejeu, seul le retour compte (retour standard, voir
    // [AppTopBar]) : pas de menu. Les commandes du rejeu (vitesse comprise)
    // sont en bas de l'écran, sous le journal.
    if (widget.replayMode) return const [];

    final l10n = AppLocalizations.of(context);
    PopupMenuItem<VoidCallback> item(IconData icon, String label, VoidCallback open) => PopupMenuItem(
          value: open,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(label),
          ),
        );
    return [
      PopupMenuButton<VoidCallback>(
        icon: const Icon(Icons.menu),
        onSelected: (open) => open(),
        itemBuilder: (_) => [
          item(Icons.grid_on, l10n.scoreGridLabel, () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => _gridScreen(players)));
          }),
          item(Icons.show_chart, l10n.scoreChartTitle, () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScoreChartScreen()));
          }),
          item(Icons.bar_chart, l10n.gameStatsTitle, () => _openGameStats(context)),
          item(Icons.help_outline, l10n.helpTooltip, () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RulesScreen()));
          }),
          item(Icons.settings, l10n.settingsTooltip, () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          }),
        ],
      ),
    ];
  }

  /// Ouvre le bilan de la partie en cours ([GameStatisticsScreen]) par-dessus
  /// le navigateur de [navigatorContext] : l'écran de jeu, ou une popup qu'on
  /// retrouve au retour. Le bilan est calculé à l'ouverture, sur le journal du
  /// moment.
  Widget _gameStatsButton(BuildContext navigatorContext) {
    return IconButton(
      icon: const Icon(Icons.bar_chart),
      tooltip: AppLocalizations.of(context).gameStatsTitle,
      onPressed: () => _openGameStats(navigatorContext),
    );
  }

  void _openGameStats(BuildContext navigatorContext) {
    final engine = ref.read(gameProvider);
    final record = ref.read(gameProvider.notifier).gameRecord;
    if (engine == null || record == null) return;
    Navigator.of(navigatorContext).push(
      MaterialPageRoute(
        builder: (_) => GameStatisticsScreen(
          players: engine.players,
          winnerIndex: engine.winnerIndex,
          record: record,
        ),
      ),
    );
  }

  /// Ouvre la grille de score complète (le carrousel de tous les adversaires), posée sur la
  /// page du joueur dont on a touché la ligne dans le [ScoreSheet].
  void _openPlayerGrid(Player player) {
    final engine = ref.read(gameProvider);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _gridScreen(engine?.players ?? [player], initialPlayer: player),
      ),
    );
  }

  /// Le joueur depuis lequel le radar et les grilles se lisent : le joueur
  /// courant en partie locale (l'appareil passe de main en main), moi en ligne
  /// — chacun est devant son téléphone, le tour des autres ne change pas ce
  /// qu'il lit —, de nouveau le joueur courant pour un spectateur, qui n'a pas
  /// de siège.
  int _referenceIndex(GameEngine engine) {
    final mine = ref.read(gameProvider.notifier).onlineLink?.myEngineIndex;
    return mine != null && mine >= 0 && mine < engine.players.length ? mine : engine.currentPlayerIndex;
  }

  /// La grille de score de [players], lue depuis [_referenceIndex] et son total
  /// potentiel. Même seul à l'écran, un joueur garde sa couleur
  /// de pastille de la table entière (voir [ScoreGridScreen.roster]).
  ScoreGridScreen _gridScreen(List<Player> players, {Player? initialPlayer}) {
    final engine = ref.read(gameProvider);
    return ScoreGridScreen(
      players: players,
      roster: engine?.players,
      reference: engine == null ? null : engine.players[_referenceIndex(engine)],
      potentialTotal: _gridPotential,
      displayNames: ref.read(displayNamesProvider),
      looks: ref.read(avatarLooksProvider),
      handBankable: _gridBankable,
      initialPlayer: initialPlayer,
    );
  }

  /// Déclenche [_showInheritedHandDialog] quand c'est pertinent — tour
  /// humain hors rejeu en attente d'un choix de main héritée — et au plus
  /// une fois par occasion de choix : l'[GameEngine] courant reste la MÊME
  /// instance (égalité de référence) tant que le joueur n'a pas décidé
  /// (aucune transition d'état tant que [GameEngine.activeTurn] reste null),
  /// donc comparer à la dernière instance pour laquelle la popup a déjà été
  /// ouverte suffit à éviter les doublons sur les rebuilds répétés — même
  /// mécanisme que [_bustKeyBeingRevealed] pour le craque.
  ///
  /// Ne fait rien tant que cet écran n'est pas la route active : sinon, un
  /// appel programmé dans le même passage de `build()` qui vient de pousser
  /// [PassDeviceScreen] ouvrirait la popup PAR-DESSUS cet écran de
  /// transition. Appelé à la fois depuis `build()` (cas sans écran de
  /// transition) et depuis le `.then()` du push de [PassDeviceScreen] (une
  /// fois cet écran dépilé), donc pas besoin d'attendre un rebuild
  /// supplémentaire dans ce second cas.
  void _maybeShowInheritedHandDialog() {
    if (!mounted || _coveredByReplay) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final engine = ref.read(gameProvider);
    if (engine == null || engine.activeTurn != null) return;
    // Un rejeu démarre sur une partie neuve dont le premier tour n'est pas
    // encore lancé (`activeTurn` nul, 5 dés, rien d'hérité) : il n'y a aucune
    // main à reprendre. En jeu réel, un choix n'existe qu'avec moins de 5 dés.
    if (engine.nextTurnDice >= 5) return;
    if (ref.read(gameProvider.notifier).isObservedTurn(engine.currentPlayerIndex)) {
      return;
    }
    if (_inheritedHandDialogShownFor == engine) return;
    _inheritedHandDialogShownFor = engine;
    _showInheritedHandDialog(engine);
  }

  /// Popup dédiée proposant de reprendre la main laissée par le joueur
  /// précédent ou d'en repartir une neuve : annonce le score déjà acquis et
  /// le nombre de dés hérités, puis pose la question en deux icônes (voir
  /// [_inheritedHandActions]), chacune sous-titrée du pourcentage de chance
  /// de marquer sur le tout premier lancer de cette option — même calcul que
  /// le reste de l'écran (voir [_scorePercentLabel]), pour rester cohérent
  /// avec le pourcentage déjà affiché sur le bouton "Lancer" partout ailleurs.
  ///
  /// En mode rejeu, la même popup s'affiche, inerte : les deux icônes ne
  /// répondent pas, et celle du choix que le joueur a fait est mise en
  /// évidence (voir [_inheritedHandActions]). Le rejeu la referme en passant à
  /// l'étape suivante (voir [_closeReplayPopup]).
  void _showInheritedHandDialog(GameEngine engine) {
    final l10n = AppLocalizations.of(context);
    final canResume = !engine.inheritedHandCannotBank;
    // Le choix que le journal va appliquer juste après : `useFullHand` faux,
    // c'est la reprise de la main héritée.
    // La disposition suit la main du joueur qui a la main : voir
    // [currentSeatRightHandedProvider].
    final rightHanded = ref.read(currentSeatRightHandedProvider);
    final replayResumes = widget.replayMode
        ? switch (ref.read(gameProvider.notifier).nextReplayAction) {
            final action? when action.type == GameActionType.startTurn =>
              !(action.params['useFullHand'] as bool? ?? false),
            _ => null,
          }
        : null;
    // La valeur du sélecteur de reprise : purement informative, elle ne règle que le radar
    // des scores (lu avec ou sans la reprise) — ce sont les deux boutons qui répondent.
    // Reprise montrée par défaut quand elle est possible ; en rejeu, le choix que le
    // joueur avait fait.
    final resume = ValueNotifier<bool>(replayResumes ?? canResume);
    // Réglage lu à l'ouverture : un seul bouton (le sélecteur décide) ou deux (voir
    // [AppSettings.inheritedHandTwoButtons]).
    final twoButtons = ref.read(settingsProvider).inheritedHandTwoButtons;
    showDialog<void>(
      context: context,
      barrierDismissible: widget.replayMode,
      // Voir [_showBustDialog] : sans ce PopScope, le bouton retour dépile la
      // popup et le tour reste bloqué faute d'activeTurn — le choix qu'elle
      // porte n'est proposé nulle part ailleurs. En rejeu elle ne porte aucune
      // action : la refermer ne coûte rien.
      builder: (dialogContext) => _trackReplayPopup(
        dialogContext,
        PopScope(
          canPop: widget.replayMode,
          child: AlertDialog(
            title: Text(l10n.inheritedHandDialogTitle, textAlign: TextAlign.center),
            // Tout est empilé dans le contenu, boutons compris, plutôt que
            // laissé à `actions` : celui-ci aligne ses boutons à droite et ne
            // les met l'un sous l'autre que faute de place. Ici l'ordre de haut
            // en bas est voulu — les dés, ce qu'ils valent, puis les deux
            // suites possibles — et chaque élément est centré.
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (engine.inheritedKeptDice.isNotEmpty) ...[
                  // Un liseré par lancer, comme dans la zone "Main courante" et
                  // la popup de craque : la main proposée s'est bâtie en
                  // plusieurs lancers, et c'est sur elle que porte le choix.
                  _PopupDiceRow(
                    groups: [
                      for (final batch in _keptDiceByRoll(engine.inheritedKeptDice))
                        _PopupDiceGroup.kept(batch),
                    ],
                    colorMode: ref.read(settingsProvider).diceColorMode,
                  ),
                  const SizedBox(height: 12),
                ],
                // Les dés qu'une extension fait valoir 100 dans la suite de cette
                // main : à savoir avant de la reprendre.
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: l10n.inheritedHandDialogMessage(engine.inheritedScore, engine.nextTurnDice)),
                    ..._extensionSpans(engine.inheritedExtendedValues, glyphSize: 15),
                  ]),
                  textAlign: TextAlign.center,
                ),
                // En rejeu, rien à consulter : la popup se referme d'elle-même,
                // et fermerait l'écran consulté à sa place.
                if (!widget.replayMode) ...[
                  const SizedBox(height: 4),
                  _popupConsultRow(dialogContext, engine, rightHanded: rightHanded),
                ],
                if (!canResume) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.inheritedHandExceedsWinning,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 12),
                // Le sélecteur, au-dessus du radar qu'il commande.
                _inheritedHandSwitch(engine, canResume: canResume, resume: resume),
                // Le radar des scores tel que la réponse le ferait : l'écart se mesure
                // depuis la main reprise (le score du joueur plus les points hérités) quand
                // le sélecteur est activé, depuis son score seul sinon.
                ValueListenableBuilder<bool>(
                  valueListenable: resume,
                  builder: (_, resumed, _) => ScoreSheet(
                    players: engine.players,
                    currentPlayerIndex: engine.currentPlayerIndex,
                    displayNames: ref.read(displayNamesProvider),
                    looks: ref.read(avatarLooksProvider),
                    botIndices: _botIndices(engine),
                    potentialTotal: engine.currentPlayer.totalScore + (resumed ? engine.inheritedScore : 0),
                    // Une main reprise oblige à relancer : son total tel quel n'est pas atteignable.
                    canStop: !resumed,
                  ),
                ),
                const SizedBox(height: 4),
                _inheritedHandActions(
                  dialogContext,
                  engine,
                  canResume: canResume,
                  resume: resume,
                  twoButtons: twoButtons,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Les trois icônes de consultation des popups de reprise de main et de
  /// craque, sous la ligne du score : la grille des scores, l'évolution des
  /// scores et le bilan de la partie. Aucune ne tranche la popup, d'où leur
  /// place à part des icônes de décision.
  ///
  /// Chacune est centrée dans un tiers de la popup, dans cet ordre pour un
  /// droitier et dans l'ordre inverse pour un gaucher — du côté de la main
  /// libre, comme le reste des commandes. Toutes s'empilent PAR-DESSUS la popup
  /// et on y revient — surtout pas un `pop`, qui laisserait le tour bloqué : la
  /// décision que porte la popup n'est proposée nulle part ailleurs.
  Widget _popupConsultRow(
    BuildContext dialogContext,
    GameEngine engine, {
    required bool rightHanded,
  }) {
    final l10n = AppLocalizations.of(context);
    final grid = IconButton(
      icon: const Icon(Icons.grid_on),
      tooltip: l10n.scoreGridLabel,
      onPressed: () => Navigator.of(dialogContext).push(
        MaterialPageRoute(builder: (_) => _gridScreen(engine.players)),
      ),
    );
    final chart = IconButton(
      icon: const Icon(Icons.show_chart),
      tooltip: l10n.scoreChartTitle,
      onPressed: () => Navigator.of(dialogContext).push(
        MaterialPageRoute(builder: (_) => const ScoreChartScreen()),
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          for (final icon in rightHanded
              ? [grid, chart, _gameStatsButton(dialogContext)]
              : [_gameStatsButton(dialogContext), chart, grid])
            Expanded(child: Center(child: icon)),
        ],
      ),
    );
  }

  /// Le sélecteur informatif de la popup de main héritée, au-dessus du radar des scores :
  /// son libellé dit ce que le radar montre, « Main reprise » ou « Nouvelle main ».
  Widget _inheritedHandSwitch(
    GameEngine engine, {
    required bool canResume,
    required ValueNotifier<bool> resume,
  }) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: resume,
      builder: (_, resumed, _) => SwitchListTile(
        key: const ValueKey('inherited-hand-resume'),
        contentPadding: EdgeInsets.zero,
        dense: true,
        // Pas de titre : le libellé dit la valeur, « Main reprise » ou « Nouvelle main ».
        title: Text(resumed ? l10n.inheritedHandKeep : l10n.inheritedHandFresh),
        value: resumed,
        onChanged: canResume && !widget.replayMode ? (value) => resume.value = value : null,
      ),
    );
  }

  /// Le choix de main héritée, selon [AppSettings.inheritedHandTwoButtons]. Par défaut
  /// ([twoButtons] faux) : **une seule icône ✓** et c'est le sélecteur qui décide — activé,
  /// ✓ reprend la main, éteint, elle repart à 5 dés neufs (même quand la reprise est
  /// impossible : le sélecteur est alors éteint et grisé, ✓ lance une main neuve) ; la
  /// probabilité sous ✓ suit le sélecteur. Avec [twoButtons] : voir ci-dessous.
  ///
  /// Deux icônes qui tranchent — **valider** reprend la main
  /// laissée par le joueur précédent, **annuler** la refuse et repart à 5 dés neufs — au
  /// pied d'un sélecteur qui, lui, ne décide de rien : il ne sert qu'à lire le radar des
  /// scores avec ou sans la reprise (voir [_showInheritedHandDialog]), et son libellé dit
  /// ce qu'il montre, « Main reprise » ou « Nouvelle main ». Quel que soit son état, le
  /// bouton pressé fait la réponse.
  ///
  /// Aucune des deux ne lance les dés : le joueur les lance lui-même, sauf en mode AutoRoll
  /// (voir [_isAutoSeat]), où l'auto-avancement s'en charge dès que le tour est ouvert.
  /// La consultation (grille, courbe, bilan), elle, a sa propre ligne, plus haut : elle ne
  /// tranche rien et ne dépile pas la popup (voir [_popupConsultRow]).
  ///
  /// Sous chaque icône, la probabilité de marquer au tout premier lancer de cette option
  /// (voir [_percentCaption]), si l'affichage des probabilités est activé.
  ///
  /// [canResume] faux : le sélecteur est éteint et grisé, et valider est inerte (la reprise
  /// est impossible) ; annuler reste possible. En rejeu, où tout est inerte, le sélecteur
  /// et l'icône du choix que le joueur avait fait sont mis en évidence.
  Widget _inheritedHandActions(
    BuildContext dialogContext,
    GameEngine engine, {
    required bool canResume,
    required ValueNotifier<bool> resume,
    required bool twoButtons,
  }) {
    final inert = widget.replayMode;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(gameProvider.notifier);
    final scheme = Theme.of(dialogContext).colorScheme;

    // Ces popups surgissent sous le doigt du joueur : un tap déjà parti ne doit pas les
    // valider au vol (voir _lockControlsBriefly). Contrôle à l'exécution ici, la popup
    // étant une route à part que nos setState ne redessinent pas.
    VoidCallback decide({required bool fullHand}) => () {
          if (_controlsLocked) return;
          Navigator.of(dialogContext).pop();
          notifier.startTurn(useFullHand: fullHand);
        };

    if (!twoButtons) {
      // Un seul bouton : le sélecteur décide, ✓ transmet sa valeur.
      return ValueListenableBuilder<bool>(
        valueListenable: resume,
        builder: (_, resumed, _) => _popupDecisionIcon(
          dialogContext,
          key: widget.tutorial?.keyFor(TutorialTarget.inheritTake),
          icon: Icons.check,
          onPressed: inert ? null : () => decide(fullHand: !resume.value)(),
          background: scheme.primary,
          foreground: scheme.onPrimary,
          chosen: inert,
          percent: resumed
              ? _percentCaption(engine.nextTurnDice, engine.inheritedExtendedValues)
              : _percentCaption(5, const {}),
          tooltip: l10n.validateButton,
        ),
      );
    }

    return ValueListenableBuilder<bool>(
      valueListenable: resume,
      builder: (_, resumed, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Deux colonnes égales, moitiés de la popup, chacune centrant son icône.
          // Annuler (nouvelle main) à gauche, valider (reprendre) à droite.
          SizedBox(
            width: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final decision in [
                  _popupDecisionIcon(
                    dialogContext,
                    icon: Icons.close,
                    onPressed: inert ? null : decide(fullHand: true),
                    background: scheme.secondary,
                    foreground: scheme.onSecondary,
                    chosen: inert && !resumed,
                    percent: _percentCaption(5, const {}),
                    tooltip: l10n.newHandButton,
                  ),
                  _popupDecisionIcon(
                    dialogContext,
                    key: widget.tutorial?.keyFor(TutorialTarget.inheritTake),
                    icon: Icons.check,
                    // Reprise impossible : l'icône reste visible mais inerte, plutôt que de
                    // disparaître en recentrant l'autre.
                    onPressed: canResume && !inert ? decide(fullHand: false) : null,
                    background: scheme.primary,
                    foreground: scheme.onPrimary,
                    chosen: inert && resumed,
                    percent: canResume ? _percentCaption(engine.nextTurnDice, engine.inheritedExtendedValues) : '',
                    tooltip: l10n.validateButton,
                  ),
                ])
                  Expanded(child: Center(child: decision)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Une icône de décision de popup (reprendre, refuser, valider un craque) :
  /// grosse icône sur fond plein, avec sous elle un éventuel [percent].
  ///
  /// [chosen] : en rejeu, où les icônes sont inertes, garde les couleurs
  /// pleines de l'option que le joueur avait choisie.
  Widget _popupDecisionIcon(
    BuildContext dialogContext, {
    Key? key,
    required IconData icon,
    required VoidCallback? onPressed,
    required Color background,
    required Color foreground,
    required String tooltip,
    String percent = '',
    bool chosen = false,
  }) {
    final scheme = Theme.of(dialogContext).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          // [key] : là où une bulle du tutoriel peut pointer.
          key: key,
          onPressed: onPressed,
          tooltip: tooltip,
          iconSize: 30,
          // L'état désactivé garde un contour plein : sans lui, l'icône
          // grisée sur le fond de la popup se lit comme ABSENTE plutôt que
          // comme indisponible, ce qui rendrait la rangée fixe inutile.
          style: IconButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: chosen ? background : Colors.transparent,
            disabledForegroundColor: chosen ? foreground : scheme.outline,
            side: onPressed == null && !chosen ? BorderSide(color: scheme.outline) : null,
            padding: const EdgeInsets.all(12),
          ),
          icon: Icon(icon),
        ),
        if (percent.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              percent,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }

  /// « · (un dé) = 100 » : la valeur que la règle d'extension fait valoir 100 dans
  /// la suite de la main, à la suite d'un libellé de score (zone « Main
  /// courante », popup de reprise). Rien quand aucune ne s'applique.
  ///
  /// La valeur 1 est filtrée : `applyKeep` l'y met dès qu'un as isolé est gardé
  /// (les as isolés sont des groupes obligatoires), mais un as vaut déjà 100 —
  /// l'annoncer n'apprendrait rien. Après ce filtre il reste au plus UNE
  /// valeur : la seule façon d'en ajouter une est un brelan/carré, qui laisse au
  /// plus 2 dés à relancer — de quoi ne jamais refaire de brelan avant la main
  /// pleine, qui remet ces valeurs à zéro. Une main pleine efface donc la
  /// mention EN MÊME TEMPS que les dés rouges qu'elle explique.
  ///
  /// Elle n'est volontairement PAS rouge comme ces dés : sur le feutre vert, un
  /// rouge se lit mal et n'attire pas l'œil (voir [kExtensionLabelColor]). Le dé
  /// est dessiné et non écrit (ni chiffre, ni caractère ⚁⚂⚃⚄⚅, qu'aucune police
  /// embarquée ne couvre) ; un WidgetSpan ne prenant pas la taille de la police
  /// ambiante, [glyphSize] la fixe sous la hauteur de ligne du libellé.
  List<InlineSpan> _extensionSpans(Set<int> extendedValues, {required double glyphSize}) {
    final extended = extendedValues.where((v) => v != 1).toList()..sort();
    if (extended.isEmpty) return const [];
    return [
      const TextSpan(text: '  ·  '),
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: DieGlyph(
          value: extended.first,
          state: DieVisualState.extended,
          size: glyphSize,
          accent: kExtensionLabelColor,
          // Des pips sombres : rouges sur le corps ivoire du glyphe, ils se
          // lisaient mal à cette taille, le 6 surtout.
          pipColor: pipColorFor(DieVisualState.kept),
        ),
      ),
      TextSpan(text: ' = 100', style: TextStyle(color: TableColors.of(context).extensionLabel)),
    ];
  }

  /// Marge interne réduite des zones "Piste"/"Main courante" (contrairement
  /// au défaut de [BorderedSection], pensé pour les zones plus hautes de
  /// l'écran d'accueil). Latéralement au plus juste : chaque pixel repris ici
  /// est un pixel rendu aux dés, dont la taille est contrainte par la largeur
  /// restante (voir [_fittedDieSize]). L'étiquette incrustée ne suit pas
  /// cette marge (elle est positionnée à part), elle ne bouge donc pas.
  static const _diceZonePadding = EdgeInsets.fromLTRB(8, 14, 8, 6);

  static const _previewFadeDuration = Duration(milliseconds: 300);

  /// Numéro du prochain lancer de la main courante (voir [KeptDie.rollIndex]).
  int _pendingRollIndex(List<KeptDie> kept) => kept.isEmpty ? 0 : kept.last.rollIndex + 1;

  /// Sel de chaque lancer de la main courante, retiré à chaque nouveau lancer
  /// (voir le `ref.listen` de [build]) : avec la place du dé dans l'ordre de
  /// la main (voir [keptDisplayOrder]), il donne la graine d'orientation
  /// ([DieWidget.restSeed]) que le dé garde en quittant la piste pour la main
  /// courante, puis lancer après lancer — sans quoi chaque nouveau widget tirait
  /// une orientation au hasard, d'où un « flick » à chaque transfert.
  final Map<int, int> _rollSalts = {};
  final _saltRandom = math.Random();

  int _restSeed(int rollIndex, int slot) =>
      Object.hash(_rollSalts.putIfAbsent(rollIndex, () => _saltRandom.nextInt(1 << 30)), slot);

  /// Les dés qui n'ont pas été gardés au dernier lancer, tels qu'ils étaient sur
  /// la piste (même place, même orientation), et le tour auquel ils appartiennent.
  /// Entre la garde appliquée et le lancer suivant — long en AutoRoll, où la garde
  /// s'applique seule après `autoActionDelay` —, ce sont les dés qu'il reste à
  /// lancer : sans eux, la piste se vidait au moment où la garde rejoignait la main.
  /// Valable tant que le tour est le même objet ([TurnState] est immuable : un
  /// lancer, une prise ou un autre joueur en crée un autre).
  ({TurnState turn, List<_LeftoverDie> dice})? _leftover;

  /// Les dés restés sur la piste une fois [before] décidé : ceux qui ne marquent
  /// pas, et les 5 déclinés. Rien si la garde a vidé la main (main pleine : cinq
  /// dés neufs, que rien n'a encore lancés).
  ({TurnState turn, List<_LeftoverDie> dice})? _leftoverAfterKeep(TurnState before, RollAnalysis roll, TurnState after) {
    final fives = roll.declinableFives?.diceCount ?? 0;
    final junk = classifyDiceForDisplay(roll, 0).where((s) => s == DieVisualState.junk).length;
    final declined = after.diceToRoll - junk;
    if (declined < 0 || declined > fives) return null;
    final states = classifyDiceForDisplay(roll, fives - declined);
    final order = keptDisplayOrder(roll);
    final rollIndex = _pendingRollIndex(before.keptDiceThisTurn);
    return (
      turn: after,
      dice: [
        for (var i = 0; i < roll.faces.length; i++)
          _LeftoverDie(
            value: roll.faces[i],
            state: states[i],
            index: i,
            shown: states[i] == DieVisualState.junk || states[i] == DieVisualState.declined,
            restSeed: _restSeed(rollIndex, order.indexOf(i)),
          ),
      ],
    );
  }

  /// Zone bordurée "Piste" : uniquement les dés du lancer en attente de
  /// décision — ou, la garde appliquée et le lancer suivant pas encore parti, les
  /// dés qui restent à lancer (voir [_leftover]) —, sinon rien, zone vide. Son score va dans
  /// le libellé lui-même, entre parenthèses, une fois [showScore] (les dés
  /// immobilisés, voir `_rollSettled`). `selectedKeep` ne pèse que sur
  /// l'aperçu visuel (voir `classifyDiceForDisplay`) : 0 pour l'IA/un
  /// craque (rien n'est encore "décidé" à afficher), la sélection réelle du
  /// joueur sinon. Les dés d'indice dans [previewIndices] s'effacent en
  /// fondu une fois [previewRevealed] (migration visuelle vers "Main
  /// courante", voir `_scheduleRollSettleAndPreviewMove`).
  Widget _buildRollZone(
    TurnState turn,
    int selectedKeep, {
    required bool showScore,
    required Set<int> previewIndices,
    required bool previewRevealed,
    required bool isAiTurn,
  }) {
    final l10n = AppLocalizations.of(context);
    final analysis = turn.pendingRoll;
    final leftover = analysis == null && !turn.busted && identical(_leftover?.turn, turn) ? _leftover!.dice : null;
    final label = showScore
        ? l10n.currentRollZoneLabelWithScore(
            _previewPoints(analysis!, selectedKeep),
          )
        : l10n.currentRollZoneLabel;
    return BorderedSection(
      label: label,
      fillAvailableSpace: false,
      padding: _diceZonePadding,
      child: _DiceZoneBody(
        child: analysis == null
              ? (leftover == null
                    ? const SizedBox.shrink()
                    // Les dés qui restent à lancer, là où ils étaient : ceux de la
                    // garde, déjà dans la main, gardent leur place vide.
                    : _fittedDiceRow(leftover.length, key: ObjectKey(leftover), (i, size) {
                        final d = leftover[i];
                        final die = DieWidget(
                          value: d.value,
                          state: d.state,
                          bodyColor: _diceColor(d.index),
                          size: size,
                          restSeed: d.restSeed,
                        );
                        return d.shown ? die : Opacity(opacity: 0, child: die);
                      }, isAiTurn: isAiTurn))
              // Chaque dé du lancer est TOUJOURS rendu ici (composition
              // fixe) : seule son opacité varie selon previewIndices, pour
              // un fondu propre dans les deux sens (garder <-> redonner —
              // voir aussi _buildHandZone) plutôt qu'une apparition/
              // disparition instantanée si le widget était conditionnel.
              //
              // La rangée est réattachée à chaque lancer (clé) : sinon les
              // dés partis vers la main courante, restés à opacité nulle,
              // réapparaissaient en fondu au lancer suivant au lieu de se
              // montrer en train de rouler.
              : _fittedDiceRow(analysis.faces.length, key: ObjectKey(analysis), (i, size) {
                  final states = classifyDiceForDisplay(
                    analysis,
                    selectedKeep,
                  );
                  final die = DieWidget(
                    value: analysis.faces[i],
                    state: states[i],
                    rollToken: analysis,
                    onRollEnd: () => _onDieStopped(analysis),
                    bodyColor: _diceColor(i),
                    size: size,
                    restSeed: _restSeed(_pendingRollIndex(turn.keptDiceThisTurn), keptDisplayOrder(analysis).indexOf(i)),
                  );
                  final opacity =
                      (previewRevealed && previewIndices.contains(i))
                      ? 0.0
                      : 1.0;
                  return AnimatedOpacity(
                    opacity: opacity,
                    duration: _previewFadeDuration,
                    child: die,
                  );
                }, isAiTurn: isAiTurn),
      ),
    );
  }

  /// Vrai si la main affichée pourrait être encaissée maintenant : la garde en
  /// cours appliquée quand un lancer attend (et que ses dés sont immobilisés).
  bool _handBankable(GameEngine engine, TurnState turn, bool withPendingRoll) {
    if (engine.activeTurn == null || turn.busted) return false;
    final pending = turn.pendingRoll;
    TurnState effective = turn;
    if (pending != null) {
      if (!withPendingRoll) return false;
      final minKeep = minKeepableFives(pending);
      final maxKeep = maxKeepableFives(turn, pending, currentTotal: engine.currentPlayer.totalScore);
      final keep = _selectedKeep.clamp(minKeep, maxKeep < minKeep ? minKeep : maxKeep);
      effective = applyKeepDecision(turn, declineFivesCount: (pending.declinableFives?.diceCount ?? 0) - keep);
    }
    return tryBank(
      effective,
      minimumRequired: engine.minimumForCurrentPlayer,
      currentTotal: engine.currentPlayer.totalScore,
      isFinalRound: engine.isInFinalRound,
    ).success;
  }

  /// Zone bordurée "Main courante" : les dés gardés ce tour, avec le score du
  /// tour (et, en dessous du minimum, le minimum requis ; au-delà, le total
  /// potentiel du joueur) dans le libellé, coloré comme avant cette
  /// refonte (juste déplacé depuis sa propre ligne). Affiche en plus, en
  /// fondu, les dés du lancer en attente d'indice dans [previewIndices] une
  /// fois [previewRevealed] : une prévisualisation de ce que "garder par
  /// défaut" donnerait, purement visuelle (la décision réelle n'est
  /// appliquée qu'au clic sur Lancer/Arrêter).
  Widget _buildHandZone(
    TurnState turn, {
    required int liveScore,
    required int minimum,
    required Color scoreColor,
    required int potentialTotal,
    required Color potentialColor,
    required RollAnalysis? pendingAnalysis,
    required Set<int> previewIndices,
    required List<DieVisualState>? previewStates,
    required bool previewRevealed,
    required bool frameShown,
    required bool isAiTurn,
    required Set<int> extendedValues,
  }) {
    final l10n = AppLocalizations.of(context);
    final kept = turn.keptDiceThisTurn;
    // Composition fixe, symétrique à _buildRollZone : une place est TOUJOURS
    // réservée pour chaque dé du lancer en attente (pas seulement ceux
    // actuellement dans previewIndices), invisible par défaut — sans ça, le
    // nombre de dés affichés changerait avec la sélection et un dé qui
    // quitte previewIndices disparaîtrait instantanément plutôt qu'en
    // fondu. kept.length + pendingCount ne dépasse jamais 5 (partition des
    // dés du tour entre déjà-gardés et en-attente).
    //
    // Ces places suivent l'ordre dans lequel les dés rejoindront la main
    // (voir [keptDisplayOrder]), pas celui du lancer : sans ça, valider la
    // garde les rebattrait d'un coup au moment où ils deviennent des dés
    // gardés, déjà triés par le moteur.
    final pendingOrder = pendingAnalysis == null
        ? const <int>[]
        : keptDisplayOrder(pendingAnalysis);
    final totalCount = kept.length + pendingOrder.length;
    // [extendedValues] vient de `build` et reflète déjà la garde en cours, pas
    // seulement ce que le moteur a encaissé (voir [_extensionSpans]).
    return BorderedSection(
      label: l10n.currentHandZoneLabel,
      fillAvailableSpace: false,
      padding: _diceZonePadding,
      // Le contour de la zone reprend la couleur du score qu'elle affiche :
      // vert dès que le joueur peut s'arrêter, rouge tant qu'il ne le peut
      // pas (voir `scoreColor` dans [build]).
      borderColor: scoreColor,
      labelSuffix: [
        const TextSpan(text: ' '),
        TextSpan(
          text: '$liveScore',
          style: TextStyle(color: scoreColor),
        ),
        // Sous le minimum, seul le minimum à atteindre compte ; au-delà, le
        // total que donnerait cette main (voir `potentialColor` dans [build]).
        if (liveScore < minimum)
          TextSpan(text: ' (<$minimum)', style: TextStyle(color: TableColors.of(context).negative))
        else
          TextSpan(text: ' → $potentialTotal', style: TextStyle(color: potentialColor)),
        ..._extensionSpans(extendedValues, glyphSize: 13),
      ],
      child: _DiceZoneBody(
        child: totalCount == 0
            ? const SizedBox.shrink()
            : _keptDiceRow(
                kept: kept,
                pendingAnalysis: pendingAnalysis,
                pendingOrder: pendingOrder,
                previewIndices: previewIndices,
                previewStates: previewStates,
                previewRevealed: previewRevealed,
                frameShown: frameShown,
                isAiTurn: isAiTurn,
              ),
      ),
    );
  }

  /// Rangée de la main courante : les dés déjà gardés, un cadre par lancer
  /// dont ils proviennent (voir [KeptDie.rollIndex] et [_KeptRollFrame]), puis
  /// les places du lancer en attente — sans cadre tant qu'il n'est pas validé,
  /// sa composition dépendant encore de la sélection en cours.
  Widget _keptDiceRow({
    required List<KeptDie> kept,
    required RollAnalysis? pendingAnalysis,
    required List<int> pendingOrder,
    required Set<int> previewIndices,
    required List<DieVisualState>? previewStates,
    required bool previewRevealed,
    required bool frameShown,
    required bool isAiTurn,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Même taille pour tous les dés, qu'ils soient les miens ou ceux d'un adversaire.
        final size = _fittedDieSize(constraints.maxWidth);
        // Rang du dé dans la rangée entière, pour que le mode panaché garde
        // une couleur différente par dé d'un bout à l'autre de la main.
        var position = 0;
        final children = <Widget>[];

        for (final batch in _keptDiceByRoll(kept)) {
          final dice = <Widget>[];
          var slot = 0;
          for (final d in batch) {
            dice.add(
              _tightDie(
                DieWidget(
                  value: d.value,
                  state: d.isExtended ? DieVisualState.extended : DieVisualState.kept,
                  bodyColor: _diceColor(position),
                  size: size,
                  restSeed: _restSeed(d.rollIndex, slot),
                ),
              ),
            );
            position++;
            slot++;
          }
          children.add(
            _KeptRollFrame(
              key: ValueKey('kept-roll-frame-${children.length}'),
              child: Row(mainAxisSize: MainAxisSize.min, children: dice),
            ),
          );
        }

        if (pendingOrder.isNotEmpty) {
          final slots = <Widget>[];
          final pendingRollIndex = _pendingRollIndex(kept);
          for (var slot = 0; slot < pendingOrder.length; slot++) {
            final faceIndex = pendingOrder[slot];
            final visible = previewRevealed && previewIndices.contains(faceIndex);
            slots.add(
              _tightDie(
                AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: _previewFadeDuration,
                  child: DieWidget(
                    value: pendingAnalysis!.faces[faceIndex],
                    state: previewStates![faceIndex],
                    bodyColor: _diceColor(position),
                    size: size,
                    restSeed: _restSeed(pendingRollIndex, slot),
                  ),
                ),
              ),
            );
            position++;
          }
          // Le liseré du lancer en cours se pose PAR-DESSUS la rangée, sans
          // la découper : ses dés gardent chacun leur place quoi qu'il arrive
          // (composition fixe), ce dont dépendent les fondus dans les deux
          // sens. Il couvre les dés retenus, qui occupent toujours les
          // premières places (voir [keptDisplayOrder]) — sa largeur suit donc
          // l'échange de 5 sans qu'aucun dé n'ait à changer de parent.
          //
          // Présent ou absent, jamais en fondu (voir [_previewFrameShown]) :
          // recréé à chaque venue, il n'anime que ce qui se passe pendant
          // qu'il est là, soit le seul échange de 5.
          //
          // Tout ce bloc est réattaché à CHAQUE lancer (clé) : ses widgets
          // étant sinon réutilisés à l'identique, leurs fondus repartaient de
          // l'opacité atteinte au lancer précédent — pleine — et
          // redescendaient vers zéro en montrant les dés retenus du nouveau
          // lancer, dont le joueur découvrait le résultat avant même qu'ils
          // aient fini de rouler.
          children.add(
            Stack(
              key: ObjectKey(pendingAnalysis),
              children: [
                Row(mainAxisSize: MainAxisSize.min, children: slots),
                if (frameShown)
                  AnimatedPositioned(
                    duration: _previewFadeDuration,
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: previewIndices.length * (size + _dieMargin) * _sameRollSpacing,
                    child: const _RollFrameBorder(
                      key: ValueKey('kept-roll-frame-pending'),
                    ),
                  ),
              ],
            ),
          );
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: children,
        );
      },
    );
  }

  /// Journal de partie : lecture seule, horodaté, du plus récent (en haut) au
  /// plus ancien — pas besoin de gérer le défilement, une nouvelle entrée
  /// apparaît directement en haut, déjà dans la zone visible.
  /// Colonnes "qui / quand / quoi" (voir [_buildGameLog]) : largeurs fixes
  /// pour "qui" (pastille) et "quand" (heure), le reste à "quoi" (message, qui
  /// enchaîne sur plusieurs lignes si besoin plutôt que d'être tronqué).
  static const _logWhoColumnWidth = 26.0;
  static const _logWhenColumnWidth = 52.0;

  /// Cellule "quoi" d'une ligne de journal : texte simple, sauf pour une
  /// entrée de collision de score ([_LogEntry.scoreBarred]), qui affiche en
  /// plus le score barré (barré visuellement) suivi de la pastille du joueur
  /// concerné.
  /// [oneLine] : sur une seule ligne, coupée au besoin (l'aperçu de la barre
  /// d'historique, voir [_historyBar]).
  Widget _buildLogWhatCell(_LogEntry entry, AvatarSet avatars, {bool oneLine = false}) {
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
          if (entry.textAfterBarredScore != null)
            TextSpan(text: ' ${entry.textAfterBarredScore}'),
        ],
      ),
    );
  }

  Widget _buildGameLog(AvatarSet avatars) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _log.isEmpty
          ? Center(
              child: Text('—', style: TextStyle(color: TableColors.of(context).muted)),
            )
          : Scrollbar(
              controller: _logScrollController,
              thumbVisibility: true,
              thickness: 3,
              child: SingleChildScrollView(
                controller: _logScrollController,
                child: Table(
                  defaultVerticalAlignment: TableCellVerticalAlignment.top,
                  columnWidths: const {
                    0: FixedColumnWidth(_logWhoColumnWidth),
                    1: FixedColumnWidth(_logWhenColumnWidth),
                    2: FlexColumnWidth(),
                  },
                  children: [
                    // Le plus récent en haut (voir la doc de classe) : on
                    // parcourt _log à l'envers plutôt que de le retourner
                    // (évite une copie à chaque rebuild).
                    for (var i = _log.length - 1; i >= 0; i--)
                      TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: avatars.of(_log[i].playerName, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(
                              _formatLogTime(_log[i].timestamp),
                              style: TextStyle(
                                color: TableColors.of(context).muted,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: _buildLogWhatCell(_log[i], avatars),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Tour d'un autre joueur en ligne : aucune commande, juste qui joue. Ses
  /// lancers et ses gardes arrivent du serveur et se voient dans les zones du
  /// dessus, comme ceux d'un bot.
  ///
  /// Le dé gris porte sur ses faces ce que fait le joueur :
  /// ▶ il joue ; ⏭ il vient de reprendre la main héritée, ⏮ il l'a refusée
  /// (tant qu'il n'a pas encore lancé).
  Widget _buildRemoteTurnView(GameEngine engine) {
    final l10n = AppLocalizations.of(context);
    final turn = engine.activeTurn;
    // Une main était à reprendre (moins de 5 dés transmis) et le joueur a
    // choisi, sans avoir encore lancé : reprise s'il est reparti des dés
    // gardés par le joueur précédent, nouvelle main sinon.
    final justChose = turn != null && !turn.busted && !turn.hasRolledThisTurn && engine.nextTurnDice < 5;
    if (justChose) {
      final tookOver = turn.keptDiceThisTurn.isNotEmpty;
      return _controlRow(
        primary: tookOver
            ? _observedDie(engine, const DieMark.icon(Icons.skip_next), l10n.actionTakesOver)
            : _observedDie(engine, const DieMark.icon(Icons.skip_previous), l10n.actionNewHand),
      );
    }
    return _controlRow(
      primary: _observedDie(engine, const DieMark.icon(Icons.play_arrow), l10n.onlineWaitingFor),
    );
  }

  /// Le dé gris, inerte, du tour d'un autre joueur (bot, joueur en ligne) :
  /// [mark] sur ses trois faces visibles, et dessous le libellé
  /// que [captionFor] écrit pour un nom de joueur. Le nom y est affiché sous la
  /// forme de sa pastille, plus étroite qu'un pseudo ; le lecteur d'écran, lui,
  /// lit le pseudo du joueur, ou son nom s'il n'en a pas.
  Widget _observedDie(GameEngine engine, DieMark mark, String Function(String playerName) captionFor) {
    final name = engine.currentPlayer.name;
    final avatars = AvatarSet.resolve(engine.players.map((p) => p.name), ref.watch(avatarLooksProvider));
    final look = avatars.looks[name];
    // Le libellé traduit, écrit avec une marque à la place du nom : la pastille
    // prend la place de la marque, là où chaque langue met le nom.
    const marker = '\u{E000}';
    final parts = captionFor(marker).split(marker);
    final captionSpan = parts.length < 2
        ? null
        : TextSpan(children: [
            for (var i = 0; i < parts.length; i++) ...[
              if (i > 0)
                // La pastille déborde de la ligne sans la grandir : la barre
                // d'action garde la même hauteur que sous un libellé tout texte.
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: SizedBox(
                    width: 18,
                    height: 12,
                    child: OverflowBox(
                      maxHeight: 18,
                      child: PlayerAvatarWidget.seat(name, looks: avatars.looks, color: avatars.color(name), size: 18),
                    ),
                  ),
                ),
              if (parts[i].isNotEmpty) TextSpan(text: parts[i]),
            ],
          ]);
    return ActionDie.uniform(
      kind: ActionDieKind.observed,
      mark: mark,
      color: _observedDieColor,
      ink: Colors.white,
      size: _actionDieSize,
      // Le lecteur d'écran lit le nom affiché : le pseudo s'il existe, le nom
      // en jeu sinon — celui dont la pastille porte la lettre.
      caption: captionFor(look?.name ?? name),
      captionSpan: captionSpan,
      dimmed: false,
    );
  }

  /// Tour de l'IA en cours : comme celui d'un autre joueur en ligne (voir
  /// [_buildRemoteTurnView]), aucune commande — un seul dé gris, inerte
  /// ([_observedDie]), qui dit qui joue. Ce que l'IA décide se lit dans les zones du dessus, et
  /// dans le journal. Le craque est géré séparément par [_buildBustedView]
  /// (appelé avant celle-ci par l'appelant, IA ou humain confondus).
  Widget _buildAiTurnView(GameEngine engine) => _buildRemoteTurnView(engine);

  /// [isAiTurn] : un tour IA n'attend jamais de clic sur ce bouton (le
  /// craque est acquitté tout seul par [GameNotifier.playAiTurnStep], ou par le
  /// rejeu) — il reste affiché tel quel, purement informatif. Pour un tour
  /// humain, c'est [_showBustDialog] (une popup dédiée, en rejeu aussi) qui
  /// porte le craque : cette zone ne montre alors plus rien une fois le craque
  /// révélé, pour ne pas dupliquer le bouton.
  ///
  /// Un autre joueur en ligne compte aussi comme [isAiTurn]
  /// ([GameNotifier.isObservedTurn]) : son craque se montre, mais c'est à lui
  /// de l'acquitter — ici le libellé reste, sans aucune action.
  Widget _buildBustedView(TurnState turn, {required bool isAiTurn}) {
    // Le résultat n'est révélé qu'une fois l'animation de lancer des dés
    // terminée (cf. _scheduleBustRevealIfNeeded) : le suspense du lancer ne
    // doit pas être gâché par un message qui s'affiche trop tôt.
    final key = turn.pendingRoll ?? turn;
    final revealed = _bustRevealed && _bustKeyBeingRevealed == key;

    // Un craque ne change rien à la ligne de contrôle : le bouton Lancer
    // reste à sa place, à son libellé d'avant le lancer, simplement
    // désactivé. Pendant le suspense, un indicateur d'attente à sa place
    // annoncerait qu'il se passe quelque chose ; une fois le craque révélé,
    // c'est la popup qui porte l'action (voir [_showBustDialog]), et laisser
    // la ligne se vider ferait sauter la mise en page.
    if (!revealed || !isAiTurn) {
      // Un bot ou un joueur distant, avant la révélation : le même dé gris que
      // pendant son tour, qui ne trahit rien du lancer.
      if (isAiTurn) return _buildRemoteTurnView(ref.read(gameProvider)!);
      return _controlRow(
        primary: _rollButton(
          onPressed: null,
          label: _rollLabel(turn.diceToRoll, turn.extendedValues),
        ),
      );
    }

    // Tour IA ou distant : aucune action ici (le bot acquitte tout seul, voir
    // [_scheduleAiIfNeeded] ; un joueur distant, c'est à lui) — le libellé
    // reste affiché le temps de la temporisation des messages.
    return _controlRow(
      primary: _observedDie(ref.read(gameProvider)!, const DieMark.emoji('💥'), (_) => AppLocalizations.of(context).bustedTitle),
    );
  }

  /// Lance les dés du tour humain en cours, en appliquant d'abord la
  /// sélection de 5 courante ([_selectedKeep]) s'il y a un lancer en attente
  /// à trancher — logique du bouton "Lancer" de [_buildHumanControlRow],
  /// extraite pour être partagée avec [_handleShake] (secouer le téléphone
  /// équivaut à un tap sur ce même bouton).
  void _rollForHumanTurn(GameEngine engine, TurnState turn) {
    final pending = turn.pendingRoll;
    final notifier = ref.read(gameProvider.notifier);
    if (pending != null) {
      final currentTotal = engine.currentPlayer.totalScore;
      // Atteindre exactement 10000 est automatique (voir
      // winningDeclineFivesCount) : un tap sur "Lancer" (déjà désactivé, voir
      // _buildHumanControlRow) ou une secousse ne doivent pas pouvoir s'en
      // détourner — le déclenchement automatique (_scheduleAutoAdvanceIfNeeded)
      // s'en occupe déjà.
      if (winningDeclineFivesCount(turn, pending, currentTotal: currentTotal) != null) return;
      final fives = pending.declinableFives;
      final minKeep = minKeepableFives(pending);
      final maxKeep = maxKeepableFives(turn, pending, currentTotal: currentTotal);
      final selectedKeep = _selectedKeep.clamp(minKeep, maxKeep < minKeep ? minKeep : maxKeep);
      final declineCount = (fives?.diceCount ?? 0) - selectedKeep;
      notifier.applyKeep(declineFivesCount: declineCount);
      // La décision de garde peut elle-même conclure le tour : dépassement de
      // 10000 ou main pleine tombant pile dessus (craque, activeTurn reste
      // affiché busted), ou l'exception de la quinte d'as (victoire
      // immédiate, activeTurn redevient null — voir GameEngine.applyKeep).
      // Dans les deux cas, relancer lèverait "Le tour est terminé" : il n'y a
      // plus rien à lancer, le résultat est déjà à l'écran.
      final afterKeep = ref.read(gameProvider)?.activeTurn;
      if (afterKeep == null || afterKeep.busted) return;
    } else if (engine.currentPlayer.totalScore + turn.bankedScore == winningScore) {
      // Garde déjà appliquée, pile sur 10000, bank restant à faire : même
      // garde-fou, pour le même motif (voir ci-dessus) — relancer ferait
      // nécessairement dépasser la cible.
      return;
    }
    notifier.roll();
  }

  /// Appelé par [ShakeDetector] : équivaut à un tap sur le bouton "Lancer"
  /// actuellement affiché, uniquement quand ce geste a un sens sans
  /// ambiguïté — jamais pendant le tour d'une IA, sur un craque déjà
  /// affiché, ou tant que cet écran n'est pas la route au premier plan
  /// (partie en pause, écran de paramètres ouvert...). Ignore volontairement
  /// le choix de main héritée (`activeTurn == null`) : sa propre popup (voir
  /// [_showInheritedHandDialog]) propose déjà deux actions bien distinctes
  /// entre lesquelles secouer ne permettrait pas de choisir sans ambiguïté.
  void _handleShake() {
    if (!mounted || widget.replayMode || widget.tutorial != null) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final engine = ref.read(gameProvider);
    if (engine == null || engine.gameOver || engine.activeTurn == null) return;
    if (ref.read(gameProvider.notifier).isObservedTurn(engine.currentPlayerIndex)) return;
    final turn = engine.activeTurn!;
    if (turn.busted) return;
    // Comme le bouton : pas de nouveau lancer tant que les dés roulent.
    if (!_rollSettled || !_rollButtonReady) return;
    _rollForHumanTurn(engine, turn);
  }

  /// Ligne de contrôle unique pour un tour humain, que le joueur soit en
  /// train de choisir combien de 5 garder sur un lancer en attente ou
  /// simplement idle (rien en attente) — même méthode dans les deux cas,
  /// pour que la zone de contrôle garde toujours la même forme (voir
  /// CLAUDE.md, "espace entre main courante et le journal"). Le bouton
  /// "Lancer" porte le pourcentage de chance de marquer au lancer suivant
  /// (dé + %), "Stop" est toujours affiché mais désactivé quand banquer
  /// n'est pas légal, et le pictogramme de recyclage + les boutons radio de
  /// choix des 5 ne sont présents QUE quand un vrai choix existe (sinon la
  /// décision forcée est appliquée directement avec l'action suivante, pas
  /// d'écran "Valider" intermédiaire).
  Widget _buildHumanControlRow(GameEngine engine, TurnState turn) {
    final l10n = AppLocalizations.of(context);
    final pending = turn.pendingRoll;
    final currentTotal = engine.currentPlayer.totalScore;
    // Atteindre exactement 10000 est automatique (voir
    // winningDeclineFivesCount) : ni le choix des 5 ni "Lancer" ne doivent
    // alors rester actionnables, ou un tap pourrait s'en détourner avant que
    // le déclenchement automatique (_scheduleAutoAdvanceIfNeeded) n'ait joué —
    // la garde affichée est alors forcée à cette valeur, "Stop" restant la
    // seule issue (il suffit d'accélérer le délai, voir _skipPendingAction).
    final winningDecline = pending == null
        ? null
        : winningDeclineFivesCount(turn, pending, currentTotal: currentTotal);
    // Idem sans lancer en attente : garde déjà appliquée, pile sur 10000,
    // bank restant à faire (reprise, écho en ligne — voir
    // _scheduleAutoAdvanceIfNeeded) — "Lancer" ne doit pas plus y être actionnable.
    final reachedTargetIdle = pending == null && currentTotal + turn.bankedScore == winningScore;
    // La désactivation elle-même attend `_rollSettled` : sinon elle trahirait
    // d'avance, pendant que les dés roulent encore, que CE lancer gagne — le
    // même suspense que pour "Stop" juste en dessous.
    final forcedWin = (winningDecline != null || reachedTargetIdle) && _rollSettled;
    final canChoose = pending != null &&
        (winningDecline == null || !_rollSettled) &&
        _hasRealChoice(turn, pending, currentTotal: currentTotal);
    final fives = pending?.declinableFives;
    final minKeep = pending != null ? minKeepableFives(pending) : 0;
    // Garder plus que cette borne ferait dépasser 10000 : ces options ne sont
    // pas proposées du tout (voir maxKeepableFives).
    final maxKeep = pending != null ? maxKeepableFives(turn, pending, currentTotal: currentTotal) : 0;
    final selectedKeep = _selectedKeep.clamp(minKeep, maxKeep < minKeep ? minKeep : maxKeep);
    final declineCount = pending == null
        ? 0
        : winningDecline ?? (fives?.diceCount ?? 0) - selectedKeep;

    // État hypothétique si la sélection en cours était appliquée (ou déjà
    // décidé si aucun lancer en attente) : sert à la fois au pourcentage du
    // bouton "Lancer" et à la légalité de "Stop" — évite un écran "Valider"
    // séparé de la décision de continuer/s'arrêter.
    final effective = pending != null
        ? applyKeepDecision(turn, declineFivesCount: declineCount)
        : turn;
    final bankAttempt = tryBank(
      effective,
      minimumRequired: engine.minimumForCurrentPlayer,
      currentTotal: engine.currentPlayer.totalScore,
      isFinalRound: engine.isInFinalRound,
    );
    // mustContinue doit refléter l'état hypothétique (`effective`), pas
    // l'état déjà commité (`turn`) : tant qu'un lancer reste en attente sans
    // choix réel, la décision de garde n'a pas encore été appliquée côté
    // moteur, donc `turn.mustContinue` est toujours celui d'AVANT ce lancer
    // (un tour de retard sur les dés chauds qui viennent d'être complétés).
    final rollLabel = effective.mustContinue
        ? l10n.logHotDiceMessage
        : _rollLabel(effective.diceToRoll, effective.extendedValues);

    void onRoll() => _rollForHumanTurn(engine, turn);

    void onStop() => ref.read(gameProvider.notifier).stopTurn(declineFivesCount: declineCount);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // "Main pleine" et "dépasserait 10000" ont désormais leur propre
        // entrée dans le journal de partie (voir logHotDiceMessage, déjà
        // repris comme libellé du bouton Lancer ci-dessous, et _logBust)
        // plutôt qu'un bandeau ici : cette zone ne doit jamais changer de
        // forme selon la raison pour laquelle on ne peut pas (encore)
        // s'arrêter. Les autres raisons (score insuffisant, finirait sur
        // 50...) restent expliquées ici, le bouton Stop étant alors
        // simplement absent plutôt que désactivé (voir plus bas).
        // La ligne est toujours là, vide sans message : la barre garde la même
        // hauteur (voir [_messageLine]).
        _messageLine(
          pending == null &&
                  !effective.mustContinue &&
                  !bankAttempt.success &&
                  bankAttempt.reason != BankFailureReason.notRolledYet
              ? _failureMessage(l10n, bankAttempt)
              : null,
        ),
        _controlRow(
          // Stop (encaisser) n'apparaît que lorsqu'il est actif : s'arrêter est
          // légal, et les dés sont immobilisés (`_rollSettled`, comme les scores
          // affichés) — le voir apparaître pendant que les dés roulent encore
          // révélerait d'avance que le lancer marque assez pour s'arrêter, le
          // suspense serait gâché. Sans lancer en attente, `_rollSettled` est
          // déjà vrai : rien ne change pour l'état au repos. Son absence ne
          // déplace pas "Lancer", toujours au centre (voir [_controlRow]).
          leading: bankAttempt.success && _rollSettled && _tutorialAllows(engine, TutorialTarget.stop)
              ? KeyedSubtree(
                  key: widget.tutorial?.keyFor(TutorialTarget.stop),
                  child: _stopButton(onPressed: _guarded(onStop)),
                )
              : null,
          primary: KeyedSubtree(
            key: widget.tutorial?.keyFor(TutorialTarget.roll),
            child: _rollButton(
              // Inerte tant que les dés roulent (`_rollSettled`) : l'inertie brève d'après une
              // transition (`_guarded`, 300 ms) ne couvre pas toute l'animation du lancer, et le
              // bouton se réactivait avant que le résultat soit effectif.
              onPressed: !forcedWin && _rollSettled && _rollButtonReady && _tutorialAllows(engine, TutorialTarget.roll)
                  ? _guarded(onRoll)
                  : null,
              label: rollLabel,
            ),
          ),
          // Le dé de recyclage, de même, n'apparaît que lorsqu'il y a des 5 à
          // échanger.
          trailing: canChoose && _tutorialAllows(engine, TutorialTarget.exchange)
              ? KeyedSubtree(
                  key: widget.tutorial?.keyFor(TutorialTarget.exchange),
                  child: _exchangeControl(
                    value: selectedKeep,
                    minKeep: minKeep,
                    maxKeep: maxKeep,
                    fivesCount: fives?.diceCount ?? 0,
                    potentialFor: (keep) => currentTotal + turn.bankedScore + _previewPoints(pending, keep),
                  ),
                )
              : null,
        ),
      ],
    );
  }

  /// La ligne de message au-dessus de la barre d'action (pourquoi on ne peut
  /// pas encore s'arrêter, voir [_buildHumanControlRow]). Elle est toujours
  /// réservée, vide quand il n'y a rien à dire (une espace insécable donne la
  /// hauteur d'une ligne de texte) : la barre ne change pas de hauteur quand le
  /// message apparaît ou disparaît.
  /// La ligne vide est exclue de la s\u00E9mantique : un lecteur d'\u00E9cran ne doit
  /// pas s'arr\u00EAter sur un blanc invisible au-dessus des boutons.
  Widget _messageLine(String? message) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ExcludeSemantics(
      excluding: message == null,
      child: Text(
        message ?? '\u00A0',
        textAlign: TextAlign.center,
        style: TextStyle(color: TableColors.of(context).muted),
      ),
    ),
  );

  /// [row] sous une ligne de message vide : la même hauteur qu'une barre
  /// d'action de tour humain (voir [_messageLine]).
  Widget _withMessageLine(Widget row) =>
      Column(mainAxisSize: MainAxisSize.min, children: [_messageLine(null), row]);

  /// Gabarit unique de la ligne de contrôle, partagé par TOUS les tours —
  /// humain, IA, main héritée. Le bouton principal reste toujours à la même
  /// position, aligné à gauche, à sa largeur fixe ([_controlButtonWidth])
  /// pour ne pas changer de taille selon son libellé ; les commandes annexes
  /// apparaissent à sa droite, à la demande, sans jamais le déplacer. Passer
  /// par ce seul gabarit est ce qui garantit qu'un tour IA ne se présente pas
  /// autrement qu'un tour humain (emplacement, taille, alignement).
  /// [leading] et [trailing] désignent des RÔLES, pas des côtés : le premier
  /// est la commande d'arrêt, le second l'option du tour (échange des 5,
  /// "Refuser"). Quel côté chacun occupe dépend du réglage droitier/gaucher
  /// (voir [AppSettings.rightHanded]), qui les intervertit ici, en un seul
  /// endroit, pour tous les tours.
  Widget _controlRow({
    Widget? leading,
    required Widget primary,
    Widget? trailing,
  }) {
    // La latéralité du joueur du siège courant l'emporte sur le réglage
    // d'appareil, qui ne sert plus que de repli (bot, partie antérieure à la
    // base de joueurs). Voir [currentSeatRightHandedProvider].
    final rightHanded = ref.watch(currentSeatRightHandedProvider);
    final left = rightHanded ? trailing : leading;
    final right = rightHanded ? leading : trailing;
    return SizedBox(
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Les deux côtés prennent une part égale de la largeur restante :
          // c'est ce qui garde le bouton principal exactement au centre, quelle
          // que soit la taille de ce qui l'encadre — et donc au même endroit
          // d'un tour à l'autre, humain comme IA.
          Expanded(
            child: Align(alignment: Alignment.topLeft, child: left ?? const SizedBox.shrink()),
          ),
          primary,
          Expanded(
            child: Align(alignment: Alignment.topRight, child: right ?? const SizedBox.shrink()),
          ),
        ],
      ),
    );
  }

  /// Le nombre de 5 gardés que l'autre joueur en ligne a sélectionné sur le
  /// lancer en attente de [engine] (voir `onlineKeepSelectionProvider`), borné
  /// comme le sélecteur ; nul si ce n'est pas son tour, si rien n'a été
  /// sélectionné, ou si la sélection date d'un autre lancer.
  int? _remoteSelectedKeep(GameEngine engine) {
    final notifier = ref.read(gameProvider.notifier);
    final turn = engine.activeTurn;
    final analysis = turn?.pendingRoll;
    if (turn == null || analysis == null || turn.busted || !notifier.isRemotePlayer(engine.currentPlayerIndex)) {
      return null;
    }
    final selection = ref.read(onlineKeepSelectionProvider);
    if (selection == null || selection.seq != notifier.onlineActionCount) return null;
    final minKeep = minKeepableFives(analysis);
    final maxKeep = maxKeepableFives(turn, analysis, currentTotal: engine.currentPlayer.totalScore);
    final keep = (analysis.declinableFives?.diceCount ?? 0) - selection.declineFivesCount;
    return keep.clamp(minKeep, maxKeep < minKeep ? minKeep : maxKeep);
  }

  /// Le joueur change le nombre de 5 qu'il garde. En ligne, les autres joueurs
  /// le voient aussitôt (voir [GameNotifier.shareKeepSelection]) : leur écran
  /// suit la même sélection, score de la main compris.
  void _changeSelectedKeep(int keep) {
    setState(() => _selectedKeep = keep);
    final roll = ref.read(gameProvider)?.activeTurn?.pendingRoll;
    if (roll == null) return;
    ref.read(gameProvider.notifier).shareKeepSelection((roll.declinableFives?.diceCount ?? 0) - keep);
  }

  /// Le bouton de recyclage — l'échange de dés — à côté de la ligne de contrôle.
  /// Un tap ouvre, dans une bulle de bande dessinée au-dessus de lui, tous les
  /// choix de garde possibles — « Ignorer le cinq », « Garder un seul cinq »,
  /// « Garder tous les cinq »… —, chacun suivi du total potentiel qu'il donnerait
  /// (voir [_keepChoiceLabel]) ; toucher l'un le choisit. Toujours présent, pour
  /// que la ligne ne change pas de forme, mais inerte tant qu'aucun choix réel
  /// ne se pose.
  ///
  /// Les bornes sont assainies ici : [maxKeep] peut tomber sous [minKeep] quand
  /// garder le minimum dépasserait déjà 10000. [fivesCount] est le nombre de 5
  /// déclinables du lancer, [potentialFor] le total potentiel pour un nombre de
  /// 5 gardés.
  Widget _exchangeControl({
    required int value,
    required int minKeep,
    required int maxKeep,
    required int fivesCount,
    required int Function(int keep) potentialFor,
  }) {
    final highest = maxKeep < minKeep ? minKeep : maxKeep;
    final current = value.clamp(minKeep, highest);
    final l10n = AppLocalizations.of(context);

    // Un dé de la taille du dé Stop ([_stopButton]). Il n'est affiché que
    // lorsqu'il est actif ; seul le verrou bref d'après une transition
    // (`_controlsLocked`) le rend un instant inerte.
    return Builder(
      builder: (buttonContext) => ActionDie.uniform(
        kind: ActionDieKind.exchange,
        mark: const DieMark.icon(Icons.recycling),
        color: _exchangeDieColor,
        ink: Colors.white,
        size: _actionDieSize,
        // Inerte seulement le temps du verrou ([_controlsLocked]) : il garde ses
        // couleurs, ou il clignoterait grisé à chaque transition.
        dimmed: false,
        onPressed: !_controlsLocked
            ? () async {
                final picked = await showChoiceBubble(
                  context,
                  buttonContext,
                  selectedId: '$current',
                  choices: [
                    for (var keep = minKeep; keep <= highest; keep++)
                      (id: '$keep', text: '${_keepChoiceLabel(l10n, keep, fivesCount)} · ${potentialFor(keep)}'),
                  ],
                );
                if (picked != null && mounted) _changeSelectedKeep(int.parse(picked));
              }
            : null,
        caption: l10n.actionExchange,
        tooltip: l10n.exchangeFivesTooltip,
      ),
    );
  }

  /// Le libellé de garder [keep] des [fivesCount] 5 déclinables : « Ignorer le
  /// cinq » / « Ignorer tous les cinq » pour aucun ; « Garder le cinq » (un seul
  /// 5 en jeu) ou « Garder un seul cinq » pour un ; « Garder tous les cinq » pour
  /// tous ; « Garder N cinq » entre les deux (plus de deux 5, rare).
  static String _keepChoiceLabel(AppLocalizations l10n, int keep, int fivesCount) {
    if (keep == 0) return fivesCount == 1 ? l10n.exchangeIgnoreOne : l10n.exchangeIgnoreAll;
    if (fivesCount == 1) return l10n.exchangeKeepOne;
    if (keep == fivesCount) return l10n.exchangeKeepAll;
    if (keep == 1) return l10n.exchangeKeepSingle;
    return l10n.exchangeKeepCount(keep);
  }

  /// Le dé Stop : or, un dollar sur toutes ses faces — il encaisse les
  /// points de la main courante —, « Encaisser » écrit dessous.
  /// N'est affiché que lorsque s'arrêter est possible.
  Widget _stopButton({required VoidCallback? onPressed}) {
    return ActionDie.uniform(
      kind: ActionDieKind.stop,
      mark: const DieMark.icon(Icons.attach_money),
      color: _stopDieColor,
      ink: Colors.white,
      size: _actionDieSize,
      caption: AppLocalizations.of(context).actionBank,
      tooltip: AppLocalizations.of(context).stopButton,
      // Comme le dé de recyclage : inerte seulement le temps du verrou
      // ([_controlsLocked]), sans être grisé.
      dimmed: false,
      onPressed: onPressed,
    );
  }

  String _failureMessage(AppLocalizations l10n, BankAttempt attempt) {
    switch (attempt.reason) {
      case BankFailureReason.belowMinimum:
        return l10n.failureBelowMinimum;
      case BankFailureReason.endsIn50:
        return l10n.failureEndsIn50;
      case BankFailureReason.mustContinueHotDice:
        return l10n.failureMustContinueHotDice;
      case BankFailureReason.notRolledYet:
        return l10n.failureNotRolledYet;
      case BankFailureReason.wouldMakeWinningImpossible:
        return l10n.failureWouldMakeWinningImpossible;
      case BankFailureReason.mustContinueFinalRound:
        return l10n.failureMustContinueFinalRound;
      case null:
        return '';
    }
  }

  Color? _diceColor(int index) =>
      diceBodyColorFor(ref.watch(settingsProvider).diceColorMode, index);

  /// Libellé d'un bouton qui lance les dés : la probabilité de marquer quand
  /// l'option est active (voir [AppSettings.showProbabilities], désactivée par
  /// défaut), sinon un simple "Lancer".
  String _rollLabel(int diceCount, Set<int> extendedValues) =>
      ref.watch(settingsProvider).showProbabilities
          ? _scorePercentLabel(diceCount, extendedValues)
          : AppLocalizations.of(context).rollButton;

  /// Pourcentage nu "76 %" posé sous une icône d'action de la popup de main
  /// héritée, vide quand l'option est désactivée. Lu avec `ref.read` : la
  /// popup est une route à part, construite hors de notre `build`.
  String _percentCaption(int diceCount, Set<int> extendedValues) =>
      ref.read(settingsProvider).showProbabilities
          ? _scorePercentLabel(diceCount, extendedValues)
          : '';
}

/// Construit une rangée d'exactement [count] dés qui tient toujours sur une
/// seule ligne. La taille est calculée pour [_diceRowReferenceCount] dés
/// (jamais en dessous de 40px, jamais au-dessus de la taille par défaut) —
/// PAS pour [count] : la taille d'un dé doit rester la même quel que soit le
/// nombre de dés affichés dans la rangée (1 dé n'est pas plus gros qu'une
/// main pleine), donc toujours calculée comme si les 5 dés y étaient, la
/// taille "idéale". Adaptée à la fois à la largeur de l'écran et à son
/// orientation.
const int _diceRowReferenceCount = 5;

/// Place occupée horizontalement par un dé en plus de son côté : sa marge
/// propre, de chaque côté (voir [DieWidget.margin]).
const double _dieMargin = DieWidget.margin * 2;

/// Part de sa place qu'un dé garde dans une rangée de dés d'un même lancer
/// (main courante, popups) : le cube 3D n'occupe qu'un peu plus de la moitié de
/// la case du dé, si bien qu'à pleine largeur deux voisins paraissaient très
/// éloignés. Les cases se chevauchent donc d'autant (le dessin déborde, sans
/// rien rogner), et le cadre du lancer se resserre avec elles.
const double _sameRollSpacing = 0.7;

/// Idem en hauteur : le cadre du lancer épouse le cube au lieu de la case
/// entière, dont il dépassait nettement en haut et en bas.
const double _sameRollHeight = 0.78;

/// [die] dans une rangée de dés d'un même lancer : sa place est réduite à
/// [_sameRollSpacing] en largeur et [_sameRollHeight] en hauteur, le dé restant
/// centré dessus.
Widget _tightDie(Widget die) => Align(widthFactor: _sameRollSpacing, heightFactor: _sameRollHeight, child: die);

const double _minDieSize = 40.0;

/// Côté d'un dé pour une largeur disponible donnée, de sorte que
/// [_diceRowReferenceCount] dés tiennent toujours sur une seule ligne. Sert
/// aussi bien à construire la rangée qu'à dimensionner la hauteur des zones
/// qui l'accueillent (voir `_diceZoneHeight`), pour qu'aucune n'ait de place
/// perdue au-dessus ou en dessous des dés.
double _fittedDieSize(double availableWidth) {
  final available = availableWidth.isFinite
      ? availableWidth
      : DieWidget.defaultSize * _diceRowReferenceCount;
  return ((available / _diceRowReferenceCount) - _dieMargin)
      .clamp(_minDieSize, DieWidget.defaultSize);
}

/// Un dé du dernier lancer, tel que la piste le montrait (voir
/// `_GameScreenState._leftover`) : [shown] faux pour ceux que la garde a déjà
/// posés dans la main, dont la place reste vide.
class _LeftoverDie {
  final int value;
  final DieVisualState state;

  /// Rang du dé dans le lancer (sa place, sa couleur en mode panaché).
  final int index;
  final bool shown;
  final int restSeed;

  const _LeftoverDie({
    required this.value,
    required this.state,
    required this.index,
    required this.shown,
    required this.restSeed,
  });
}

/// Corps des zones "Piste" et "Main courante" : réserve exactement la hauteur
/// d'une rangée de dés à la taille que ceux-ci auront pour la largeur
/// disponible, quel que soit le contenu (dés, ou zone vide) — les zones ne
/// changent donc jamais de hauteur d'un état du tour à l'autre, sans pour
/// autant réserver la place d'un dé plus gros que celui réellement affiché.
class _DiceZoneBody extends StatelessWidget {
  final Widget child;

  const _DiceZoneBody({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: _fittedDieSize(constraints.maxWidth) + _dieMargin,
        // Toujours à gauche : les dés gardent la même place d'une zone à
        // l'autre et d'un lancer à l'autre (pas de saut quand la rangée
        // change de largeur).
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
  }
}

/// Le seul trait du liseré d'un lancer, peint en surimpression : il ne prend
/// aucune place dans la mise en page — la rangée remplit déjà toute la largeur
/// disponible (voir [_fittedDieSize]), y ajouter la moindre épaisseur
/// rétrécirait les dés — et se pose dans la marge propre des dés (voir
/// [DieWidget.margin]).
///
/// Le retrait latéral détache deux liserés voisins : les paquets se touchent,
/// leurs traits se confondraient sinon en un seul. Le même retrait en hauteur
/// dégage l'étiquette incrustée de la zone, dont le liseré frôlait le trait.
///
/// Ce retrait vaut exactement la marge d'un dé (voir [DieWidget.margin]) : le
/// trait vient donc se poser sur la boîte des dés, sans jamais mordre dessus.
class _RollFrameBorder extends StatelessWidget {
  const _RollFrameBorder({super.key});

  static const double _inset = DieWidget.margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(_inset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

/// Liseré autour des dés issus d'un même lancer déjà validé, pour distinguer
/// les lancers successifs qui composent la main courante.
class _KeptRollFrame extends StatelessWidget {
  final Widget child;

  const _KeptRollFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [child, const Positioned.fill(child: _RollFrameBorder())],
    );
  }
}

/// Découpe les dés gardés en paquets, un par lancer d'origine (voir
/// [KeptDie.rollIndex]) : ils s'accumulent lancer après lancer, les dés d'un
/// même lancer sont donc toujours contigus.
List<List<KeptDie>> _keptDiceByRoll(List<KeptDie> kept) {
  final batches = <List<KeptDie>>[];
  for (final d in kept) {
    if (batches.isEmpty || batches.last.first.rollIndex != d.rollIndex) {
      batches.add(<KeptDie>[]);
    }
    batches.last.add(d);
  }
  return batches;
}

/// États d'affichage des dés déjà mis de côté : leur mise en évidence
/// habituelle, la même dans les popups que dans la zone "Main courante".
List<DieVisualState> _keptDiceStates(List<KeptDie> kept) => [
      for (final d in kept) d.isExtended ? DieVisualState.extended : DieVisualState.kept,
    ];

/// Un bloc de dés d'une rangée de popup : encadré d'un liseré quand il forme
/// un lancer à part entière (voir [_KeptRollFrame]), nu sinon.
class _PopupDiceGroup {
  final List<int> values;
  final List<DieVisualState> states;
  final bool framed;

  const _PopupDiceGroup({required this.values, required this.states}) : framed = false;

  /// Les dés gardés d'un même lancer, que leur liseré rassemble.
  _PopupDiceGroup.kept(List<KeptDie> kept)
      : values = [for (final d in kept) d.value],
        states = _keptDiceStates(kept),
        framed = true;
}

/// Une rangée de dés dans une popup : les dés hérités sous le score annoncé
/// (le joueur voit sur quoi porte le choix au lieu de se fier au seul total),
/// ou ce que le craque emporte (voir [_showBustDialog]).
///
/// Ils tiennent toujours sur une seule ligne, quitte à rétrécir : une popup est
/// bien plus étroite que les zones de l'écran de jeu, et la rangée s'y ajuste
/// au lieu de déborder. Les liserés n'y changent rien, n'occupant aucune place
/// (voir [_RollFrameBorder]).
class _PopupDiceRow extends StatelessWidget {
  final List<_PopupDiceGroup> groups;
  final DiceColorMode colorMode;

  const _PopupDiceRow({required this.groups, required this.colorMode});

  /// Taille de confort, jamais dépassée même quand la place ne manque pas :
  /// ces dés informent, ils ne sont pas le sujet principal de la popup.
  static const double _maxSize = 56.0;

  /// Largeur que la rangée ne dépasse jamais, quel que soit le nombre de dés :
  /// les dés rétrécissent à la place. Tenir cette largeur d'avance évite un
  /// `LayoutBuilder`, qui ne sait pas répondre aux mesures intrinsèques dont
  /// [AlertDialog] a besoin pour dimensionner son contenu.
  static const double _maxRowWidth = 240.0;

  @override
  Widget build(BuildContext context) {
    final total = groups.fold<int>(0, (n, g) => n + g.values.length);
    final size = ((_maxRowWidth / (total * _sameRollSpacing)) - DieWidget.margin * 2).clamp(14.0, _maxSize);

    var position = 0;
    var framedCount = 0;
    final children = <Widget>[];
    for (final group in groups) {
      final dice = <Widget>[];
      for (var i = 0; i < group.values.length; i++) {
        dice.add(
          _tightDie(
            DieWidget(
              value: group.values[i],
              state: group.states[i],
              bodyColor: diceBodyColorFor(colorMode, position),
              size: size,
            ),
          ),
        );
        position++;
      }
      final row = Row(mainAxisSize: MainAxisSize.min, children: dice);
      children.add(
        group.framed
            ? _KeptRollFrame(key: ValueKey('popup-roll-frame-${framedCount++}'), child: row)
            : row,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }
}

Widget _fittedDiceRow(
  int count,
  Widget Function(int index, double size) builder, {
  bool isAiTurn = false,
  Key? key,
}) {
  if (count == 0) return const SizedBox.shrink();
  return LayoutBuilder(
    key: key,
    builder: (context, constraints) {
      // Même taille pour tous les dés, qu'ils soient les miens ou ceux d'un adversaire.
      final size = _fittedDieSize(constraints.maxWidth);
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [for (var i = 0; i < count; i++) builder(i, size)],
      );
    },
  );
}


/// Le minuteur d'un bouton de popup : une bordure qui se remplit, tour complet à la fin de
/// [duration], puis [onElapsed] (la popup se ferme toute seule). Une durée nulle : pas de
/// minuteur, [child] seul.
///
/// Le minuteur s'arrête tant que la popup n'est plus la route du dessus (la grille ou la
/// courbe consultées par-dessus) : il ne doit ni se terminer ni dépiler l'écran consulté à
/// sa place, et reprend où il en était au retour.
class _TimerRing extends StatefulWidget {
  final Duration duration;
  final VoidCallback onElapsed;
  final Color color;
  final Color trackColor;
  final Widget child;

  const _TimerRing({
    required this.duration,
    required this.onElapsed,
    required this.color,
    required this.trackColor,
    required this.child,
  });

  @override
  State<_TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<_TimerRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _watch;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.duration <= Duration.zero) return;
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) widget.onElapsed();
    });
    _controller.forward();
    _watch = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      final onTop = ModalRoute.of(context)?.isCurrent ?? true;
      if (!onTop && _controller.isAnimating) {
        _controller.stop();
      } else if (onTop && !_controller.isAnimating && !_controller.isCompleted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _watch?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.duration <= Duration.zero) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => CustomPaint(
        foregroundPainter: _RingPainter(
          progress: _controller.value,
          color: widget.color,
          trackColor: widget.trackColor,
        ),
        child: Padding(padding: const EdgeInsets.all(7), child: child),
      ),
      child: widget.child,
    );
  }
}

/// L'anneau de [_TimerRing] : un cercle de fond, et l'arc rempli depuis le haut dans le
/// sens des aiguilles d'une montre.
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  const _RingPainter({required this.progress, required this.color, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    const width = 4.0;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - width / 2 - 1);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.trackColor != trackColor;
}

/// Pour les tests seulement : impose la durée du minuteur de la popup de craque à la place du
/// réglage. `pumpAndSettle` laisse courir l'anneau jusqu'au bout, et la popup se refermerait
/// seule au milieu d'un test qui l'inspecte : la suite le coupe (voir `flutter_test_config.dart`),
/// les tests du minuteur le rallument.
@visibleForTesting
int? debugBustPopupTimerSeconds;

/// Ce que le joueur choisit en quittant une partie en ligne (annuler = pas de choix).
enum _OnlineExit { pause, leave }

/// Fait défiler [child] en lui donnant au moins la hauteur disponible, pour
/// qu'une `Column(spaceBetween)` répartisse ce qui reste.
///
/// [child] est construit par l'appelant, dans son `build` : le `LayoutBuilder`
/// ne fait que l'envelopper. Construit dans son `builder` (qui tourne pendant
/// la mise en page), chaque `ref.watch` du corps serait fermé à chaque
/// reconstruction de l'écran, puis rouvert.
class _FillAvailableHeight extends StatelessWidget {
  const _FillAvailableHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );
}

/// Ne rétrécit jamais : garde la plus grande hauteur que son enfant a eue,
/// l'enfant posé en bas de cette hauteur. Pour la barre d'action de l'écran de
/// jeu, dont la hauteur varie selon l'état (vide pendant le choix de la main
/// héritée, message sur deux lignes…) : la piste et la main, réparties autour
/// d'elle, ne bougent pas à chaque changement. La hauteur gardée vit avec
/// l'objet de rendu, c'est-à-dire avec l'écran.
class _StableHeight extends SingleChildRenderObjectWidget {
  const _StableHeight({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStableHeight();
}

class _RenderStableHeight extends RenderShiftedBox {
  _RenderStableHeight() : super(null);

  double _height = 0;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(constraints.minWidth, _height));
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    _height = math.max(_height, child.size.height);
    size = constraints.constrain(Size(child.size.width, _height));
    (child.parentData! as BoxParentData).offset = Offset(0, size.height - child.size.height);
  }

  // La même hauteur gardée pour la mise en page « à sec » et les hauteurs
  // intrinsèques que pour la vraie : RenderShiftedBox n'implémente pas la
  // première, et lirait les secondes sur l'enfant seul.
  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final childSize = child?.getDryLayout(constraints) ?? Size(constraints.minWidth, 0);
    return constraints.constrain(Size(childSize.width, math.max(_height, childSize.height)));
  }

  @override
  double computeMinIntrinsicHeight(double width) => math.max(_height, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(_height, super.computeMaxIntrinsicHeight(width));
}
