// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get splashPresents => 'presenta';

  @override
  String get validateButton => 'Confirmar';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get helpTooltip => 'Reglas del juego';

  @override
  String get aboutTooltip => 'Acerca de';

  @override
  String aboutVersionLabel(String version, String buildNumber) {
    return 'Versión $version ($buildNumber)';
  }

  @override
  String get closeButton => 'Cerrar';

  @override
  String playersCountTitle(int count) {
    return 'Jugadores ($count)';
  }

  @override
  String get autoChipLabel => 'AutoRoll';

  @override
  String get settingsAutoRollSubtitle =>
      'Tus lanzamientos se hacen solos cuando no hay nada que decidir.';

  @override
  String get startGameButton => 'Empezar partida';

  @override
  String get newGameSectionLabel => 'Nueva run...';

  @override
  String get resumeGamesButton => 'Reanudar partidas';

  @override
  String get managePlayersButton => 'Gestionar jugadores';

  @override
  String get finishedGamesButton => 'Últimas partidas terminadas';

  @override
  String get statisticsButton => 'Estadísticas';

  @override
  String playersScreenTitle(int count) {
    return 'Jugadores ($count)';
  }

  @override
  String get addPlayerTooltip => 'Añadir un jugador';

  @override
  String get noPlayersMessage => 'Aún no hay jugadores guardados.';

  @override
  String get newPlayerTitle => 'Nuevo jugador';

  @override
  String get editPlayerTitle => 'Editar jugador';

  @override
  String get playerNameLabel => 'Nombre';

  @override
  String get playerNicknameLabel => 'Apodo (opcional)';

  @override
  String get avatarSectionTitle => 'Insignia';

  @override
  String get avatarColorLabel => 'Color';

  @override
  String get avatarAnimalLabel => 'Animal';

  @override
  String get avatarAutomatic => 'Automático';

  @override
  String get avatarLetter => 'Letra';

  @override
  String get playerNameRequiredError => 'El nombre es obligatorio.';

  @override
  String get playerNameTakenError => 'Este nombre ya lo usa otro jugador.';

  @override
  String get deletePlayerConfirmTitle => '¿Eliminar este jugador?';

  @override
  String deletePlayerConfirmMessage(String name) {
    return 'La ficha de «$name» y sus estadísticas se eliminarán definitivamente. Las partidas ya jugadas se conservan.';
  }

  @override
  String get statsSectionTime => 'Tiempo de juego';

  @override
  String get statsSectionGames => 'Partidas';

  @override
  String get statsSectionFigures => 'Combinaciones';

  @override
  String get statsSectionRolls => 'Turnos y tiradas';

  @override
  String get statsTurns => 'Turnos jugados';

  @override
  String get statsRolls => 'Tiradas';

  @override
  String get statsRollsPerTurn => 'Tiradas por turno';

  @override
  String get statsSectionMisc => 'Hazañas';

  @override
  String get statsTotalTime => 'Total';

  @override
  String get statsAverageTime => 'Media por partida';

  @override
  String get statsShortestTime => 'La más corta';

  @override
  String get statsLongestTime => 'La más larga';

  @override
  String get statsGamesPlayed => 'Jugadas';

  @override
  String get statsGamesWon => 'Ganadas';

  @override
  String get statsGamesLost => 'Perdidas';

  @override
  String get statsLoneAces => '1 sueltos guardados';

  @override
  String get statsLoneFives => '5 sueltos guardados';

  @override
  String get statsBrelans => 'Tríos';

  @override
  String get statsCarres => 'Póqueres';

  @override
  String get statsQuintes => 'Repóqueres';

  @override
  String get statsSuites => 'Escaleras';

  @override
  String get statsSmallSuites => 'de ellas bajas';

  @override
  String get statsBigSuites => 'de ellas altas';

  @override
  String get statsAceQuints => 'Cinco 1';

  @override
  String get statsAceQuintsWon => 'de ellos ganadores';

  @override
  String get statsBestTurn => 'Mejor turno';

  @override
  String get statsHotDiceRun => 'Dados calientes seguidos';

  @override
  String get statsBusts => 'Pases';

  @override
  String get statsLongestBustStreak => 'racha más larga';

  @override
  String get statsSelfBars => 'Tachados a sí mismo';

  @override
  String get statsBarsInflicted => 'Tachados a otros';

  @override
  String get scoreChartTitle => 'Evolución de las puntuaciones';

  @override
  String get gameStatsTitle => 'Estadísticas de la partida';

  @override
  String get gameStatsGameSection => 'Partida';

  @override
  String get gameStatsFiguresSection => 'Combinaciones de la partida';

  @override
  String get gameStatsDuration => 'Tiempo de juego';

  @override
  String gameStatsPlayerSummary(int turns, int best, int busts) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turnos',
      one: '$turns turno',
    );
    String _temp1 = intl.Intl.pluralLogic(
      busts,
      locale: localeName,
      other: '$busts pases',
      one: '$busts pase',
    );
    return '$_temp0 · mejor $best · $_temp1';
  }

  @override
  String statsPlayerSummary(int games, int won, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games partidas',
      one: '$games partida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won ganadas',
      one: '$won ganada',
    );
    return '$_temp0 · $_temp1 · mejor $best';
  }

  @override
  String get scoreChartEmpty =>
      'Aún no ha terminado ningún turno: no hay nada que trazar.';

  @override
  String get replayUnavailable =>
      'Esta partida no se puede volver a ver: su registro está incompleto.';

  @override
  String get replayPlay => 'Reproducir';

  @override
  String get replayPause => 'Pausa';

  @override
  String replayTurnOf(int turn, int count) {
    return '$turn / $count';
  }

  @override
  String scoreChartTurn(int turn) {
    return 'Turno $turn';
  }

  @override
  String get scoreChartXAxis => 'Turnos jugados';

  @override
  String get statsBreakdownRow => 'de ellos';

  @override
  String get statsRecordsTitle => 'Récords';

  @override
  String get statsNoRecordYet => 'Aún no hay récords.';

  @override
  String statsValueWithHolder(String value, String holders) {
    return '$value — $holders';
  }

  @override
  String get pickPlayersTitle => 'Elegir jugadores';

  @override
  String get addHumanTooltip => 'Añadir un jugador';

  @override
  String get addBotTooltip => 'Añadir un bot';

  @override
  String get createPlayerButton => 'Nuevo jugador';

  @override
  String get noPlayersToPickMessage =>
      'No hay jugadores guardados. Crea uno para empezar.';

  @override
  String get botLabel => 'Bot';

  @override
  String get removeSeatTooltip => 'Quitar de la partida';

  @override
  String get notEnoughPlayersMessage => 'Hacen falta al menos dos jugadores.';

  @override
  String playerGamesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas jugadas',
      one: '$count partida jugada',
      zero: 'Ninguna partida jugada',
    );
    return '$_temp0';
  }

  @override
  String pausedGamesSectionLabel(int count) {
    return 'Runs interrumpidas ($count)';
  }

  @override
  String finishedRunsSectionLabel(int count) {
    return 'Runs terminadas ($count)';
  }

  @override
  String get noPausedGamesMessage => 'Aún no hay partidas en pausa.';

  @override
  String get noFinishedRunsMessage => 'Aún no hay runs terminadas.';

  @override
  String get gameRunParticipantsSeparator => ' vs ';

  @override
  String get deleteGameConfirmTitle => '¿Eliminar esta partida?';

  @override
  String deleteGameConfirmMessage(String alias) {
    return 'La partida «$alias» se eliminará definitivamente.';
  }

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String get resumeLastGameDialogTitle => '¿Reanudar la partida?';

  @override
  String resumeLastGameDialogMessage(String alias) {
    return 'Hay una partida «$alias» en curso. ¿Quieres reanudarla?';
  }

  @override
  String get resumeGameButton => 'Reanudar';

  @override
  String get gameOverReplayButton => 'Volver a ver la partida';

  @override
  String get gameOverRestartButton => 'Jugar otra vez';

  @override
  String get scoreGridLabel => 'Tabla de puntuaciones';

  @override
  String get finalRoundBanner =>
      '¡Última ronda: un jugador ha alcanzado 10000!';

  @override
  String get currentRollZoneLabel => 'Pista';

  @override
  String currentRollZoneLabelWithScore(int points) {
    return 'Pista ($points)';
  }

  @override
  String get currentHandZoneLabel => 'Mano actual';

  @override
  String get logHotDiceMessage => '¡Dados calientes!';

  @override
  String get logScoreCollisionMessage => 'Puntuación tachada:';

  @override
  String logRollGainMessage(String kept, int gain, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dados',
      one: '$count dado',
    );
    return '$kept: $gain, $_temp0 => $total ptos';
  }

  @override
  String logRollGainHotDiceMessage(String kept, int gain, int total) {
    return '$kept: $gain, dados calientes => $total ptos';
  }

  @override
  String logRollOvershootMessage(String kept, int gain, int total, int score) {
    return '$kept: $gain => $total ptos, o sea $score en total';
  }

  @override
  String logBankedMessage(int score, int total) {
    return '$score ptos anotados => $total ptos';
  }

  @override
  String logResumedHandMessage(int score) {
    return '$score ptos retomados';
  }

  @override
  String logBustMessage(int lost) {
    return '$lost: ¡Te has pasado!';
  }

  @override
  String logBustTiretMessage(int lost, int score) {
    return '$lost: ¡Te has pasado! => $score guion';
  }

  @override
  String logBustBarredPrefix(int lost) {
    return '$lost: ¡Te has pasado! =>';
  }

  @override
  String logBustBarredReturnMessage(int score) {
    return 'vuelta a $score';
  }

  @override
  String get inheritedHandExceedsWinning =>
      'Retomar esta mano ya superaría 10000: no se puede plantar.';

  @override
  String get rollButton => 'Tirar';

  @override
  String get showProbabilitiesSetting => 'Mostrar probabilidades';

  @override
  String get showProbabilitiesSettingSubtitle =>
      'Muestra en el botón «Tirar» la probabilidad de sumar al menos un punto';

  @override
  String get stopButton => 'Plantarse';

  @override
  String get bustedTitle => '¡Te has pasado!';

  @override
  String get bustExceedsTarget => 'Esta tirada superaría 10000.';

  @override
  String get bustFullHandAtTarget =>
      'Dados calientes en 10000: no puedes plantarte y volver a tirarlo todo te pasaría.';

  @override
  String get bustContinueButton => 'Continuar';

  @override
  String get inheritedHandDialogTitle => '¿Retomar?';

  @override
  String inheritedHandDialogMessage(int score, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dados',
      one: '$count dado',
    );
    return '$score, $_temp0';
  }

  @override
  String get resumeHandButton => 'Retomar la mano';

  @override
  String get newHandButton => 'Nueva mano';

  @override
  String get inheritedHandKeep => 'Mano retomada';

  @override
  String get inheritedHandFresh => 'Mano nueva';

  @override
  String get failureBelowMinimum => 'Puntuación insuficiente para plantarse.';

  @override
  String get failureEndsIn50 =>
      'No puedes plantarte con una puntuación que termine en 50.';

  @override
  String get failureMustContinueHotDice => 'Debes volver a tirar.';

  @override
  String get failureMustContinueFinalRound =>
      'No puedes plantarte: la última ronda exige alcanzar exactamente 10000.';

  @override
  String get failureNotRolledYet =>
      'Debes lanzar los dados antes de poder plantarte.';

  @override
  String get failureWouldMakeWinningImpossible =>
      'Plantarte ahora haría imposible llegar exactamente a 10000.';

  @override
  String get settingsDelaysTitle => 'Temporizaciones';

  @override
  String get settingsDelaysDescription =>
      'Retraso antes de que una acción automática se active sola. 0 para desactivar.';

  @override
  String get settingsAiDelayLabel => 'Mensajes de la IA (ms)';

  @override
  String get settingsAutoActionDelayLabel =>
      'Acciones automáticas del jugador humano (ms)';

  @override
  String get settingsBustPopupTimerLabel =>
      'Temporizador de la ventana de fallo (s, 0 = ninguno)';

  @override
  String get settingsDiceTitle => 'Dados';

  @override
  String get settingsDiceUniform => 'Uniforme';

  @override
  String get settingsDiceVaried => 'Variado';

  @override
  String get settingsDiceRenderingLabel => 'Renderizado de los dados';

  @override
  String get settingsDiceRenderingAuto => 'Auto';

  @override
  String get settingsDiceRendering3d => '3D';

  @override
  String get settingsDiceRenderingFlat => '2D';

  @override
  String get settingsDiceRenderingHint =>
      'El 2D ahorra batería. Auto lo elige en los teléfonos modestos.';

  @override
  String get settingsSoundsTitle => 'Sonido';

  @override
  String get settingsMusicLabel => 'Música de fondo';

  @override
  String get settingsMusicTrackLabel => 'Bucle de música';

  @override
  String get settingsMusicTrackOriginal => 'Original';

  @override
  String get settingsAdvancedTitle => 'Opciones avanzadas';

  @override
  String get settingsAdvancedModeLabel => 'Modo avanzado';

  @override
  String get settingsAdvancedModeSubtitle =>
      'Desactívalo para volver al modo normal (Wonderland).';

  @override
  String get advancedModePromptTitle => '¿Activar el modo avanzado?';

  @override
  String get advancedModePromptBody =>
      'El modo avanzado muestra opciones para curiosos: temporizaciones, probabilidades, copia de seguridad de los datos. Puedes volver al modo normal (Wonderland) cuando quieras.';

  @override
  String get advancedModeEnableButton => 'Activar';

  @override
  String get settingsSoundEffectsLabel => 'Efectos de sonido';

  @override
  String get settingsHandednessLabel => 'Disposición de los botones';

  @override
  String get settingsHandednessRight => 'Diestro';

  @override
  String get settingsHandednessLeft => 'Zurdo';

  @override
  String get settingsControlsTitle => 'Controles';

  @override
  String get settingsShakeToRollLabel => 'Agitar para tirar los dados';

  @override
  String get settingsInheritedHandTwoButtonsLabel =>
      'Ventana de reanudación: dos botones';

  @override
  String get settingsInheritedHandTwoButtonsSubtitle =>
      'Desactivado: un solo botón de validar, el interruptor decide la reanudación. Activado: un botón para reanudar y otro para rechazar.';

  @override
  String get settingsPausedGamesTitle => 'Partidas en pausa';

  @override
  String get settingsConfirmBeforeDeleteGameLabel =>
      'Confirmar antes de eliminar una partida';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageSystemOption => 'Idioma del teléfono';

  @override
  String get reorderPlayersHint =>
      'Arrastra a un jugador por su asa para cambiar el orden alrededor de la mesa.';

  @override
  String get reorderPlayerHandleLabel => 'Mover a este jugador';

  @override
  String get diceOffTitle => '¿Quién empieza?';

  @override
  String get diceOffInstructions =>
      'Todos lanzan su dado a la vez: empieza el más bajo. En caso de empate, los empatados vuelven a lanzar.';

  @override
  String diceOffTieBreak(String names) {
    return 'Empate: $names vuelven a tirar.';
  }

  @override
  String diceOffWinnerAnnouncement(String playerName) {
    return '¡$playerName empieza la partida!';
  }

  @override
  String get gameOverTitle => 'Fin de la partida';

  @override
  String winnerAnnouncement(String playerName) {
    return '¡$playerName gana!';
  }

  @override
  String playerScoreLine(String name, int score) {
    return '$name: $score';
  }

  @override
  String get passDeviceInstruction => 'Pasa el dispositivo a';

  @override
  String get readyButton => 'Listo';

  @override
  String get notEnteredLabel => '(no ha entrado)';

  @override
  String get opportunityTooltip =>
      '¡A 200 puntos de tachar al jugador justo por encima!';

  @override
  String get dangerTooltip =>
      'Peligro: el jugador justo por debajo está a solo 200 puntos, riesgo de que te tache';

  @override
  String get tiretTooltip => 'Guion: un segundo pase tachará la puntuación';

  @override
  String get radarTargetsTooltip =>
      'Puntuaciones que la mano en curso podría tachar';

  @override
  String get radarGapTooltip => 'Diferencia con el total de la mano en curso';

  @override
  String gridGapAhead(int points) {
    return '$points por delante';
  }

  @override
  String gridGapBehind(int points) {
    return '$points por detrás';
  }

  @override
  String get previousScoreHadTiretTooltip =>
      'La puntuación anterior tenía un guion';

  @override
  String get rankFirstTooltip => 'En cabeza';

  @override
  String get rankSecondTooltip => '2.º en puntuación';

  @override
  String get rankThirdTooltip => '3.º en puntuación';

  @override
  String get rulesScreenTitle => 'Reglas del juego';

  @override
  String get tutorialTitle => 'Tutorial';

  @override
  String get tutorialSkip => 'Saltar';

  @override
  String get tutorialLessonHome => 'La pantalla de inicio';

  @override
  String get tutorialHomeIntro =>
      'Esta es la pantalla de inicio. Cada ficha abre una pantalla; una pulsación larga en una ficha muestra su nombre. Hagamos el recorrido.';

  @override
  String get tutorialHomeNewGame =>
      'Nueva partida: elige a los jugadores, humanos o bots, y su orden en la mesa, para jugar en este teléfono.';

  @override
  String get tutorialHomeOnline =>
      'Jugar en línea: crea una sala y comparte su código, o únete a la de un amigo; cada uno juega en su teléfono.';

  @override
  String get tutorialHomeResume =>
      'Reanudar: las partidas en pausa, retomadas donde las dejaste. Esta ficha queda inactiva mientras no haya ninguna.';

  @override
  String get tutorialHomePlayers =>
      'Jugadores: las fichas de los jugadores, con su apodo y su mano (diestro o zurdo).';

  @override
  String get tutorialHomeFinished =>
      'Partidas terminadas: revívelas jugada a jugada, con su hoja, su gráfica y sus estadísticas.';

  @override
  String get tutorialHomeStatistics =>
      'Estadísticas: los récords y el balance de cada jugador.';

  @override
  String get tutorialHomeRules =>
      'Reglas: las reglas del juego y las lecciones de este tutorial, para repetirlas una a una.';

  @override
  String get tutorialHomeSettings =>
      'Ajustes: idioma, sonidos, colores de los dados, tiempos y otras opciones.';

  @override
  String get tutorialHomeAbout =>
      'Acerca de: la versión de la aplicación y su información.';

  @override
  String get tutorialHomeOutro =>
      'A jugar: la siguiente lección te hace jugar tu primer turno.';

  @override
  String get tutorialFinalOutro =>
      'El bot queda tachado y ahora debe intentar los 10 000. Ya conoces todas las reglas: ¡buena partida!';

  @override
  String get tutorialFinalExact =>
      'Tres 4: ¡10 000 justos! Se toma automáticamente.';

  @override
  String get tutorialFinalNoStop =>
      '100: 9600. En la ronda final no se puede plantar: vuelve a tirar.';

  @override
  String get tutorialFinalIntro =>
      'El bot ha alcanzado 10 000: es la ronda final. Para ganar hay que igualarlo, lo que lo tacha. Plantarse antes está prohibido.';

  @override
  String get tutorialCollisionOutro =>
      'El bot queda tachado y vuelve a 1500. Alcanzar una línea de otro jugador, aunque sea antigua, también la tacha.';

  @override
  String get tutorialCollisionCollide =>
      'Dos 1: 200. Estarías en 2000, la puntuación del bot, en rojo en su radar. Plántate para tacharla.';

  @override
  String get tutorialCollisionIntro =>
      'En la línea del bot, el radar muestra las puntuaciones que podrías tacharle: alcanzar el mismo total le hace retroceder.';

  @override
  String get tutorialInheritOutro =>
      'Tras un pase, siempre se empieza con 5 dados nuevos. Nunca se ofrece una mano que ya no se podría anotar.';

  @override
  String get tutorialInheritStop => 'Un 1: la mano vale 1100. Plántate.';

  @override
  String get tutorialInheritTake =>
      'El bot se plantó en 1000 dejando 2 dados. Toca ✓ para retomar su mano: partes de sus 1000 puntos.';

  @override
  String get tutorialInheritIntro =>
      'Cuando un jugador se planta dejando dados, el siguiente puede retomarlos, con sus puntos como base.';

  @override
  String get tutorialExtensionOutro =>
      'La extensión dura todo el turno, incluso para un 5 (100 en vez de 50), y se borra con los dados calientes.';

  @override
  String get tutorialExtensionExtended =>
      'Un 2 solo no vale nada… salvo aquí: tras tu trío de 2, vale 100 (en rojo). La mano suma 300: plántate.';

  @override
  String get tutorialExtensionBrelan =>
      'Tres 2: 200. Vuelve a tirar los 2 últimos dados.';

  @override
  String get tutorialExtensionIntro =>
      'Tras un trío de un valor, un dado solo del mismo valor, más adelante en el turno, vale 100 puntos.';

  @override
  String get tutorialBustOutro =>
      'Un pase marca la línea con un guion; un segundo la tacha. Con 0, un pase no cuesta nada.';

  @override
  String get tutorialBustBarred =>
      'Segundo pase: la línea de 1500 queda tachada, vuelves a 500, tu puntuación anterior. Pulsa ✓.';

  @override
  String get tutorialBustRollAgain =>
      'Tu línea tiene un guion: un segundo pase la tacharía. Tira de todos modos.';

  @override
  String get tutorialBustTiret =>
      '¡Pase! La mano se pierde, y tu línea de 1500 recibe un guion. Pulsa ✓.';

  @override
  String get tutorialBustIntro =>
      'Una tirada que no puntúa es un pase: la mano en curso se pierde. Tienes 1500 puntos.';

  @override
  String get tutorialHotDiceOutro =>
      'Recuerda: nunca te plantes en un total que acabe en 50, y los dados calientes siempre se vuelven a tirar.';

  @override
  String get tutorialHotDiceStop =>
      '500: suficiente para entrar, y sin 50 al final. Plántate.';

  @override
  String get tutorialHotDiceFives =>
      'Dos 5, pero opcionales: este botón propone guardar 0, 1 o 2, con el total que tendrías. Con los dos, 550 acabaría en 50: no podrías plantarte. Guarda solo uno.';

  @override
  String get tutorialHotDiceFullHand =>
      'Tres 3: 300, la mano sube a 450. Todos los dados han puntuado: ¡dados calientes! El marco de la mano muestra el total que tendrías; se vuelven a tirar los 5 dados, sin poder plantarse.';

  @override
  String get tutorialHotDiceKept =>
      'El 1 y el 5 se guardan: la mano vale 150. Vuelve a tirar los otros 3 dados.';

  @override
  String get tutorialHotDiceIntro =>
      'Cuando todos los dados puntúan, son dados calientes: se vuelven a tirar los 5. Y un 5 solo a veces es opcional.';

  @override
  String get tutorialBasicsOutro =>
      '700 puntos anotados: ¡estás en la partida! A partir de ahora, cada turno debe dar al menos 200 puntos.';

  @override
  String get tutorialBasicsBrelan =>
      'Tres 6: un trío vale 100 veces su valor, aquí 600 (tres 1: 1000). La mano vale 700, suficiente para entrar: pulsa la mano para plantarte.';

  @override
  String get tutorialBasicsAce =>
      'Solos, solo puntúan el 1 (100) y el 5 (50): el 1 se aparta. Para entrar en la partida hacen falta 500 puntos en un turno: vuelve a tirar los otros 4 dados.';

  @override
  String get tutorialBasicsIntro =>
      '¡Bienvenido a Le 10000! El objetivo: alcanzar exactamente 10 000 puntos. En cada turno se tiran 5 dados y se apartan los que puntúan.';

  @override
  String get tutorialLessonFinalRound => 'La ronda final';

  @override
  String get tutorialLessonCollision => 'Tachar a un jugador';

  @override
  String get tutorialLessonInheritedHand => 'La mano heredada';

  @override
  String get tutorialLessonExtension => 'La regla de extensión';

  @override
  String get tutorialLessonBust => 'El pase';

  @override
  String get tutorialLessonHotDice => 'Dados calientes';

  @override
  String get tutorialLessonBasics => 'Lo básico';

  @override
  String get tutorialBotTurn => 'Turno del bot: juega solo.';

  @override
  String get tutorialRollPrompt => 'Pulsa el botón de tirar.';

  @override
  String get tutorialWholePath => 'Todo el tutorial';

  @override
  String get tutorialLessonsTitle => 'Lecciones del tutorial';

  @override
  String get tutorialNextLesson => 'Lección siguiente';

  @override
  String tutorialLessonCounter(int number, int total, String title) {
    return 'Lección $number/$total: $title';
  }

  @override
  String get tutorialPlayerName => 'Tú';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialFinish => 'Empezar a jugar';

  @override
  String get tutorialReplayButton => 'Lecciones del tutorial';

  @override
  String get rulesGoalTitle => 'Objetivo del juego';

  @override
  String get rulesGoalBody =>
      'Alcanzar exactamente 10 000 puntos. Pasarse no cuenta.';

  @override
  String get rulesTurnTitle => 'Cómo se juega un turno';

  @override
  String get rulesTurnBody =>
      'Tiras 5 dados, apartas al menos un dado que puntúe y luego vuelves a tirar los restantes o te plantas y anotas. Si una tirada no da nada, es un pase: pierdes todo lo acumulado en este turno.';

  @override
  String get rulesScoringTitle => 'Qué da puntos';

  @override
  String get rulesScoringBody =>
      '• Un 1 suelto: 100 puntos. Un 5 suelto: 50 puntos. Los demás valores sueltos (2, 3, 4, 6) no dan nada.\n• Un trío: el valor del dado × 100 (tres 6 valen 600), salvo tres 1, que valen 1000.\n• Un póker: 1000 puntos más que el trío correspondiente (cuatro 6 valen 1600, cuatro 1 valen 2000).\n• Cinco dados iguales valen el valor del dado × 1000. Cinco 1 dan directamente 10 000 puntos: la victoria inmediata.\n• Una escalera de 5 dados consecutivos (1-2-3-4-5 o 2-3-4-5-6) vale 500 puntos.';

  @override
  String get rulesBustTitle => 'Pase y tachado';

  @override
  String get rulesBustBody =>
      'Un pase pone un guion en tu línea de puntuación actual. Si ya tenía uno, la línea se tacha y vuelves a tu puntuación anterior. Si alcanzas el mismo total que otro jugador, es él quien queda tachado.';

  @override
  String get rulesEntryTitle => 'Plantarse';

  @override
  String get rulesEntryBody =>
      '• Necesitas al menos 500 puntos para entrar en la partida, y después al menos 200 por turno.\n• Nunca puedes plantarte con un total de turno que acabe en 50 (250, 450…).\n• Si todos tus dados puntúan («dados calientes»), debes volver a tirar los 5.';

  @override
  String get rulesExtensionTitle => 'La regla de extensión';

  @override
  String get rulesExtensionBody =>
      'Una vez anotado un trío o un póker, todo dado suelto del mismo valor más adelante en el turno vale 100, incluido un 5. Desaparece con los dados calientes.';

  @override
  String get rulesInheritTitle => 'Heredar los dados del jugador anterior';

  @override
  String get rulesInheritBody =>
      'Si te plantas con dados sin tirar, el siguiente jugador puede quedarse con esos dados y tu puntuación como base, o empezar con 5 dados nuevos. Tras un pase, siempre empieza con 5 dados nuevos.';

  @override
  String get rulesVictoryTitle => '10 000 exactos y ronda final';

  @override
  String get rulesVictoryBody =>
      'En cuanto una tirada permite llegar a exactamente 10 000, la toma es automática y el turno se detiene. Los demás jugadores tienen entonces un último turno para igualar esa puntuación: en él nadie puede plantarse por debajo de 10 000, hay que igualarla o hacer un pase. Si otro jugador también llega a 10 000 justos, tacha al primero y empieza una nueva ronda final a su alrededor.\nCaso particular: una mano llena que cae justo en 10 000 es un pase, porque obliga a volver a tirar. Solo gana la quintilla de ases.';

  @override
  String get onlinePlayButton => 'Jugar en línea';

  @override
  String get onlineResumeButton => 'Reanudar la partida en línea';

  @override
  String get onlineTitle => 'Partida en línea';

  @override
  String get onlineCreateButton => 'Crear una sala';

  @override
  String get onlineJoinButton => 'Unirse';

  @override
  String get onlineCodeLabel => 'Código de la sala';

  @override
  String get onlineOrDivider => 'o';

  @override
  String get onlineShareHint =>
      'Da este código a los demás jugadores para que se unan.';

  @override
  String get onlineShareButton => 'Compartir el código';

  @override
  String onlineShareMessage(String code, String link) {
    return '¡Únete a mi partida en línea de Le 10000! Código de la sala: $code\n$link';
  }

  @override
  String onlinePlayersHeader(int count, int max) {
    return 'Jugadores ($count/$max)';
  }

  @override
  String get onlineHostBadge => 'Anfitrión';

  @override
  String get onlineDisconnectedBadge => 'Desconectado';

  @override
  String get onlineNeedTwoPlayers =>
      'Se necesitan al menos 2 jugadores, todos conectados.';

  @override
  String get onlineWaitingForHost => 'Esperando a que el anfitrión empiece…';

  @override
  String get onlineResumeDialogTitle => '¿Reanudar la partida en línea?';

  @override
  String get onlineResumeDialogMessage =>
      'Hay una partida en línea en curso. ¿Quieres volver a unirte?';

  @override
  String get onlinePauseButton => 'Pausar';

  @override
  String get onlineLeaveButton => 'Salir';

  @override
  String get onlineLeaveConfirmTitle => '¿Salir de la partida en línea?';

  @override
  String get onlineLeaveConfirmBody =>
      'En una partida ya empezada, tu sitio quedará vacío y la partida esperará a que vuelvas.';

  @override
  String get onlineLeaveGameBody =>
      'Sales de la sala: un bot jugará en tu lugar hasta el final de la partida.';

  @override
  String get onlineDiceOffWaitingStart => 'Esperando el inicio de la partida';

  @override
  String get logPlayerReplacedByBot =>
      'ha dejado la partida: un bot juega en su lugar';

  @override
  String get botSeatTooltip => 'Jugado por un bot (jugador ausente)';

  @override
  String get rematchButton => 'Volver a jugar';

  @override
  String rematchProposal(String name) {
    return '$name propone una revancha';
  }

  @override
  String get rematchWaiting => 'Esperando a los demás jugadores…';

  @override
  String rematchSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get rematchAccept => 'Aceptar';

  @override
  String get rematchRefuse => 'Rechazar';

  @override
  String get rematchExcludedNotice =>
      'Has salido de la sala: no hay revancha para ti.';

  @override
  String get rematchCancelledNotice =>
      'No hay revancha: hacen falta al menos dos jugadores.';

  @override
  String get onlineConnecting => 'Conectando con el servidor…';

  @override
  String get onlineReconnecting => 'Conexión perdida, reconectando…';

  @override
  String get onlineSuspended =>
      'Partida suspendida: un jugador lleva demasiado tiempo ausente.';

  @override
  String onlineWaitingFor(String playerName) {
    return '$playerName está jugando…';
  }

  @override
  String actionTakesOver(String playerName) {
    return '$playerName retoma';
  }

  @override
  String actionNewHand(String playerName) {
    return '$playerName mano nueva';
  }

  @override
  String get actionBank => 'Cobrar';

  @override
  String get actionExchange => 'Cambiar';

  @override
  String get onlineDiceOffContinue => 'Jugar';

  @override
  String get onlineErrorUnreachable => 'Servidor inaccesible.';

  @override
  String get onlineErrorRoomNotFound => 'No hay ninguna sala con este código.';

  @override
  String get onlineErrorRoomFull => 'Esta sala está llena.';

  @override
  String get onlineErrorGameStarted => 'Esta partida ya ha empezado.';

  @override
  String get onlineErrorRateLimited =>
      'Demasiados intentos: vuelve a probar en un momento.';

  @override
  String get onlineErrorBadToken => 'Tu sitio en esta sala ya no existe.';

  @override
  String get onlineErrorUnsupportedVersion =>
      'Actualiza la aplicación para jugar en línea.';

  @override
  String get onlineErrorGeneric => 'Se ha producido un error.';

  @override
  String get myProfileTitle => 'Mi perfil';

  @override
  String get myProfileWelcomeTitle => '¡Bienvenido!';

  @override
  String get myProfileWelcomeMessage =>
      'Crea tu perfil: tu nombre, un apodo si quieres y la mano con la que juegas. En línea, los demás jugadores verán tu apodo, o tu nombre si no tienes.';

  @override
  String get myProfileExistingPrompt =>
      '¿Ya estás en la lista de jugadores? Toca tu nombre.';

  @override
  String get myProfileCreateButton => 'Crear mi perfil';

  @override
  String get myProfileEditButton => 'Editar mi perfil';

  @override
  String get myProfileBadge => 'Yo';

  @override
  String onlinePlayingAs(String name) {
    return 'Juegas como «$name»';
  }

  @override
  String get onlineNameInvalidError =>
      'En línea, tu apodo (o tu nombre) debe tener como máximo 20 caracteres, sin caracteres invisibles.';

  @override
  String get settingsDiceSoundLabel => 'Sonido de los dados';

  @override
  String get settingsDiceSoundRealistic => 'Realista';

  @override
  String get settingsDiceSoundSynthetic => 'Sintético';

  @override
  String get emoteThoughtful => 'Pensativo';

  @override
  String get emoteMocking => 'Muerto de risa';

  @override
  String get emoteDevastated => 'Destrozado';

  @override
  String get emoteJoyful => 'Abrazo';

  @override
  String get emotePhraseCoincidence => 'Qué casualidad...';

  @override
  String get emotePhraseStickyFive => '¡Ese cinco no se despega!';

  @override
  String get emotePhraseFullHandEmptyHand => '¡Mano llena, mano vana!';

  @override
  String get emotePhraseNeverTakeA1000 => '¡Un 1000 nunca se retoma!';

  @override
  String get emotePhraseNoWay => '¡Simplemente imposible!';

  @override
  String get emotePhraseArgh => '¡Aaaaaarg!';

  @override
  String get emotePhraseHello => '¡Hola!';

  @override
  String get emotePhraseYes => '¡Sí!';

  @override
  String get emotePhraseTooGreedy => '¡La codicia es un mal defecto!';

  @override
  String get emotePhraseTooLucky => 'Un poco demasiada suerte...';

  @override
  String get emotePhraseDryTenThousand => 'A por los 10000 de golpe';

  @override
  String get emotePhraseLucky => '¡Qué suertudo!';

  @override
  String get emotePhraseGoodLuck => '¡Buena suerte!';

  @override
  String get emotePhraseThanks => 'Gracias';

  @override
  String get emotePhraseSorryMustGo => 'Lo siento, pero tengo que irme';

  @override
  String get emoteAngry => 'Enfadado';

  @override
  String get emoteRelieved => 'Aliviado';

  @override
  String get emotePhraseStrangeChoice =>
      '¿Pero qué elección tan extraña es esta?';

  @override
  String get emotePhraseAllThatForThis => '¡Tanto esfuerzo para esto!';

  @override
  String get emotePhraseAnyoneThere => '¿Hay alguien?';

  @override
  String get emotePhraseEndlessGame => 'Esta partida es interminable...';

  @override
  String get emotePhraseAllByFives => '¡Todo con los cincos!';

  @override
  String get emotePhraseWithPanache => '¡Con estilo!';

  @override
  String get emotePhraseSmallPlayer => '¡Aficionado!';

  @override
  String get emotePhraseHaha => '¡Jaja!';

  @override
  String get emotePhraseUnfair => 'Es realmente muy injusto';

  @override
  String get emotePhrasePhew => '¡Uf!';

  @override
  String get emotePhraseAtLast => '¡Por fin!';

  @override
  String get emotePhraseCloseCall => '¡Ha estado cerca!';

  @override
  String get emotePhraseNoRefuse => 'No se le dice que no';

  @override
  String get emotePhraseWorthTrying => 'Vale la pena intentarlo';

  @override
  String get emotePhraseWellPlayed => 'Bien jugado';

  @override
  String get emotePhraseSorry => 'Lo siento';

  @override
  String get gameHistoryBar => 'Historial';

  @override
  String updateAvailableMessage(String version, int build) {
    return 'Hay una nueva versión disponible ($version, compilación $build).';
  }

  @override
  String get updateNowButton => 'Actualizar';

  @override
  String get updateLaterButton => 'Más tarde';

  @override
  String get settingsThemeTitle => 'Apariencia';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeChoiceTitle => 'Elige tu tema';

  @override
  String get themeChoiceMessage => 'Podrás cambiarlo más tarde en los ajustes.';

  @override
  String get themeChoiceContinue => 'Continuar';

  @override
  String get exchangeFivesTooltip => 'Elegir cuántos 5 guardar';

  @override
  String get exchangeIgnoreOne => 'Ignorar el cinco';

  @override
  String get exchangeIgnoreAll => 'Ignorar todos los cincos';

  @override
  String get exchangeKeepOne => 'Guardar el cinco';

  @override
  String get exchangeKeepSingle => 'Guardar un solo cinco';

  @override
  String get exchangeKeepAll => 'Guardar todos los cincos';

  @override
  String exchangeKeepCount(int count) {
    return 'Guardar $count cincos';
  }

  @override
  String get backupSectionTitle => 'Copia de seguridad';

  @override
  String get backupSectionHint =>
      'Exporta tus partidas, jugadores y ajustes a un archivo protegido con contraseña y restáuralo en este teléfono o en otro.';

  @override
  String get backupExportButton => 'Exportar mis datos';

  @override
  String get backupImportButton => 'Importar una copia';

  @override
  String get backupExportTitle => 'Proteger la copia';

  @override
  String get backupExportExplain =>
      'Elige una contraseña: es la única llave del archivo. No se guarda en ningún sitio y, sin ella, la copia es irrecuperable. Guárdala en el gestor de contraseñas del teléfono cuando te lo ofrezca.';

  @override
  String get backupAccountLabel => 'Usuario';

  @override
  String get backupPasswordLabel => 'Contraseña';

  @override
  String get backupPasswordConfirmLabel => 'Confirmar contraseña';

  @override
  String backupPasswordTooShort(int min) {
    return 'Al menos $min caracteres.';
  }

  @override
  String get backupPasswordMismatch => 'Las dos contraseñas no coinciden.';

  @override
  String get backupExportConfirm => 'Exportar';

  @override
  String get backupImportTitle => 'Restaurar una copia';

  @override
  String get backupImportModeMerge => 'Combinar';

  @override
  String get backupImportModeMergeHint =>
      'Añade las partidas y los jugadores que faltan. Los ajustes del archivo sustituyen a los actuales.';

  @override
  String get backupImportModeReplace => 'Reemplazar todo';

  @override
  String get backupImportModeReplaceHint =>
      'Borra las partidas, los jugadores y los ajustes actuales e instala los del archivo.';

  @override
  String get backupImportConfirm => 'Restaurar';

  @override
  String get backupWrongPassword =>
      'Contraseña incorrecta o archivo modificado.';

  @override
  String get backupNotABackup =>
      'Este archivo no es una copia de seguridad de TenK.';

  @override
  String get backupTooNew =>
      'Esta copia procede de una versión más reciente de TenK. Actualiza la aplicación.';

  @override
  String get backupCorrupted => 'La copia es ilegible.';

  @override
  String get backupBlockedByGame =>
      'Termina o abandona la partida en curso antes de restaurar una copia.';

  @override
  String get backupExported => 'Copia exportada.';

  @override
  String backupRestored(int games, int profiles) {
    return 'Datos restaurados: $games partidas, $profiles jugadores.';
  }

  @override
  String get backupFailed => 'La operación ha fallado.';

  @override
  String get backupWorking => 'Procesando…';

  @override
  String get backupOk => 'Aceptar';

  @override
  String get acknowledgementsButton => 'Agradecimientos';

  @override
  String get creditsButton => 'Créditos';

  @override
  String get acknowledgementsIntro =>
      'Muchas gracias a todos los beta testers de la primera hora por sus comentarios y consejos, en particular:';

  @override
  String get onlineWatchPrompt => '¿Quieres ver la partida en curso?';

  @override
  String get onlineSpectatorsTitle => 'Espectadores';

  @override
  String onlineSpectatorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espectadores',
      one: '$count espectador',
    );
    return '$_temp0';
  }

  @override
  String get onlineSpectatingBanner => 'Estás viendo esta partida.';

  @override
  String get onlineSpectatedGameClosedNotice =>
      'Todos los jugadores han abandonado la partida.';
}
