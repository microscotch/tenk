// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get splashPresents => 'представя';

  @override
  String get validateButton => 'Потвърди';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get helpTooltip => 'Правила на играта';

  @override
  String get aboutTooltip => 'Относно';

  @override
  String aboutVersionLabel(String version, String buildNumber) {
    return 'Версия $version ($buildNumber)';
  }

  @override
  String get closeButton => 'Затвори';

  @override
  String playersCountTitle(int count) {
    return 'Играчи ($count)';
  }

  @override
  String get autoChipLabel => 'AutoRoll';

  @override
  String get settingsAutoRollSubtitle =>
      'Хвърлянията ви се правят сами, когато няма какво да избирате.';

  @override
  String get startGameButton => 'Започни играта';

  @override
  String get newGameSectionLabel => 'Нов run...';

  @override
  String get resumeGamesButton => 'Продължаване на игри';

  @override
  String get managePlayersButton => 'Управление на играчите';

  @override
  String get finishedGamesButton => 'Последни завършени игри';

  @override
  String get statisticsButton => 'Статистика';

  @override
  String playersScreenTitle(int count) {
    return 'Играчи ($count)';
  }

  @override
  String get addPlayerTooltip => 'Добави играч';

  @override
  String get noPlayersMessage => 'Все още няма записани играчи.';

  @override
  String get newPlayerTitle => 'Нов играч';

  @override
  String get editPlayerTitle => 'Редактиране на играч';

  @override
  String get playerNameLabel => 'Име';

  @override
  String get playerNicknameLabel => 'Прякор (по избор)';

  @override
  String get avatarSectionTitle => 'Значка';

  @override
  String get avatarColorLabel => 'Цвят';

  @override
  String get avatarAnimalLabel => 'Животно';

  @override
  String get avatarAutomatic => 'Автоматично';

  @override
  String get avatarLetter => 'Буква';

  @override
  String get playerNameRequiredError => 'Името е задължително.';

  @override
  String get playerNameTakenError => 'Това име вече се използва от друг играч.';

  @override
  String get deletePlayerConfirmTitle => 'Изтриване на този играч?';

  @override
  String deletePlayerConfirmMessage(String name) {
    return 'Профилът на „$name“ и статистиката му ще бъдат окончателно изтрити. Вече изиграните игри се запазват.';
  }

  @override
  String get statsSectionTime => 'Време за игра';

  @override
  String get statsSectionGames => 'Игри';

  @override
  String get statsSectionFigures => 'Комбинации';

  @override
  String get statsSectionRolls => 'Ходове и хвърляния';

  @override
  String get statsTurns => 'Изиграни ходове';

  @override
  String get statsRolls => 'Хвърляния';

  @override
  String get statsRollsPerTurn => 'Хвърляния на ход';

  @override
  String get statsSectionMisc => 'Подвизи';

  @override
  String get statsTotalTime => 'Общо';

  @override
  String get statsAverageTime => 'Средно на игра';

  @override
  String get statsShortestTime => 'Най-кратка';

  @override
  String get statsLongestTime => 'Най-дълга';

  @override
  String get statsGamesPlayed => 'Изиграни';

  @override
  String get statsGamesWon => 'Спечелени';

  @override
  String get statsGamesLost => 'Загубени';

  @override
  String get statsLoneAces => 'Запазени единични 1';

  @override
  String get statsLoneFives => 'Запазени единични 5';

  @override
  String get statsBrelans => 'Тройки';

  @override
  String get statsCarres => 'Каре';

  @override
  String get statsQuintes => 'Пет еднакви';

  @override
  String get statsSuites => 'Кентове';

  @override
  String get statsSmallSuites => 'от тях малки';

  @override
  String get statsBigSuites => 'от тях големи';

  @override
  String get statsAceQuints => 'Пет единици';

  @override
  String get statsAceQuintsWon => 'от тях печеливши';

  @override
  String get statsBestTurn => 'Най-добър ход';

  @override
  String get statsHotDiceRun => 'Горещи зарове подред';

  @override
  String get statsBusts => 'Провали';

  @override
  String get statsLongestBustStreak => 'най-дълга серия';

  @override
  String get statsSelfBars => 'Зачеркнати сами';

  @override
  String get statsBarsInflicted => 'Зачеркнати други';

  @override
  String get scoreChartTitle => 'Развитие на резултатите';

  @override
  String get gameStatsTitle => 'Статистика на играта';

  @override
  String get gameStatsGameSection => 'Игра';

  @override
  String get gameStatsFiguresSection => 'Комбинации в играта';

  @override
  String get gameStatsDuration => 'Време за игра';

  @override
  String gameStatsPlayerSummary(int turns, int best, int busts) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns хода',
      one: '$turns ход',
    );
    String _temp1 = intl.Intl.pluralLogic(
      busts,
      locale: localeName,
      other: '$busts провала',
      one: '$busts провал',
    );
    return '$_temp0 · най-добър $best · $_temp1';
  }

  @override
  String statsPlayerSummary(int games, int won, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games игри',
      one: '$games игра',
    );
    String _temp1 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won спечелени',
      one: '$won спечелена',
    );
    return '$_temp0 · $_temp1 · най-добър $best';
  }

  @override
  String get scoreChartEmpty =>
      'Все още няма завършен ход: няма какво да се начертае.';

  @override
  String get replayUnavailable =>
      'Тази игра не може да бъде преиграна: дневникът ѝ е непълен.';

  @override
  String get replayPlay => 'Пусни';

  @override
  String get replayPause => 'Пауза';

  @override
  String replayTurnOf(int turn, int count) {
    return '$turn / $count';
  }

  @override
  String scoreChartTurn(int turn) {
    return 'Ход $turn';
  }

  @override
  String get scoreChartXAxis => 'Изиграни ходове';

  @override
  String get statsBreakdownRow => 'от тях';

  @override
  String get statsRecordsTitle => 'Рекорди';

  @override
  String get statsNoRecordYet => 'Все още няма рекорди.';

  @override
  String statsValueWithHolder(String value, String holders) {
    return '$value — $holders';
  }

  @override
  String get pickPlayersTitle => 'Избор на играчи';

  @override
  String get addHumanTooltip => 'Добави играч';

  @override
  String get addBotTooltip => 'Добави бот';

  @override
  String get createPlayerButton => 'Нов играч';

  @override
  String get noPlayersToPickMessage =>
      'Няма записани играчи. Създайте един, за да започнете.';

  @override
  String get botLabel => 'Бот';

  @override
  String get removeSeatTooltip => 'Премахни от играта';

  @override
  String get notEnoughPlayersMessage => 'Нужни са поне двама играчи.';

  @override
  String playerGamesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изиграни игри',
      one: '$count изиграна игра',
      zero: 'Няма изиграни игри',
    );
    return '$_temp0';
  }

  @override
  String pausedGamesSectionLabel(int count) {
    return 'Прекъснати runs ($count)';
  }

  @override
  String finishedRunsSectionLabel(int count) {
    return 'Завършени runs ($count)';
  }

  @override
  String get noPausedGamesMessage => 'Все още няма игри на пауза.';

  @override
  String get noFinishedRunsMessage => 'Все още няма завършени runs.';

  @override
  String get gameRunParticipantsSeparator => ' срещу ';

  @override
  String get deleteGameConfirmTitle => 'Изтриване на тази игра?';

  @override
  String deleteGameConfirmMessage(String alias) {
    return 'Играта „$alias“ ще бъде окончателно изтрита.';
  }

  @override
  String get cancelButton => 'Отказ';

  @override
  String get deleteButton => 'Изтрий';

  @override
  String get resumeLastGameDialogTitle => 'Продължаване на играта?';

  @override
  String resumeLastGameDialogMessage(String alias) {
    return 'Игра „$alias“ е в ход. Искате ли да я продължите?';
  }

  @override
  String get resumeGameButton => 'Продължи';

  @override
  String get gameOverReplayButton => 'Преглед на играта';

  @override
  String get gameOverRestartButton => 'Играй отново';

  @override
  String get scoreGridLabel => 'Таблица с резултати';

  @override
  String get finalRoundBanner => 'Последен рунд: играч достигна 10000!';

  @override
  String get currentRollZoneLabel => 'Писта';

  @override
  String currentRollZoneLabelWithScore(int points) {
    return 'Писта ($points)';
  }

  @override
  String get currentHandZoneLabel => 'Текуща ръка';

  @override
  String get logHotDiceMessage => 'Горещи зарове!';

  @override
  String get logScoreCollisionMessage => 'Зачеркнат резултат:';

  @override
  String logRollGainMessage(String kept, int gain, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зара',
      one: '$count зар',
    );
    return '$kept: $gain, $_temp0 => $total т.';
  }

  @override
  String logRollGainHotDiceMessage(String kept, int gain, int total) {
    return '$kept: $gain, горещи зарове => $total т.';
  }

  @override
  String logRollOvershootMessage(String kept, int gain, int total, int score) {
    return '$kept: $gain => $total т., т.е. $score общо';
  }

  @override
  String logBankedMessage(int score, int total) {
    return '$score т. записани => $total т.';
  }

  @override
  String logResumedHandMessage(int score) {
    return '$score т. поети';
  }

  @override
  String logBustMessage(int lost) {
    return '$lost: Изгоря!';
  }

  @override
  String logBustTiretMessage(int lost, int score) {
    return '$lost: Изгоря! => $score черта';
  }

  @override
  String logBustBarredPrefix(int lost) {
    return '$lost: Изгоря! =>';
  }

  @override
  String logBustBarredReturnMessage(int score) {
    return 'обратно на $score';
  }

  @override
  String get inheritedHandExceedsWinning =>
      'Поемането на тази ръка вече би надвишило 10000: не може да запишеш резултата.';

  @override
  String get rollButton => 'Хвърли';

  @override
  String get showProbabilitiesSetting => 'Показване на вероятностите';

  @override
  String get showProbabilitiesSettingSubtitle =>
      'Показва на бутона „Хвърли“ шанса да вкарате поне една точка';

  @override
  String get stopButton => 'Спри се';

  @override
  String get bustedTitle => 'Изгоря!';

  @override
  String get bustExceedsTarget => 'Това хвърляне би надвишило 10000.';

  @override
  String get bustFullHandAtTarget =>
      'Горещи зарове на 10000: не можете да спрете, а хвърлянето на всичко отново би надвишило.';

  @override
  String get bustContinueButton => 'Продължи';

  @override
  String get inheritedHandDialogTitle => 'Поемане?';

  @override
  String inheritedHandDialogMessage(int score, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зара',
      one: '$count зар',
    );
    return '$score, $_temp0';
  }

  @override
  String get resumeHandButton => 'Поеми ръката';

  @override
  String get newHandButton => 'Нова ръка';

  @override
  String get inheritedHandKeep => 'Ръката е поета';

  @override
  String get inheritedHandFresh => 'Нова ръка';

  @override
  String get failureBelowMinimum => 'Недостатъчен резултат, за да спреш.';

  @override
  String get failureEndsIn50 =>
      'Не можеш да спреш на резултат, завършващ на 50.';

  @override
  String get failureMustContinueHotDice => 'Трябва да хвърлиш отново.';

  @override
  String get failureMustContinueFinalRound =>
      'Не можете да спрете: последният рунд изисква точно 10000 точки.';

  @override
  String get failureNotRolledYet =>
      'Трябва да хвърлиш заровете, преди да можеш да спреш.';

  @override
  String get failureWouldMakeWinningImpossible =>
      'Ако спреш сега, ще стане невъзможно да достигнеш точно 10000.';

  @override
  String get settingsDelaysTitle => 'Забавяния';

  @override
  String get settingsDelaysDescription =>
      'Забавяне, преди автоматично действие да се задейства само. 0 за изключване.';

  @override
  String get settingsAiDelayLabel => 'Съобщения на ИИ (мс)';

  @override
  String get settingsAutoActionDelayLabel =>
      'Автоматични действия на човешкия играч (мс)';

  @override
  String get settingsBustPopupTimerLabel =>
      'Таймер на прозореца за провал (с, 0 = няма)';

  @override
  String get settingsDiceTitle => 'Зарове';

  @override
  String get settingsDiceUniform => 'Еднакви';

  @override
  String get settingsDiceVaried => 'Разноцветни';

  @override
  String get settingsDiceRenderingLabel => 'Изобразяване на заровете';

  @override
  String get settingsDiceRenderingAuto => 'Авто';

  @override
  String get settingsDiceRendering3d => '3D';

  @override
  String get settingsDiceRenderingFlat => '2D';

  @override
  String get settingsDiceRenderingHint =>
      '2D пести батерията. Авто го избира на по-слабите телефони.';

  @override
  String get settingsSoundsTitle => 'Звук';

  @override
  String get settingsMusicLabel => 'Фонова музика';

  @override
  String get settingsMusicTrackLabel => 'Музикален цикъл';

  @override
  String get settingsMusicTrackOriginal => 'Оригинален';

  @override
  String get settingsAdvancedTitle => 'Разширени опции';

  @override
  String get settingsAdvancedModeLabel => 'Разширен режим';

  @override
  String get settingsAdvancedModeSubtitle =>
      'Изключи го, за да се върнеш към нормалния режим (Wonderland).';

  @override
  String get advancedModePromptTitle => 'Да се включи ли разширеният режим?';

  @override
  String get advancedModePromptBody =>
      'Разширеният режим показва опции за любопитните: забавяния, вероятности, архивиране на данните. Можеш да се върнеш към нормалния режим (Wonderland) по всяко време.';

  @override
  String get advancedModeEnableButton => 'Включи';

  @override
  String get settingsSoundEffectsLabel => 'Звукови ефекти';

  @override
  String get settingsHandednessLabel => 'Разположение на бутоните';

  @override
  String get settingsHandednessRight => 'Десняк';

  @override
  String get settingsHandednessLeft => 'Левичар';

  @override
  String get settingsControlsTitle => 'Управление';

  @override
  String get settingsShakeToRollLabel => 'Разклатете, за да хвърлите заровете';

  @override
  String get settingsInheritedHandTwoButtonsLabel =>
      'Прозорец за поемане на ръката: два бутона';

  @override
  String get settingsInheritedHandTwoButtonsSubtitle =>
      'Изключено: един бутон за потвърждение, превключвателят решава поемането. Включено: един бутон за поемане и един за отказ.';

  @override
  String get settingsPausedGamesTitle => 'Игри на пауза';

  @override
  String get settingsConfirmBeforeDeleteGameLabel =>
      'Потвърждение преди изтриване на игра';

  @override
  String get settingsLanguageTitle => 'Език';

  @override
  String get settingsLanguageSystemOption => 'Език на телефона';

  @override
  String get reorderPlayersHint =>
      'Плъзнете играч за дръжката му, за да промените реда около масата.';

  @override
  String get reorderPlayerHandleLabel => 'Преместване на този играч';

  @override
  String get diceOffTitle => 'Кой започва?';

  @override
  String get diceOffInstructions =>
      'Всички хвърлят зара си едновременно: започва най-ниският. При равенство изравнените хвърлят отново.';

  @override
  String diceOffTieBreak(String names) {
    return 'Равенство: $names хвърлят отново.';
  }

  @override
  String diceOffWinnerAnnouncement(String playerName) {
    return '$playerName започва играта!';
  }

  @override
  String get gameOverTitle => 'Край на играта';

  @override
  String winnerAnnouncement(String playerName) {
    return '$playerName печели!';
  }

  @override
  String playerScoreLine(String name, int score) {
    return '$name: $score';
  }

  @override
  String get passDeviceInstruction => 'Подай устройството на';

  @override
  String get readyButton => 'Готово';

  @override
  String get notEnteredLabel => '(не е влязъл)';

  @override
  String get opportunityTooltip =>
      'На 200 точки от зачеркването на играча точно отгоре!';

  @override
  String get dangerTooltip =>
      'Опасност: играчът точно отдолу е само на 200 точки, риск да те зачеркне';

  @override
  String get tiretTooltip => 'Черта: втори провал ще зачеркне резултата';

  @override
  String get radarTargetsTooltip =>
      'Резултати, които текущата ръка може да зачеркне';

  @override
  String get radarGapTooltip => 'Разлика до сбора на текущата ръка';

  @override
  String gridGapAhead(int points) {
    return '$points напред';
  }

  @override
  String gridGapBehind(int points) {
    return '$points назад';
  }

  @override
  String get previousScoreHadTiretTooltip => 'Предишният резултат имаше черта';

  @override
  String get rankFirstTooltip => 'Води';

  @override
  String get rankSecondTooltip => '2-ри по точки';

  @override
  String get rankThirdTooltip => '3-ти по точки';

  @override
  String get rulesScreenTitle => 'Правила на играта';

  @override
  String get tutorialTitle => 'Урок';

  @override
  String get tutorialSkip => 'Пропусни';

  @override
  String get tutorialLessonHome => 'Началният екран';

  @override
  String get tutorialHomeIntro =>
      'Това е началният екран. Всеки жетон отваря екран; продължително натискане на жетон показва името му. Да ги обиколим.';

  @override
  String get tutorialHomeNewGame =>
      'Нова игра: изберете играчите, хора или ботове, и реда им около масата, за игра на този телефон.';

  @override
  String get tutorialHomeOnline =>
      'Игра онлайн: създайте стая и споделете кода ѝ или се присъединете към стаята на приятел; всеки играе на своя телефон.';

  @override
  String get tutorialHomeResume =>
      'Продължи: игрите на пауза, продължени оттам, където сте ги оставили. Този жетон е неактивен, докато няма такива.';

  @override
  String get tutorialHomePlayers =>
      'Играчи: профилите на играчите, с прякор и водеща ръка (десняк или левак).';

  @override
  String get tutorialHomeFinished =>
      'Завършени игри: прегледайте ги ход по ход, с таблицата, графиката и статистиката им.';

  @override
  String get tutorialHomeStatistics =>
      'Статистика: рекордите и резултатите на всеки играч.';

  @override
  String get tutorialHomeRules =>
      'Правила: правилата на играта и уроците от това ръководство, за повторение един по един.';

  @override
  String get tutorialHomeSettings =>
      'Настройки: език, звуци, цветове на заровете, забавяния и други опции.';

  @override
  String get tutorialHomeAbout =>
      'Относно: версията на приложението и информация за него.';

  @override
  String get tutorialHomeOutro =>
      'Да играем: следващият урок ви кара да изиграете първия си ход.';

  @override
  String get tutorialFinalOutro =>
      'Ботът е зачеркнат и сега трябва сам да опита за 10 000. Вече знаете всички правила: приятна игра!';

  @override
  String get tutorialFinalExact =>
      'Три четворки: точно 10 000! Взема се автоматично.';

  @override
  String get tutorialFinalNoStop =>
      '100: 9600. Във финалния кръг не може да се спре: хвърлете отново.';

  @override
  String get tutorialFinalIntro =>
      'Ботът достигна 10 000: това е финалният кръг. За да спечелите, трябва да го изравните, което го зачерква. Спирането преди това е забранено.';

  @override
  String get tutorialCollisionOutro =>
      'Ботът е зачеркнат и се връща на 1500. Достигането на ред на друг играч, дори стар, също го зачерква.';

  @override
  String get tutorialCollisionCollide =>
      'Две единици: 200. Бихте имали 2000, резултата на бота, в червено в радара му. Спрете, за да го зачеркнете.';

  @override
  String get tutorialCollisionIntro =>
      'На реда на бота радарът показва резултатите му, които бихте могли да зачеркнете: достигането на същия сбор го връща назад.';

  @override
  String get tutorialInheritOutro =>
      'След провал винаги се започва с 5 нови зара. Ръка, която вече не би могла да се запише, никога не се предлага.';

  @override
  String get tutorialInheritStop => 'Единица: ръката струва 1100. Спрете.';

  @override
  String get tutorialInheritTake =>
      'Ботът спря на 1000 и остави 2 зара. Докоснете ✓, за да поемете ръката му: започвате от неговите 1000 точки.';

  @override
  String get tutorialInheritIntro =>
      'Когато играч спре и остави зарове, следващият може да ги поеме, с неговите точки като основа.';

  @override
  String get tutorialExtensionOutro =>
      'Разширението важи през целия ход, дори за петица (100 вместо 50), и изчезва при горещи зарове.';

  @override
  String get tutorialExtensionExtended =>
      'Една двойка не струва нищо… освен тук: след трите ви двойки тя струва 100 (в червено). Ръката е 300: спрете.';

  @override
  String get tutorialExtensionBrelan =>
      'Три двойки: 200. Хвърлете отново последните 2 зара.';

  @override
  String get tutorialExtensionIntro =>
      'След три еднакви от дадена стойност, един зар със същата стойност по-късно в хода струва 100 точки.';

  @override
  String get tutorialBustOutro =>
      'Провалът отбелязва реда с черта; вторият го зачерква. При 0 провалът не струва нищо.';

  @override
  String get tutorialBustBarred =>
      'Втори провал: редът от 1500 е зачеркнат, връщате се на 500, предишния ви резултат. Натиснете ✓.';

  @override
  String get tutorialBustRollAgain =>
      'Редът ви има черта: втори провал би го зачеркнал. Хвърлете въпреки това.';

  @override
  String get tutorialBustTiret =>
      'Изгоря! Ръката е загубена, а редът ви от 1500 получава черта. Натиснете ✓.';

  @override
  String get tutorialBustIntro =>
      'Хвърляне без точки е провал: текущата ръка се губи. Имате 1500 точки.';

  @override
  String get tutorialHotDiceOutro =>
      'Запомнете: никога не спирайте на сбор, завършващ на 50, а горещите зарове винаги се хвърлят отново.';

  @override
  String get tutorialHotDiceStop =>
      '500: достатъчно за влизане и без 50 накрая. Спрете.';

  @override
  String get tutorialHotDiceFives =>
      'Две петици, но по избор: този бутон предлага да запазите 0, 1 или 2, с общия резултат, който бихте имали. С двете 550 би завършило на 50: не бихте могли да спрете. Запазете само една.';

  @override
  String get tutorialHotDiceFullHand =>
      'Три тройки: 300, ръката става 450. Всички зарове донесоха точки: горещи зарове! Рамката на ръката показва сбора, който бихте имали; хвърлят се отново и петте, без да можете да спрете.';

  @override
  String get tutorialHotDiceKept =>
      'Единицата и петицата се пазят: ръката струва 150. Хвърлете отново другите 3 зара.';

  @override
  String get tutorialHotDiceIntro =>
      'Когато всички зарове носят точки, това са горещи зарове: хвърлят се отново и петте. А една петица понякога е по избор.';

  @override
  String get tutorialBasicsOutro =>
      '700 точки записани: вие сте в играта! Отсега всеки ход трябва да носи поне 200 точки.';

  @override
  String get tutorialBasicsBrelan =>
      'Три шестици: три еднакви струват 100 пъти стойността си, тук 600 (три единици: 1000). Ръката струва 700, достатъчно за влизане: натиснете ръката, за да спрете.';

  @override
  String get tutorialBasicsAce =>
      'Сами точки носят само единицата (100) и петицата (50): единицата се отделя. За да влезете в играта, трябват 500 точки за един ход: хвърлете отново другите 4 зара.';

  @override
  String get tutorialBasicsIntro =>
      'Добре дошли в Le 10000! Целта: да достигнете точно 10 000 точки. На всеки ход хвърляте 5 зара и отделяте тези, които носят точки.';

  @override
  String get tutorialLessonFinalRound => 'Финалният кръг';

  @override
  String get tutorialLessonCollision => 'Зачеркване на играч';

  @override
  String get tutorialLessonInheritedHand => 'Наследената ръка';

  @override
  String get tutorialLessonExtension => 'Правилото за разширение';

  @override
  String get tutorialLessonBust => 'Провалът';

  @override
  String get tutorialLessonHotDice => 'Горещи зарове';

  @override
  String get tutorialLessonBasics => 'Основите';

  @override
  String get tutorialBotTurn => 'Ред на бота: играе сам.';

  @override
  String get tutorialRollPrompt => 'Натиснете бутона за хвърляне.';

  @override
  String get tutorialWholePath => 'Цялото ръководство';

  @override
  String get tutorialLessonsTitle => 'Уроци от ръководството';

  @override
  String get tutorialNextLesson => 'Следващ урок';

  @override
  String tutorialLessonCounter(int number, int total, String title) {
    return 'Урок $number/$total: $title';
  }

  @override
  String get tutorialPlayerName => 'Вие';

  @override
  String get tutorialNext => 'Напред';

  @override
  String get tutorialFinish => 'Започни да играеш';

  @override
  String get tutorialReplayButton => 'Уроци от ръководството';

  @override
  String get rulesGoalTitle => 'Цел на играта';

  @override
  String get rulesGoalBody =>
      'Достигнете точно 10 000 точки. Надхвърлянето не се брои.';

  @override
  String get rulesTurnTitle => 'Как се играе един ход';

  @override
  String get rulesTurnBody =>
      'Хвърляте 5 зара, оставяте настрана поне един зар, който носи точки, след което хвърляте отново останалите или спирате и записвате. Ако едно хвърляне не носи нищо, това е провал: губите всичко натрупано през този ход.';

  @override
  String get rulesScoringTitle => 'Какво носи точки';

  @override
  String get rulesScoringBody =>
      '• Единична 1: 100 точки. Единична 5: 50 точки. Другите единични стойности (2, 3, 4, 6) не носят нищо.\n• Три еднакви зара: стойността на зара × 100 (три шестици са 600), освен три единици — 1000.\n• Каре: с 1000 повече от съответните три еднакви (четири шестици са 1600, четири единици — 2000).\n• Пет еднакви зара струват стойността на зара × 1000. Пет единици носят направо 10 000 точки: незабавна победа.\n• Кент от 5 последователни зара (1-2-3-4-5 или 2-3-4-5-6) струва 500 точки.';

  @override
  String get rulesBustTitle => 'Провал и зачертаване';

  @override
  String get rulesBustBody =>
      'Провалът слага черта на текущия ви ред в резултатите. Ако вече е имало такава, редът се зачерква и резултатът ви се връща към предишния. Ако стигнете същия сбор като друг играч, той бива зачертан.';

  @override
  String get rulesEntryTitle => 'Кога можете да спрете';

  @override
  String get rulesEntryBody =>
      '• Трябват поне 500 точки, за да влезете в играта, после поне 200 на ход.\n• Никога не може да спрете при сбор за хода, завършващ на 50 (250, 450…).\n• Ако всички зарове носят точки („горещи зарове“), трябва да хвърлите и петте отново.';

  @override
  String get rulesExtensionTitle => 'Правилото за разширение';

  @override
  String get rulesExtensionBody =>
      'След като вече сте записали три или четири еднакви, всеки единичен зар със същата стойност по-късно в хода струва 100, включително 5. Изчезва при горещи зарове.';

  @override
  String get rulesInheritTitle => 'Наследяване на заровете на предишния играч';

  @override
  String get rulesInheritBody =>
      'Ако спрете с неизхвърлени зарове, следващият играч може да вземе тези зарове и вашия резултат като база или да започне с 5 нови зара. След провал винаги започва с 5 нови зара.';

  @override
  String get rulesVictoryTitle => 'Точно 10 000 и последен кръг';

  @override
  String get rulesVictoryBody =>
      'Щом едно хвърляне позволи да се достигнат точно 10 000, вземането е автоматично и ходът спира. Останалите играчи имат последен ход, за да изравнят резултата: в него не може да се спира под 10 000 — трябва да го изравните или да се провалите. Ако друг играч също достигне точно 10 000, той зачертава първия и около него започва нов финален кръг.\nОсобен случай: пълна ръка, която пада точно на 10 000, е провал, защото налага ново хвърляне. Печели само петорката единици.';

  @override
  String get onlinePlayButton => 'Игра онлайн';

  @override
  String get onlineResumeButton => 'Продължаване на онлайн играта';

  @override
  String get onlineTitle => 'Онлайн игра';

  @override
  String get onlineCreateButton => 'Създаване на стая';

  @override
  String get onlineJoinButton => 'Присъединяване';

  @override
  String get onlineCodeLabel => 'Код на стаята';

  @override
  String get onlineOrDivider => 'или';

  @override
  String get onlineShareHint =>
      'Дайте този код на другите играчи, за да се присъединят към вас.';

  @override
  String get onlineShareButton => 'Споделяне на кода';

  @override
  String onlineShareMessage(String code, String link) {
    return 'Присъедини се към моята онлайн игра на Le 10000! Код на стаята: $code\n$link';
  }

  @override
  String onlinePlayersHeader(int count, int max) {
    return 'Играчи ($count/$max)';
  }

  @override
  String get onlineHostBadge => 'Домакин';

  @override
  String get onlineDisconnectedBadge => 'Изключен';

  @override
  String get onlineNeedTwoPlayers => 'Трябват поне 2 играчи, всички свързани.';

  @override
  String get onlineWaitingForHost => 'Изчакване домакинът да започне…';

  @override
  String get onlineResumeDialogTitle => 'Продължаване на онлайн играта?';

  @override
  String get onlineResumeDialogMessage =>
      'Има онлайн игра в ход. Искате ли да се върнете в нея?';

  @override
  String get onlinePauseButton => 'Пауза';

  @override
  String get onlineLeaveButton => 'Напускане';

  @override
  String get onlineLeaveConfirmTitle => 'Напускане на онлайн играта?';

  @override
  String get onlineLeaveConfirmBody =>
      'В започната игра мястото ви остава празно и играта чака да се върнете.';

  @override
  String get onlineLeaveGameBody =>
      'Напускате стаята: бот ще играе вместо вас до края на играта.';

  @override
  String get onlineDiceOffWaitingStart => 'Изчаква се началото на играта';

  @override
  String get logPlayerReplacedByBot => 'напусна играта: бот играе вместо него';

  @override
  String get botSeatTooltip => 'Играно от бот (играчът напусна)';

  @override
  String get rematchButton => 'Играй пак';

  @override
  String rematchProposal(String name) {
    return '$name предлага реванш';
  }

  @override
  String get rematchWaiting => 'Изчакват се другите играчи…';

  @override
  String rematchSecondsLeft(int seconds) {
    return '$seconds с';
  }

  @override
  String get rematchAccept => 'Приеми';

  @override
  String get rematchRefuse => 'Откажи';

  @override
  String get rematchExcludedNotice => 'Напуснахте стаята: няма реванш за вас.';

  @override
  String get rematchCancelledNotice =>
      'Няма реванш: нужни са поне двама играчи.';

  @override
  String get onlineConnecting => 'Свързване със сървъра…';

  @override
  String get onlineReconnecting => 'Връзката е прекъсната, свързване отново…';

  @override
  String get onlineSuspended => 'Играта е спряна: играч отсъства твърде дълго.';

  @override
  String onlineWaitingFor(String playerName) {
    return '$playerName играе…';
  }

  @override
  String actionTakesOver(String playerName) {
    return '$playerName поема';
  }

  @override
  String actionNewHand(String playerName) {
    return '$playerName нова ръка';
  }

  @override
  String get actionBank => 'Прибери';

  @override
  String get actionExchange => 'Смени';

  @override
  String get onlineDiceOffContinue => 'Играй';

  @override
  String get onlineErrorUnreachable => 'Сървърът не е достъпен.';

  @override
  String get onlineErrorRoomNotFound => 'Няма стая с този код.';

  @override
  String get onlineErrorRoomFull => 'Тази стая е пълна.';

  @override
  String get onlineErrorGameStarted => 'Тази игра вече е започнала.';

  @override
  String get onlineErrorRateLimited =>
      'Твърде много опити: опитайте отново след малко.';

  @override
  String get onlineErrorBadToken =>
      'Мястото ви в тази стая вече не съществува.';

  @override
  String get onlineErrorUnsupportedVersion =>
      'Обновете приложението, за да играете онлайн.';

  @override
  String get onlineErrorGeneric => 'Възникна грешка.';

  @override
  String get myProfileTitle => 'Моят профил';

  @override
  String get myProfileWelcomeTitle => 'Добре дошли!';

  @override
  String get myProfileWelcomeMessage =>
      'Създайте профила си: вашето име, прякор, ако желаете, и ръката, с която играете. Онлайн другите играчи ще виждат прякора ви или името ви, ако нямате прякор.';

  @override
  String get myProfileExistingPrompt =>
      'Вече сте в списъка с играчи? Докоснете името си.';

  @override
  String get myProfileCreateButton => 'Създай моя профил';

  @override
  String get myProfileEditButton => 'Редактирай моя профил';

  @override
  String get myProfileBadge => 'Аз';

  @override
  String onlinePlayingAs(String name) {
    return 'Играете като „$name“';
  }

  @override
  String get onlineNameInvalidError =>
      'Онлайн прякорът ви (или името ви) трябва да е най-много 20 знака, без невидими знаци.';

  @override
  String get settingsDiceSoundLabel => 'Звук на заровете';

  @override
  String get settingsDiceSoundRealistic => 'Реалистичен';

  @override
  String get settingsDiceSoundSynthetic => 'Синтетичен';

  @override
  String get emoteThoughtful => 'Замислен';

  @override
  String get emoteMocking => 'Умирам от смях';

  @override
  String get emoteDevastated => 'Съкрушен';

  @override
  String get emoteJoyful => 'Прегръдка';

  @override
  String get emotePhraseCoincidence => 'Какво съвпадение...';

  @override
  String get emotePhraseStickyFive => 'Залепнала петица!';

  @override
  String get emotePhraseFullHandEmptyHand => 'Пълна ръка, празна ръка!';

  @override
  String get emotePhraseNeverTakeA1000 => '1000 никога не се поема!';

  @override
  String get emotePhraseNoWay => 'Просто невъзможно!';

  @override
  String get emotePhraseArgh => 'Аааааргх!';

  @override
  String get emotePhraseHello => 'Здрасти!';

  @override
  String get emotePhraseYes => 'Да!';

  @override
  String get emotePhraseTooGreedy => 'Алчността е грозен порок!';

  @override
  String get emotePhraseTooLucky => 'Малко прекалено голям късмет...';

  @override
  String get emotePhraseDryTenThousand => 'Направо към 10000';

  @override
  String get emotePhraseLucky => 'Късметлия!';

  @override
  String get emotePhraseGoodLuck => 'Успех!';

  @override
  String get emotePhraseThanks => 'Благодаря';

  @override
  String get emotePhraseSorryMustGo => 'Съжалявам, но трябва да тръгвам';

  @override
  String get emoteAngry => 'Ядосан';

  @override
  String get emoteRelieved => 'Облекчен';

  @override
  String get emotePhraseStrangeChoice => 'Но какъв е този странен избор?';

  @override
  String get emotePhraseAllThatForThis => 'Толкова усилия за това!';

  @override
  String get emotePhraseAnyoneThere => 'Има ли някой?';

  @override
  String get emotePhraseEndlessGame => 'Тази игра няма край...';

  @override
  String get emotePhraseAllByFives => 'Всичко с петиците!';

  @override
  String get emotePhraseWithPanache => 'С финес!';

  @override
  String get emotePhraseSmallPlayer => 'Аматьор!';

  @override
  String get emotePhraseHaha => 'Хаха!';

  @override
  String get emotePhraseUnfair => 'Това е наистина много несправедливо';

  @override
  String get emotePhrasePhew => 'Уф!';

  @override
  String get emotePhraseAtLast => 'Най-сетне!';

  @override
  String get emotePhraseCloseCall => 'На косъм беше!';

  @override
  String get emotePhraseNoRefuse => 'От това не се отказва';

  @override
  String get emotePhraseWorthTrying => 'Струва си да опиташ';

  @override
  String get emotePhraseWellPlayed => 'Добре изиграно';

  @override
  String get emotePhraseSorry => 'Съжалявам';

  @override
  String get gameHistoryBar => 'История';

  @override
  String updateAvailableMessage(String version, int build) {
    return 'Налична е нова версия ($version, компилация $build).';
  }

  @override
  String get updateNowButton => 'Обнови';

  @override
  String get updateLaterButton => 'По-късно';

  @override
  String get settingsThemeTitle => 'Външен вид';

  @override
  String get themeDark => 'Тъмна';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeChoiceTitle => 'Изберете тема';

  @override
  String get themeChoiceMessage =>
      'Можете да я промените по-късно в настройките.';

  @override
  String get themeChoiceContinue => 'Продължи';

  @override
  String get exchangeFivesTooltip => 'Изберете колко петици да запазите';

  @override
  String get exchangeIgnoreOne => 'Игнорирай петицата';

  @override
  String get exchangeIgnoreAll => 'Игнорирай всички петици';

  @override
  String get exchangeKeepOne => 'Запази петицата';

  @override
  String get exchangeKeepSingle => 'Запази само една петица';

  @override
  String get exchangeKeepAll => 'Запази всички петици';

  @override
  String exchangeKeepCount(int count) {
    return 'Запази $count петици';
  }

  @override
  String get backupSectionTitle => 'Резервно копие на данните';

  @override
  String get backupSectionHint =>
      'Експортирайте играите, играчите и настройките си във файл, защитен с парола, и го възстановете на този или на друг телефон.';

  @override
  String get backupExportButton => 'Експортиране на данните ми';

  @override
  String get backupImportButton => 'Импортиране на копие';

  @override
  String get backupExportTitle => 'Защита на копието';

  @override
  String get backupExportExplain =>
      'Изберете парола: тя е единственият ключ към файла. Не се съхранява никъде и без нея копието не може да бъде възстановено. Запазете я в мениджъра на пароли на телефона, когато ви предложи.';

  @override
  String get backupAccountLabel => 'Потребителско име';

  @override
  String get backupPasswordLabel => 'Парола';

  @override
  String get backupPasswordConfirmLabel => 'Потвърдете паролата';

  @override
  String backupPasswordTooShort(int min) {
    return 'Поне $min знака.';
  }

  @override
  String get backupPasswordMismatch => 'Двете пароли са различни.';

  @override
  String get backupExportConfirm => 'Експортиране';

  @override
  String get backupImportTitle => 'Възстановяване на копие';

  @override
  String get backupImportModeMerge => 'Обединяване';

  @override
  String get backupImportModeMergeHint =>
      'Добавя липсващите игри и играчи. Настройките от файла заместват текущите.';

  @override
  String get backupImportModeReplace => 'Замяна на всичко';

  @override
  String get backupImportModeReplaceHint =>
      'Изтрива текущите игри, играчи и настройки и инсталира тези от файла.';

  @override
  String get backupImportConfirm => 'Възстановяване';

  @override
  String get backupWrongPassword => 'Грешна парола или файлът е променен.';

  @override
  String get backupNotABackup => 'Този файл не е резервно копие на TenK.';

  @override
  String get backupTooNew =>
      'Това копие е от по-нова версия на TenK. Обновете приложението.';

  @override
  String get backupCorrupted => 'Копието не може да се прочете.';

  @override
  String get backupBlockedByGame =>
      'Завършете или напуснете текущата игра, преди да възстановите копие.';

  @override
  String get backupExported => 'Копието е експортирано.';

  @override
  String backupRestored(int games, int profiles) {
    return 'Данните са възстановени: $games игри, $profiles играчи.';
  }

  @override
  String get backupFailed => 'Операцията не успя.';

  @override
  String get backupWorking => 'Изчисляване…';

  @override
  String get backupOk => 'ОК';

  @override
  String get acknowledgementsButton => 'Благодарности';

  @override
  String get creditsButton => 'Кредити';

  @override
  String get acknowledgementsIntro =>
      'Голямо благодаря на всички бета тестери от първия час за забележките и съветите им, и по-специално на:';

  @override
  String get onlineWatchPrompt => 'Искаш ли да гледаш текущата игра?';

  @override
  String get onlineSpectatorsTitle => 'Зрители';

  @override
  String onlineSpectatorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зрители',
      one: '$count зрител',
    );
    return '$_temp0';
  }

  @override
  String get onlineSpectatingBanner => 'Гледаш тази игра.';

  @override
  String get onlineSpectatedGameClosedNotice =>
      'Всички играчи напуснаха играта.';
}
