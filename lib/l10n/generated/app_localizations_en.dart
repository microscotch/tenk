// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splashPresents => 'presents';

  @override
  String get validateButton => 'Confirm';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get helpTooltip => 'Game rules';

  @override
  String get aboutTooltip => 'About';

  @override
  String aboutVersionLabel(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String get closeButton => 'Close';

  @override
  String playersCountTitle(int count) {
    return 'Players ($count)';
  }

  @override
  String get autoChipLabel => 'AutoRoll';

  @override
  String get settingsAutoRollSubtitle =>
      'Your rolls fire on their own when there is no choice to make.';

  @override
  String get startGameButton => 'Start game';

  @override
  String get newGameSectionLabel => 'New run...';

  @override
  String get resumeGamesButton => 'Resume games';

  @override
  String get managePlayersButton => 'Manage players';

  @override
  String get finishedGamesButton => 'Recently finished games';

  @override
  String get statisticsButton => 'Statistics';

  @override
  String playersScreenTitle(int count) {
    return 'Players ($count)';
  }

  @override
  String get addPlayerTooltip => 'Add a player';

  @override
  String get noPlayersMessage => 'No players saved yet.';

  @override
  String get newPlayerTitle => 'New player';

  @override
  String get editPlayerTitle => 'Edit player';

  @override
  String get playerNameLabel => 'Name';

  @override
  String get playerNicknameLabel => 'Nickname (optional)';

  @override
  String get avatarSectionTitle => 'Badge';

  @override
  String get avatarColorLabel => 'Colour';

  @override
  String get avatarAnimalLabel => 'Animal';

  @override
  String get avatarAutomatic => 'Automatic';

  @override
  String get avatarLetter => 'Letter';

  @override
  String get playerNameRequiredError => 'A name is required.';

  @override
  String get playerNameTakenError =>
      'This name is already used by another player.';

  @override
  String get deletePlayerConfirmTitle => 'Delete this player?';

  @override
  String deletePlayerConfirmMessage(String name) {
    return 'The profile of “$name” and its statistics will be permanently deleted. Games already played are kept.';
  }

  @override
  String get statsSectionTime => 'Playing time';

  @override
  String get statsSectionGames => 'Games';

  @override
  String get statsSectionFigures => 'Combinations';

  @override
  String get statsSectionRolls => 'Turns and rolls';

  @override
  String get statsTurns => 'Turns played';

  @override
  String get statsRolls => 'Rolls';

  @override
  String get statsRollsPerTurn => 'Rolls per turn';

  @override
  String get statsSectionMisc => 'Feats';

  @override
  String get statsTotalTime => 'Total';

  @override
  String get statsAverageTime => 'Average per game';

  @override
  String get statsShortestTime => 'Shortest';

  @override
  String get statsLongestTime => 'Longest';

  @override
  String get statsGamesPlayed => 'Played';

  @override
  String get statsGamesWon => 'Won';

  @override
  String get statsGamesLost => 'Lost';

  @override
  String get statsLoneAces => 'Single 1s kept';

  @override
  String get statsLoneFives => 'Single 5s kept';

  @override
  String get statsBrelans => 'Three of a kind';

  @override
  String get statsCarres => 'Four of a kind';

  @override
  String get statsQuintes => 'Five of a kind';

  @override
  String get statsSuites => 'Straights';

  @override
  String get statsSmallSuites => 'of which low';

  @override
  String get statsBigSuites => 'of which high';

  @override
  String get statsAceQuints => 'Five 1s';

  @override
  String get statsAceQuintsWon => 'of which winning';

  @override
  String get statsBestTurn => 'Best turn';

  @override
  String get statsHotDiceRun => 'Hot dice in a row';

  @override
  String get statsBusts => 'Busts';

  @override
  String get statsLongestBustStreak => 'longest streak';

  @override
  String get statsSelfBars => 'Self-crossed out';

  @override
  String get statsBarsInflicted => 'Crossed out others';

  @override
  String get scoreChartTitle => 'Score progression';

  @override
  String get gameStatsTitle => 'Game statistics';

  @override
  String get gameStatsGameSection => 'Game';

  @override
  String get gameStatsFiguresSection => 'Combinations this game';

  @override
  String get gameStatsDuration => 'Playing time';

  @override
  String gameStatsPlayerSummary(int turns, int best, int busts) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turns',
      one: '$turns turn',
    );
    String _temp1 = intl.Intl.pluralLogic(
      busts,
      locale: localeName,
      other: '$busts busts',
      one: '$busts bust',
    );
    return '$_temp0 · best $best · $_temp1';
  }

  @override
  String statsPlayerSummary(int games, int won, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '$games game',
    );
    String _temp1 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won won',
      one: '$won won',
    );
    return '$_temp0 · $_temp1 · best $best';
  }

  @override
  String get scoreChartEmpty =>
      'No turn finished yet: there is nothing to plot.';

  @override
  String get replayUnavailable =>
      'This game can\'t be replayed: its log is incomplete.';

  @override
  String get replayPlay => 'Play';

  @override
  String get replayPause => 'Pause';

  @override
  String replayTurnOf(int turn, int count) {
    return '$turn / $count';
  }

  @override
  String scoreChartTurn(int turn) {
    return 'Turn $turn';
  }

  @override
  String get scoreChartXAxis => 'Turns played';

  @override
  String get statsBreakdownRow => 'of which';

  @override
  String get statsRecordsTitle => 'Records';

  @override
  String get statsNoRecordYet => 'No records yet.';

  @override
  String statsValueWithHolder(String value, String holders) {
    return '$value — $holders';
  }

  @override
  String get pickPlayersTitle => 'Choose players';

  @override
  String get addHumanTooltip => 'Add a player';

  @override
  String get addBotTooltip => 'Add a bot';

  @override
  String get createPlayerButton => 'New player';

  @override
  String get noPlayersToPickMessage =>
      'No players saved. Create one to get started.';

  @override
  String get botLabel => 'Bot';

  @override
  String get removeSeatTooltip => 'Remove from the game';

  @override
  String get notEnoughPlayersMessage => 'At least two players are needed.';

  @override
  String playerGamesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games played',
      one: '$count game played',
      zero: 'No games played',
    );
    return '$_temp0';
  }

  @override
  String pausedGamesSectionLabel(int count) {
    return 'Interrupted runs ($count)';
  }

  @override
  String finishedRunsSectionLabel(int count) {
    return 'Finished runs ($count)';
  }

  @override
  String get noPausedGamesMessage => 'No paused games yet.';

  @override
  String get noFinishedRunsMessage => 'No finished runs yet.';

  @override
  String get gameRunParticipantsSeparator => ' vs ';

  @override
  String get deleteGameConfirmTitle => 'Delete this game?';

  @override
  String deleteGameConfirmMessage(String alias) {
    return 'The game “$alias” will be permanently deleted.';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get resumeLastGameDialogTitle => 'Resume the game?';

  @override
  String resumeLastGameDialogMessage(String alias) {
    return 'A game “$alias” is in progress. Do you want to resume it?';
  }

  @override
  String get resumeGameButton => 'Resume';

  @override
  String get gameOverReplayButton => 'Watch the game again';

  @override
  String get gameOverRestartButton => 'Play again';

  @override
  String get scoreGridLabel => 'Score grid';

  @override
  String get finalRoundBanner => 'Final round: a player has reached 10000!';

  @override
  String get currentRollZoneLabel => 'Track';

  @override
  String currentRollZoneLabelWithScore(int points) {
    return 'Track ($points)';
  }

  @override
  String get currentHandZoneLabel => 'Current hand';

  @override
  String get logHotDiceMessage => 'Hot dice!';

  @override
  String get logScoreCollisionMessage => 'Score crossed out:';

  @override
  String logRollGainMessage(String kept, int gain, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dice',
      one: '$count die',
    );
    return '$kept: $gain, $_temp0 => $total pts';
  }

  @override
  String logRollGainHotDiceMessage(String kept, int gain, int total) {
    return '$kept: $gain, hot dice => $total pts';
  }

  @override
  String logRollOvershootMessage(String kept, int gain, int total, int score) {
    return '$kept: $gain => $total pts, i.e. $score in all';
  }

  @override
  String logBankedMessage(int score, int total) {
    return '$score pts banked => $total pts';
  }

  @override
  String logResumedHandMessage(int score) {
    return '$score pts taken over';
  }

  @override
  String logBustMessage(int lost) {
    return '$lost: Busted!';
  }

  @override
  String logBustTiretMessage(int lost, int score) {
    return '$lost: Busted! => $score strike';
  }

  @override
  String logBustBarredPrefix(int lost) {
    return '$lost: Busted! =>';
  }

  @override
  String logBustBarredReturnMessage(int score) {
    return 'back to $score';
  }

  @override
  String get inheritedHandExceedsWinning =>
      'Taking over this hand would already exceed 10000: can\'t bank.';

  @override
  String get rollButton => 'Roll';

  @override
  String get showProbabilitiesSetting => 'Show probabilities';

  @override
  String get showProbabilitiesSettingSubtitle =>
      'Shows on the \"Roll\" button the chance of scoring at least one point';

  @override
  String get stopButton => 'Stop';

  @override
  String get bustedTitle => 'Busted!';

  @override
  String get bustExceedsTarget => 'This roll would go over 10000.';

  @override
  String get bustFullHandAtTarget =>
      'Hot dice at 10000: you can\'t stop, and rerolling everything would go over.';

  @override
  String get bustContinueButton => 'Continue';

  @override
  String get inheritedHandDialogTitle => 'Take over?';

  @override
  String inheritedHandDialogMessage(int score, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dice',
      one: '$count die',
    );
    return '$score, $_temp0';
  }

  @override
  String get resumeHandButton => 'Take over the hand';

  @override
  String get newHandButton => 'New hand';

  @override
  String get inheritedHandKeep => 'Hand taken over';

  @override
  String get inheritedHandFresh => 'New hand';

  @override
  String get failureBelowMinimum => 'Score too low to stop.';

  @override
  String get failureEndsIn50 => 'You can\'t stop on a score ending in 50.';

  @override
  String get failureMustContinueHotDice => 'You must reroll.';

  @override
  String get failureMustContinueFinalRound =>
      'Can\'t stop: the final round requires reaching exactly 10000.';

  @override
  String get failureNotRolledYet =>
      'You must roll the dice before you can stop.';

  @override
  String get failureWouldMakeWinningImpossible =>
      'Stopping now would make reaching exactly 10000 impossible.';

  @override
  String get settingsDelaysTitle => 'Delays';

  @override
  String get settingsDelaysDescription =>
      'Delay before an automatic action triggers on its own. 0 to disable.';

  @override
  String get settingsAiDelayLabel => 'AI messages (ms)';

  @override
  String get settingsAutoActionDelayLabel =>
      'Human player automatic actions (ms)';

  @override
  String get settingsBustPopupTimerLabel => 'Bust popup timer (s, 0 = none)';

  @override
  String get settingsDiceTitle => 'Dice';

  @override
  String get settingsDiceUniform => 'Uniform';

  @override
  String get settingsDiceVaried => 'Mixed';

  @override
  String get settingsDiceRenderingLabel => 'Dice rendering';

  @override
  String get settingsDiceRenderingAuto => 'Auto';

  @override
  String get settingsDiceRendering3d => '3D';

  @override
  String get settingsDiceRenderingFlat => '2D';

  @override
  String get settingsDiceRenderingHint =>
      '2D saves battery. Auto picks it on modest phones.';

  @override
  String get settingsSoundsTitle => 'Sound';

  @override
  String get settingsMusicLabel => 'Background music';

  @override
  String get settingsMusicTrackLabel => 'Music loop';

  @override
  String get settingsMusicTrackOriginal => 'Original';

  @override
  String get settingsAdvancedTitle => 'Advanced options';

  @override
  String get settingsAdvancedModeLabel => 'Advanced mode';

  @override
  String get settingsAdvancedModeSubtitle =>
      'Turn it off to go back to normal mode (Wonderland).';

  @override
  String get advancedModePromptTitle => 'Turn on advanced mode?';

  @override
  String get advancedModePromptBody =>
      'Advanced mode shows options for the curious: delays, probabilities, data backup. You can go back to normal mode (Wonderland) at any time.';

  @override
  String get advancedModeEnableButton => 'Turn on';

  @override
  String get settingsSoundEffectsLabel => 'Sound effects';

  @override
  String get settingsHandednessLabel => 'Button layout';

  @override
  String get settingsHandednessRight => 'Right-handed';

  @override
  String get settingsHandednessLeft => 'Left-handed';

  @override
  String get settingsControlsTitle => 'Controls';

  @override
  String get settingsShakeToRollLabel => 'Shake to roll the dice';

  @override
  String get settingsInheritedHandTwoButtonsLabel =>
      'Inherited-hand popup: two buttons';

  @override
  String get settingsInheritedHandTwoButtonsSubtitle =>
      'Off: a single validate button, the switch decides whether to take the hand over. On: one button to take it, one to refuse.';

  @override
  String get settingsPausedGamesTitle => 'Paused games';

  @override
  String get settingsConfirmBeforeDeleteGameLabel =>
      'Confirm before deleting a game';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystemOption => 'Phone language';

  @override
  String get reorderPlayersHint =>
      'Drag a player by their handle to change the order around the table.';

  @override
  String get reorderPlayerHandleLabel => 'Move this player';

  @override
  String get diceOffTitle => 'Who starts?';

  @override
  String get diceOffInstructions =>
      'Everyone rolls their die at the same time: the lowest starts. On a tie, the tied players roll again.';

  @override
  String diceOffTieBreak(String names) {
    return 'Tie: $names roll again.';
  }

  @override
  String diceOffWinnerAnnouncement(String playerName) {
    return '$playerName starts the game!';
  }

  @override
  String get gameOverTitle => 'Game over';

  @override
  String winnerAnnouncement(String playerName) {
    return '$playerName wins!';
  }

  @override
  String playerScoreLine(String name, int score) {
    return '$name: $score';
  }

  @override
  String get passDeviceInstruction => 'Pass the device to';

  @override
  String get readyButton => 'Ready';

  @override
  String get notEnteredLabel => '(not entered)';

  @override
  String get opportunityTooltip =>
      '200 points away from crossing out the player just above!';

  @override
  String get dangerTooltip =>
      'Danger: the player just below is only 200 points away, risking crossing you out';

  @override
  String get tiretTooltip => 'Strike: a second bust will cross out the score';

  @override
  String get radarTargetsTooltip => 'Scores the current hand could strike out';

  @override
  String get radarGapTooltip => 'Gap to the current hand\'s total';

  @override
  String gridGapAhead(int points) {
    return '$points ahead';
  }

  @override
  String gridGapBehind(int points) {
    return '$points behind';
  }

  @override
  String get previousScoreHadTiretTooltip => 'The previous score had a strike';

  @override
  String get rankFirstTooltip => 'In the lead';

  @override
  String get rankSecondTooltip => '2nd on score';

  @override
  String get rankThirdTooltip => '3rd on score';

  @override
  String get rulesScreenTitle => 'Game rules';

  @override
  String get tutorialTitle => 'Tutorial';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialLessonHome => 'The home screen';

  @override
  String get tutorialHomeIntro =>
      'This is the home screen. Each chip opens a screen; a long press on a chip shows its name. Let\'s take the tour.';

  @override
  String get tutorialHomeNewGame =>
      'New game: choose the players, humans or bots, and their order around the table, to play on this phone.';

  @override
  String get tutorialHomeOnline =>
      'Play online: create a room and share its code, or join a friend\'s; everyone plays on their own phone.';

  @override
  String get tutorialHomeResume =>
      'Resume: paused games, picked up where you left them. This chip stays inactive while there are none.';

  @override
  String get tutorialHomePlayers =>
      'Players: the player records, with their nickname and their hand (right- or left-handed).';

  @override
  String get tutorialHomeFinished =>
      'Finished games: replay them move by move, with their score sheet, chart and statistics.';

  @override
  String get tutorialHomeStatistics =>
      'Statistics: the records and each player\'s results.';

  @override
  String get tutorialHomeRules =>
      'Rules: the game rules, and the lessons of this tutorial, to replay one by one.';

  @override
  String get tutorialHomeSettings =>
      'Settings: language, sounds, dice colours, delays and other options.';

  @override
  String get tutorialHomeAbout => 'About: the app version and its information.';

  @override
  String get tutorialHomeOutro =>
      'Time to play: the next lesson has you play your first turn.';

  @override
  String get tutorialFinalOutro =>
      'The bot is struck out and must now try for 10,000 itself. You now know all the rules: have a good game!';

  @override
  String get tutorialFinalExact =>
      'Three 4s: exactly 10,000! Taking it is automatic.';

  @override
  String get tutorialFinalNoStop =>
      '100: 9,600. In the final round, stopping isn\'t allowed: roll again.';

  @override
  String get tutorialFinalIntro =>
      'The bot has reached 10,000: this is the final round. To win, you must match it, which strikes it out. Stopping before that is forbidden.';

  @override
  String get tutorialCollisionOutro =>
      'The bot is struck out and falls back to 1,500. Reaching any of another player\'s lines, even an old one, strikes it out too.';

  @override
  String get tutorialCollisionCollide =>
      'Two aces: 200. You\'d be at 2,000, the bot\'s score, in red on its radar. Stop to strike it out.';

  @override
  String get tutorialCollisionIntro =>
      'On the bot\'s line, the radar shows its scores you could strike out: reaching the same total pushes it back.';

  @override
  String get tutorialInheritOutro =>
      'After a bust, you always start again with 5 fresh dice. A hand that could no longer be banked is never offered.';

  @override
  String get tutorialInheritStop => 'An ace: the hand is worth 1,100. Stop.';

  @override
  String get tutorialInheritTake =>
      'The bot stopped at 1,000 leaving 2 dice. Tap ✓ to take its hand over: you start from its 1,000 points.';

  @override
  String get tutorialInheritIntro =>
      'When a player stops leaving dice, the next one may take them over, with their points as a base.';

  @override
  String get tutorialExtensionOutro =>
      'The extension lasts the whole turn, even for a 5 (100 instead of 50), and is cleared by hot dice.';

  @override
  String get tutorialExtensionExtended =>
      'A lone 2 is worth nothing… except here: after your three 2s, it\'s worth 100 (in red). The hand is 300: stop.';

  @override
  String get tutorialExtensionBrelan =>
      'Three 2s: 200. Reroll the last 2 dice.';

  @override
  String get tutorialExtensionIntro =>
      'After three of a kind, a lone die of the same value later in the turn is worth 100 points.';

  @override
  String get tutorialBustOutro =>
      'A bust marks the line with a dash; a second one strikes it out. At 0, a bust costs nothing.';

  @override
  String get tutorialBustBarred =>
      'Second bust: the 1,500 line is struck out, you fall back to 500, your previous score. Tap ✓.';

  @override
  String get tutorialBustRollAgain =>
      'Your line has a dash: a second bust would strike it out. Roll anyway.';

  @override
  String get tutorialBustTiret =>
      'Busted! The hand is lost, and your 1,500 line gets a dash. Tap ✓.';

  @override
  String get tutorialBustIntro =>
      'A roll that scores nothing is a bust: the current hand is lost. You have 1,500 points.';

  @override
  String get tutorialHotDiceOutro =>
      'Remember: never stop on a total ending in 50, and hot dice are always rerolled.';

  @override
  String get tutorialHotDiceStop =>
      '500: enough to enter, and no 50 at the end. Stop.';

  @override
  String get tutorialHotDiceFives =>
      'Two 5s, but they\'re optional: this button offers to keep 0, 1 or 2, with the total you\'d have. With both, 550 would end in 50: you couldn\'t stop. Keep just one.';

  @override
  String get tutorialHotDiceFullHand =>
      'Three 3s: 300, the hand rises to 450. Every die scored: hot dice! The hand\'s frame shows the total you would have; you reroll all 5 dice and can\'t stop.';

  @override
  String get tutorialHotDiceKept =>
      'The ace and the 5 are kept: the hand is worth 150. Reroll the other 3 dice.';

  @override
  String get tutorialHotDiceIntro =>
      'When every die scores, that\'s hot dice: you reroll all 5. And a lone 5 is sometimes optional.';

  @override
  String get tutorialBasicsOutro =>
      '700 points banked: you\'re in the game! From now on, each turn must score at least 200 points.';

  @override
  String get tutorialBasicsBrelan =>
      'Three 6s: three of a kind is worth 100 times its value, here 600 (three aces: 1000). The hand is worth 700, enough to enter: tap the hand to stop.';

  @override
  String get tutorialBasicsAce =>
      'Only the ace (100) and the 5 (50) score on their own: the ace is set aside. To enter the game you need 500 points in one turn: reroll the other 4 dice.';

  @override
  String get tutorialBasicsIntro =>
      'Welcome to Le 10000! The goal: reach exactly 10,000 points. On each turn, you roll 5 dice and set aside the ones that score.';

  @override
  String get tutorialLessonFinalRound => 'The final round';

  @override
  String get tutorialLessonCollision => 'Striking out a player';

  @override
  String get tutorialLessonInheritedHand => 'Inherited dice';

  @override
  String get tutorialLessonExtension => 'The extension rule';

  @override
  String get tutorialLessonBust => 'Busting';

  @override
  String get tutorialLessonHotDice => 'Hot dice';

  @override
  String get tutorialLessonBasics => 'The basics';

  @override
  String get tutorialBotTurn => 'The bot\'s turn: it plays on its own.';

  @override
  String get tutorialRollPrompt => 'Tap the roll button.';

  @override
  String get tutorialWholePath => 'The whole tutorial';

  @override
  String get tutorialLessonsTitle => 'Tutorial lessons';

  @override
  String get tutorialNextLesson => 'Next lesson';

  @override
  String tutorialLessonCounter(int number, int total, String title) {
    return 'Lesson $number/$total: $title';
  }

  @override
  String get tutorialPlayerName => 'You';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialFinish => 'Start playing';

  @override
  String get tutorialReplayButton => 'Tutorial lessons';

  @override
  String get rulesGoalTitle => 'Goal of the game';

  @override
  String get rulesGoalBody =>
      'Reach exactly 10,000 points. Going over doesn\'t count.';

  @override
  String get rulesTurnTitle => 'How a turn works';

  @override
  String get rulesTurnBody =>
      'You roll 5 dice, set aside at least one scoring die, then reroll the rest or stop and bank. If a roll scores nothing, it\'s a bust: you lose everything you accumulated this turn.';

  @override
  String get rulesScoringTitle => 'What scores points';

  @override
  String get rulesScoringBody =>
      '• A single ace (1): 100 points. A single 5: 50 points. Other single values (2, 3, 4, 6) score nothing.\n• Three of a kind: the die value × 100 (three 6s are worth 600), except three aces, worth 1000.\n• Four of a kind: 1000 more than the matching three of a kind (four 6s are worth 1600, four aces 2000).\n• Five of a kind: the die value × 1000. Five aces (the ace quint) score 10,000 outright: an immediate win.\n• A straight of 5 (ace-2-3-4-5 or 2-3-4-5-6) is worth 500 points.';

  @override
  String get rulesBustTitle => 'Bust and barred';

  @override
  String get rulesBustBody =>
      'A bust puts a dash on your score line. If it already had one, the line is barred and you fall back to your previous score. If you reach the same total as another player, they are barred.';

  @override
  String get rulesEntryTitle => 'To stop';

  @override
  String get rulesEntryBody =>
      '• You need at least 500 points to get into the game, then at least 200 per turn.\n• You can never stop on a turn total ending in 50 (250, 450…).\n• If all your dice score (\"hot dice\"), you must reroll all 5.';

  @override
  String get rulesExtensionTitle => 'The extension rule';

  @override
  String get rulesExtensionBody =>
      'Once a three or four of a kind is banked, any single die of the same value later in the turn is worth 100, including a 5. It ends on hot dice.';

  @override
  String get rulesInheritTitle => 'Inheriting the previous player\'s dice';

  @override
  String get rulesInheritBody =>
      'If you stop with unrolled dice, the next player may take those dice and your score as a base, or start with 5 fresh dice. After a bust, they always start with 5 fresh dice.';

  @override
  String get rulesVictoryTitle => 'Exactly 10,000 and the final round';

  @override
  String get rulesVictoryBody =>
      'As soon as a roll lets you land on exactly 10,000, the take is automatic and the turn ends. The other players then get one last turn to match that score: nobody may stop below 10,000 in it, you must match it or bust. If another player also hits 10,000, they bar the first and a new final round starts around them.\nSpecial case: a full hand landing exactly on 10,000 is a bust, since it forces a reroll. Only the ace quint wins.';

  @override
  String get onlinePlayButton => 'Play online';

  @override
  String get onlineResumeButton => 'Resume the online game';

  @override
  String get onlineTitle => 'Online game';

  @override
  String get onlineCreateButton => 'Create a room';

  @override
  String get onlineJoinButton => 'Join';

  @override
  String get onlineCodeLabel => 'Room code';

  @override
  String get onlineOrDivider => 'or';

  @override
  String get onlineShareHint =>
      'Give this code to the other players so they can join you.';

  @override
  String get onlineShareButton => 'Share the code';

  @override
  String onlineShareMessage(String code, String link) {
    return 'Join my online game of Le 10000! Room code: $code\n$link';
  }

  @override
  String onlinePlayersHeader(int count, int max) {
    return 'Players ($count/$max)';
  }

  @override
  String get onlineHostBadge => 'Host';

  @override
  String get onlineDisconnectedBadge => 'Disconnected';

  @override
  String get onlineNeedTwoPlayers =>
      'At least 2 players are needed, all connected.';

  @override
  String get onlineWaitingForHost => 'Waiting for the host to start…';

  @override
  String get onlineResumeDialogTitle => 'Resume the online game?';

  @override
  String get onlineResumeDialogMessage =>
      'An online game is in progress. Do you want to rejoin it?';

  @override
  String get onlinePauseButton => 'Pause';

  @override
  String get onlineLeaveButton => 'Leave';

  @override
  String get onlineLeaveConfirmTitle => 'Leave the online game?';

  @override
  String get onlineLeaveConfirmBody =>
      'In a game that has started, your seat stays empty and the game waits for you to come back.';

  @override
  String get onlineLeaveGameBody =>
      'You\'re leaving the room: a bot will play in your place until the end of the game.';

  @override
  String get onlineDiceOffWaitingStart => 'Waiting for the game to start';

  @override
  String get logPlayerReplacedByBot =>
      'left the game: a bot is playing in their place';

  @override
  String get botSeatTooltip => 'Played by a bot (player left)';

  @override
  String get rematchButton => 'Play again';

  @override
  String rematchProposal(String name) {
    return '$name offers a rematch';
  }

  @override
  String get rematchWaiting => 'Waiting for the other players…';

  @override
  String rematchSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get rematchAccept => 'Accept';

  @override
  String get rematchRefuse => 'Decline';

  @override
  String get rematchExcludedNotice => 'You left the room: no rematch for you.';

  @override
  String get rematchCancelledNotice =>
      'No rematch: at least two players are needed.';

  @override
  String get onlineConnecting => 'Connecting to the server…';

  @override
  String get onlineReconnecting => 'Connection lost, reconnecting…';

  @override
  String get onlineSuspended =>
      'Game suspended: a player has been away for too long.';

  @override
  String onlineWaitingFor(String playerName) {
    return '$playerName is playing…';
  }

  @override
  String actionTakesOver(String playerName) {
    return '$playerName takes over';
  }

  @override
  String actionNewHand(String playerName) {
    return '$playerName new hand';
  }

  @override
  String get actionBank => 'Bank';

  @override
  String get actionExchange => 'Swap';

  @override
  String get onlineDiceOffContinue => 'Play';

  @override
  String get onlineErrorUnreachable => 'Server unreachable.';

  @override
  String get onlineErrorRoomNotFound => 'No room with this code.';

  @override
  String get onlineErrorRoomFull => 'This room is full.';

  @override
  String get onlineErrorGameStarted => 'This game has already started.';

  @override
  String get onlineErrorRateLimited =>
      'Too many attempts: try again in a moment.';

  @override
  String get onlineErrorBadToken => 'Your seat in this room no longer exists.';

  @override
  String get onlineErrorUnsupportedVersion => 'Update the app to play online.';

  @override
  String get onlineErrorGeneric => 'Something went wrong.';

  @override
  String get myProfileTitle => 'My profile';

  @override
  String get myProfileWelcomeTitle => 'Welcome!';

  @override
  String get myProfileWelcomeMessage =>
      'Create your profile: your name, a nickname if you like, and the hand you play with. Online, other players will see your nickname, or your name if you have none.';

  @override
  String get myProfileExistingPrompt =>
      'Already in the players list? Tap your name.';

  @override
  String get myProfileCreateButton => 'Create my profile';

  @override
  String get myProfileEditButton => 'Edit my profile';

  @override
  String get myProfileBadge => 'Me';

  @override
  String onlinePlayingAs(String name) {
    return 'You are playing as “$name”';
  }

  @override
  String get onlineNameInvalidError =>
      'Online, your nickname (or your name) must be at most 20 characters, with no invisible character.';

  @override
  String get settingsDiceSoundLabel => 'Dice sound';

  @override
  String get settingsDiceSoundRealistic => 'Realistic';

  @override
  String get settingsDiceSoundSynthetic => 'Synthetic';

  @override
  String get emoteThoughtful => 'Thoughtful';

  @override
  String get emoteMocking => 'Dying of laughter';

  @override
  String get emoteDevastated => 'Devastated';

  @override
  String get emoteJoyful => 'Hug';

  @override
  String get emotePhraseCoincidence => 'What a coincidence...';

  @override
  String get emotePhraseStickyFive => 'Sticky five!';

  @override
  String get emotePhraseFullHandEmptyHand => 'Full hand, empty hand!';

  @override
  String get emotePhraseNeverTakeA1000 => 'Never take over a 1000!';

  @override
  String get emotePhraseNoWay => 'Just not possible!';

  @override
  String get emotePhraseArgh => 'Aaaaaargh!';

  @override
  String get emotePhraseHello => 'Hi!';

  @override
  String get emotePhraseYes => 'Yes!';

  @override
  String get emotePhraseTooGreedy => 'Greed is an ugly flaw!';

  @override
  String get emotePhraseTooLucky => 'A bit too much luck...';

  @override
  String get emotePhraseDryTenThousand => 'Going for a straight 10000';

  @override
  String get emotePhraseLucky => 'Lucky devil!';

  @override
  String get emotePhraseGoodLuck => 'Good luck!';

  @override
  String get emotePhraseThanks => 'Thanks';

  @override
  String get emotePhraseSorryMustGo => 'Sorry, but I have to go';

  @override
  String get emoteAngry => 'Angry';

  @override
  String get emoteRelieved => 'Relieved';

  @override
  String get emotePhraseStrangeChoice => 'Now what is this strange choice?';

  @override
  String get emotePhraseAllThatForThis => 'All that for this!';

  @override
  String get emotePhraseAnyoneThere => 'Anyone there?';

  @override
  String get emotePhraseEndlessGame => 'This game is never-ending...';

  @override
  String get emotePhraseAllByFives => 'All by the fives!';

  @override
  String get emotePhraseWithPanache => 'With panache!';

  @override
  String get emotePhraseSmallPlayer => 'Amateur!';

  @override
  String get emotePhraseHaha => 'Haha!';

  @override
  String get emotePhraseUnfair => 'That\'s just so unfair';

  @override
  String get emotePhrasePhew => 'Phew!';

  @override
  String get emotePhraseAtLast => 'At last!';

  @override
  String get emotePhraseCloseCall => 'That was close!';

  @override
  String get emotePhraseNoRefuse => 'Can\'t say no to that';

  @override
  String get emotePhraseWorthTrying => 'Worth a try';

  @override
  String get emotePhraseWellPlayed => 'Well played';

  @override
  String get emotePhraseSorry => 'Sorry';

  @override
  String get gameHistoryBar => 'History';

  @override
  String updateAvailableMessage(String version, int build) {
    return 'A new version is available ($version, build $build).';
  }

  @override
  String get updateNowButton => 'Update';

  @override
  String get updateLaterButton => 'Later';

  @override
  String get settingsThemeTitle => 'Appearance';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeChoiceTitle => 'Choose your theme';

  @override
  String get themeChoiceMessage => 'You can change it later in the settings.';

  @override
  String get themeChoiceContinue => 'Continue';

  @override
  String get exchangeFivesTooltip => 'Choose how many 5s to keep';

  @override
  String get exchangeIgnoreOne => 'Ignore the five';

  @override
  String get exchangeIgnoreAll => 'Ignore all fives';

  @override
  String get exchangeKeepOne => 'Keep the five';

  @override
  String get exchangeKeepSingle => 'Keep just one five';

  @override
  String get exchangeKeepAll => 'Keep all fives';

  @override
  String exchangeKeepCount(int count) {
    return 'Keep $count fives';
  }

  @override
  String get backupSectionTitle => 'Data backup';

  @override
  String get backupSectionHint =>
      'Export your games, players and settings to a password-protected file, then restore it on this phone or another one.';

  @override
  String get backupExportButton => 'Export my data';

  @override
  String get backupImportButton => 'Import a backup';

  @override
  String get backupExportTitle => 'Protect the backup';

  @override
  String get backupExportExplain =>
      'Choose a password: it is the only key to the file. It is stored nowhere, and without it the backup cannot be recovered. Save it in your phone\'s password manager when it offers to.';

  @override
  String get backupAccountLabel => 'Username';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Confirm password';

  @override
  String backupPasswordTooShort(int min) {
    return 'At least $min characters.';
  }

  @override
  String get backupPasswordMismatch => 'The two passwords differ.';

  @override
  String get backupExportConfirm => 'Export';

  @override
  String get backupImportTitle => 'Restore a backup';

  @override
  String get backupImportModeMerge => 'Merge';

  @override
  String get backupImportModeMergeHint =>
      'Adds the games and players that are missing. The file\'s settings replace the current ones.';

  @override
  String get backupImportModeReplace => 'Replace everything';

  @override
  String get backupImportModeReplaceHint =>
      'Erases the current games, players and settings and installs those of the file.';

  @override
  String get backupImportConfirm => 'Restore';

  @override
  String get backupWrongPassword => 'Wrong password, or the file was modified.';

  @override
  String get backupNotABackup => 'This file is not a TenK backup.';

  @override
  String get backupTooNew =>
      'This backup comes from a newer version of TenK. Please update the app.';

  @override
  String get backupCorrupted => 'The backup is unreadable.';

  @override
  String get backupBlockedByGame =>
      'Finish or leave the current game before restoring a backup.';

  @override
  String get backupExported => 'Backup exported.';

  @override
  String backupRestored(int games, int profiles) {
    return 'Data restored: $games games, $profiles players.';
  }

  @override
  String get backupFailed => 'The operation failed.';

  @override
  String get backupWorking => 'Working…';

  @override
  String get backupOk => 'OK';

  @override
  String get acknowledgementsButton => 'Acknowledgements';

  @override
  String get creditsButton => 'Credits';

  @override
  String get acknowledgementsIntro =>
      'A big thank you to all the first-hour beta testers for their feedback and advice, in particular:';

  @override
  String get onlineWatchPrompt =>
      'Would you like to watch the game in progress?';

  @override
  String get onlineSpectatorsTitle => 'Spectators';

  @override
  String onlineSpectatorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spectators',
      one: '$count spectator',
    );
    return '$_temp0';
  }

  @override
  String get onlineSpectatingBanner => 'You are watching this game.';

  @override
  String get onlineSpectatedGameClosedNotice =>
      'All the players have left the game.';
}
