import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/ai/ai_profiles.dart';
import '../game/ai/ai_strategy.dart';
import '../game/ai/ai_turn.dart';
import '../game/game_engine.dart';
import '../game/game_recording.dart';
import '../game/dice_roll.dart';
import '../game/game_setup.dart';
import '../game/turn_result.dart';
import '../game/turn_state.dart';
import '../game/tutorial.dart';
import 'game_save_store.dart';
import 'player_statistics.dart';

export '../game/game_setup.dart' show GameSetup;

final gameProvider = NotifierProvider<GameNotifier, GameEngine?>(GameNotifier.new);

/// Ce qui relie la partie à l'écran à un serveur, quand elle se joue en ligne
/// (voir `online_providers.dart`) : qui je suis dans le salon, l'ordre de jeu
/// que le départage a fixé, et où envoyer mes coups. Un joueur en ligne ne joue
/// jamais lui-même : il DEMANDE un coup, et le serveur, qui tire les dés et
/// arbitre, le renvoie à tous.
class OnlineGameLink {
  /// Mon siège dans le salon (avant départage) ; nul quand je ne fais que
  /// regarder la partie (voir `spectateFeature`) : tous les tours sont alors
  /// ceux des autres.
  final int? mySeat;

  /// Le siège d'origine de chaque joueur, dans l'ordre de jeu.
  final List<int> playOrder;

  final void Function(GameActionType intent, Map<String, dynamic> params) sendIntent;

  /// Ma fiche (mon profil), rattachée à mon siège : ma latéralité s'applique à
  /// mon tour, et la partie archivée compte pour elle par son identifiant, même
  /// quand mon pseudo est un surnom. Nul sans profil (tests).
  final String? myProfileId;

  /// Fait voir aux autres joueurs ma sélection de 5 en cours, avant que je la
  /// valide (voir [GameNotifier.shareKeepSelection]). Nul sans session (tests).
  final void Function(int declineFivesCount)? sendSelection;

  const OnlineGameLink({
    required this.mySeat,
    required this.playOrder,
    required this.sendIntent,
    this.myProfileId,
    this.sendSelection,
  });

  /// Vrai quand je regarde la partie sans y jouer.
  bool get isSpectating => mySeat == null;

  /// Mon index de joueur dans le moteur ; -1 quand je regarde sans jouer.
  int get myEngineIndex => mySeat == null ? -1 : playOrder.indexOf(mySeat!);
}

/// Où en est le rejeu : [turn] tours de joueur déjà joués, sur [count] que
/// compte la partie. Sert de valeur et de borne au curseur du rejeu.
class ReplayProgress {
  final int turn;
  final int count;

  const ReplayProgress({required this.turn, required this.count});
}

class GameNotifier extends Notifier<GameEngine?> {
  /// Config courante, dans l'ordre de jeu réordonné (index 0 = vainqueur du
  /// départage) — sert aux lookups IA/auto par index de joueur courant.
  GameSetup? _setup;

  /// Config d'origine, telle que saisie avant le départage (non réordonnée)
  /// — c'est elle qui doit être persistée : `replayGame` réordonne lui-même
  /// une fois le départage rejoué, donc persister la version déjà réordonnée
  /// la ferait réordonner une seconde fois à la reprise.
  GameSetup? _originalSetup;

  int? _seed;
  Random? _random;
  String? _alias;
  DateTime? _createdAt;
  DateTime? _enteredPlayAt;
  final List<GameAction> _actions = [];

  /// Non nul quand la partie se joue en ligne ([startOnlineGame]).
  OnlineGameLink? _online;

  @override
  GameEngine? build() => null;

  bool get isOnline => _online != null;
  OnlineGameLink? get onlineLink => _online;

  /// Vrai quand une partie locale est à l'écran et pas finie : la session en
  /// ligne ne doit alors ni y écrire ni la remplacer de sa propre initiative
  /// (le moteur, le journal et la sauvegarde de cette partie sont les siens).
  bool get hasLiveLocalGame => _online == null && !_isReplay && state != null && !state!.gameOver;

  /// Vrai quand c'est à moi de jouer en ligne (toujours vrai hors ligne : le
  /// tour de l'appareil est alors celui de qui le tient). Faux une fois la
  /// partie finie.
  bool get isMyOnlineTurn {
    final link = _online;
    final engine = state;
    if (link == null) return true;
    return engine != null && !engine.gameOver && engine.currentPlayerIndex == link.myEngineIndex;
  }

  /// Nombre d'actions du journal en ligne déjà appliquées : le rang attendu de
  /// la prochaine action du serveur.
  int get onlineActionCount => _actions.length;

  /// Seed/config d'origine/journal d'actions de la partie en cours, pour
  /// dériver le journal de partie affiché à l'écran (voir
  /// `game_screen.dart`, `_seedLogFromHistory`) — mêmes valeurs que celles
  /// écrites dans le `.run`, exposées en lecture seule. Toutes nulles/vides
  /// hors partie persistée (ex: `debugLoadState` en test, ou mode rejeu).
  int? get seed => _seed;
  GameSetup? get originalSetup => _originalSetup;

  /// Journal complet (seed, config d'origine, toutes les actions) de la partie
  /// actuellement à l'écran, qu'elle soit jouée ou rejouée — de quoi en
  /// reconstruire la courbe des scores et les statistiques (voir
  /// `score_series.dart`, `game_statistics.dart`). Nul quand aucun journal
  /// n'existe (état chargé par `debugLoadState`).
  ///
  /// Un point d'entrée unique, pour ne jamais lire `seed`/`actions` à la
  /// main : en rejeu ils ne décrivent PAS la partie affichée (voir
  /// [startGameReplay], qui les vide), et les recoller à la main ferait
  /// tracer la courbe d'une autre partie.
  SavedGame? get gameRecord {
    if (_replaySource != null) return _replaySource;
    // En ligne il n'y a pas de seed (le serveur seul la connaît) : le journal
    // porte les faces de chaque lancer, ce qui suffit à le rejouer.
    if (_online != null) {
      return SavedGame.online(
        names: _originalSetup!.playerNames,
        actions: _actions,
        mySeat: _online!.mySeat,
        myProfileId: _online!.myProfileId,
      );
    }
    if (_seed == null || _originalSetup == null) return null;
    return _currentSavedGame();
  }

  /// Le run archivé dont le rejeu est en cours, tel que lu sur disque : seul
  /// endroit où son journal est entier, [GameRecordingHandoff] n'en
  /// transmettant que la fin, après le départage.
  SavedGame? _replaySource;

  /// Config réordonnée par le départage — celle qu'indexent
  /// `currentPlayerIndex` et consorts (voir [currentSeatRightHandedProvider]).
  GameSetup? get orderedSetup => _setup;
  List<GameAction> get actions => List.unmodifiable(_actions);

  bool isAiPlayer(int index) => _setup?.isAi(index) ?? false;

  /// Vrai quand, en ligne, le joueur [index] est quelqu'un d'autre que moi : je
  /// regarde son tour sans pouvoir y toucher.
  bool isRemotePlayer(int index) => _online != null && index != _online!.myEngineIndex;

  /// Vrai quand le tour du joueur [index] se joue sans moi : un bot, ou un
  /// autre joueur en ligne. L'écran n'y propose aucune commande ni popup.
  bool isObservedTurn(int index) => isAiPlayer(index) || isRemotePlayer(index);

  /// Vrai si les actions du joueur [index] doivent se valider seules après
  /// le délai réglé dans les préférences (sinon elles attendent toujours un
  /// clic manuel sur le bouton, quel que soit ce délai).
  bool isAutoPlayer(int index) => _setup?.isAuto(index) ?? false;

  /// Nombre de joueurs humains dans la partie (les autres sont des bots IA).
  int get humanPlayerCount => (_setup?.playerNames.length ?? 0) - (_setup?.aiPlayers.length ?? 0);

  /// Vrai si passer la main au joueur [index] doit afficher l'écran "passez
  /// l'appareil" : c'est un humain, et il y a plus d'un joueur humain dans la
  /// partie (sinon l'appareil est déjà devant la bonne personne).
  bool shouldShowPassDevice(int index) => _online == null && !isAiPlayer(index) && humanPlayerCount > 1;

  /// Démarre la partie principale une fois le départage résolu. [handoff],
  /// quand fourni (partie réellement jouée, pas un test), transmet la
  /// seed/le générateur/le journal accumulés pendant le départage : voir
  /// [GameRecordingHandoff] pour pourquoi c'est la même instance de
  /// [Random], pas seulement la même seed, qui doit continuer d'être
  /// consommée.
  void startGame(GameSetup setup, {GameRecordingHandoff? handoff}) {
    _setup = setup;
    _isReplay = false;
    _replaySource = null;
    _online = null;
    if (handoff != null) {
      _originalSetup = handoff.originalSetup;
      _seed = handoff.seed;
      _random = handoff.random;
      _alias = handoff.alias;
      _createdAt = handoff.createdAt;
      _actions
        ..clear()
        ..addAll(handoff.actions);
    }
    _enteredPlayAt = DateTime.now();
    _commit(
      GameEngine.newGame(setup.playerNames).startTurn(),
      [GameAction.startTurn(useFullHand: false, at: _enteredPlayAt)],
    );
  }

  /// Démarre une leçon du tutoriel ([lesson]) : [playerName] contre un bot,
  /// dans la situation que la leçon prépare, sur ses dés et non du hasard. Ce
  /// n'est pas une vraie partie : ni seed, ni sauvegarde, ni archive — `_commit`
  /// ne persiste rien sans seed. Le bot, prudent, ne joue que quand la leçon le
  /// prévoit (voir `TutorialLesson.botMayPlay`, appliqué par l'écran de jeu).
  /// Écrase l'état du notifier, qui est celui de la partie à l'écran : à ne
  /// lancer que si aucun autre écran de jeu n'est empilé (voir [endTutorial]).
  void startTutorial(TutorialLesson lesson, {required String playerName, required String botName}) {
    _setup = GameSetup(playerNames: [playerName, botName], aiPlayers: const {1: AiDifficulty.prudent});
    _originalSetup = null;
    _seed = null;
    _alias = null;
    _createdAt = null;
    _enteredPlayAt = null;
    _isReplay = false;
    _replaySource = null;
    _online = null;
    _random = ScriptedRandom(lesson.faces);
    _actions.clear();
    state = lesson.setup(playerName, botName);
  }

  /// Referme le tutoriel : plus aucune partie à l'écran ni de dés scénarisés,
  /// pour que rien ne le prenne pour une partie locale en cours
  /// ([hasLiveLocalGame]) ni que l'accueil affiche ses réglages.
  void endTutorial() {
    _setup = null;
    _random = null;
    _actions.clear();
    state = null;
  }

  /// Reprend une partie en pause : rejoue son journal d'actions (voir
  /// `lib/game/game_recording.dart`) pour reconstruire l'état exact où elle
  /// avait été laissée, puis continue de consommer le même flux aléatoire
  /// pour la suite.
  void resumeFromSave(SavedGame saved) {
    final replay = replayGame(saved.setup, saved.seed, saved.actions);
    assert(
      replay.engine != null,
      'départage pas encore tranché : c\'est lui qu\'il faut reprendre (DiceOffNotifier.resumeFromSave)',
    );

    _setup = replay.orderedSetup;
    _isReplay = false;
    _replaySource = null;
    _online = null;
    _originalSetup = saved.setup;
    _seed = saved.seed;
    _random = replay.random;
    _alias = saved.alias;
    _createdAt = saved.createdAt;
    _enteredPlayAt = saved.enteredPlayAt;
    _actions
      ..clear()
      ..addAll(saved.actions);
    // Borne l'interruption qui vient de s'achever : sans ce marqueur, le temps
    // passé hors du jeu compterait dans la durée active de la partie (voir
    // [activePlayingSecondsFor]). Posé APRÈS `_seed`, dont la persistance
    // dépend.
    _commit(replay.engine!, [GameAction.resume()]);
    // Partie quittée sur le résultat du départage, avant « Commencer la
    // partie » : aucun tour n'a été lancé, et rien ne le lancerait. Le premier
    // tour démarre donc ici, comme l'aurait fait [startGame].
    if (replay.engine!.activeTurn == null) _enteredPlayAt ??= DateTime.now();
    _startTurnIfNoChoice();
  }

  // Rejeu (spectateur) d'un run archivé : lecture seule, aucune écriture —
  // `_seed` n'est jamais posée sur ce chemin, donc `_commit` ne persiste
  // jamais rien.
  bool _isReplay = false;
  List<GameAction> _replayQueue = const [];
  Random? _replayRandom;

  /// Toutes les actions de la partie principale du rejeu (le départage n'en
  /// fait pas partie, on ne le rejoue pas), dont [_replayQueue] est la fin
  /// restant à appliquer.
  List<GameAction> _replayGameActions = const [];

  /// Début de chaque tour dans le journal du run rejoué (voir
  /// [replayTurnStarts]) ; vide sans run source, on ne peut alors pas
  /// naviguer.
  List<int> _replayTurnStarts = const [];

  /// Vrai depuis [startGameReplay] jusqu'à la partie suivante ([startGame],
  /// [resumeFromSave]) : le moteur exposé est alors celui d'un rejeu, que
  /// l'écran de jeu « vivant » resté empilé dessous ne doit pas prendre pour
  /// sa partie (voir `GameScreen`).
  bool get isReplay => _isReplay;
  bool get hasNextReplayAction => _replayQueue.isNotEmpty;

  /// Nombre d'actions du départage en tête du journal du run rejoué : la
  /// partie rejouée commence après.
  int get _replayDiceOffCount => _replaySource == null
      ? 0
      : _replaySource!.actions.length - _replayGameActions.length;

  /// Progression du rejeu en tours de joueur (voir `ReplayProgress`) : le tour
  /// à l'écran, sur le nombre de tours de la partie. Sans run source, ni
  /// progression ni navigation : zéro tour.
  ReplayProgress get replayProgress {
    if (_replayTurnStarts.isEmpty) return const ReplayProgress(turn: 0, count: 0);
    final consumed = _replayDiceOffCount + _replayGameActions.length - _replayQueue.length;
    final started = _replayTurnStarts.where((start) => start <= consumed).length;
    return ReplayProgress(
      turn: started.clamp(1, _replayTurnStarts.length),
      count: _replayTurnStarts.length,
    );
  }

  /// Amène le rejeu au début du tour [turn] (de 1 au nombre de tours), qu'il
  /// soit avant ou après le tour actuel : l'état exact en est reconstruit en
  /// rejouant le journal jusque-là, et le générateur de dés y reprend là où le
  /// journal l'a laissé — la suite du rejeu tombe donc sur les mêmes tirages
  /// que la partie jouée.
  void seekReplay(int turn) {
    final source = _replaySource;
    if (source == null || _replayTurnStarts.isEmpty) return;
    final target = _replayTurnStarts[(turn - 1).clamp(0, _replayTurnStarts.length - 1)];
    final replayed = replayGame(source.setup, source.seed, source.actions.sublist(0, target));
    _replayRandom = replayed.random;
    _replayQueue = _replayGameActions.sublist(target - _replayDiceOffCount);
    state = replayed.engine;
  }

  /// Les actions déjà appliquées du rejeu, départage compris : de quoi en
  /// reconstruire le journal de partie affiché (voir `GameScreen`).
  List<GameAction> get replayAppliedActions {
    final source = _replaySource;
    if (source == null) return const [];
    return source.actions.sublist(0, _replayDiceOffCount + _replayGameActions.length - _replayQueue.length);
  }

  /// La prochaine action du journal de rejeu qui change quelque chose à
  /// l'écran (une reprise de partie n'en est pas une, voir
  /// [applyNextReplayAction]) : de quoi montrer d'avance, sur la popup de
  /// reprise de main, le choix que le joueur va faire.
  GameAction? get nextReplayAction {
    for (final action in _replayQueue) {
      if (action.type != GameActionType.resume) return action;
    }
    return null;
  }

  /// Démarre le rejeu de la partie principale (voir [startReplay], qui le fait
  /// depuis un run archivé) : même principe que [startGame], mais sans seed
  /// donc sans aucune persistance.
  ///
  /// [source] est le run archivé rejoué, pour [gameRecord]. Les champs de la
  /// partie « vivante » sont vidés au passage : ils gardaient sinon la
  /// dernière partie jouée dans la session, que [gameRecord] aurait prise
  /// pour celle qu'on regarde.
  void startGameReplay(GameSetup orderedSetup, GameRecordingHandoff handoff, {SavedGame? source}) {
    _setup = orderedSetup;
    _isReplay = true;
    _online = null;
    _replaySource = source;
    _seed = null;
    _originalSetup = null;
    _actions.clear();
    _replayRandom = handoff.random;
    _replayGameActions = List.unmodifiable(handoff.actions);
    _replayQueue = List.of(handoff.actions);
    // Un journal qui se rejoue mal n'empêche pas de regarder ce qui peut l'être :
    // seule la navigation par tour en fait les frais.
    List<int> starts = const [];
    if (source != null) {
      try {
        starts = replayTurnStarts(source.setup, source.seed, source.actions);
      } catch (_) {
        starts = const [];
      }
    }
    _replayTurnStarts = starts;
    state = GameEngine.newGame(orderedSetup.playerNames);
  }

  /// Démarre le rejeu de [saved], un run archivé, directement sur sa partie :
  /// le départage qui a fixé l'ordre de jeu n'est pas remis en scène, on n'en
  /// garde que le résultat (qui commence, et le générateur de dés dans l'état
  /// où il laisse la partie).
  void startReplay(SavedGame saved) {
    final diceOffCount = diceOffActionCount(saved.actions);
    final afterDiceOff = replayGame(saved.setup, saved.seed, saved.actions.sublist(0, diceOffCount));
    final orderedSetup = afterDiceOff.orderedSetup;
    if (orderedSetup == null) {
      throw StateError('le départage de ce run n\'est pas résolu : il n\'y a pas de partie à rejouer');
    }
    startGameReplay(
      orderedSetup,
      GameRecordingHandoff(
        seed: 0,
        random: afterDiceOff.random,
        originalSetup: saved.setup,
        alias: '',
        createdAt: saved.createdAt,
        actions: saved.actions.sublist(diceOffCount),
      ),
      source: saved,
    );
  }

  /// Applique la prochaine action du journal de rejeu, via le même dispatch
  /// que [replayGame] (voir [applyGameAction]), sans jamais persister.
  void applyNextReplayAction() {
    if (!_isReplay || _replayQueue.isEmpty) return;
    final action = _replayQueue.removeAt(0);
    // Une reprise ne change rien à l'écran : la consommer sans y passer un
    // tic de temporisation, sinon le rejeu spectateur marquerait une pause
    // inexpliquée là où le joueur avait simplement fermé l'app.
    if (action.type == GameActionType.resume) {
      applyNextReplayAction();
      return;
    }
    state = applyGameAction(state!, action, _replayRandom!);
  }

  /// Ouvre une partie en ligne à partir du journal que le serveur vient
  /// d'envoyer (`snapshot`) : [names] dans l'ordre des sièges du salon,
  /// [actions] le départage puis les coups, faces comprises. L'état se
  /// reconstruit avec `replayGame`, sans seed — [mySeat] dit lequel des joueurs
  /// est moi, nul pour un spectateur (qui ne joue ni n'archive rien). Rien n'est persisté en cours de partie (le serveur la garde, pas
  /// `in-progress/`) ; une partie finie est archivée (voir [_archiveOnline]),
  /// y compris quand c'est ce journal-ci qui en apporte la fin (reconnexion).
  void startOnlineGame({
    required List<String> names,
    required List<GameAction> actions,
    required int? mySeat,
    required void Function(GameActionType intent, Map<String, dynamic> params) sendIntent,
    String? myProfileId,
    void Function(int declineFivesCount)? sendSelection,
  }) {
    final original = GameSetup(playerNames: names, playerIds: {if (mySeat != null && myProfileId != null) mySeat: myProfileId});
    final replay = replayGame(original, 0, actions);
    final engine = replay.engine;
    if (engine == null) throw StateError('le serveur n\'a pas envoyé de partie commencée');
    _onlineBots = const {};
    _online = OnlineGameLink(
      mySeat: mySeat,
      playOrder: replay.playOrder!,
      sendIntent: sendIntent,
      myProfileId: myProfileId,
      sendSelection: sendSelection,
    );
    _setup = replay.orderedSetup;
    _originalSetup = original;
    _isReplay = false;
    // Un rejeu ouvert avant (depuis l'écran de fin de la partie précédente) ne doit
    // pas continuer d'appliquer ses actions à cette partie.
    _replayQueue = const [];
    _replayGameActions = const [];
    _replayTurnStarts = const [];
    _replaySource = null;
    _seed = null;
    _random = null;
    _actions
      ..clear()
      ..addAll(actions);
    state = engine;
    if (engine.gameOver) _archiveOnline();
  }

  /// Vrai quand la partie en ligne de l'écran se regarde sans y jouer.
  bool get isSpectating => _online?.isSpectating ?? false;

  /// Les joueurs (index du moteur) d'une partie en ligne repris par un bot du
  /// serveur après leur départ (voir `seatBotsFeature`). À part de
  /// `_setup.aiPlayers` : ce sont des joueurs distants comme les autres — le
  /// serveur joue pour eux, jamais cet appareil.
  Set<int> _onlineBots = const {};

  /// Les sièges du salon repris par un bot (voir [isOnlineBot]).
  void setOnlineBotSeats(Set<int> seats) {
    final link = _online;
    if (link == null) return;
    _onlineBots = {for (final seat in seats) if (link.playOrder.contains(seat)) link.playOrder.indexOf(seat)};
  }

  /// Vrai quand le joueur d'index [index] d'une partie en ligne est joué par un
  /// bot du serveur.
  bool isOnlineBot(int index) => _online != null && _onlineBots.contains(index);

  /// En ligne, à mon tour, fait voir aux autres joueurs le nombre de 5 que je
  /// m'apprête à écarter sur le lancer en attente : leur écran suit ma
  /// sélection (score de la main, dés qui migrent) avant que je la valide.
  /// Sans effet hors ligne, ou quand ce n'est pas mon tour.
  void shareKeepSelection(int declineFivesCount) {
    final link = _online;
    if (link == null || !isMyOnlineTurn || state?.activeTurn?.pendingRoll == null) return;
    link.sendSelection?.call(declineFivesCount);
  }

  /// Applique une action décidée par le serveur. Les lancers portent leurs
  /// faces : un générateur vide fait échouer bruyamment un lancer qui n'en
  /// aurait pas, plutôt que de tirer des dés que le serveur n'a pas vus.
  void applyOnlineAction(GameAction action) {
    // Jamais sur une partie locale : elle a sa seed, donc `_commit` la persisterait.
    if (_online == null) return;
    _commit(applyGameAction(state!, action, ScriptedRandom(const [])), [action]);
  }

  /// Quitte la partie en ligne : l'écran de jeu n'a plus rien à afficher.
  void endOnlineGame() {
    // Sans effet hors partie en ligne : ne jamais vider une partie locale.
    if (_online == null) return;
    _online = null;
    _setup = null;
    _originalSetup = null;
    _actions.clear();
    state = null;
  }

  /// Charge un état de partie déjà construit, sans passer par [startGame].
  /// Réservé aux tests, pour vérifier des scénarios (craque, victoire...)
  /// sans dépendre de vrais lancers de dés aléatoires. N'active aucune
  /// persistance (pas de seed). [random] fixe les faces des lancers suivants
  /// (par exemple un `ScriptedRandom`) : sans lui, un lancer automatique après
  /// le chargement peut craquer au hasard et faire dévier le scénario.
  @visibleForTesting
  void debugLoadState(GameEngine engine, GameSetup setup, {Random? random}) {
    _setup = setup;
    _random = random;
    state = engine;
  }

  void roll() {
    if (_online != null) return _online!.sendIntent(GameActionType.roll, const {});
    _commit(state!.roll(random: _random), [GameAction.roll()]);
  }

  void applyKeep({int declineFivesCount = 0}) {
    if (_online != null) {
      return _online!.sendIntent(GameActionType.applyKeep, {'declineFivesCount': declineFivesCount});
    }
    _commit(
      state!.applyKeep(declineFivesCount: declineFivesCount),
      [GameAction.applyKeep(declineFivesCount: declineFivesCount)],
    );
    // La quinte d'as banque dans la garde même : le tour est fini sans passer par
    // [bank], et le joueur suivant doit démarrer comme après un banquage (sans
    // effet quand le tour continue, ou que la partie est finie).
    _startTurnIfNoChoice();
  }

  void endBustedTurn() {
    if (_online != null) return _online!.sendIntent(GameActionType.endBustedTurn, const {});
    // Un craque remet toujours à 5 dés neufs : aucun choix de main possible.
    final ended = state!.endBustedTurn();
    _commit(
      ended.gameOver ? ended : ended.startTurn(),
      [
        GameAction.endBustedTurn(),
        if (!ended.gameOver) GameAction.startTurn(useFullHand: false),
      ],
    );
  }

  BankAttempt bank() {
    final (engine, attempt) = state!.bank();
    if (_online != null) {
      // Le verdict se lit sur l'état local (mêmes règles) ; c'est le serveur
      // qui banque vraiment, et rediffuse.
      if (attempt.success) _online!.sendIntent(GameActionType.bank, const {});
      return attempt;
    }
    if (attempt.success) {
      _commit(engine, [GameAction.bank()]);
      // Sinon : gameOver (rien de plus à faire), ou le joueur suivant hérite
      // de dés d'un tour précédent — activeTurn reste à null en attendant
      // son choix (cf. [startTurn]).
      _startTurnIfNoChoice();
    }
    return attempt;
  }

  /// « S'arrêter » sur le tour courant, y compris quand un lancer attend
  /// encore sa décision de garde : la garde est appliquée d'abord, puis on
  /// banque. En ligne l'état local ne bouge qu'à la réponse du serveur, donc
  /// [bank] ne pourrait pas juger un lancer encore en attente (il lèverait) :
  /// le verdict se lit ici sur l'état où la garde est appliquée, puis les deux
  /// demandes partent dans l'ordre — le serveur les traite dans cet ordre.
  BankAttempt stopTurn({int declineFivesCount = 0}) {
    final engine = state!;
    final pending = engine.activeTurn?.pendingRoll;
    if (_online == null) {
      if (pending != null) {
        final afterKeep = engine.applyKeep(declineFivesCount: declineFivesCount);
        applyKeep(declineFivesCount: declineFivesCount);
        // La quinte d'as banque dans la garde même : le tour est déjà fini, et
        // [bank] banquerait pour le joueur suivant.
        if (afterKeep.activeTurn == null || afterKeep.gameOver) {
          final me = engine.currentPlayerIndex;
          return BankAttempt.success(afterKeep.players[me].totalScore - engine.players[me].totalScore);
        }
      }
      return bank();
    }
    final afterKeep = pending != null ? engine.applyKeep(declineFivesCount: declineFivesCount) : engine;
    // La quinte d'as banque dans la garde même : le tour est déjà fini.
    final turn = afterKeep.activeTurn;
    if (turn == null || afterKeep.gameOver) {
      if (pending != null) _online!.sendIntent(GameActionType.applyKeep, {'declineFivesCount': declineFivesCount});
      final me = engine.currentPlayerIndex;
      return BankAttempt.success(afterKeep.players[me].totalScore - engine.players[me].totalScore);
    }
    final (_, attempt) = afterKeep.bank();
    if (!attempt.success) return attempt;
    if (pending != null) _online!.sendIntent(GameActionType.applyKeep, {'declineFivesCount': declineFivesCount});
    _online!.sendIntent(GameActionType.bank, const {});
    return attempt;
  }

  /// Démarre seul le tour du joueur courant quand il n'a aucun choix de main à
  /// faire : soit il n'hérite d'aucun dé, soit la main héritée ne pourrait plus
  /// banquer (voir [GameEngine.inheritedHandCannotBank]) et repartir à 5 dés
  /// neufs est sa seule suite jouable. On ne lui pose jamais une question à une
  /// seule réponse. Sans effet si un tour est déjà en cours ou la partie finie.
  void _startTurnIfNoChoice() {
    final engine = state!;
    if (engine.gameOver || engine.activeTurn != null) return;
    if (engine.nextTurnDice < 5 && !engine.inheritedHandCannotBank) return;
    final useFullHand = engine.inheritedHandCannotBank;
    _commit(engine.startTurn(useFullHand: useFullHand), [GameAction.startTurn(useFullHand: useFullHand)]);
  }

  /// À appeler quand le joueur courant doit choisir entre hériter des dés
  /// du tour précédent ou repartir avec une main pleine de 5 dés neufs
  /// (state.activeTurn est alors null, cf. [bank]).
  void startTurn({required bool useFullHand}) {
    if (_online != null) return _online!.sendIntent(GameActionType.startTurn, {'useFullHand': useFullHand});
    _commit(
      state!.startTurn(useFullHand: useFullHand),
      [GameAction.startTurn(useFullHand: useFullHand)],
    );
  }

  /// Joue une unique action du tour du joueur IA courant (un lancer, une
  /// décision de garde, ou un banquage/craque). L'appelant (UI) répète les
  /// appels avec un délai pour créer un effet de "réflexion" de l'IA,
  /// jusqu'à ce que la main passe à un autre joueur.
  void playAiTurnStep() {
    // Le coup lui-même est choisi en Dart pur (voir [nextAiMove]), le même
    // calcul que celui du bot de siège du serveur.
    final move = nextAiMove(state!, _currentStrategy());
    switch (move.type) {
      case GameActionType.startTurn:
        startTurn(useFullHand: move.params['useFullHand'] as bool);
      case GameActionType.endBustedTurn:
        endBustedTurn();
      case GameActionType.applyKeep:
        applyKeep(declineFivesCount: move.params['declineFivesCount'] as int);
      case GameActionType.bank:
        bank();
      case GameActionType.roll:
        roll();
      default:
        throw StateError('coup d\'IA inattendu : ${move.type}');
    }
  }

  /// Prévisualise, sans rien modifier, si l'IA du joueur courant accepterait
  /// la main héritée en attente (voir [aiAcceptsInheritedHand]). Utilisé à la
  /// fois par [playAiTurnStep] et par l'UI pour afficher un libellé de bouton
  /// explicite avant que la décision ne s'exécute.
  bool previewAiAcceptInheritedHand() => aiAcceptsInheritedHand(state!, _currentStrategy());

  /// Nombre de 5 que l'IA du joueur courant déclinerait sur le lancer en
  /// attente de [turn] (voir [aiDeclineFives]) : l'UI peut afficher à l'avance
  /// ce que [playAiTurnStep] appliquera — par le MÊME calcul, pour que
  /// l'affiché et le joué ne puissent pas diverger.
  int previewAiDeclineFives(TurnState turn) => aiDeclineFives(state!, turn, _currentStrategy());

  /// Prévisualise si l'IA du joueur courant choisirait de continuer à lancer
  /// plutôt que de s'arrêter sur [turn] (voir [aiContinues]).
  bool previewAiContinue(TurnState turn) => aiContinues(state!, turn, _currentStrategy());

  AiStrategy _currentStrategy() {
    final difficulty = _setup!.aiPlayers[state!.currentPlayerIndex]!;
    return aiStrategyFor(difficulty);
  }

  /// Chaîne chaque écriture/suppression sur la précédente : deux transitions
  /// rapprochées (ex: coups IA enchaînés) déclenchent chacune une
  /// persistance fire-and-forget, et sans cette sérialisation deux écritures
  /// concurrentes sur le même fichier `.tmp` peuvent se marcher dessus
  /// (`PathNotFoundException` au renommage, l'une ayant déjà consommé le
  /// fichier temporaire de l'autre).
  Future<void> _persistChain = Future.value();

  /// Passe la partie à l'état [next] : journalise [actions] puis persiste (ou
  /// archive dans `over/` et retire de `in-progress/`, si la partie vient de se
  /// terminer) la sauvegarde correspondante. En ligne, n'écrit qu'à la fin de la
  /// partie, dans `over/` seulement (voir [_archiveOnline]). Sans seed ni lien
  /// en ligne (ex: [debugLoadState] en test), ne persiste rien : il n'y a pas
  /// de partie à persister.
  ///
  /// Le journal est complété AVANT d'assigner `state` : tout ce qui écoute le
  /// moteur (l'écran de jeu, qui lit le journal pour l'écran de fin dès que la
  /// partie est gagnée) s'exécute dans l'assignation, et verrait sinon un
  /// journal auquel manque le coup qu'il vient d'annoncer — une partie
  /// « inachevée » pour ses statistiques et son rejeu. Pour la même raison
  /// `state` reflète déjà [next] quand on décide de persister ou d'archiver,
  /// d'après `state!.gameOver`.
  void _commit(GameEngine next, List<GameAction> actions) {
    _actions.addAll(actions);
    state = next;
    if (_online != null) {
      if (state!.gameOver) _archiveOnline();
      return;
    }
    if (_seed == null) return;
    // .catchError avale l'échec d'UNE persistance (ex: disque plein) sans
    // jamais laisser la chaîne elle-même rejetée — sinon, plus aucune
    // sauvegarde suivante ne s'exécuterait (.then court-circuite sur une
    // future rejetée).
    if (state!.gameOver) {
      _persistChain = _persistChain.then((_) => _archiveAndRemove()).catchError((_) {});
    } else {
      _persistChain = _persistChain.then((_) => _persist()).catchError((_) {});
    }
  }

  SavedGame _currentSavedGame() => SavedGame(
        seed: _seed!,
        setup: _originalSetup!,
        alias: _alias ?? '',
        createdAt: _createdAt ?? DateTime.now(),
        enteredPlayAt: _enteredPlayAt,
        durationSeconds: durationSecondsFor(_actions),
        actions: List.unmodifiable(_actions),
      );

  Future<void> _persist() async {
    await ref.read(gameSaveStoreProvider).write(_currentSavedGame());
  }

  /// Une partie terminée n'est plus "en pause" : son fichier passe de
  /// `in-progress/` à `over/` (archivage) au lieu d'être simplement effacé,
  /// pour rester rejouable depuis la zone "Runs terminés".
  ///
  /// Les statistiques des fiches ne se recalculent qu'à la lecture de
  /// [playerStatisticsSyncProvider], mis en cache pour la session : sans cette
  /// invalidation, une partie terminée après une première visite des
  /// statistiques n'y apparaîtrait qu'au prochain lancement.
  Future<void> _archiveAndRemove() async {
    await ref.read(archivedGameSaveStoreProvider).write(_currentSavedGame());
    ref.invalidate(playerStatisticsSyncProvider);
    await ref.read(gameSaveStoreProvider).delete(_seed!);
  }

  /// Archive la partie en ligne qui vient de se terminer, pour la zone « Runs
  /// terminés » et les statistiques, comme [_archiveAndRemove] le fait d'une
  /// partie locale — sans rien à retirer de `in-progress/`, où elle n'a jamais
  /// été.
  ///
  /// Le run est construit TOUT DE SUITE, pas quand la chaîne l'écrit : quitter
  /// l'écran de fin ([endOnlineGame]) vide le journal et la config, et une
  /// écriture encore en attente archiverait sinon une partie vide. Archivée
  /// deux fois (sur son dernier coup, puis depuis un journal renvoyé par le
  /// serveur), elle réécrit le même fichier (voir [SavedGame.online]).
  void _archiveOnline() {
    // Une partie seulement regardée n'est pas la mienne : ni archive, ni statistiques.
    if (_online?.isSpectating ?? false) return;
    final record = gameRecord!;
    _persistChain = _persistChain.then((_) async {
      await ref.read(archivedGameSaveStoreProvider).write(record);
      ref.invalidate(playerStatisticsSyncProvider);
    }).catchError((_) {});
  }
}
