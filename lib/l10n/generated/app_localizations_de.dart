// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get splashPresents => 'präsentiert';

  @override
  String get validateButton => 'Bestätigen';

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get helpTooltip => 'Spielregeln';

  @override
  String get aboutTooltip => 'Über';

  @override
  String aboutVersionLabel(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String get closeButton => 'Schließen';

  @override
  String playersCountTitle(int count) {
    return 'Spieler ($count)';
  }

  @override
  String get autoChipLabel => 'AutoRoll';

  @override
  String get settingsAutoRollSubtitle =>
      'Deine Würfe lösen sich von selbst aus, wenn es nichts zu entscheiden gibt.';

  @override
  String get startGameButton => 'Spiel starten';

  @override
  String get newGameSectionLabel => 'Neuer Run...';

  @override
  String get resumeGamesButton => 'Spiele fortsetzen';

  @override
  String get managePlayersButton => 'Spieler verwalten';

  @override
  String get finishedGamesButton => 'Zuletzt beendete Spiele';

  @override
  String get statisticsButton => 'Statistiken';

  @override
  String playersScreenTitle(int count) {
    return 'Spieler ($count)';
  }

  @override
  String get addPlayerTooltip => 'Spieler hinzufügen';

  @override
  String get noPlayersMessage => 'Noch keine Spieler gespeichert.';

  @override
  String get newPlayerTitle => 'Neuer Spieler';

  @override
  String get editPlayerTitle => 'Spieler bearbeiten';

  @override
  String get playerNameLabel => 'Name';

  @override
  String get playerNicknameLabel => 'Spitzname (optional)';

  @override
  String get avatarSectionTitle => 'Abzeichen';

  @override
  String get avatarColorLabel => 'Farbe';

  @override
  String get avatarAnimalLabel => 'Tier';

  @override
  String get avatarAutomatic => 'Automatisch';

  @override
  String get avatarLetter => 'Buchstabe';

  @override
  String get playerNameRequiredError => 'Der Name ist erforderlich.';

  @override
  String get playerNameTakenError =>
      'Dieser Name wird bereits von einem anderen Spieler verwendet.';

  @override
  String get deletePlayerConfirmTitle => 'Diesen Spieler löschen?';

  @override
  String deletePlayerConfirmMessage(String name) {
    return 'Das Profil von „$name“ und seine Statistiken werden endgültig gelöscht. Bereits gespielte Spiele bleiben erhalten.';
  }

  @override
  String get statsSectionTime => 'Spielzeit';

  @override
  String get statsSectionGames => 'Spiele';

  @override
  String get statsSectionFigures => 'Kombinationen';

  @override
  String get statsSectionRolls => 'Züge und Würfe';

  @override
  String get statsTurns => 'Gespielte Züge';

  @override
  String get statsRolls => 'Würfe';

  @override
  String get statsRollsPerTurn => 'Würfe pro Zug';

  @override
  String get statsSectionMisc => 'Heldentaten';

  @override
  String get statsTotalTime => 'Gesamt';

  @override
  String get statsAverageTime => 'Durchschnitt pro Spiel';

  @override
  String get statsShortestTime => 'Kürzestes';

  @override
  String get statsLongestTime => 'Längstes';

  @override
  String get statsGamesPlayed => 'Gespielt';

  @override
  String get statsGamesWon => 'Gewonnen';

  @override
  String get statsGamesLost => 'Verloren';

  @override
  String get statsLoneAces => 'Einzelne 1en behalten';

  @override
  String get statsLoneFives => 'Einzelne 5en behalten';

  @override
  String get statsBrelans => 'Drillinge';

  @override
  String get statsCarres => 'Vierlinge';

  @override
  String get statsQuintes => 'Fünflinge';

  @override
  String get statsSuites => 'Straßen';

  @override
  String get statsSmallSuites => 'davon kleine';

  @override
  String get statsBigSuites => 'davon große';

  @override
  String get statsAceQuints => 'Fünf 1en';

  @override
  String get statsAceQuintsWon => 'davon siegreich';

  @override
  String get statsBestTurn => 'Bester Zug';

  @override
  String get statsHotDiceRun => 'Heiße Würfel in Folge';

  @override
  String get statsBusts => 'Fehlwürfe';

  @override
  String get statsLongestBustStreak => 'längste Serie';

  @override
  String get statsSelfBars => 'Selbst gestrichen';

  @override
  String get statsBarsInflicted => 'Andere gestrichen';

  @override
  String get scoreChartTitle => 'Punkteverlauf';

  @override
  String get gameStatsTitle => 'Spielstatistiken';

  @override
  String get gameStatsGameSection => 'Spiel';

  @override
  String get gameStatsFiguresSection => 'Kombinationen im Spiel';

  @override
  String get gameStatsDuration => 'Spielzeit';

  @override
  String gameStatsPlayerSummary(int turns, int best, int busts) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns Züge',
      one: '$turns Zug',
    );
    String _temp1 = intl.Intl.pluralLogic(
      busts,
      locale: localeName,
      other: '$busts Fehlwürfe',
      one: '$busts Fehlwurf',
    );
    return '$_temp0 · bester $best · $_temp1';
  }

  @override
  String statsPlayerSummary(int games, int won, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games Spiele',
      one: '$games Spiel',
    );
    String _temp1 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won gewonnen',
      one: '$won gewonnen',
    );
    return '$_temp0 · $_temp1 · bester $best';
  }

  @override
  String get scoreChartEmpty =>
      'Noch kein Zug beendet: Es gibt noch nichts darzustellen.';

  @override
  String get replayUnavailable =>
      'Dieses Spiel kann nicht wiedergegeben werden: sein Protokoll ist unvollständig.';

  @override
  String get replayPlay => 'Abspielen';

  @override
  String get replayPause => 'Pause';

  @override
  String replayTurnOf(int turn, int count) {
    return '$turn / $count';
  }

  @override
  String scoreChartTurn(int turn) {
    return 'Zug $turn';
  }

  @override
  String get scoreChartXAxis => 'Gespielte Züge';

  @override
  String get statsBreakdownRow => 'davon';

  @override
  String get statsRecordsTitle => 'Rekorde';

  @override
  String get statsNoRecordYet => 'Noch keine Rekorde.';

  @override
  String statsValueWithHolder(String value, String holders) {
    return '$value — $holders';
  }

  @override
  String get pickPlayersTitle => 'Spieler auswählen';

  @override
  String get addHumanTooltip => 'Spieler hinzufügen';

  @override
  String get addBotTooltip => 'Bot hinzufügen';

  @override
  String get createPlayerButton => 'Neuer Spieler';

  @override
  String get noPlayersToPickMessage =>
      'Keine Spieler gespeichert. Lege einen an, um zu beginnen.';

  @override
  String get botLabel => 'Bot';

  @override
  String get removeSeatTooltip => 'Aus dem Spiel entfernen';

  @override
  String get notEnoughPlayersMessage =>
      'Es werden mindestens zwei Spieler benötigt.';

  @override
  String playerGamesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spiele gespielt',
      one: '$count Spiel gespielt',
      zero: 'Noch kein Spiel gespielt',
    );
    return '$_temp0';
  }

  @override
  String pausedGamesSectionLabel(int count) {
    return 'Unterbrochene Runs ($count)';
  }

  @override
  String finishedRunsSectionLabel(int count) {
    return 'Beendete Runs ($count)';
  }

  @override
  String get noPausedGamesMessage => 'Noch keine pausierten Spiele.';

  @override
  String get noFinishedRunsMessage => 'Noch keine beendeten Runs.';

  @override
  String get gameRunParticipantsSeparator => ' vs. ';

  @override
  String get deleteGameConfirmTitle => 'Dieses Spiel löschen?';

  @override
  String deleteGameConfirmMessage(String alias) {
    return 'Das Spiel „$alias“ wird endgültig gelöscht.';
  }

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get deleteButton => 'Löschen';

  @override
  String get resumeLastGameDialogTitle => 'Spiel fortsetzen?';

  @override
  String resumeLastGameDialogMessage(String alias) {
    return 'Ein Spiel „$alias“ läuft noch. Möchtest du es fortsetzen?';
  }

  @override
  String get resumeGameButton => 'Fortsetzen';

  @override
  String get gameOverReplayButton => 'Spiel noch einmal ansehen';

  @override
  String get gameOverRestartButton => 'Nochmal spielen';

  @override
  String get scoreGridLabel => 'Punktetabelle';

  @override
  String get finalRoundBanner =>
      'Letzte Runde: Ein Spieler hat 10000 erreicht!';

  @override
  String get currentRollZoneLabel => 'Spielfeld';

  @override
  String currentRollZoneLabelWithScore(int points) {
    return 'Spielfeld ($points)';
  }

  @override
  String get currentHandZoneLabel => 'Aktuelle Hand';

  @override
  String get logHotDiceMessage => 'Heiße Würfel!';

  @override
  String get logScoreCollisionMessage => 'Punktzahl gestrichen:';

  @override
  String logRollGainMessage(String kept, int gain, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Würfel',
      one: '$count Würfel',
    );
    return '$kept: $gain, $_temp0 => $total Pkt.';
  }

  @override
  String logRollGainHotDiceMessage(String kept, int gain, int total) {
    return '$kept: $gain, heiße Würfel => $total Pkt.';
  }

  @override
  String logRollOvershootMessage(String kept, int gain, int total, int score) {
    return '$kept: $gain => $total Pkt., also $score insgesamt';
  }

  @override
  String logBankedMessage(int score, int total) {
    return '$score Pkt. eingelöst => $total Pkt.';
  }

  @override
  String logResumedHandMessage(int score) {
    return '$score Pkt. übernommen';
  }

  @override
  String logBustMessage(int lost) {
    return '$lost: Fehlwurf!';
  }

  @override
  String logBustTiretMessage(int lost, int score) {
    return '$lost: Fehlwurf! => $score Strich';
  }

  @override
  String logBustBarredPrefix(int lost) {
    return '$lost: Fehlwurf! =>';
  }

  @override
  String logBustBarredReturnMessage(int score) {
    return 'zurück auf $score';
  }

  @override
  String get inheritedHandExceedsWinning =>
      'Diese Hand zu übernehmen würde bereits 10000 überschreiten: Einlösen nicht möglich.';

  @override
  String get rollButton => 'Würfeln';

  @override
  String get showProbabilitiesSetting => 'Wahrscheinlichkeiten anzeigen';

  @override
  String get showProbabilitiesSettingSubtitle =>
      'Zeigt auf der Schaltfläche „Würfeln“ die Chance, mindestens einen Punkt zu erzielen';

  @override
  String get stopButton => 'Aufhören';

  @override
  String get bustedTitle => 'Verloren!';

  @override
  String get bustExceedsTarget => 'Dieser Wurf würde 10000 überschreiten.';

  @override
  String get bustFullHandAtTarget =>
      'Heiße Würfel bei 10000: Aufhören ist nicht erlaubt, und alles neu zu würfeln würde überschreiten.';

  @override
  String get bustContinueButton => 'Weiter';

  @override
  String get inheritedHandDialogTitle => 'Übernehmen?';

  @override
  String inheritedHandDialogMessage(int score, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Würfel',
      one: '$count Würfel',
    );
    return '$score, $_temp0';
  }

  @override
  String get resumeHandButton => 'Hand übernehmen';

  @override
  String get newHandButton => 'Neue Hand';

  @override
  String get inheritedHandKeep => 'Hand übernommen';

  @override
  String get inheritedHandFresh => 'Neue Hand';

  @override
  String get failureBelowMinimum => 'Punktzahl zu niedrig, um aufzuhören.';

  @override
  String get failureEndsIn50 =>
      'Du darfst nicht bei einer Punktzahl aufhören, die auf 50 endet.';

  @override
  String get failureMustContinueHotDice => 'Du musst erneut würfeln.';

  @override
  String get failureMustContinueFinalRound =>
      'Du kannst nicht aufhören: Die letzte Runde erfordert genau 10000 Punkte.';

  @override
  String get failureNotRolledYet =>
      'Du musst würfeln, bevor du aufhören kannst.';

  @override
  String get failureWouldMakeWinningImpossible =>
      'Jetzt aufzuhören würde es unmöglich machen, genau 10000 zu erreichen.';

  @override
  String get settingsDelaysTitle => 'Verzögerungen';

  @override
  String get settingsDelaysDescription =>
      'Verzögerung, bevor eine automatische Aktion von selbst ausgelöst wird. 0 zum Deaktivieren.';

  @override
  String get settingsAiDelayLabel => 'KI-Nachrichten (ms)';

  @override
  String get settingsAutoActionDelayLabel =>
      'Automatische Aktionen des menschlichen Spielers (ms)';

  @override
  String get settingsBustPopupTimerLabel =>
      'Timer des Patzer-Dialogs (s, 0 = keiner)';

  @override
  String get settingsDiceTitle => 'Würfel';

  @override
  String get settingsDiceUniform => 'Einheitlich';

  @override
  String get settingsDiceVaried => 'Bunt gemischt';

  @override
  String get settingsDiceRenderingLabel => 'Würfeldarstellung';

  @override
  String get settingsDiceRenderingAuto => 'Auto';

  @override
  String get settingsDiceRendering3d => '3D';

  @override
  String get settingsDiceRenderingFlat => '2D';

  @override
  String get settingsDiceRenderingHint =>
      '2D schont den Akku. Auto wählt es auf einfachen Handys.';

  @override
  String get settingsSoundsTitle => 'Sound';

  @override
  String get settingsMusicLabel => 'Hintergrundmusik';

  @override
  String get settingsMusicTrackLabel => 'Musikschleife';

  @override
  String get settingsMusicTrackOriginal => 'Original';

  @override
  String get settingsAdvancedTitle => 'Erweiterte Optionen';

  @override
  String get settingsAdvancedModeLabel => 'Erweiterter Modus';

  @override
  String get settingsAdvancedModeSubtitle =>
      'Schalte ihn aus, um zum normalen Modus (Wonderland) zurückzukehren.';

  @override
  String get advancedModePromptTitle => 'Erweiterten Modus aktivieren?';

  @override
  String get advancedModePromptBody =>
      'Der erweiterte Modus zeigt Optionen für Neugierige: Verzögerungen, Wahrscheinlichkeiten, Datensicherung. Du kannst jederzeit zum normalen Modus (Wonderland) zurückkehren.';

  @override
  String get advancedModeEnableButton => 'Aktivieren';

  @override
  String get settingsSoundEffectsLabel => 'Soundeffekte';

  @override
  String get settingsHandednessLabel => 'Anordnung der Schaltflächen';

  @override
  String get settingsHandednessRight => 'Rechtshänder';

  @override
  String get settingsHandednessLeft => 'Linkshänder';

  @override
  String get settingsControlsTitle => 'Steuerung';

  @override
  String get settingsShakeToRollLabel => 'Schütteln zum Würfeln';

  @override
  String get settingsInheritedHandTwoButtonsLabel =>
      'Übernahme-Dialog: zwei Schaltflächen';

  @override
  String get settingsInheritedHandTwoButtonsSubtitle =>
      'Aus: nur eine Bestätigungsschaltfläche, der Schalter entscheidet über die Übernahme. An: eine Schaltfläche zum Übernehmen, eine zum Ablehnen.';

  @override
  String get settingsPausedGamesTitle => 'Pausierte Spiele';

  @override
  String get settingsConfirmBeforeDeleteGameLabel =>
      'Vor dem Löschen eines Spiels bestätigen';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get settingsLanguageSystemOption => 'Telefonsprache';

  @override
  String get reorderPlayersHint =>
      'Ziehe einen Spieler an seinem Griff, um die Reihenfolge am Tisch zu ändern.';

  @override
  String get reorderPlayerHandleLabel => 'Diesen Spieler verschieben';

  @override
  String get diceOffTitle => 'Wer beginnt?';

  @override
  String get diceOffInstructions =>
      'Alle würfeln gleichzeitig: Der Niedrigste beginnt. Bei Gleichstand würfeln die Gleichplatzierten erneut.';

  @override
  String diceOffTieBreak(String names) {
    return 'Unentschieden: $names würfeln erneut.';
  }

  @override
  String diceOffWinnerAnnouncement(String playerName) {
    return '$playerName beginnt das Spiel!';
  }

  @override
  String get gameOverTitle => 'Spielende';

  @override
  String winnerAnnouncement(String playerName) {
    return '$playerName gewinnt!';
  }

  @override
  String playerScoreLine(String name, int score) {
    return '$name: $score';
  }

  @override
  String get passDeviceInstruction => 'Gib das Gerät weiter an';

  @override
  String get readyButton => 'Bereit';

  @override
  String get notEnteredLabel => '(noch nicht eingestiegen)';

  @override
  String get opportunityTooltip =>
      'Nur 200 Punkte davon entfernt, den Spieler direkt darüber zu streichen!';

  @override
  String get dangerTooltip =>
      'Gefahr: Der Spieler direkt darunter ist nur 200 Punkte entfernt und könnte dich streichen';

  @override
  String get tiretTooltip =>
      'Strich: Ein zweiter Fehlwurf streicht die Punktzahl';

  @override
  String get radarTargetsTooltip =>
      'Punktestände, die die laufende Hand streichen könnte';

  @override
  String get radarGapTooltip => 'Abstand zur Summe der laufenden Hand';

  @override
  String gridGapAhead(int points) {
    return '$points vorn';
  }

  @override
  String gridGapBehind(int points) {
    return '$points hinten';
  }

  @override
  String get previousScoreHadTiretTooltip =>
      'Die vorige Punktzahl trug einen Strich';

  @override
  String get rankFirstTooltip => 'In Führung';

  @override
  String get rankSecondTooltip => '2. nach Punkten';

  @override
  String get rankThirdTooltip => '3. nach Punkten';

  @override
  String get rulesScreenTitle => 'Spielregeln';

  @override
  String get tutorialTitle => 'Tutorial';

  @override
  String get tutorialSkip => 'Überspringen';

  @override
  String get tutorialLessonHome => 'Der Startbildschirm';

  @override
  String get tutorialHomeIntro =>
      'Das ist der Startbildschirm. Jeder Chip öffnet einen Bildschirm; langes Drücken auf einen Chip zeigt seinen Namen. Machen wir einen Rundgang.';

  @override
  String get tutorialHomeNewGame =>
      'Neues Spiel: Wähle die Spieler, Menschen oder Bots, und ihre Reihenfolge am Tisch, um auf diesem Telefon zu spielen.';

  @override
  String get tutorialHomeOnline =>
      'Online spielen: Erstelle einen Raum und teile seinen Code, oder tritt dem eines Freundes bei; jeder spielt auf seinem Telefon.';

  @override
  String get tutorialHomeResume =>
      'Fortsetzen: pausierte Spiele, dort fortgesetzt, wo du sie verlassen hast. Dieser Chip bleibt inaktiv, solange es keine gibt.';

  @override
  String get tutorialHomePlayers =>
      'Spieler: die Spielerprofile, mit Spitznamen und Händigkeit (Rechts- oder Linkshänder).';

  @override
  String get tutorialHomeFinished =>
      'Beendete Spiele: Sieh sie dir Zug für Zug an, mit Punktetabelle, Verlauf und Statistiken.';

  @override
  String get tutorialHomeStatistics =>
      'Statistiken: die Rekorde und die Bilanz jedes Spielers.';

  @override
  String get tutorialHomeRules =>
      'Regeln: die Spielregeln und die Lektionen dieses Tutorials, einzeln wiederholbar.';

  @override
  String get tutorialHomeSettings =>
      'Einstellungen: Sprache, Töne, Würfelfarben, Verzögerungen und weitere Optionen.';

  @override
  String get tutorialHomeAbout =>
      'Über: die Version der App und ihre Informationen.';

  @override
  String get tutorialHomeOutro =>
      'Jetzt wird gespielt: In der nächsten Lektion spielst du deinen ersten Zug.';

  @override
  String get tutorialFinalOutro =>
      'Der Bot ist gestrichen und muss nun selbst die 10.000 versuchen. Jetzt kennst du alle Regeln: Viel Spaß!';

  @override
  String get tutorialFinalExact =>
      'Drei 4en: genau 10.000! Das wird automatisch genommen.';

  @override
  String get tutorialFinalNoStop =>
      '100: 9.600. In der Schlussrunde darfst du nicht aufhören: Wirf weiter.';

  @override
  String get tutorialFinalIntro =>
      'Der Bot hat 10.000 erreicht: Das ist die Schlussrunde. Um zu gewinnen, musst du gleichziehen, was ihn streicht. Vorher aufzuhören ist verboten.';

  @override
  String get tutorialCollisionOutro =>
      'Der Bot ist gestrichen und fällt auf 1.500 zurück. Auch eine ältere Zeile eines anderen Spielers wird gestrichen, wenn du sie erreichst.';

  @override
  String get tutorialCollisionCollide =>
      'Zwei Einsen: 200. Du hättest 2.000, den Stand des Bots, rot in seinem Radar. Hör auf, um ihn zu streichen.';

  @override
  String get tutorialCollisionIntro =>
      'Auf der Zeile des Bots zeigt das Radar seine Punktestände, die du streichen könntest: Dieselbe Summe zu erreichen wirft ihn zurück.';

  @override
  String get tutorialInheritOutro =>
      'Nach einem Fehlwurf beginnt man immer mit 5 neuen Würfeln. Eine Hand, die nicht mehr verbucht werden könnte, wird nie angeboten.';

  @override
  String get tutorialInheritStop => 'Eine 1: Die Hand ist 1.100 wert. Hör auf.';

  @override
  String get tutorialInheritTake =>
      'Der Bot hat bei 1.000 aufgehört und 2 Würfel übrig gelassen. Tippe auf ✓, um seine Hand zu übernehmen: Du startest mit seinen 1.000 Punkten.';

  @override
  String get tutorialInheritIntro =>
      'Wenn ein Spieler aufhört und Würfel übrig lässt, darf der nächste sie übernehmen, mit seinen Punkten als Basis.';

  @override
  String get tutorialExtensionOutro =>
      'Die Erweiterung gilt den ganzen Zug, sogar für eine 5 (100 statt 50), und verfällt bei heißen Würfeln.';

  @override
  String get tutorialExtensionExtended =>
      'Eine einzelne 2 zählt nichts… außer hier: Nach deinem Drilling aus 2en ist sie 100 wert (in Rot). Die Hand hat 300: Hör auf.';

  @override
  String get tutorialExtensionBrelan =>
      'Drei 2en: 200. Wirf die letzten 2 Würfel neu.';

  @override
  String get tutorialExtensionIntro =>
      'Nach einem Drilling zählt ein einzelner Würfel desselben Werts später im Zug 100 Punkte.';

  @override
  String get tutorialBustOutro =>
      'Ein Fehlwurf markiert die Zeile mit einem Strich; ein zweiter streicht sie. Bei 0 kostet ein Fehlwurf nichts.';

  @override
  String get tutorialBustBarred =>
      'Zweiter Fehlwurf: Die Zeile 1.500 ist gestrichen, du fällst auf 500 zurück, deinen vorherigen Stand. Tippe auf ✓.';

  @override
  String get tutorialBustRollAgain =>
      'Deine Zeile hat einen Strich: Ein zweiter Fehlwurf würde sie streichen. Wirf trotzdem.';

  @override
  String get tutorialBustTiret =>
      'Fehlwurf! Die Hand ist verloren, und deine Zeile mit 1.500 bekommt einen Strich. Tippe auf ✓.';

  @override
  String get tutorialBustIntro =>
      'Ein Wurf ohne Punkte ist ein Fehlwurf: Die laufende Hand ist verloren. Du hast 1.500 Punkte.';

  @override
  String get tutorialHotDiceOutro =>
      'Merke: Nie bei einer Summe aufhören, die auf 50 endet, und heiße Würfel werden immer neu geworfen.';

  @override
  String get tutorialHotDiceStop =>
      '500: genug zum Einstieg, und keine 50 am Ende. Hör auf.';

  @override
  String get tutorialHotDiceFives =>
      'Zwei 5en, aber freiwillig: Dieser Knopf bietet an, 0, 1 oder 2 zu behalten, mit der Gesamtpunktzahl, die du hättest. Mit beiden würden 550 auf 50 enden: Aufhören wäre unmöglich. Behalte nur eine.';

  @override
  String get tutorialHotDiceFullHand =>
      'Drei 3en: 300, die Hand steigt auf 450. Alle Würfel haben gezählt: heiße Würfel! Der Rahmen der Hand zeigt deine mögliche Summe; du wirfst alle 5 neu und darfst nicht aufhören.';

  @override
  String get tutorialHotDiceKept =>
      'Die 1 und die 5 bleiben liegen: Die Hand ist 150 wert. Wirf die anderen 3 Würfel neu.';

  @override
  String get tutorialHotDiceIntro =>
      'Wenn alle Würfel zählen, sind es heiße Würfel: Man wirft alle 5 neu. Und eine einzelne 5 ist manchmal freiwillig.';

  @override
  String get tutorialBasicsOutro =>
      '700 Punkte verbucht: Du bist im Spiel! Ab jetzt muss jeder Zug mindestens 200 Punkte bringen.';

  @override
  String get tutorialBasicsBrelan =>
      'Drei 6en: Ein Drilling zählt das Hundertfache seines Werts, hier 600 (drei Einsen: 1000). Die Hand ist 700 wert, genug zum Einstieg: Tippe auf die Hand, um aufzuhören.';

  @override
  String get tutorialBasicsAce =>
      'Allein zählen nur die 1 (100) und die 5 (50): Die 1 wird beiseitegelegt. Zum Einstieg braucht man 500 Punkte in einem Zug: Wirf die anderen 4 Würfel neu.';

  @override
  String get tutorialBasicsIntro =>
      'Willkommen bei Le 10000! Ziel: genau 10.000 Punkte erreichen. In jedem Zug wirfst du 5 Würfel und legst die zählenden beiseite.';

  @override
  String get tutorialLessonFinalRound => 'Die Schlussrunde';

  @override
  String get tutorialLessonCollision => 'Einen Spieler streichen';

  @override
  String get tutorialLessonInheritedHand => 'Die geerbte Hand';

  @override
  String get tutorialLessonExtension => 'Die Erweiterungsregel';

  @override
  String get tutorialLessonBust => 'Der Fehlwurf';

  @override
  String get tutorialLessonHotDice => 'Heiße Würfel';

  @override
  String get tutorialLessonBasics => 'Die Grundlagen';

  @override
  String get tutorialBotTurn => 'Der Bot ist dran: Er spielt allein.';

  @override
  String get tutorialRollPrompt => 'Tippe auf den Würfeln-Knopf.';

  @override
  String get tutorialWholePath => 'Das ganze Tutorial';

  @override
  String get tutorialLessonsTitle => 'Tutorial-Lektionen';

  @override
  String get tutorialNextLesson => 'Nächste Lektion';

  @override
  String tutorialLessonCounter(int number, int total, String title) {
    return 'Lektion $number/$total: $title';
  }

  @override
  String get tutorialPlayerName => 'Du';

  @override
  String get tutorialNext => 'Weiter';

  @override
  String get tutorialFinish => 'Spielen';

  @override
  String get tutorialReplayButton => 'Tutorial-Lektionen';

  @override
  String get rulesGoalTitle => 'Ziel des Spiels';

  @override
  String get rulesGoalBody =>
      'Genau 10.000 Punkte erreichen. Überschreiten zählt nicht.';

  @override
  String get rulesTurnTitle => 'Ablauf eines Zuges';

  @override
  String get rulesTurnBody =>
      'Du würfelst 5 Würfel, legst mindestens einen punktebringenden Würfel beiseite und würfelst dann die übrigen neu oder hörst auf und verbuchst. Bringt ein Wurf nichts, ist es ein Fehlwurf: Du verlierst alles, was du in diesem Zug gesammelt hast.';

  @override
  String get rulesScoringTitle => 'Was Punkte bringt';

  @override
  String get rulesScoringBody =>
      '• Eine einzelne 1: 100 Punkte. Eine einzelne 5: 50 Punkte. Andere einzelne Werte (2, 3, 4, 6) bringen nichts.\n• Ein Drilling: Augenzahl × 100 (drei 6en sind 600 wert), außer drei 1en: 1000.\n• Ein Vierling: 1000 Punkte mehr als der passende Drilling (vier 6en sind 1600 wert, vier 1en 2000).\n• Fünf gleiche Würfel sind Augenzahl × 1000 wert. Fünf 1en bringen direkt 10.000 Punkte: der sofortige Sieg.\n• Eine Straße aus 5 aufeinanderfolgenden Würfeln (1-2-3-4-5 oder 2-3-4-5-6) ist 500 Punkte wert.';

  @override
  String get rulesBustTitle => 'Fehlwurf und Streichung';

  @override
  String get rulesBustBody =>
      'Ein Fehlwurf setzt einen Strich auf deine aktuelle Punktezeile. Hatte sie schon einen, wird sie gestrichen und du fällst auf deinen vorigen Stand zurück. Erreichst du dieselbe Summe wie ein anderer Spieler, wird dieser gestrichen.';

  @override
  String get rulesEntryTitle => 'Aufhören';

  @override
  String get rulesEntryBody =>
      '• Du brauchst mindestens 500 Punkte, um ins Spiel zu kommen, danach mindestens 200 pro Zug.\n• Du darfst nie bei einer Zugsumme aufhören, die auf 50 endet (250, 450…).\n• Bringen alle deine Würfel Punkte („heiße Würfel“), musst du alle 5 neu würfeln.';

  @override
  String get rulesExtensionTitle => 'Die Erweiterungsregel';

  @override
  String get rulesExtensionBody =>
      'Hast du einen Drilling oder Vierling verbucht, ist jeder einzelne Würfel desselben Werts später im Zug 100 wert, auch eine 5. Bei heißen Würfeln entfällt das.';

  @override
  String get rulesInheritTitle => 'Die Würfel des vorigen Spielers erben';

  @override
  String get rulesInheritBody =>
      'Hörst du mit ungeworfenen Würfeln auf, darf der nächste Spieler diese Würfel samt deinem Punktestand als Basis übernehmen oder mit 5 neuen Würfeln beginnen. Nach einem Fehlwurf beginnt er immer mit 5 neuen Würfeln.';

  @override
  String get rulesVictoryTitle => 'Genau 10.000 und Schlussrunde';

  @override
  String get rulesVictoryBody =>
      'Sobald ein Wurf genau 10.000 ermöglicht, erfolgt die Aufnahme automatisch und der Zug endet. Die anderen Spieler haben dann einen letzten Zug, um gleichzuziehen: Darin darf niemand unter 10.000 aufhören, man muss gleichziehen oder einen Fehlwurf machen. Erreicht ein anderer Spieler ebenfalls genau 10.000, streicht er den ersten und eine neue Schlussrunde beginnt um ihn herum.\nSonderfall: Eine volle Hand, die genau auf 10.000 fällt, ist ein Fehlwurf, da sie zum Weiterwürfeln zwingt. Nur das Ass-Quintett gewinnt.';

  @override
  String get onlinePlayButton => 'Online spielen';

  @override
  String get onlineResumeButton => 'Online-Spiel fortsetzen';

  @override
  String get onlineTitle => 'Online-Spiel';

  @override
  String get onlineCreateButton => 'Raum erstellen';

  @override
  String get onlineJoinButton => 'Beitreten';

  @override
  String get onlineCodeLabel => 'Raumcode';

  @override
  String get onlineOrDivider => 'oder';

  @override
  String get onlineShareHint =>
      'Gib diesen Code an die anderen Spieler weiter, damit sie beitreten können.';

  @override
  String get onlineShareButton => 'Code teilen';

  @override
  String onlineShareMessage(String code, String link) {
    return 'Tritt meiner Online-Partie von Le 10000 bei! Raumcode: $code\n$link';
  }

  @override
  String onlinePlayersHeader(int count, int max) {
    return 'Spieler ($count/$max)';
  }

  @override
  String get onlineHostBadge => 'Gastgeber';

  @override
  String get onlineDisconnectedBadge => 'Getrennt';

  @override
  String get onlineNeedTwoPlayers =>
      'Es braucht mindestens 2 Spieler, alle verbunden.';

  @override
  String get onlineWaitingForHost => 'Warten, bis der Gastgeber startet …';

  @override
  String get onlineResumeDialogTitle => 'Online-Spiel fortsetzen?';

  @override
  String get onlineResumeDialogMessage =>
      'Ein Online-Spiel läuft. Möchtest du ihm wieder beitreten?';

  @override
  String get onlinePauseButton => 'Pausieren';

  @override
  String get onlineLeaveButton => 'Verlassen';

  @override
  String get onlineLeaveConfirmTitle => 'Online-Spiel verlassen?';

  @override
  String get onlineLeaveConfirmBody =>
      'In einem begonnenen Spiel bleibt dein Platz leer und das Spiel wartet auf deine Rückkehr.';

  @override
  String get onlineLeaveGameBody =>
      'Du verlässt den Raum: Ein Bot spielt bis zum Ende der Partie an deiner Stelle.';

  @override
  String get onlineDiceOffWaitingStart => 'Warten auf den Spielbeginn';

  @override
  String get logPlayerReplacedByBot =>
      'hat die Partie verlassen: Ein Bot spielt an seiner Stelle';

  @override
  String get botSeatTooltip => 'Von einem Bot gespielt (Spieler gegangen)';

  @override
  String get rematchButton => 'Nochmal spielen';

  @override
  String rematchProposal(String name) {
    return '$name schlägt eine Revanche vor';
  }

  @override
  String get rematchWaiting => 'Warten auf die anderen Spieler…';

  @override
  String rematchSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get rematchAccept => 'Annehmen';

  @override
  String get rematchRefuse => 'Ablehnen';

  @override
  String get rematchExcludedNotice =>
      'Du hast den Raum verlassen: keine Revanche für dich.';

  @override
  String get rematchCancelledNotice =>
      'Keine Revanche: Es braucht mindestens zwei Spieler.';

  @override
  String get onlineConnecting => 'Verbindung zum Server …';

  @override
  String get onlineReconnecting => 'Verbindung verloren, verbinde neu …';

  @override
  String get onlineSuspended =>
      'Spiel unterbrochen: Ein Spieler ist zu lange abwesend.';

  @override
  String onlineWaitingFor(String playerName) {
    return '$playerName ist am Zug …';
  }

  @override
  String actionTakesOver(String playerName) {
    return '$playerName übernimmt';
  }

  @override
  String actionNewHand(String playerName) {
    return '$playerName neue Hand';
  }

  @override
  String get actionBank => 'Kassieren';

  @override
  String get actionExchange => 'Tauschen';

  @override
  String get onlineDiceOffContinue => 'Spielen';

  @override
  String get onlineErrorUnreachable => 'Server nicht erreichbar.';

  @override
  String get onlineErrorRoomNotFound => 'Kein Raum mit diesem Code.';

  @override
  String get onlineErrorRoomFull => 'Dieser Raum ist voll.';

  @override
  String get onlineErrorGameStarted => 'Dieses Spiel hat bereits begonnen.';

  @override
  String get onlineErrorRateLimited =>
      'Zu viele Versuche: Versuche es gleich noch einmal.';

  @override
  String get onlineErrorBadToken =>
      'Dein Platz in diesem Raum existiert nicht mehr.';

  @override
  String get onlineErrorUnsupportedVersion =>
      'Aktualisiere die App, um online zu spielen.';

  @override
  String get onlineErrorGeneric => 'Es ist ein Fehler aufgetreten.';

  @override
  String get myProfileTitle => 'Mein Profil';

  @override
  String get myProfileWelcomeTitle => 'Willkommen!';

  @override
  String get myProfileWelcomeMessage =>
      'Erstelle dein Profil: deinen Namen, auf Wunsch einen Spitznamen, und die Hand, mit der du spielst. Online sehen die anderen Spieler deinen Spitznamen oder, falls du keinen hast, deinen Namen.';

  @override
  String get myProfileExistingPrompt =>
      'Schon in der Spielerliste? Tippe auf deinen Namen.';

  @override
  String get myProfileCreateButton => 'Mein Profil erstellen';

  @override
  String get myProfileEditButton => 'Mein Profil bearbeiten';

  @override
  String get myProfileBadge => 'Ich';

  @override
  String onlinePlayingAs(String name) {
    return 'Du spielst als „$name“';
  }

  @override
  String get onlineNameInvalidError =>
      'Online darf dein Spitzname (oder dein Name) höchstens 20 Zeichen lang sein, ohne unsichtbare Zeichen.';

  @override
  String get settingsDiceSoundLabel => 'Würfelgeräusch';

  @override
  String get settingsDiceSoundRealistic => 'Realistisch';

  @override
  String get settingsDiceSoundSynthetic => 'Synthetisch';

  @override
  String get emoteThoughtful => 'Nachdenklich';

  @override
  String get emoteMocking => 'Totgelacht';

  @override
  String get emoteDevastated => 'Am Boden zerstört';

  @override
  String get emoteJoyful => 'Umarmung';

  @override
  String get emotePhraseCoincidence => 'Was für ein Zufall...';

  @override
  String get emotePhraseStickyFive => 'Die Fünf klebt!';

  @override
  String get emotePhraseFullHandEmptyHand => 'Volle Hand, leere Hand!';

  @override
  String get emotePhraseNeverTakeA1000 => 'Eine 1000 übernimmt man nie!';

  @override
  String get emotePhraseNoWay => 'Einfach nicht möglich!';

  @override
  String get emotePhraseArgh => 'Aaaaaargh!';

  @override
  String get emotePhraseHello => 'Hallo!';

  @override
  String get emotePhraseYes => 'Ja!';

  @override
  String get emotePhraseTooGreedy => 'Gier ist eine hässliche Schwäche!';

  @override
  String get emotePhraseTooLucky => 'Ein bisschen zu viel Glück...';

  @override
  String get emotePhraseDryTenThousand => 'Die 10000 auf einen Schlag';

  @override
  String get emotePhraseLucky => 'Du Glückspilz!';

  @override
  String get emotePhraseGoodLuck => 'Viel Glück!';

  @override
  String get emotePhraseThanks => 'Danke';

  @override
  String get emotePhraseSorryMustGo => 'Sorry, aber ich muss los';

  @override
  String get emoteAngry => 'Verärgert';

  @override
  String get emoteRelieved => 'Erleichtert';

  @override
  String get emotePhraseStrangeChoice =>
      'Was ist denn das für eine seltsame Wahl?';

  @override
  String get emotePhraseAllThatForThis => 'So viel Aufwand dafür!';

  @override
  String get emotePhraseAnyoneThere => 'Ist da jemand?';

  @override
  String get emotePhraseEndlessGame => 'Dieses Spiel nimmt kein Ende...';

  @override
  String get emotePhraseAllByFives => 'Alles mit den Fünfen!';

  @override
  String get emotePhraseWithPanache => 'Mit Bravour!';

  @override
  String get emotePhraseSmallPlayer => 'Anfänger!';

  @override
  String get emotePhraseHaha => 'Haha!';

  @override
  String get emotePhraseUnfair => 'Das ist echt total unfair';

  @override
  String get emotePhrasePhew => 'Puh!';

  @override
  String get emotePhraseAtLast => 'Endlich!';

  @override
  String get emotePhraseCloseCall => 'Das war knapp!';

  @override
  String get emotePhraseNoRefuse => 'Da sage ich nicht nein';

  @override
  String get emotePhraseWorthTrying => 'Einen Versuch ist es wert';

  @override
  String get emotePhraseWellPlayed => 'Gut gespielt';

  @override
  String get emotePhraseSorry => 'Tut mir leid';

  @override
  String get gameHistoryBar => 'Verlauf';

  @override
  String updateAvailableMessage(String version, int build) {
    return 'Eine neue Version ist verfügbar ($version, Build $build).';
  }

  @override
  String get updateNowButton => 'Aktualisieren';

  @override
  String get updateLaterButton => 'Später';

  @override
  String get settingsThemeTitle => 'Darstellung';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeChoiceTitle => 'Wähle dein Design';

  @override
  String get themeChoiceMessage =>
      'Du kannst es später in den Einstellungen ändern.';

  @override
  String get themeChoiceContinue => 'Weiter';

  @override
  String get exchangeFivesTooltip => 'Anzahl behaltener 5er wählen';

  @override
  String get exchangeIgnoreOne => 'Die 5 ignorieren';

  @override
  String get exchangeIgnoreAll => 'Alle 5en ignorieren';

  @override
  String get exchangeKeepOne => 'Die 5 behalten';

  @override
  String get exchangeKeepSingle => 'Nur eine 5 behalten';

  @override
  String get exchangeKeepAll => 'Alle 5en behalten';

  @override
  String exchangeKeepCount(int count) {
    return '$count 5en behalten';
  }

  @override
  String get backupSectionTitle => 'Datensicherung';

  @override
  String get backupSectionHint =>
      'Exportiere deine Spiele, Spieler und Einstellungen in eine passwortgeschützte Datei und stelle sie auf diesem oder einem anderen Telefon wieder her.';

  @override
  String get backupExportButton => 'Meine Daten exportieren';

  @override
  String get backupImportButton => 'Sicherung importieren';

  @override
  String get backupExportTitle => 'Sicherung schützen';

  @override
  String get backupExportExplain =>
      'Wähle ein Passwort: Es ist der einzige Schlüssel zur Datei. Es wird nirgends gespeichert, und ohne es ist die Sicherung nicht wiederherstellbar. Speichere es im Passwortmanager deines Telefons, wenn er es anbietet.';

  @override
  String get backupAccountLabel => 'Benutzername';

  @override
  String get backupPasswordLabel => 'Passwort';

  @override
  String get backupPasswordConfirmLabel => 'Passwort bestätigen';

  @override
  String backupPasswordTooShort(int min) {
    return 'Mindestens $min Zeichen.';
  }

  @override
  String get backupPasswordMismatch =>
      'Die beiden Passwörter sind verschieden.';

  @override
  String get backupExportConfirm => 'Exportieren';

  @override
  String get backupImportTitle => 'Sicherung wiederherstellen';

  @override
  String get backupImportModeMerge => 'Zusammenführen';

  @override
  String get backupImportModeMergeHint =>
      'Fügt fehlende Spiele und Spieler hinzu. Die Einstellungen der Datei ersetzen die aktuellen.';

  @override
  String get backupImportModeReplace => 'Alles ersetzen';

  @override
  String get backupImportModeReplaceHint =>
      'Löscht die aktuellen Spiele, Spieler und Einstellungen und installiert die der Datei.';

  @override
  String get backupImportConfirm => 'Wiederherstellen';

  @override
  String get backupWrongPassword => 'Falsches Passwort oder Datei verändert.';

  @override
  String get backupNotABackup => 'Diese Datei ist keine TenK-Sicherung.';

  @override
  String get backupTooNew =>
      'Diese Sicherung stammt aus einer neueren TenK-Version. Bitte aktualisiere die App.';

  @override
  String get backupCorrupted => 'Die Sicherung ist nicht lesbar.';

  @override
  String get backupBlockedByGame =>
      'Beende oder verlasse das laufende Spiel, bevor du eine Sicherung wiederherstellst.';

  @override
  String get backupExported => 'Sicherung exportiert.';

  @override
  String backupRestored(int games, int profiles) {
    return 'Daten wiederhergestellt: $games Spiele, $profiles Spieler.';
  }

  @override
  String get backupFailed => 'Der Vorgang ist fehlgeschlagen.';

  @override
  String get backupWorking => 'Wird berechnet…';

  @override
  String get backupOk => 'OK';

  @override
  String get acknowledgementsButton => 'Danksagung';

  @override
  String get creditsButton => 'Mitwirkende';

  @override
  String get acknowledgementsIntro =>
      'Ein großes Dankeschön an alle Beta-Tester der ersten Stunde für ihre Anmerkungen und Ratschläge, insbesondere:';

  @override
  String get onlineWatchPrompt => 'Möchtest du das laufende Spiel ansehen?';

  @override
  String get onlineSpectatorsTitle => 'Zuschauer';

  @override
  String onlineSpectatorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zuschauer',
      one: '$count Zuschauer',
    );
    return '$_temp0';
  }

  @override
  String get onlineSpectatingBanner => 'Du schaust diesem Spiel zu.';

  @override
  String get onlineSpectatedGameClosedNotice =>
      'Alle Spieler haben das Spiel verlassen.';
}
