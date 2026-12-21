// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get splashPresents => 'presenterer';

  @override
  String get validateButton => 'Bekreft';

  @override
  String get settingsTooltip => 'Innstillinger';

  @override
  String get helpTooltip => 'Spilleregler';

  @override
  String get aboutTooltip => 'Om';

  @override
  String aboutVersionLabel(String version, String buildNumber) {
    return 'Versjon $version ($buildNumber)';
  }

  @override
  String get closeButton => 'Lukk';

  @override
  String playersCountTitle(int count) {
    return 'Spillere ($count)';
  }

  @override
  String get autoChipLabel => 'AutoRoll';

  @override
  String get settingsAutoRollSubtitle =>
      'Kastene dine skjer av seg selv når det ikke er noe å velge.';

  @override
  String get startGameButton => 'Start spillet';

  @override
  String get newGameSectionLabel => 'Ny run...';

  @override
  String get resumeGamesButton => 'Fortsett spill';

  @override
  String get managePlayersButton => 'Administrer spillere';

  @override
  String get finishedGamesButton => 'Sist fullførte spill';

  @override
  String get statisticsButton => 'Statistikk';

  @override
  String playersScreenTitle(int count) {
    return 'Spillere ($count)';
  }

  @override
  String get addPlayerTooltip => 'Legg til en spiller';

  @override
  String get noPlayersMessage => 'Ingen lagrede spillere ennå.';

  @override
  String get newPlayerTitle => 'Ny spiller';

  @override
  String get editPlayerTitle => 'Rediger spiller';

  @override
  String get playerNameLabel => 'Navn';

  @override
  String get playerNicknameLabel => 'Kallenavn (valgfritt)';

  @override
  String get avatarSectionTitle => 'Brikke';

  @override
  String get avatarColorLabel => 'Farge';

  @override
  String get avatarAnimalLabel => 'Dyr';

  @override
  String get avatarAutomatic => 'Automatisk';

  @override
  String get avatarLetter => 'Bokstav';

  @override
  String get playerNameRequiredError => 'Navn er påkrevd.';

  @override
  String get playerNameTakenError =>
      'Dette navnet brukes allerede av en annen spiller.';

  @override
  String get deletePlayerConfirmTitle => 'Slette denne spilleren?';

  @override
  String deletePlayerConfirmMessage(String name) {
    return 'Profilen til «$name» og statistikken blir slettet for godt. Spill som allerede er spilt, beholdes.';
  }

  @override
  String get statsSectionTime => 'Spilletid';

  @override
  String get statsSectionGames => 'Spill';

  @override
  String get statsSectionFigures => 'Kombinasjoner';

  @override
  String get statsSectionRolls => 'Runder og kast';

  @override
  String get statsTurns => 'Spilte runder';

  @override
  String get statsRolls => 'Kast';

  @override
  String get statsRollsPerTurn => 'Kast per runde';

  @override
  String get statsSectionMisc => 'Bragder';

  @override
  String get statsTotalTime => 'Totalt';

  @override
  String get statsAverageTime => 'Snitt per spill';

  @override
  String get statsShortestTime => 'Korteste';

  @override
  String get statsLongestTime => 'Lengste';

  @override
  String get statsGamesPlayed => 'Spilt';

  @override
  String get statsGamesWon => 'Vunnet';

  @override
  String get statsGamesLost => 'Tapt';

  @override
  String get statsLoneAces => 'Enkeltstående enere beholdt';

  @override
  String get statsLoneFives => 'Enkeltstående femmere beholdt';

  @override
  String get statsBrelans => 'Tre like';

  @override
  String get statsCarres => 'Fire like';

  @override
  String get statsQuintes => 'Fem like';

  @override
  String get statsSuites => 'Straights';

  @override
  String get statsSmallSuites => 'hvorav små';

  @override
  String get statsBigSuites => 'hvorav store';

  @override
  String get statsAceQuints => 'Fem enere';

  @override
  String get statsAceQuintsWon => 'hvorav vinnende';

  @override
  String get statsBestTurn => 'Beste runde';

  @override
  String get statsHotDiceRun => 'Varme terninger på rad';

  @override
  String get statsBusts => 'Bom';

  @override
  String get statsLongestBustStreak => 'lengste rekke';

  @override
  String get statsSelfBars => 'Strøket selv';

  @override
  String get statsBarsInflicted => 'Strøket for andre';

  @override
  String get scoreChartTitle => 'Poengutvikling';

  @override
  String get gameStatsTitle => 'Spillstatistikk';

  @override
  String get gameStatsGameSection => 'Spill';

  @override
  String get gameStatsFiguresSection => 'Kombinasjoner i spillet';

  @override
  String get gameStatsDuration => 'Spilletid';

  @override
  String gameStatsPlayerSummary(int turns, int best, int busts) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns runder',
      one: '$turns runde',
    );
    String _temp1 = intl.Intl.pluralLogic(
      busts,
      locale: localeName,
      other: '$busts bom',
      one: '$busts bom',
    );
    return '$_temp0 · beste $best · $_temp1';
  }

  @override
  String statsPlayerSummary(int games, int won, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games spill',
      one: '$games spill',
    );
    String _temp1 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won vunnet',
      one: '$won vunnet',
    );
    return '$_temp0 · $_temp1 · beste $best';
  }

  @override
  String get scoreChartEmpty =>
      'Ingen runde er ferdig ennå: det er ingenting å tegne.';

  @override
  String get replayUnavailable =>
      'Dette spillet kan ikke spilles av på nytt: loggen er ufullstendig.';

  @override
  String get replayPlay => 'Spill av';

  @override
  String get replayPause => 'Pause';

  @override
  String replayTurnOf(int turn, int count) {
    return '$turn / $count';
  }

  @override
  String scoreChartTurn(int turn) {
    return 'Runde $turn';
  }

  @override
  String get scoreChartXAxis => 'Spilte runder';

  @override
  String get statsBreakdownRow => 'hvorav';

  @override
  String get statsRecordsTitle => 'Rekorder';

  @override
  String get statsNoRecordYet => 'Ingen rekorder ennå.';

  @override
  String statsValueWithHolder(String value, String holders) {
    return '$value — $holders';
  }

  @override
  String get pickPlayersTitle => 'Velg spillere';

  @override
  String get addHumanTooltip => 'Legg til en spiller';

  @override
  String get addBotTooltip => 'Legg til en bot';

  @override
  String get createPlayerButton => 'Ny spiller';

  @override
  String get noPlayersToPickMessage =>
      'Ingen lagrede spillere. Opprett en for å begynne.';

  @override
  String get botLabel => 'Bot';

  @override
  String get removeSeatTooltip => 'Fjern fra spillet';

  @override
  String get notEnoughPlayersMessage => 'Det trengs minst to spillere.';

  @override
  String playerGamesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spill spilt',
      one: '$count spill spilt',
      zero: 'Ingen spill spilt',
    );
    return '$_temp0';
  }

  @override
  String pausedGamesSectionLabel(int count) {
    return 'Avbrutte runs ($count)';
  }

  @override
  String finishedRunsSectionLabel(int count) {
    return 'Fullførte runs ($count)';
  }

  @override
  String get noPausedGamesMessage => 'Ingen pausede spill ennå.';

  @override
  String get noFinishedRunsMessage => 'Ingen fullførte runs ennå.';

  @override
  String get gameRunParticipantsSeparator => ' mot ';

  @override
  String get deleteGameConfirmTitle => 'Slette dette spillet?';

  @override
  String deleteGameConfirmMessage(String alias) {
    return 'Spillet «$alias» blir slettet for godt.';
  }

  @override
  String get cancelButton => 'Avbryt';

  @override
  String get deleteButton => 'Slett';

  @override
  String get resumeLastGameDialogTitle => 'Fortsette spillet?';

  @override
  String resumeLastGameDialogMessage(String alias) {
    return 'Spillet «$alias» pågår. Vil du fortsette det?';
  }

  @override
  String get resumeGameButton => 'Fortsett';

  @override
  String get gameOverReplayButton => 'Se spillet igjen';

  @override
  String get gameOverRestartButton => 'Spill igjen';

  @override
  String get scoreGridLabel => 'Poengtabell';

  @override
  String get finalRoundBanner => 'Siste runde: en spiller har nådd 10000!';

  @override
  String get currentRollZoneLabel => 'Bane';

  @override
  String currentRollZoneLabelWithScore(int points) {
    return 'Bane ($points)';
  }

  @override
  String get currentHandZoneLabel => 'Nåværende hånd';

  @override
  String get logHotDiceMessage => 'Varme terninger!';

  @override
  String get logScoreCollisionMessage => 'Poengsum strøket:';

  @override
  String logRollGainMessage(String kept, int gain, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terninger',
      one: '$count terning',
    );
    return '$kept: $gain, $_temp0 => $total p';
  }

  @override
  String logRollGainHotDiceMessage(String kept, int gain, int total) {
    return '$kept: $gain, varme terninger => $total p';
  }

  @override
  String logRollOvershootMessage(String kept, int gain, int total, int score) {
    return '$kept: $gain => $total p, altså $score totalt';
  }

  @override
  String logBankedMessage(int score, int total) {
    return '$score p notert => $total p';
  }

  @override
  String logResumedHandMessage(int score) {
    return '$score p overtatt';
  }

  @override
  String logBustMessage(int lost) {
    return '$lost: Bom!';
  }

  @override
  String logBustTiretMessage(int lost, int score) {
    return '$lost: Bom! => $score strek';
  }

  @override
  String logBustBarredPrefix(int lost) {
    return '$lost: Bom! =>';
  }

  @override
  String logBustBarredReturnMessage(int score) {
    return 'tilbake til $score';
  }

  @override
  String get inheritedHandExceedsWinning =>
      'Å overta denne hånden ville allerede overskride 10000: kan ikke stoppe.';

  @override
  String get rollButton => 'Kast';

  @override
  String get showProbabilitiesSetting => 'Vis sannsynligheter';

  @override
  String get showProbabilitiesSettingSubtitle =>
      'Viser på «Kast»-knappen sjansen for å få minst ett poeng';

  @override
  String get stopButton => 'Stopp';

  @override
  String get bustedTitle => 'Bom!';

  @override
  String get bustExceedsTarget => 'Dette kastet ville overskride 10000.';

  @override
  String get bustFullHandAtTarget =>
      'Varme terninger på 10000: du kan ikke stoppe, og å kaste alt på nytt ville gått over.';

  @override
  String get bustContinueButton => 'Fortsett';

  @override
  String get inheritedHandDialogTitle => 'Overta?';

  @override
  String inheritedHandDialogMessage(int score, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terninger',
      one: '$count terning',
    );
    return '$score, $_temp0';
  }

  @override
  String get resumeHandButton => 'Overta hånden';

  @override
  String get newHandButton => 'Ny hånd';

  @override
  String get inheritedHandKeep => 'Hånd overtatt';

  @override
  String get inheritedHandFresh => 'Ny hånd';

  @override
  String get failureBelowMinimum => 'For lav poengsum til å stoppe.';

  @override
  String get failureEndsIn50 =>
      'Du kan ikke stoppe på en poengsum som ender på 50.';

  @override
  String get failureMustContinueHotDice => 'Du må kaste på nytt.';

  @override
  String get failureMustContinueFinalRound =>
      'Du kan ikke stoppe: siste runde krever at du når nøyaktig 10000.';

  @override
  String get failureNotRolledYet => 'Du må kaste terningene før du kan stoppe.';

  @override
  String get failureWouldMakeWinningImpossible =>
      'Å stoppe nå ville gjort det umulig å nå nøyaktig 10000.';

  @override
  String get settingsDelaysTitle => 'Forsinkelser';

  @override
  String get settingsDelaysDescription =>
      'Forsinkelse før en automatisk handling utløses av seg selv. 0 for å deaktivere.';

  @override
  String get settingsAiDelayLabel => 'KI-meldinger (ms)';

  @override
  String get settingsAutoActionDelayLabel =>
      'Automatiske handlinger for den menneskelige spilleren (ms)';

  @override
  String get settingsBustPopupTimerLabel =>
      'Tidtaker for bust-dialogen (s, 0 = ingen)';

  @override
  String get settingsDiceTitle => 'Terninger';

  @override
  String get settingsDiceUniform => 'Ensfarget';

  @override
  String get settingsDiceVaried => 'Blandet';

  @override
  String get settingsDiceRenderingLabel => 'Visning av terningene';

  @override
  String get settingsDiceRenderingAuto => 'Auto';

  @override
  String get settingsDiceRendering3d => '3D';

  @override
  String get settingsDiceRenderingFlat => '2D';

  @override
  String get settingsDiceRenderingHint =>
      '2D sparer batteri. Auto velger det på enkle telefoner.';

  @override
  String get settingsSoundsTitle => 'Lyd';

  @override
  String get settingsMusicLabel => 'Bakgrunnsmusikk';

  @override
  String get settingsMusicTrackLabel => 'Musikksløyfe';

  @override
  String get settingsMusicTrackOriginal => 'Original';

  @override
  String get settingsAdvancedTitle => 'Avanserte alternativer';

  @override
  String get settingsAdvancedModeLabel => 'Avansert modus';

  @override
  String get settingsAdvancedModeSubtitle =>
      'Slå den av for å gå tilbake til normal modus (Wonderland).';

  @override
  String get advancedModePromptTitle => 'Slå på avansert modus?';

  @override
  String get advancedModePromptBody =>
      'Avansert modus viser valg for nysgjerrige: forsinkelser, sannsynligheter, sikkerhetskopi av data. Du kan gå tilbake til normal modus (Wonderland) når som helst.';

  @override
  String get advancedModeEnableButton => 'Slå på';

  @override
  String get settingsSoundEffectsLabel => 'Lydeffekter';

  @override
  String get settingsHandednessLabel => 'Plassering av knapper';

  @override
  String get settingsHandednessRight => 'Høyrehendt';

  @override
  String get settingsHandednessLeft => 'Venstrehendt';

  @override
  String get settingsControlsTitle => 'Kontroller';

  @override
  String get settingsShakeToRollLabel => 'Rist for å kaste terningene';

  @override
  String get settingsInheritedHandTwoButtonsLabel =>
      'Overtakelsesdialog: to knapper';

  @override
  String get settingsInheritedHandTwoButtonsSubtitle =>
      'Av: én bekreftelsesknapp, bryteren avgjør overtakelsen. På: én knapp for å overta og én for å avslå.';

  @override
  String get settingsPausedGamesTitle => 'Pausede spill';

  @override
  String get settingsConfirmBeforeDeleteGameLabel =>
      'Bekreft før du sletter et spill';

  @override
  String get settingsLanguageTitle => 'Språk';

  @override
  String get settingsLanguageSystemOption => 'Telefonens språk';

  @override
  String get reorderPlayersHint =>
      'Dra en spiller i håndtaket for å endre rekkefølgen rundt bordet.';

  @override
  String get reorderPlayerHandleLabel => 'Flytt denne spilleren';

  @override
  String get diceOffTitle => 'Hvem begynner?';

  @override
  String get diceOffInstructions =>
      'Alle kaster terningen samtidig: den laveste begynner. Ved likt kaster de som står likt på nytt.';

  @override
  String diceOffTieBreak(String names) {
    return 'Uavgjort: $names kaster på nytt.';
  }

  @override
  String diceOffWinnerAnnouncement(String playerName) {
    return '$playerName begynner spillet!';
  }

  @override
  String get gameOverTitle => 'Spillet er over';

  @override
  String winnerAnnouncement(String playerName) {
    return '$playerName vinner!';
  }

  @override
  String playerScoreLine(String name, int score) {
    return '$name: $score';
  }

  @override
  String get passDeviceInstruction => 'Gi enheten videre til';

  @override
  String get readyButton => 'Klar';

  @override
  String get notEnteredLabel => '(ikke inne ennå)';

  @override
  String get opportunityTooltip =>
      '200 poeng unna å stryke spilleren rett over!';

  @override
  String get dangerTooltip =>
      'Fare: spilleren rett under er bare 200 poeng unna, risiko for å stryke deg';

  @override
  String get tiretTooltip => 'Strek: en ny bom vil stryke poengsummen';

  @override
  String get radarTargetsTooltip =>
      'Poengsummer den pågående hånden kan stryke';

  @override
  String get radarGapTooltip => 'Avstand til summen av den pågående hånden';

  @override
  String gridGapAhead(int points) {
    return '$points foran';
  }

  @override
  String gridGapBehind(int points) {
    return '$points bak';
  }

  @override
  String get previousScoreHadTiretTooltip => 'Forrige poengsum hadde en strek';

  @override
  String get rankFirstTooltip => 'I ledelsen';

  @override
  String get rankSecondTooltip => 'Nr. 2 på poeng';

  @override
  String get rankThirdTooltip => 'Nr. 3 på poeng';

  @override
  String get rulesScreenTitle => 'Spilleregler';

  @override
  String get tutorialTitle => 'Veiledning';

  @override
  String get tutorialSkip => 'Hopp over';

  @override
  String get tutorialLessonHome => 'Startskjermen';

  @override
  String get tutorialHomeIntro =>
      'Dette er startskjermen. Hver sjetong åpner en skjerm; trykk lenge på en sjetong for å se navnet. La oss ta en runde.';

  @override
  String get tutorialHomeNewGame =>
      'Nytt spill: velg spillerne, mennesker eller boter, og rekkefølgen rundt bordet, for å spille på denne telefonen.';

  @override
  String get tutorialHomeOnline =>
      'Spill på nett: opprett et rom og del koden, eller bli med i en venns; alle spiller på sin egen telefon.';

  @override
  String get tutorialHomeResume =>
      'Fortsett: spill på pause, fortsatt der du slapp. Denne sjetongen er inaktiv så lenge det ikke finnes noen.';

  @override
  String get tutorialHomePlayers =>
      'Spillere: spillerprofilene, med kallenavn og hånd (høyre- eller venstrehendt).';

  @override
  String get tutorialHomeFinished =>
      'Ferdige spill: se dem trekk for trekk, med poengtabell, kurve og statistikk.';

  @override
  String get tutorialHomeStatistics =>
      'Statistikk: rekordene og hver spillers resultater.';

  @override
  String get tutorialHomeRules =>
      'Regler: spillereglene og leksjonene i denne veiledningen, som kan spilles om én etter én.';

  @override
  String get tutorialHomeSettings =>
      'Innstillinger: språk, lyder, terningfarger, forsinkelser og andre valg.';

  @override
  String get tutorialHomeAbout => 'Om: appens versjon og informasjon.';

  @override
  String get tutorialHomeOutro =>
      'Nå spiller vi: neste leksjon lar deg spille din første tur.';

  @override
  String get tutorialFinalOutro =>
      'Boten er strøket og må nå selv prøve å nå 10 000. Nå kan du alle reglene: lykke til!';

  @override
  String get tutorialFinalExact =>
      'Tre firere: nøyaktig 10 000! Det tas automatisk.';

  @override
  String get tutorialFinalNoStop =>
      '100: 9600. I siste runde kan du ikke stoppe: kast igjen.';

  @override
  String get tutorialFinalIntro =>
      'Boten har nådd 10 000: dette er siste runde. For å vinne må du nå det samme, som stryker den. Å stoppe før er forbudt.';

  @override
  String get tutorialCollisionOutro =>
      'Boten er strøket og faller tilbake til 1500. Å nå en linje hos en annen spiller, selv en gammel, stryker den også.';

  @override
  String get tutorialCollisionCollide =>
      'To enere: 200. Du ville vært på 2000, botens poengsum, i rødt på radaren. Stopp for å stryke den.';

  @override
  String get tutorialCollisionIntro =>
      'På botens linje viser radaren poengsummene dens som du kunne strøket: å nå samme sum setter den tilbake.';

  @override
  String get tutorialInheritOutro =>
      'Etter en bom starter man alltid med 5 nye terninger. En hånd som ikke lenger kan noteres, blir aldri tilbudt.';

  @override
  String get tutorialInheritStop => 'En ener: hånden er verdt 1100. Stopp.';

  @override
  String get tutorialInheritTake =>
      'Boten stoppet på 1000 og etterlot 2 terninger. Trykk på ✓ for å overta hånden: du starter fra dens 1000 poeng.';

  @override
  String get tutorialInheritIntro =>
      'Når en spiller stopper og etterlater terninger, kan den neste overta dem, med poengene som utgangspunkt.';

  @override
  String get tutorialExtensionOutro =>
      'Utvidelsen gjelder hele turen, selv for en femmer (100 i stedet for 50), og forsvinner ved varme terninger.';

  @override
  String get tutorialExtensionExtended =>
      'En enslig toer er verdt ingenting… unntatt her: etter dine tre toere er den verdt 100 (i rødt). Hånden er på 300: stopp.';

  @override
  String get tutorialExtensionBrelan =>
      'Tre toere: 200. Kast de 2 siste terningene på nytt.';

  @override
  String get tutorialExtensionIntro =>
      'Etter tre like av en verdi er en enslig terning med samme verdi senere i turen verdt 100 poeng.';

  @override
  String get tutorialBustOutro =>
      'En bom merker linjen med en strek; en til stryker den. På 0 koster en bom ingenting.';

  @override
  String get tutorialBustBarred =>
      'Andre bom: linjen på 1500 er strøket, du faller tilbake til 500, forrige poengsum. Trykk på ✓.';

  @override
  String get tutorialBustRollAgain =>
      'Linjen din har en strek: en ny bom ville stryke den. Kast likevel.';

  @override
  String get tutorialBustTiret =>
      'Bom! Hånden er tapt, og linjen din på 1500 får en strek. Trykk på ✓.';

  @override
  String get tutorialBustIntro =>
      'Et kast uten poeng er en bom: den pågående hånden er tapt. Du har 1500 poeng.';

  @override
  String get tutorialHotDiceOutro =>
      'Husk: aldri stopp på en sum som ender på 50, og varme terninger kastes alltid på nytt.';

  @override
  String get tutorialHotDiceStop =>
      '500: nok til å komme inn, og ingen 50 til slutt. Stopp.';

  @override
  String get tutorialHotDiceFives =>
      'To femmere, men valgfrie: denne knappen foreslår å beholde 0, 1 eller 2, med totalen du ville fått. Med begge ville 550 ende på 50: du kunne ikke stoppe. Behold bare én.';

  @override
  String get tutorialHotDiceFullHand =>
      'Tre treere: 300, hånden stiger til 450. Alle terningene ga poeng: varme terninger! Rammen rundt hånden viser summen du ville hatt; du kaster alle 5 på nytt og kan ikke stoppe.';

  @override
  String get tutorialHotDiceKept =>
      'Eneren og femmeren beholdes: hånden er verdt 150. Kast de 3 andre terningene på nytt.';

  @override
  String get tutorialHotDiceIntro =>
      'Når alle terningene gir poeng, er det varme terninger: man kaster alle 5 på nytt. Og en enslig femmer er noen ganger valgfri.';

  @override
  String get tutorialBasicsOutro =>
      '700 poeng notert: du er med i spillet! Fra nå må hver tur gi minst 200 poeng.';

  @override
  String get tutorialBasicsBrelan =>
      'Tre seksere: tre like er verdt 100 ganger verdien, her 600 (tre enere: 1000). Hånden er verdt 700, nok til å komme inn: trykk på hånden for å stoppe.';

  @override
  String get tutorialBasicsAce =>
      'Alene gir bare eneren (100) og femmeren (50) poeng: eneren legges til side. For å komme inn i spillet trengs 500 poeng på én tur: kast de 4 andre terningene på nytt.';

  @override
  String get tutorialBasicsIntro =>
      'Velkommen til Le 10000! Målet: nå nøyaktig 10 000 poeng. Hver tur kaster du 5 terninger og legger til side dem som gir poeng.';

  @override
  String get tutorialLessonFinalRound => 'Siste runde';

  @override
  String get tutorialLessonCollision => 'Å stryke en spiller';

  @override
  String get tutorialLessonInheritedHand => 'Den arvede hånden';

  @override
  String get tutorialLessonExtension => 'Utvidelsesregelen';

  @override
  String get tutorialLessonBust => 'Bom';

  @override
  String get tutorialLessonHotDice => 'Varme terninger';

  @override
  String get tutorialLessonBasics => 'Det grunnleggende';

  @override
  String get tutorialBotTurn => 'Botens tur: den spiller selv.';

  @override
  String get tutorialRollPrompt => 'Trykk på kastknappen.';

  @override
  String get tutorialWholePath => 'Hele veiledningen';

  @override
  String get tutorialLessonsTitle => 'Veiledningens leksjoner';

  @override
  String get tutorialNextLesson => 'Neste leksjon';

  @override
  String tutorialLessonCounter(int number, int total, String title) {
    return 'Leksjon $number/$total: $title';
  }

  @override
  String get tutorialPlayerName => 'Du';

  @override
  String get tutorialNext => 'Neste';

  @override
  String get tutorialFinish => 'Begynn å spille';

  @override
  String get tutorialReplayButton => 'Veiledningens leksjoner';

  @override
  String get rulesGoalTitle => 'Målet med spillet';

  @override
  String get rulesGoalBody =>
      'Nå nøyaktig 10 000 poeng. Å gå over teller ikke.';

  @override
  String get rulesTurnTitle => 'Slik spilles en runde';

  @override
  String get rulesTurnBody =>
      'Du kaster 5 terninger, legger til side minst én terning som gir poeng, og kaster deretter resten på nytt eller stopper og noterer. Hvis et kast ikke gir noe, er det en bom: du mister alt du har samlet denne runden.';

  @override
  String get rulesScoringTitle => 'Hva som gir poeng';

  @override
  String get rulesScoringBody =>
      '• En enkeltstående ener: 100 poeng. En enkeltstående femmer: 50 poeng. Andre enkeltstående verdier (2, 3, 4, 6) gir ingenting.\n• Tre like: terningens verdi × 100 (tre seksere er verdt 600), unntatt tre enere: 1000.\n• Fire like: 1000 poeng mer enn de tilsvarende tre like (fire seksere er verdt 1600, fire enere 2000).\n• Fem like er verdt terningens verdi × 1000. Fem enere gir 10 000 poeng direkte: umiddelbar seier.\n• En straight med 5 påfølgende terninger (1-2-3-4-5 eller 2-3-4-5-6) er verdt 500 poeng.';

  @override
  String get rulesBustTitle => 'Bom og strøket';

  @override
  String get rulesBustBody =>
      'En bom setter en strek på din nåværende poenglinje. Hadde den allerede en, blir den strøket og du faller tilbake til forrige verdi. Hvis du når samme sum som en annen spiller, blir vedkommende strøket.';

  @override
  String get rulesEntryTitle => 'Å stoppe';

  @override
  String get rulesEntryBody =>
      '• Du trenger minst 500 poeng for å komme inn i spillet, deretter minst 200 per runde.\n• Du kan aldri stoppe på en rundesum som ender på 50 (250, 450…).\n• Hvis alle terningene dine gir poeng («varme terninger»), må du kaste alle 5 på nytt.';

  @override
  String get rulesExtensionTitle => 'Utvidelsesregelen';

  @override
  String get rulesExtensionBody =>
      'Når du har notert tre eller fire like, er hver enkeltstående terning med samme verdi senere i runden verdt 100, også en femmer. Det forsvinner med varme terninger.';

  @override
  String get rulesInheritTitle => 'Arve terningene til forrige spiller';

  @override
  String get rulesInheritBody =>
      'Hvis du stopper med terninger igjen, kan neste spiller ta over dem og poengsummen din som utgangspunkt, eller starte med 5 nye terninger. Etter en bom starter vedkommende alltid med 5 nye terninger.';

  @override
  String get rulesVictoryTitle => 'Nøyaktig 10 000 og siste runde';

  @override
  String get rulesVictoryBody =>
      'Så snart et kast gjør det mulig å nå nøyaktig 10 000, tas poengene automatisk og runden stopper. De andre spillerne får da en siste runde for å utligne: i den kan ingen stoppe under 10 000, man må utligne eller bomme. Hvis en annen spiller også når nøyaktig 10 000, stryker vedkommende den første, og en ny siste runde starter rundt dem.\nSpesialtilfelle: En full hånd som lander nøyaktig på 10 000 er en bom, fordi den tvinger til nytt kast. Bare ess-femmeren vinner.';

  @override
  String get onlinePlayButton => 'Spill på nett';

  @override
  String get onlineResumeButton => 'Gjenoppta nettspillet';

  @override
  String get onlineTitle => 'Nettspill';

  @override
  String get onlineCreateButton => 'Opprett et rom';

  @override
  String get onlineJoinButton => 'Bli med';

  @override
  String get onlineCodeLabel => 'Romkode';

  @override
  String get onlineOrDivider => 'eller';

  @override
  String get onlineShareHint =>
      'Gi denne koden til de andre spillerne, så kan de bli med.';

  @override
  String get onlineShareButton => 'Del koden';

  @override
  String onlineShareMessage(String code, String link) {
    return 'Bli med i nettspillet mitt av Le 10000! Romkode: $code\n$link';
  }

  @override
  String onlinePlayersHeader(int count, int max) {
    return 'Spillere ($count/$max)';
  }

  @override
  String get onlineHostBadge => 'Vert';

  @override
  String get onlineDisconnectedBadge => 'Frakoblet';

  @override
  String get onlineNeedTwoPlayers =>
      'Det trengs minst 2 spillere, alle tilkoblet.';

  @override
  String get onlineWaitingForHost => 'Venter på at verten starter…';

  @override
  String get onlineResumeDialogTitle => 'Gjenoppta nettspillet?';

  @override
  String get onlineResumeDialogMessage =>
      'Et nettspill pågår. Vil du bli med igjen?';

  @override
  String get onlinePauseButton => 'Sett på pause';

  @override
  String get onlineLeaveButton => 'Forlat';

  @override
  String get onlineLeaveConfirmTitle => 'Forlate nettspillet?';

  @override
  String get onlineLeaveConfirmBody =>
      'I et spill som har startet, blir plassen din stående tom, og spillet venter på at du kommer tilbake.';

  @override
  String get onlineLeaveGameBody =>
      'Du forlater rommet: en bot spiller i ditt sted til spillet er slutt.';

  @override
  String get onlineDiceOffWaitingStart => 'Venter på at spillet skal starte';

  @override
  String get logPlayerReplacedByBot =>
      'forlot spillet: en bot spiller i stedet';

  @override
  String get botSeatTooltip => 'Spilt av en bot (spilleren forlot)';

  @override
  String get rematchButton => 'Spill igjen';

  @override
  String rematchProposal(String name) {
    return '$name foreslår en revansj';
  }

  @override
  String get rematchWaiting => 'Venter på de andre spillerne…';

  @override
  String rematchSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get rematchAccept => 'Godta';

  @override
  String get rematchRefuse => 'Avslå';

  @override
  String get rematchExcludedNotice =>
      'Du forlot rommet: ingen revansj for deg.';

  @override
  String get rematchCancelledNotice =>
      'Ingen revansj: det trengs minst to spillere.';

  @override
  String get onlineConnecting => 'Kobler til serveren…';

  @override
  String get onlineReconnecting =>
      'Tilkoblingen ble brutt, kobler til på nytt…';

  @override
  String get onlineSuspended =>
      'Spillet er satt på pause: en spiller har vært borte for lenge.';

  @override
  String onlineWaitingFor(String playerName) {
    return '$playerName spiller…';
  }

  @override
  String actionTakesOver(String playerName) {
    return '$playerName tar over';
  }

  @override
  String actionNewHand(String playerName) {
    return '$playerName ny hånd';
  }

  @override
  String get actionBank => 'Inkasser';

  @override
  String get actionExchange => 'Bytt';

  @override
  String get onlineDiceOffContinue => 'Spill';

  @override
  String get onlineErrorUnreachable => 'Får ikke kontakt med serveren.';

  @override
  String get onlineErrorRoomNotFound => 'Ingen rom med denne koden.';

  @override
  String get onlineErrorRoomFull => 'Dette rommet er fullt.';

  @override
  String get onlineErrorGameStarted => 'Dette spillet har allerede startet.';

  @override
  String get onlineErrorRateLimited => 'For mange forsøk: prøv igjen om litt.';

  @override
  String get onlineErrorBadToken =>
      'Plassen din i dette rommet finnes ikke lenger.';

  @override
  String get onlineErrorUnsupportedVersion =>
      'Oppdater appen for å spille på nett.';

  @override
  String get onlineErrorGeneric => 'Noe gikk galt.';

  @override
  String get myProfileTitle => 'Min profil';

  @override
  String get myProfileWelcomeTitle => 'Velkommen!';

  @override
  String get myProfileWelcomeMessage =>
      'Lag profilen din: navnet ditt, et kallenavn om du vil, og hånden du spiller med. På nett ser de andre spillerne kallenavnet ditt, eller navnet ditt hvis du ikke har noe.';

  @override
  String get myProfileExistingPrompt =>
      'Står du allerede i spillerlisten? Trykk på navnet ditt.';

  @override
  String get myProfileCreateButton => 'Lag profilen min';

  @override
  String get myProfileEditButton => 'Rediger profilen min';

  @override
  String get myProfileBadge => 'Meg';

  @override
  String onlinePlayingAs(String name) {
    return 'Du spiller som «$name»';
  }

  @override
  String get onlineNameInvalidError =>
      'På nett kan kallenavnet ditt (eller navnet ditt) ha høyst 20 tegn, uten usynlige tegn.';

  @override
  String get settingsDiceSoundLabel => 'Terningslyd';

  @override
  String get settingsDiceSoundRealistic => 'Realistisk';

  @override
  String get settingsDiceSoundSynthetic => 'Syntetisk';

  @override
  String get emoteThoughtful => 'Ettertenksom';

  @override
  String get emoteMocking => 'Dør av latter';

  @override
  String get emoteDevastated => 'Knust';

  @override
  String get emoteJoyful => 'Klem';

  @override
  String get emotePhraseCoincidence => 'For et sammentreff...';

  @override
  String get emotePhraseStickyFive => 'Femmeren som klistrer!';

  @override
  String get emotePhraseFullHandEmptyHand => 'Full hånd, tom hånd!';

  @override
  String get emotePhraseNeverTakeA1000 => 'En 1000 tar man aldri over!';

  @override
  String get emotePhraseNoWay => 'Rett og slett umulig!';

  @override
  String get emotePhraseArgh => 'Aaaaaargh!';

  @override
  String get emotePhraseHello => 'Hei!';

  @override
  String get emotePhraseYes => 'Ja!';

  @override
  String get emotePhraseTooGreedy => 'Grådighet er en stygg uvane!';

  @override
  String get emotePhraseTooLucky => 'Litt vel mye flaks...';

  @override
  String get emotePhraseDryTenThousand => 'Rett til 10000';

  @override
  String get emotePhraseLucky => 'Din heldiggris!';

  @override
  String get emotePhraseGoodLuck => 'Lykke til!';

  @override
  String get emotePhraseThanks => 'Takk';

  @override
  String get emotePhraseSorryMustGo => 'Beklager, men jeg må gå';

  @override
  String get emoteAngry => 'Sint';

  @override
  String get emoteRelieved => 'Lettet';

  @override
  String get emotePhraseStrangeChoice => 'Hva slags merkelig valg er nå dette?';

  @override
  String get emotePhraseAllThatForThis => 'Alt det for dette!';

  @override
  String get emotePhraseAnyoneThere => 'Er det noen der?';

  @override
  String get emotePhraseEndlessGame => 'Dette spillet tar aldri slutt...';

  @override
  String get emotePhraseAllByFives => 'Alt med femmerne!';

  @override
  String get emotePhraseWithPanache => 'Med stil!';

  @override
  String get emotePhraseSmallPlayer => 'Amatør!';

  @override
  String get emotePhraseHaha => 'Haha!';

  @override
  String get emotePhraseUnfair => 'Det er altfor urettferdig';

  @override
  String get emotePhrasePhew => 'Puh!';

  @override
  String get emotePhraseAtLast => 'Endelig!';

  @override
  String get emotePhraseCloseCall => 'Det var nære på!';

  @override
  String get emotePhraseNoRefuse => 'Det sier man ikke nei til';

  @override
  String get emotePhraseWorthTrying => 'Verdt et forsøk';

  @override
  String get emotePhraseWellPlayed => 'Godt spilt';

  @override
  String get emotePhraseSorry => 'Beklager';

  @override
  String get gameHistoryBar => 'Historikk';

  @override
  String updateAvailableMessage(String version, int build) {
    return 'En ny versjon er tilgjengelig ($version, bygg $build).';
  }

  @override
  String get updateNowButton => 'Oppdater';

  @override
  String get updateLaterButton => 'Senere';

  @override
  String get settingsThemeTitle => 'Utseende';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeChoiceTitle => 'Velg tema';

  @override
  String get themeChoiceMessage => 'Du kan endre det senere i innstillingene.';

  @override
  String get themeChoiceContinue => 'Fortsett';

  @override
  String get exchangeFivesTooltip => 'Velg hvor mange 5-ere du beholder';

  @override
  String get exchangeIgnoreOne => 'Ignorer femmeren';

  @override
  String get exchangeIgnoreAll => 'Ignorer alle femmerne';

  @override
  String get exchangeKeepOne => 'Behold femmeren';

  @override
  String get exchangeKeepSingle => 'Behold bare én femmer';

  @override
  String get exchangeKeepAll => 'Behold alle femmerne';

  @override
  String exchangeKeepCount(int count) {
    return 'Behold $count femmere';
  }

  @override
  String get backupSectionTitle => 'Sikkerhetskopi av data';

  @override
  String get backupSectionHint =>
      'Eksporter spill, spillere og innstillinger til en passordbeskyttet fil, og gjenopprett den på denne telefonen eller en annen.';

  @override
  String get backupExportButton => 'Eksporter dataene mine';

  @override
  String get backupImportButton => 'Importer en sikkerhetskopi';

  @override
  String get backupExportTitle => 'Beskytt sikkerhetskopien';

  @override
  String get backupExportExplain =>
      'Velg et passord: det er den eneste nøkkelen til filen. Det lagres ingen steder, og uten det kan ikke sikkerhetskopien gjenopprettes. Lagre det i telefonens passordbehandler når den foreslår det.';

  @override
  String get backupAccountLabel => 'Brukernavn';

  @override
  String get backupPasswordLabel => 'Passord';

  @override
  String get backupPasswordConfirmLabel => 'Bekreft passord';

  @override
  String backupPasswordTooShort(int min) {
    return 'Minst $min tegn.';
  }

  @override
  String get backupPasswordMismatch => 'De to passordene er forskjellige.';

  @override
  String get backupExportConfirm => 'Eksporter';

  @override
  String get backupImportTitle => 'Gjenopprett en sikkerhetskopi';

  @override
  String get backupImportModeMerge => 'Slå sammen';

  @override
  String get backupImportModeMergeHint =>
      'Legger til spillene og spillerne som mangler. Innstillingene i filen erstatter de nåværende.';

  @override
  String get backupImportModeReplace => 'Erstatt alt';

  @override
  String get backupImportModeReplaceHint =>
      'Sletter nåværende spill, spillere og innstillinger og installerer de fra filen.';

  @override
  String get backupImportConfirm => 'Gjenopprett';

  @override
  String get backupWrongPassword => 'Feil passord, eller filen er endret.';

  @override
  String get backupNotABackup => 'Denne filen er ikke en TenK-sikkerhetskopi.';

  @override
  String get backupTooNew =>
      'Denne sikkerhetskopien kommer fra en nyere versjon av TenK. Oppdater appen.';

  @override
  String get backupCorrupted => 'Sikkerhetskopien er uleselig.';

  @override
  String get backupBlockedByGame =>
      'Fullfør eller forlat det pågående spillet før du gjenoppretter en sikkerhetskopi.';

  @override
  String get backupExported => 'Sikkerhetskopien er eksportert.';

  @override
  String backupRestored(int games, int profiles) {
    return 'Data gjenopprettet: $games spill, $profiles spillere.';
  }

  @override
  String get backupFailed => 'Handlingen mislyktes.';

  @override
  String get backupWorking => 'Beregner…';

  @override
  String get backupOk => 'OK';

  @override
  String get acknowledgementsButton => 'Takk til';

  @override
  String get creditsButton => 'Medvirkende';

  @override
  String get acknowledgementsIntro =>
      'En stor takk til alle betatesterne fra første stund for tilbakemeldinger og råd, spesielt:';

  @override
  String get onlineWatchPrompt => 'Vil du se på spillet som pågår?';

  @override
  String get onlineSpectatorsTitle => 'Tilskuere';

  @override
  String onlineSpectatorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tilskuere',
      one: '$count tilskuer',
    );
    return '$_temp0';
  }

  @override
  String get onlineSpectatingBanner => 'Du ser på dette spillet.';

  @override
  String get onlineSpectatedGameClosedNotice =>
      'Alle spillerne har forlatt spillet.';
}
