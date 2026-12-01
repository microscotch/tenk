import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/l10n/generated/app_localizations.dart';
import 'package:le10000/game/dice_roll.dart';
import 'package:le10000/game/ai/ai_profiles.dart';
import 'package:le10000/game/avatar_catalog.dart' show AvatarLook;
import 'package:le10000/game/combination.dart';
import 'package:le10000/game/game_engine.dart';
import 'package:le10000/game/player.dart';
import 'package:le10000/game/player_profile.dart';
import 'package:le10000/game/turn_state.dart';
import 'package:le10000/state/game_providers.dart';
import 'package:le10000/state/player_providers.dart';
import 'package:le10000/state/player_store.dart';
import 'package:le10000/state/settings_providers.dart';
import 'package:le10000/ui/screens/game_over_screen.dart';
import 'package:le10000/ui/screens/game_screen.dart';
import 'package:le10000/ui/screens/pass_device_screen.dart';
import 'package:le10000/ui/screens/score_chart_screen.dart';
import 'package:le10000/ui/screens/score_grid_screen.dart';
import 'package:le10000/ui/widgets/dice3d/dice_face_texture.dart';
import 'package:le10000/ui/widgets/die_widget.dart';
import 'package:le10000/ui/widgets/player_avatar.dart';
import 'package:le10000/ui/widgets/score_sheet.dart';

import '../test_helpers/fake_player_store.dart';
import '../test_helpers/history.dart';
import '../test_helpers/scripted_game.dart';
import '../test_helpers/action_dice.dart';

/// Ces scénarios (craque, victoire) sont difficiles à obtenir de façon
/// fiable via de vrais lancers aléatoires en un temps raisonnable ; on
/// charge donc directement un [GameEngine] pré-construit via
/// [GameNotifier.debugLoadState] pour exercer les mêmes écrans que ceux
/// utilisés en jeu réel.
///
/// Marge au-dessus du délai par défaut réglé dans les préférences : assez
/// pour laisser UNE étape automatique se déclencher, mais pas assez pour
/// qu'une deuxième s'enchaîne dans le même pump (sinon un test qui vérifie
/// l'état juste après une seule étape deviendrait dépendant du hasard).
/// Fenêtre pendant laquelle les commandes restent inertes après une
/// transition d'écran (voir `_controlLockAfterTransition` dans
/// `game_screen.dart`), plus une marge : un test qui agit tout de suite après
/// une transition doit la laisser s'écouler, comme un vrai joueur.
const _controlLockPump = Duration(milliseconds: 400);

final _autoActionPump = const AppSettings().autoActionDelay + const Duration(milliseconds: 100);
final _aiStepPump = const AppSettings().aiMessageDelay + const Duration(milliseconds: 100);

/// Le dé Stop n'est affiché que lorsque s'arrêter est possible (voir
/// `_buildHumanControlRow` dans `game_screen.dart`) : sa présence, active, dit
/// si l'on peut s'arrêter.
bool _stopEnabled(WidgetTester tester) {
  if (stopDie.evaluate().isEmpty) return false;
  return dieOf(tester, stopDie).onPressed != null;
}

/// La popup de craque attend l'arrêt du plus lent des dés (voir
/// [GameScreen.bustRevealDelay]) : un minuteur que `pumpAndSettle` seul
/// n'atteint pas forcément, les dés pouvant s'immobiliser avant.
Future<void> revealBust(WidgetTester tester) async {
  await tester.pump(GameScreen.bustRevealDelay);
  await tester.pumpAndSettle();
}

void main() {
  group('popup de craque : le bouton minuteur', () {
    tearDown(() => debugBustPopupTimerSeconds = 0);

    Future<ProviderContainer> pumpBustPopup(WidgetTester tester, int seconds) async {
      debugBustPopupTimerSeconds = seconds;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var engine = GameEngine.newGame(['A', 'B']).startTurn();
      engine = engine.copyWith(
        players: [Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
        activeTurn: TurnState(diceToRoll: 3, pendingRoll: analyzeRoll([2, 3, 4]), busted: true),
      );
      container.read(gameProvider.notifier).debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: GameScreen(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      // Pas de pumpAndSettle : la popup s'ouvre au bout de bustRevealDelay, et si
      // les images des dés arrivent tard (CI chargée) les trames qu'elles
      // relancent avancent l'horloge jusque-là ; pumpAndSettle laisserait alors
      // l'anneau courir jusqu'au bout, et la popup se refermerait aussitôt.
      await tester.pump();
      await tester.pump(GameScreen.bustRevealDelay);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AlertDialog), findsOneWidget);
      return container;
    }

    testWidgets('au terme du minuteur la popup se ferme toute seule et passe la main', (tester) async {
      final container = await pumpBustPopup(tester, 4);

      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(AlertDialog), findsOneWidget, reason: 'à mi-parcours, la popup est toujours là');
      expect(container.read(gameProvider)!.currentPlayer.name, 'A');

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(container.read(gameProvider)!.currentPlayer.name, 'B', reason: 'comme une validation : la main passe');
    });

    testWidgets('le minuteur attend le retour de la grille consultée par-dessus, sans la dépiler', (tester) async {
      final container = await pumpBustPopup(tester, 4);

      await tester.tap(find.byTooltip('Grille des scores'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      expect(find.byType(ScoreGridScreen), findsOneWidget, reason: 'la grille consultée n\'est pas dépilée');
      expect(container.read(gameProvider)!.currentPlayer.name, 'A');

      await tester.binding.handlePopRoute();
      // Pas de pumpAndSettle : il laisserait l'anneau courir jusqu'au bout.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AlertDialog), findsOneWidget, reason: 'la popup est toujours là, son minuteur a attendu');

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(container.read(gameProvider)!.currentPlayer.name, 'B');
    });

    testWidgets('durée nulle : pas de minuteur, la popup attend la validation', (tester) async {
      final container = await pumpBustPopup(tester, 0);

      await tester.pump(const Duration(minutes: 2));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(container.read(gameProvider)!.currentPlayer.name, 'A');
    });
  });

  testWidgets('le bouton retour ne referme pas la popup de craque', (tester) async {
    // Ces popups portent la seule action qui débloque le tour : les fermer
    // avec le bouton retour laissait la partie dans un état injouable.
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(diceToRoll: 3, pendingRoll: analyzeRoll([2, 3, 4]), busted: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget,
        reason: 'la popup doit rester : son bouton porte la seule action qui passe la main');
    expect(find.byTooltip('Continuer'), findsOneWidget);

    // Le cadre du titre occupe toute la largeur de la popup quel que soit
    // l'alignement : c'est l'alignement du texte lui-même qui compte.
    final title = tester.widget<Text>(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Craqué !')),
    );
    expect(title.textAlign, TextAlign.center, reason: 'le titre doit être centré');

    final dialogRect = tester.getRect(find.byType(AlertDialog));
    final continueRect = tester.getRect(find.byTooltip('Continuer'));
    expect((continueRect.center.dx - dialogRect.center.dx).abs(), lessThan(1.0),
        reason: 'l\'icône de validation doit être centrée dans la popup');
    expect(find.descendant(of: find.byTooltip('Continuer'), matching: find.byIcon(Icons.check)), findsOneWidget,
        reason: 'une icône de validation remplace le bouton texte');
    expect(find.widgetWithText(FilledButton, 'Continuer'), findsNothing);
  });

  testWidgets('la popup de craque montre la main perdue et le lancer qui l\'emporte', (tester) async {
    // La popup recouvre les deux zones de l'écran au moment précis où le
    // joueur veut voir ce que le craque lui coûte : elle les reprend donc.
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        bankedScore: 200,
        keptDiceThisTurn: const [
          KeptDie(value: 1, points: 100, isExtended: false),
          KeptDie(value: 1, points: 100, isExtended: false),
        ],
        pendingRoll: analyzeRoll([2, 3, 4]),
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: GameScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    final inDialog = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(DieWidget),
    );
    final dice = tester.widgetList<DieWidget>(inDialog).toList();

    expect(dice.map((d) => d.value), [1, 1, 2, 3, 4],
        reason: 'la main courante d\'abord, puis les dés du lancer perdu');
    expect(dice.take(2).map((d) => d.state), everyElement(DieVisualState.kept));
    expect(dice.skip(2).map((d) => d.state), everyElement(DieVisualState.junk));

    // Ce que la main valait (200 engrangés + 2+3+4 du lancer fatal), puis ce
    // que le craque fait à la grille : ce premier craque ne pose qu'un tiret
    // sur les 700, qui gardent leur valeur.
    final score = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.textContaining('209 : 700'),
    );
    expect(score, findsOneWidget);
    expect(tester.getRect(score).top, greaterThan(tester.getRect(inDialog.first).bottom),
        reason: 'le score s\'affiche sous les dés');
    expect(
      find.descendant(of: score, matching: find.byIcon(Icons.remove)),
      findsOneWidget,
      reason: 'le tiret que le craque vient de poser accompagne le score',
    );

    // Tout tient sur une seule ligne : les dés gardés portent le liseré de
    // leur lancer, ceux de la piste n'en ont pas, le lancer ayant craqué.
    final framed = find.descendant(
      of: find.byKey(const ValueKey('popup-roll-frame-0')),
      matching: find.byType(DieWidget),
    );
    expect(tester.widgetList<DieWidget>(framed).map((d) => d.value), [1, 1]);
    expect(find.byKey(const ValueKey('popup-roll-frame-1')), findsNothing,
        reason: 'un seul lancer validé, donc un seul liseré');

    final premier = tester.getRect(inDialog.first);
    for (var i = 1; i < dice.length; i++) {
      final suivant = tester.getRect(inDialog.at(i));
      expect(suivant.center.dy, closeTo(premier.center.dy, 1.0),
          reason: 'tous les dés tiennent sur une seule ligne');
      expect(suivant.left, greaterThan(premier.left),
          reason: 'et se suivent de gauche à droite');
    }
  });

  testWidgets('la popup de craque annonce la chute de score quand la ligne est barrée',
      (tester) async {
    // Une ligne déjà tiretée : ce second craque la barre et fait retomber le
    // joueur sur sa ligne précédente — c'est le seul cas où le score de
    // grille annoncé diffère de celui qu'il avait en entrant dans le tour.
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final marque = Player(name: 'A').applySuccessfulTurn(700).applyBust();
    expect(marque.hasTiret, isTrue, reason: 'sinon ce craque ne barrerait rien');

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [marque, Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        bankedScore: 200,
        pendingRoll: analyzeRoll([2, 3, 4]),
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: GameScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    // Les 700 sont barrés et le joueur retombe sur sa ligne précédente (0) :
    // le score barré, ce que ça lui coûte, et où il atterrit.
    final score = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.textContaining('209 : 700, -700 => 0'),
    );
    expect(score, findsOneWidget);
    expect(
      find.descendant(of: score, matching: find.byIcon(Icons.remove)),
      findsNothing,
      reason: 'une ligne barrée ne porte plus de tiret',
    );

    final barre = tester.widget<Text>(score);
    expect(barre.textSpan!.toPlainText(), '209 : 700, -700 => 0');
    expect(
      (barre.textSpan! as TextSpan).children!.any((s) =>
          s is TextSpan && s.style?.decoration == TextDecoration.lineThrough && s.text == '700'),
      isTrue,
      reason: 'le score perdu doit être barré, comme dans la grille',
    );
  });

  testWidgets('la popup de craque n\'invente pas de marque pour un joueur encore à zéro',
      (tester) async {
    // Un craque à 0 ne pose rien dans la grille (voir Player.applyBust, qui
    // s'arrête là) : la ligne de bilan ne doit donc afficher ni tiret ni barre.
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([2, 3, 4]),
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: GameScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    final score = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.textContaining('9 : 0'),
    );
    expect(score, findsOneWidget);
    expect(tester.widget<Text>(score).textSpan!.toPlainText(), '9 : 0',
        reason: 'rien après le score : ce craque ne change rien à la grille');
    expect(find.descendant(of: score, matching: find.byIcon(Icons.remove)), findsNothing);
  });

  testWidgets('la popup de main héritée annonce le dé qui vaut 100 quand une extension s\'applique',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Un brelan de 4 déjà gardé : un 4 isolé vaudra 100 dans la suite de la main.
    const kept = [
      KeptDie(value: 4, points: 400, isExtended: false),
      KeptDie(value: 4, points: 0, isExtended: false),
      KeptDie(value: 4, points: 0, isExtended: false),
    ];
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 2,
      inheritedScore: 400,
      inheritedKeptDice: kept,
      inheritedExtendedValues: {4},
    );
    container.read(gameProvider.notifier).debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final inDialog = find.byType(AlertDialog);
    expect(find.descendant(of: inDialog, matching: find.textContaining('= 100', findRichText: true)), findsOneWidget);
    final glyph = tester.widget<DieGlyph>(find.descendant(of: inDialog, matching: find.byType(DieGlyph)));
    expect(glyph.value, 4);
  });

  testWidgets('sans extension, la popup de main héritée n\'annonce rien de plus', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 2,
      inheritedScore: 300,
      inheritedKeptDice: const [
        KeptDie(value: 1, points: 100, isExtended: false),
        KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
        KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
      ],
      inheritedExtendedValues: {1},
    );
    container.read(gameProvider.notifier).debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(AlertDialog), matching: find.textContaining('= 100', findRichText: true)), findsNothing,
        reason: 'un as vaut déjà 100 : rien à annoncer');
  });

  testWidgets('la popup de main héritée montre les dés déjà mis de côté, sur une seule ligne',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(settingsProvider.notifier).setInheritedHandTwoButtons(true);

    // Le joueur précédent a mis de côté un as, relancé, puis gardé deux cinq
    // (300 points en tout) et laissé 2 dés : la popup doit montrer ces 3 dés
    // sous le score annoncé, chaque lancer dans son liseré.
    const kept = [
      KeptDie(value: 1, points: 100, isExtended: false),
      KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
      KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
    ];
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 2,
      inheritedScore: 300,
      inheritedKeptDice: kept,
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final diceInDialog = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(DieWidget),
    );
    expect(diceInDialog, findsNWidgets(3));

    // Un liseré par lancer, comme dans la zone "Main courante".
    List<int> diceInFrame(int i) => tester
        .widgetList<DieWidget>(
          find.descendant(
            of: find.byKey(ValueKey('popup-roll-frame-$i')),
            matching: find.byType(DieWidget),
          ),
        )
        .map((d) => d.value)
        .toList();
    expect(diceInFrame(0), [1], reason: 'le premier lancer n\'a gardé que l\'as');
    expect(diceInFrame(1), [5, 5], reason: 'le second a gardé les deux cinq');
    expect(find.byKey(const ValueKey('popup-roll-frame-2')), findsNothing);

    // Tous alignés sur une même ligne, et contenus dans la popup.
    final dialogRect = tester.getRect(find.byType(AlertDialog));
    final boxes = tester.widgetList<DieWidget>(diceInDialog).toList();
    final tops = tester.getRect(diceInDialog.at(0)).top;
    for (var i = 0; i < boxes.length; i++) {
      final r = tester.getRect(diceInDialog.at(i));
      expect(r.top, tops, reason: 'les dés doivent être sur la même ligne');
      expect(dialogRect.contains(r.topLeft) && dialogRect.contains(r.bottomRight), isTrue,
          reason: 'chaque dé doit tenir dans la popup');
    }

    // Empilement voulu, de haut en bas : les dés, ce qu'ils valent, puis les
    // deux suites possibles.
    final diceBottom = tester.getRect(diceInDialog.at(0)).bottom;
    final score = tester.getRect(
      find.descendant(of: find.byType(AlertDialog), matching: find.textContaining('2 dés')),
    );
    final selector = tester.getRect(find.byKey(const ValueKey('inherited-hand-resume')));
    final validate = tester.getRect(
      find.descendant(of: find.byType(AlertDialog), matching: find.byTooltip('Valider')),
    );
    final cancel = tester.getRect(
      find.descendant(of: find.byType(AlertDialog), matching: find.byTooltip('Nouvelle main')),
    );

    expect(diceBottom, lessThanOrEqualTo(score.top), reason: 'les dés au-dessus du score');
    expect(score.bottom, lessThanOrEqualTo(selector.top), reason: 'le score au-dessus du sélecteur');
    expect(selector.bottom, lessThanOrEqualTo(validate.top),
        reason: 'le sélecteur de reprise au-dessus du bouton de validation');
    expect(selector.bottom, lessThanOrEqualTo(cancel.top), reason: '… et du bouton d\'annulation');

    // Le titre occupe toute la largeur de la popup : son cadre est centré
    // quel que soit l'alignement, c'est donc l'alignement du texte lui-même
    // qu'il faut vérifier.
    final title = tester.widget<Text>(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Reprendre ?')),
    );
    expect(title.textAlign, TextAlign.center, reason: 'le titre doit être centré');

    // La grille de score et la courbe se consultent depuis la popup, sous la
    // ligne du score et à part des deux icônes de décision (voir
    // « la popup de reprise offre la grille et la courbe » pour leur
    // disposition). Ce ne sont pas celles de l'AppBar, qui ont la même
    // infobulle à dessein : c'est la même destination.
    final grid = tester.getRect(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byTooltip('Grille des scores'),
    ));
    expect(score.bottom, lessThanOrEqualTo(grid.top), reason: 'la grille est sous la ligne du score');
    expect(grid.bottom, lessThanOrEqualTo(selector.top), reason: 'et au-dessus du sélecteur');
    // Sous le sélecteur : le radar des scores, une ligne par joueur, puis les boutons.
    final radar = tester.getRect(find.descendant(of: find.byType(AlertDialog), matching: find.byType(ScoreSheet)));
    expect(selector.bottom, lessThanOrEqualTo(radar.top), reason: 'le radar sous le sélecteur qu\'il suit');
    expect(radar.bottom, lessThanOrEqualTo(validate.top), reason: 'et au-dessus des boutons');
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.byIcon(Icons.grid_on)), findsOneWidget);

    // Le score est centré ; annuler (à gauche) et valider (à droite) se partagent la largeur
    // en deux moitiés égales, de part et d'autre du centre de la popup.
    expect((score.center.dx - dialogRect.center.dx).abs(), lessThan(1.0),
        reason: 'le score doit être centré dans la popup');
    expect(cancel.right, lessThanOrEqualTo(validate.left), reason: 'annuler à gauche, valider à droite');
    expect(validate.top, cancel.top, reason: 'sur une même ligne');
    expect((((validate.center.dx + cancel.center.dx) / 2) - dialogRect.center.dx).abs(), lessThan(1.0),
        reason: 'les deux boutons sont répartis de part et d\'autre du centre de la popup');
  });

  /// Une main héritée de 2 dés et 300 points, à reprendre ou à refuser.
  GameEngine inheritedHandEngine() => GameEngine.newGame(['A', 'B']).copyWith(
        players: [
          Player(name: 'A', totalScore: 2400, hasEntered: true),
          Player(name: 'B', totalScore: 3150, hasEntered: true),
        ],
        nextTurnDice: 2,
        inheritedScore: 300,
        inheritedKeptDice: const [
          KeptDie(value: 1, points: 100, isExtended: false, rollIndex: 0),
          KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
          KeptDie(value: 5, points: 50, isExtended: false, rollIndex: 1),
        ],
      );

  Future<ProviderContainer> pumpInheritedHandPopup(
    WidgetTester tester, {
    required bool rightHanded,
    bool twoButtons = true,
  }) async {
    final container = ProviderContainer(
      overrides: [currentSeatRightHandedProvider.overrideWithValue(rightHanded)],
    );
    addTearDown(container.dispose);
    container.read(settingsProvider.notifier).setInheritedHandTwoButtons(twoButtons);
    container.read(gameProvider.notifier).debugLoadState(
          inheritedHandEngine(),
          const GameSetup(playerNames: ['A', 'B']),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: GameScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Finder inDialog(Finder f) => find.descendant(of: find.byType(AlertDialog), matching: f);

  testWidgets('la popup de reprise offre la grille, la courbe et le bilan, sous le score, pour un droitier',
      (tester) async {
    await pumpInheritedHandPopup(tester, rightHanded: true);

    expect(find.descendant(of: find.byType(AlertDialog), matching: find.byType(AppBar)), findsNothing);
    final dialog = tester.getRect(find.byType(AlertDialog));
    final grid = tester.getRect(inDialog(find.byTooltip('Grille des scores')));
    final chart = tester.getRect(inDialog(find.byTooltip('Évolution des scores')));
    final stats = tester.getRect(inDialog(find.byTooltip('Statistiques de la partie')));
    final score = tester.getRect(inDialog(find.textContaining('2 dés')));

    expect(grid.top, chart.top, reason: 'côte à côte, sur une même ligne');
    expect(chart.top, stats.top);
    expect(score.bottom, lessThanOrEqualTo(grid.top), reason: 'sous la ligne annonçant le score');
    expect(grid.right, lessThanOrEqualTo(chart.left), reason: 'droitier : grille, courbe, bilan');
    expect(chart.right, lessThanOrEqualTo(stats.left));

    // Trois colonnes égales : la courbe au centre de la popup, les deux autres
    // à un tiers de rangée de part et d'autre.
    final row = tester.getRect(find
        .ancestor(of: inDialog(find.byTooltip('Grille des scores')), matching: find.byType(Row))
        .first);
    expect(row.center.dx, closeTo(dialog.center.dx, 1.0), reason: 'la rangée est centrée dans la popup');
    expect(chart.center.dx, closeTo(dialog.center.dx, 1.0));
    expect(chart.center.dx - grid.center.dx, closeTo(row.width / 3, 1.0), reason: 'trois tiers égaux');
    expect(stats.center.dx - chart.center.dx, closeTo(row.width / 3, 1.0));

    // Le titre ne porte plus d'icône.
    final title = tester.getRect(inDialog(find.text('Reprendre ?')));
    expect(grid.top, greaterThan(title.bottom));

    // Sous les icônes de consultation : le sélecteur, le radar, puis la validation.
    final selector = tester.getRect(find.byKey(const ValueKey('inherited-hand-resume')));
    final validate = tester.getRect(inDialog(find.byTooltip('Valider')));
    expect(chart.bottom, lessThanOrEqualTo(selector.top), reason: 'le sélecteur sous les icônes de consultation');
    final radar = tester.getRect(inDialog(find.byType(ScoreSheet)));
    expect(selector.bottom, lessThanOrEqualTo(radar.top), reason: 'le radar sous le sélecteur');
    expect(radar.bottom, lessThanOrEqualTo(validate.top), reason: 'la validation sous le radar');
  });

  testWidgets('pour un gaucher, les trois icônes de consultation passent dans l\'ordre inverse', (tester) async {
    await pumpInheritedHandPopup(tester, rightHanded: false);

    final grid = tester.getRect(inDialog(find.byTooltip('Grille des scores')));
    final chart = tester.getRect(inDialog(find.byTooltip('Évolution des scores')));
    final stats = tester.getRect(inDialog(find.byTooltip('Statistiques de la partie')));

    expect(stats.right, lessThanOrEqualTo(chart.left), reason: 'gaucher : bilan, courbe, grille');
    expect(chart.right, lessThanOrEqualTo(grid.left));
    expect(grid.top, chart.top);

    // Valider et annuler gardent leur place, quelle que soit la main.
    final validate = tester.getRect(inDialog(find.byTooltip('Valider')));
    final cancel = tester.getRect(inDialog(find.byTooltip('Nouvelle main')));
    expect(cancel.right, lessThanOrEqualTo(validate.left), reason: 'annuler à gauche, valider à droite');
    expect(((validate.center.dx + cancel.center.dx) / 2), closeTo(tester.getRect(find.byType(AlertDialog)).center.dx, 1.0));
  });

  group('popup de reprise : les deux boutons décident, le sélecteur informe', () {
    Finder button(String tooltip) => inDialog(find.byTooltip(tooltip));
    SwitchListTile selector(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byKey(const ValueKey('inherited-hand-resume')));

    testWidgets('valider reprend la main, même sélecteur éteint', (tester) async {
      final container = await pumpInheritedHandPopup(tester, rightHanded: true);
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.byKey(const ValueKey('inherited-hand-resume')));
      await tester.pump();
      expect(selector(tester).value, isFalse);
      expect(find.text('Nouvelle main'), findsOneWidget, reason: 'le sélecteur éteint dit « Nouvelle main »');

      await tester.tap(button('Valider'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(container.read(gameProvider)!.activeTurn!.diceToRoll, 2, reason: 'la main héritée est reprise');
      expect(container.read(gameProvider)!.activeTurn!.bankedScore, 300);
    });

    testWidgets('annuler refuse la reprise, même sélecteur activé : une main neuve de 5 dés', (tester) async {
      final container = await pumpInheritedHandPopup(tester, rightHanded: true);
      await tester.pump(const Duration(milliseconds: 400));

      expect(selector(tester).value, isTrue, reason: 'la reprise est montrée par défaut');
      await tester.tap(button('Nouvelle main'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(container.read(gameProvider)!.activeTurn!.diceToRoll, 5);
      expect(container.read(gameProvider)!.activeTurn!.bankedScore, 0, reason: 'la base héritée est abandonnée');
    });

    testWidgets('le sélecteur ne décide de rien : il change le libellé et le radar, la popup reste ouverte',
        (tester) async {
      final container = await pumpInheritedHandPopup(tester, rightHanded: true);
      await tester.pump(const Duration(milliseconds: 400));

      double potentialOf(WidgetTester tester) => tester.widget<ScoreSheet>(inDialog(find.byType(ScoreSheet))).potentialTotal!.toDouble();
      expect(find.text('Main reprise'), findsOneWidget);
      expect(potentialOf(tester), 2700, reason: '2400 + 300 hérités');

      await tester.tap(find.byKey(const ValueKey('inherited-hand-resume')));
      await tester.pump();
      expect(find.text('Nouvelle main'), findsOneWidget);
      expect(find.text('Main reprise'), findsNothing);
      expect(potentialOf(tester), 2400, reason: 'sans la reprise, le score seul');
      expect(find.byType(AlertDialog), findsOneWidget, reason: 'rien n\'est décidé');
      expect(container.read(gameProvider)!.activeTurn, isNull);

      await tester.tap(find.byKey(const ValueKey('inherited-hand-resume')));
      await tester.pump();
      expect(find.text('Main reprise'), findsOneWidget);
      expect(potentialOf(tester), 2700);
    });
  });

  group('popup de reprise par défaut : un seul bouton, le sélecteur décide', () {
    Finder validate() => inDialog(find.byTooltip('Valider'));
    SwitchListTile selector(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byKey(const ValueKey('inherited-hand-resume')));

    testWidgets('pas de bouton « Nouvelle main » ; valider reprend la main, sélecteur activé', (tester) async {
      final container = await pumpInheritedHandPopup(tester, rightHanded: true, twoButtons: false);
      await tester.pump(const Duration(milliseconds: 400));

      expect(inDialog(find.byTooltip('Nouvelle main')), findsNothing);
      expect(validate(), findsOneWidget);
      expect(selector(tester).value, isTrue);

      await tester.tap(validate());
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(container.read(gameProvider)!.activeTurn!.diceToRoll, 2);
      expect(container.read(gameProvider)!.activeTurn!.bankedScore, 300);
    });

    testWidgets('sélecteur éteint, valider repart sur une main neuve de 5 dés', (tester) async {
      final container = await pumpInheritedHandPopup(tester, rightHanded: true, twoButtons: false);
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.byKey(const ValueKey('inherited-hand-resume')));
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget, reason: 'le sélecteur seul ne ferme rien');

      await tester.tap(validate());
      await tester.pumpAndSettle();

      expect(container.read(gameProvider)!.activeTurn!.diceToRoll, 5);
      expect(container.read(gameProvider)!.activeTurn!.bankedScore, 0);
    });
  });

  testWidgets('la courbe de la popup s\'ouvre par-dessus, et on revient sur la popup', (tester) async {
    await pumpInheritedHandPopup(tester, rightHanded: true);

    await tester.tap(inDialog(find.byTooltip('Évolution des scores')));
    await tester.pumpAndSettle();
    expect(find.byType(ScoreChartScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ScoreChartScreen), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget, reason: 'le choix est toujours à faire');
  });

  testWidgets('le bouton retour ne referme pas la popup de main héritée', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Main héritée reprenable : le joueur doit choisir, et seule la popup
    // porte ce choix.
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 3,
      inheritedScore: 300,
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget,
        reason: 'sans ce choix, activeTurn reste null et plus rien n\'est jouable');
  });

  testWidgets('la grille de score s\'ouvre PAR-DESSUS la popup de main héritée, sans trancher le choix',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 3,
      inheritedScore: 300,
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // L'icône de la popup, pas celle de l'AppBar (même infobulle, à dessein :
    // c'est la même destination).
    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byTooltip('Grille des scores'),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(ScoreGridScreen), findsOneWidget);
    expect(container.read(gameProvider)!.activeTurn, isNull,
        reason: 'consulter la grille ne démarre surtout pas le tour');

    // Le PopScope(canPop: false) de la popup ne doit pas retenir la grille
    // empilée par-dessus : sinon le joueur y resterait coincé.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ScoreGridScreen), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget,
        reason: 'on revient sur la popup, le choix est toujours à faire');
    expect(container.read(gameProvider)!.activeTurn, isNull);
  });

  /// Main courante : brelan de 4 encaissé au 1er lancer, puis un 4 isolé qui
  /// vaut 100 au 2e. [extendedValues] reproduit ce qu'`applyKeep` aurait
  /// accumulé, l'as isolé compris.
  GameEngine extensionEngine({required Set<int> extendedValues}) {
    return GameEngine.newGame(['A', 'B']).copyWith(
      players: [
        Player(name: 'A', totalScore: 2400, hasEntered: true),
        Player(name: 'B', totalScore: 3150, hasEntered: true),
      ],
      currentPlayerIndex: 0,
      activeTurn: TurnState(
        diceToRoll: 1,
        bankedScore: 500,
        hasRolledThisTurn: true,
        extendedValues: extendedValues,
        keptDiceThisTurn: const [
          KeptDie(value: 4, points: 400, isExtended: false, rollIndex: 0),
          KeptDie(value: 4, points: 0, isExtended: false, rollIndex: 0),
          KeptDie(value: 4, points: 0, isExtended: false, rollIndex: 0),
          KeptDie(value: 4, points: 100, isExtended: true, rollIndex: 1),
        ],
      ),
    );
  }

  Future<void> pumpGame(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('la zone "Main courante" annonce le dé que l\'extension fait valoir 100',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).debugLoadState(
          extensionEngine(extendedValues: const {4, 1}),
          const GameSetup(playerNames: ['A', 'B']),
        );
    await pumpGame(tester, container);

    // La mention s'ajoute au libellé incrusté de la zone, à la suite du score
    // et du minimum : « Main courante 500 (<200)  ·  ⚃ = 100 ».
    expect(find.textContaining('= 100'), findsOneWidget);
    final glyph = tester.widget<DieGlyph>(find.byType(DieGlyph));
    expect(glyph.value, 4, reason: 'la valeur étendue est celle du brelan encaissé');
    expect(glyph.state, DieVisualState.extended, reason: 'le dé est dessiné, pas écrit en chiffre');

    // La mention est en or vif, pips noirs : le rouge se lisait mal sur le
    // feutre vert (le 6 surtout) et n'attirait pas l'œil.
    expect(glyph.accent, kExtensionLabelColor);
    expect(glyph.pipColor, pipColorFor(DieVisualState.kept), reason: 'pips sombres, lisibles à 13 px');
    Color? colorOf(InlineSpan root, String needle) {
      Color? found;
      root.visitChildren((span) {
        if (span is TextSpan && (span.text ?? '').contains(needle)) {
          found = span.style?.color;
          return false;
        }
        return true;
      });
      return found;
    }

    final label = tester.widget<Text>(find.textContaining('= 100'));
    expect(colorOf(label.textSpan!, '= 100'), kExtensionLabelColor);

    // Seule la mention change de couleur : les dés étendus de la main gardent
    // leur liseré et leurs pips rouges.
    expect(accentColorFor(DieVisualState.extended), Colors.red.shade600);
    expect(pipColorFor(DieVisualState.extended), Colors.red.shade700);
  });

  testWidgets('un as isolé gardé n\'ajoute aucune annonce d\'extension', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // `applyKeep` ajoute 1 à extendedValues dès qu'un as isolé est gardé (les
    // as isolés sont des groupes obligatoires), mais un as vaut déjà 100 :
    // l'annoncer n'apprendrait rien et ferait croire à un effet inexistant.
    container.read(gameProvider.notifier).debugLoadState(
          extensionEngine(extendedValues: const {1}),
          const GameSetup(playerNames: ['A', 'B']),
        );
    await pumpGame(tester, container);

    expect(find.textContaining('= 100'), findsNothing);
    expect(find.byType(DieGlyph), findsNothing);
  });

  testWidgets('sans extension en cours, la zone "Main courante" n\'annonce rien',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).debugLoadState(
          extensionEngine(extendedValues: const {}),
          const GameSetup(playerNames: ['A', 'B']),
        );
    await pumpGame(tester, container);

    expect(find.textContaining('= 100'), findsNothing);
    expect(find.byType(DieGlyph), findsNothing);
  });

  testWidgets('le brelan annonce son dé à 100 dès qu\'il rejoint la main, pas au lancer suivant',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Lancer EN ATTENTE de décision : le moteur n'a encore rien encaissé
    // (extendedValues vide), mais l'aperçu montre déjà le brelan de 4 dans la
    // main courante — l'annonce doit suivre les dés, pas le moteur.
    var engine = GameEngine.newGame(['A', 'B']).copyWith(
      players: [
        Player(name: 'A', totalScore: 2400, hasEntered: true),
        Player(name: 'B', totalScore: 3150, hasEntered: true),
      ],
      currentPlayerIndex: 0,
      activeTurn: TurnState(
        diceToRoll: 5,
        hasRolledThisTurn: true,
        // Un 5 déclinable accompagné d'un dé non marquant : le joueur a un
        // vrai choix, donc l'écran reste sur ce lancer au lieu d'enchaîner.
        pendingRoll: analyzeRoll([4, 4, 4, 5, 2]),
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );
    await pumpGame(tester, container);

    expect(container.read(gameProvider)!.activeTurn!.extendedValues, isEmpty,
        reason: 'la garde n\'est pas encore appliquée : le moteur ignore tout de l\'extension');
    expect(tester.widget<DieGlyph>(find.byType(DieGlyph)).value, 4,
        reason: 'le dé annoncé est celui du brelan qui vient de rejoindre la main');
    expect(find.textContaining('= 100'), findsOneWidget,
        reason: 'l\'annonce suit les dés affichés dans la main, pas applyKeep');
  });

  testWidgets('un brelan qui complète la main n\'annonce aucune extension', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Trois dés restants, tous les trois scorants : c'est une main pleine,
    // qui repart sur 5 dés neufs et efface la règle d'extension. L'annoncer
    // pendant l'aperçu la ferait apparaître pour disparaître aussitôt.
    var engine = GameEngine.newGame(['A', 'B']).copyWith(
      players: [
        Player(name: 'A', totalScore: 2400, hasEntered: true),
        Player(name: 'B', totalScore: 3150, hasEntered: true),
      ],
      currentPlayerIndex: 0,
      activeTurn: TurnState(
        diceToRoll: 3,
        bankedScore: 300,
        hasRolledThisTurn: true,
        pendingRoll: analyzeRoll([4, 4, 4]),
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );
    await pumpGame(tester, container);

    expect(find.textContaining('= 100'), findsNothing);
    expect(find.byType(DieGlyph), findsNothing);
  });

  testWidgets('un craque affiche l\'écran "Craqué !" puis passe la main avec un tiret', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      // Score déjà entamé : un craque à 0 ne marque plus jamais de tiret
      // (voir le test dédié plus bas), donc ce scénario générique a besoin
      // d'un score non nul pour exercer le marquage normal.
      players: [Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([2, 3, 4]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    // Le message ne doit pas gâcher le suspense : il n'apparaît pas tant que
    // l'animation de lancer des dés n'est pas terminée.
    expect(find.textContaining('Craqué'), findsNothing);

    // Ni tant que le plus lent des dés peut encore rouler : chaque dé tire sa
    // durée, jusqu'à DieWidget.maxRollDuration.
    await tester.pump(DieWidget.maxRollDuration - const Duration(milliseconds: 10));
    expect(find.textContaining('Craqué'), findsNothing, reason: 'un dé peut encore rouler');

    await tester.pumpAndSettle();
    await revealBust(tester);

    // Le message est désormais visible à deux endroits une fois révélé : le
    // journal de partie ET le bouton lui-même (voir CLAUDE.md, libellés
    // contextuels). Le journal annonce en plus la sanction encourue — ici un
    // petit trait, le score acquis restant intact.
    expect(find.textContaining('Craqué'), findsWidgets);

    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();
    // La main passe à B (écran de passation), puis le journal se relit.
    if (find.text('Prêt').evaluate().isNotEmpty) {
      await tester.tap(find.text('Prêt'));
      await tester.pumpAndSettle();
    }
    // Précédé des points perdus, comme dans la popup : 0 + 2 + 3 + 4.
    await expectInHistory(tester, '9 : Craqué ! => 700 petit trait', findsOneWidget);

    final after = container.read(gameProvider)!;
    expect(after.currentPlayerIndex, 1, reason: 'la main doit passer au joueur B');
    expect(after.players[0].hasTiret, isTrue, reason: 'le craque doit marquer un tiret sur A');
    expect(after.players[0].totalScore, 700, reason: 'le craque ne doit pas changer le score déjà acquis');
  });

  testWidgets('pendant le suspense d\'un craque, la ligne montre le bouton Lancer désactivé, sans indicateur d\'attente',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([2, 3, 4]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    // Le craque n'est pas encore révélé : rien ne doit l'annoncer.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final rollButton = rollDie;
    expect(rollButton, findsOneWidget);
    expect(dieOf(tester, rollButton).onPressed, isNull,
        reason: 'le bouton reste en place mais inerte pendant le suspense');

    await tester.pumpAndSettle();
  });

  testWidgets('le bouton Lancer reste inerte tant que les dés roulent, et ne se réactive qu\'à leur arrêt',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 300, hasRolledThisTurn: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
          // Un lancer qui marque (un as, un cinq) : ni craque ni choix de 5 qui change la forme.
          random: ScriptedRandom([1, 2, 3]),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final rollButton = rollDie;
    await tester.ensureVisible(rollButton);
    await tester.pump();
    await tester.tap(rollButton);
    await tester.pump();
    expect(container.read(gameProvider)!.activeTurn!.pendingRoll, isNotNull, reason: 'le lancer est parti');

    // Au-delà de la brève inertie qui suit une transition (300 ms), les dés roulent encore.
    await tester.pump(const Duration(milliseconds: 500));
    expect(dieOf(tester, rollButton).onPressed, isNull,
        reason: 'les dés roulent encore : on ne relance pas (125 ms après le dernier dé immobile, pas avant)');

    await tester.pump(DieWidget.maxRollDuration);
    await tester.pump(const Duration(milliseconds: 400));
    expect(dieOf(tester, rollButton).onPressed, isNotNull,
        reason: 'le résultat est effectif : le bouton redevient actif');
    await tester.pumpAndSettle();
  });

  testWidgets('les commandes restent inertes juste après une transition, puis redeviennent actives',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 300, hasRolledThisTurn: true),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final rollButton = rollDie;
    expect(dieOf(tester, rollButton).onPressed, isNotNull,
        reason: 'au repos, la commande répond');

    // Transition : le moteur change d'état sous le doigt du joueur.
    notifier.debugLoadState(
      engine.copyWith(activeTurn: const TurnState(diceToRoll: 2, bankedScore: 400, hasRolledThisTurn: true)),
      const GameSetup(playerNames: ['A', 'B']),
    );
    await tester.pump();
    expect(dieOf(tester, rollButton).onPressed, isNull,
        reason: 'un tap déjà parti ne doit pas être encaissé par la commande qui vient d\'apparaître');

    await tester.pump(_controlLockPump);
    expect(dieOf(tester, rollButton).onPressed, isNotNull,
        reason: 'la fenêtre passée, la commande répond de nouveau');

    await tester.pumpAndSettle();
  });

  testWidgets('un craque à 0 n\'affiche jamais de tiret (rien à sanctionner en dessous du plancher)',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([2, 3, 4]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();

    final after = container.read(gameProvider)!;
    expect(after.players[0].hasTiret, isFalse, reason: 'un craque à 0 ne marque jamais de tiret');
    expect(after.players[0].totalScore, 0);
  });

  testWidgets(
      'un craque par dépassement de 10000 (sans lancer en attente) ne plante pas et sanctionne le joueur',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A a 9900 points ; la décision de garde qui vient d'être appliquée
    // ajoute 200 points, détectés en trop par GameEngine.applyKeep : le tour
    // est marqué craqué SANS lancer en attente (contrairement à un craque
    // classique où aucun dé ne marque, qui garde le lancer pour l'afficher).
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9900, hasEntered: true), Player(name: 'B')],
      activeTurn: const TurnState(
        diceToRoll: 3,
        bankedScore: 200,
        busted: true,
        hasRolledThisTurn: true,
        keptDiceThisTurn: [
          KeptDie(value: 1, points: 100, isExtended: false),
          KeptDie(value: 1, points: 100, isExtended: false),
        ],
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    // Pas de lancer à animer pour ce type de craque : révélation immédiate.
    await tester.pump();

    expect(tester.takeException(), isNull, reason: 'ne doit pas planter faute de lancer en attente');
    expect(find.textContaining('Craqué'), findsWidgets);

    // La popup vient de surgir : ses commandes restent inertes le temps de la
    // fenêtre anti-clic involontaire (voir _controlLockAfterTransition), comme
    // pour un vrai joueur.
    await tester.pump(_controlLockPump);
    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();

    final after = container.read(gameProvider)!;
    expect(after.currentPlayerIndex, 1, reason: 'la main doit passer au joueur B');
    expect(after.players[0].hasTiret, isTrue, reason: 'le craque doit marquer un tiret sur A');
    expect(after.players[0].totalScore, 9900, reason: 'le craque ne doit pas changer le score déjà acquis');
    expect(after.nextTurnDice, 5, reason: 'un craque ne transmet jamais de main héritée au joueur suivant');
    expect(after.inheritedScore, 0);
  });

  testWidgets('popup de main héritée sans issue : l\'icône de reprise reste visible mais inerte', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(settingsProvider.notifier).setInheritedHandTwoButtons(true);

    // Une partie en cours ne s'arrête plus jamais sur ce choix (voir le test
    // "une main héritée sans issue ne pose aucune question") : la popup n'a
    // plus qu'un chemin, la reprise d'une sauvegarde enregistrée avant ce
    // comportement, qui rejoue jusqu'à un activeTurn null. Le garde-fou doit
    // donc y tenir aussi.
    //
    // A a 9700 points, le tour précédent laisse un score hérité de 700 :
    // 9700 + 700 = 10400 > 10000, reprendre cette main ne pourrait plus
    // jamais aboutir à un banquage réussi.
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9700, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 3,
      inheritedScore: 700,
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Popup dédiée (voir _showInheritedHandDialog) : le sélecteur de reprise
    // reste à sa place, mais éteint et grisé ; valider est inerte, annuler repart à 5 dés neufs.
    final selector = tester.widget<SwitchListTile>(find.byKey(const ValueKey('inherited-hand-resume')));
    expect(selector.value, isFalse, reason: 'reprendre cette main garantirait un dépassement de 10000');
    expect(selector.onChanged, isNull, reason: 'et le sélecteur ne peut plus être activé');
    final validate = tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip('Valider'), matching: find.byType(IconButton)),
    );
    expect(validate.onPressed, isNull, reason: 'reprendre cette main est impossible : valider est inerte');
    final cancel = tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip('Nouvelle main'), matching: find.byType(IconButton)),
    );
    expect(cancel.onPressed, isNotNull, reason: 'repartir à 5 dés neufs reste possible');
    expect(find.textContaining('impossible de banquer'), findsOneWidget);
  });

  testWidgets('une main héritée sans issue ne pose aucune question : le tour suivant démarre à 5 dés neufs',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A (déjà entré) garde une paire d'as et s'arrête : il banque 200 et
    // laisse 3 dés. B est à 9800, donc 9800 + 200 = 10000 pile — reprendre
    // cette main ne pourrait que craquer, et repartir à 5 dés neufs est sa
    // seule suite jouable. Il n'y a donc rien à lui demander.
    final engine = GameEngine(
      players: [
        Player(name: 'A', totalScore: 1500, hasEntered: true),
        Player(name: 'B', totalScore: 9800, hasEntered: true),
      ],
      currentPlayerIndex: 0,
      nextTurnDice: 3,
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 200, hasRolledThisTurn: true),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final attempt = notifier.bank();
    expect(attempt.success, isTrue);
    await tester.pumpAndSettle();

    final after = container.read(gameProvider)!;
    expect(after.currentPlayer.name, 'B');
    expect(after.activeTurn, isNotNull, reason: 'le tour de B doit avoir démarré tout seul');
    expect(after.activeTurn!.diceToRoll, 5, reason: 'une main neuve, pas les 3 dés hérités');
    expect(after.activeTurn!.bankedScore, 0, reason: 'la base héritée de 200 est abandonnée');

    expect(find.text('Reprendre ?'), findsNothing,
        reason: 'aucune popup : il n\'y a pas de choix à faire');
    expect(find.byKey(const ValueKey('inherited-hand-resume')), findsNothing);
  });

  testWidgets('un second craque barre le score : le tiret disparaît et le score retombe', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A porte déjà un tiret (posé quand son score était 700) et a depuis
    // validé un tour de 300 points ; il craque une seconde fois.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [
        Player(name: 'A', totalScore: 1000, previousScore: 700, hasEntered: true, hasTiret: true),
        Player(name: 'B'),
      ],
      currentPlayerIndex: 0,
      activeTurn: TurnState(
        diceToRoll: 4,
        pendingRoll: analyzeRoll([2, 3, 4, 6]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    // Avant le second craque : le score affiché est 1000, avec le tiret visible.
    expect(find.text('1000'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);
    expect(find.textContaining('Craqué'), findsWidgets);

    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();
    if (find.text('Prêt').evaluate().isNotEmpty) {
      await tester.tap(find.text('Prêt'));
      await tester.pumpAndSettle();
    }
    // Le journal annonce la sanction : la ligne 1000 est barrée (affichée
    // biffée) et le score retombe à 700.
    await expectInHistory(tester, 'retour à 700', findsOneWidget);

    final after = container.read(gameProvider)!;
    expect(after.players[0].totalScore, 700, reason: 'retombe au dernier score non barré');
    expect(after.players[0].hasTiret, isFalse, reason: 'le tiret est consommé par le barrage');
    expect(after.currentPlayerIndex, 1);
  });

  testWidgets('un barrage qui replie sur une ligne déjà tiretée réaffiche le point d\'exclamation',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A : 1600 tiretée, puis 1800 tiretée à son tour. Le craque qui suit
    // barre 1800 et le replie sur 1600 -- qui porte toujours son tiret dans
    // la grille : la feuille de score de l'écran de jeu doit le dire aussi
    // (bug remonté : l'avertissement disparaissait à ce moment-là).
    var player = Player(name: 'A').applySuccessfulTurn(1600);
    player = player.applyBust(); // tiret sur 1600
    player = player.applySuccessfulTurn(200); // 1600 -> 1800
    player = player.applyBust(); // tiret sur 1800
    expect(player.hasTiret, isTrue);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [player, Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([2, 3, 4]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);
    expect(find.byIcon(Icons.priority_high), findsOneWidget, reason: '1800 porte un tiret');

    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();

    // La main passe à B : on repasse par l'écran de transition avant de
    // retrouver la feuille de score.
    expect(find.byType(PassDeviceScreen), findsOneWidget);
    await tester.tap(find.text('Prêt'));
    await tester.pumpAndSettle();

    final after = container.read(gameProvider)!;
    expect(after.players[0].totalScore, 1600, reason: '1800 est barré, repli sur 1600');
    expect(after.players[0].currentEntry.hasTiret, isTrue, reason: '1600 avait déjà son tiret');
    expect(
      find.byIcon(Icons.priority_high),
      findsOneWidget,
      reason: 'la feuille de score doit montrer le tiret que la grille affiche déjà sur 1600',
    );
  });

  testWidgets('une collision de score barre l\'autre joueur, visible sur la feuille de score', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A est à 2000 (avec un tiret actif). B va banquer un tour qui l'amène
    // aussi à 2000 : la collision doit barrer A (retour à 1800) et effacer
    // son tiret, même si ce n'est pas lui qui vient de jouer.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [
        Player(name: 'A', totalScore: 2000, previousScore: 1800, hasEntered: true, hasTiret: true),
        Player(name: 'B', totalScore: 1500, hasEntered: true),
      ],
      currentPlayerIndex: 1,
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 500, hasRolledThisTurn: true), // B : 1500 -> 2000
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
          // La main neuve de A se lance seule (il ne peut pas encore s'arrêter) :
          // avec de vrais dés elle craquait une fois sur douze, et la popup de
          // craque cachait alors la barre de l'historique.
          random: ScriptedRandom([1, 2, 3, 4, 6]),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Avant le banquage de B : A affiche 2000 (en rouge : l'arrêt de B le barrerait)
    // avec son tiret ; B affiche son total potentiel 2000, puis 1500 en petit.
    // La main de B le porterait à 2000, le score de A : son total potentiel
    // s'affiche en vert dans le liseré de la main.
    // (3 : le score de A, son score barrable dans l'écart nul, le total de B.)
    expect(find.text('2000'), findsNWidgets(3));
    expect(find.textContaining('→ 2000', findRichText: true), findsOneWidget);
    expect(find.text('1500'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);

    await tester.tap(stopDie);
    await tester.pumpAndSettle();

    // La main passe à A (pass-and-play) : écran de transition affiché.
    expect(find.byType(PassDeviceScreen), findsOneWidget);
    await tester.tap(find.text('Prêt'));
    await tester.pumpAndSettle();
    // A hérite de dés : la popup de reprise (qui a son propre radar) est refermée avant de lire la feuille.
    if (find.byKey(const ValueKey('inherited-hand-resume')).evaluate().isNotEmpty) await dismissInheritedHand(tester);

    // De retour sur la feuille de score : B est à 2000, A est retombé à
    // 1800 (barré par la collision) et n'a plus son tiret.
    expect(find.text('2000'), findsOneWidget); // B
    expect(find.text('1800'), findsOneWidget); // A, barré

    expect(find.byIcon(Icons.priority_high), findsNothing);

    // Le journal de partie mentionne le score barré de A par collision. A
    // hérite des 3 dés de B : sa popup de reprise de main est ouverte, on
    // repart d'une main neuve pour pouvoir dérouler l'historique (après le
    // bref verrou des commandes qui suit chaque transition).
    await dismissInheritedHand(tester);
    await openHistory(tester);
    expect(inHistory(find.textContaining('Score barré')), findsOneWidget,
        reason: 'la collision de score doit apparaître dans le journal de partie');

    // ... précédée par l'annonce de la prise de mise de B elle-même (score
    // encaissé + nouveau total).
    expect(inHistory(find.textContaining('500 pts sont pris => 2000 pts')), findsOneWidget,
        reason: 'la prise de mise de B doit annoncer le score encaissé et son nouveau total');

    final after = container.read(gameProvider)!;
    expect(after.players[1].totalScore, 2000);
    expect(after.players[0].totalScore, 1800, reason: 'A retombe à son score précédent : collision à 2000');
    expect(after.players[0].hasTiret, isFalse);
  });

  testWidgets(
      'la quinte d\'as gagne la partie sur-le-champ et l\'annonce correctement dans le journal',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Alice à 0 : son lancer (5 as) applique la garde ET banque dans la
    // MÊME transition (exception de la quinte d'as, voir GameEngine.
    // applyKeep) -- contrairement au cas normal où ce sont deux actions
    // séparées. Régression ciblée : le journal doit annoncer les 10000 pts
    // effectivement gagnés, pas 0 (voir le commentaire sur
    // _logEntriesForStep).
    var engine = GameEngine.newGame(['Alice', 'Bob']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'Alice'), Player(name: 'Bob', totalScore: 3000, hasEntered: true)],
      currentPlayerIndex: 0,
      activeTurn: TurnState(
        diceToRoll: 5,
        pendingRoll: analyzeRoll(const [1, 1, 1, 1, 1]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['Alice', 'Bob']),
          // Le tour de Bob démarre seul sur 5 dés neufs, et son premier lancer part
          // seul aussi (s'arrêter est impossible) : au hasard, il craque une fois sur
          // treize et la popup couvre l'historique. Ici il ne craque pas, et laisse
          // un vrai choix (combien de 5 garder) : le tour s'arrête là.
          random: ScriptedRandom([5, 5, 2, 3, 4]),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(rollDie);
    await tester.pump();
    await tester.tap(rollDie);
    await tester.pumpAndSettle();

    expect(find.textContaining('Craqué'), findsNothing, reason: 'la quinte d\'as ne craque jamais');

    // La main est banquée : elle passe directement à Bob (pas de popup de
    // craque à acquitter), donc l'écran de passation s'intercale avant de
    // pouvoir relire le journal.
    expect(find.byType(PassDeviceScreen), findsOneWidget);
    await tester.tap(find.text('Prêt'));
    await tester.pumpAndSettle();

    await expectInHistory(tester, '10000 pts sont pris => 10000 pts', findsOneWidget);

    final after = container.read(gameProvider)!;
    expect(after.players[0].totalScore, 10000);
    expect(after.triggeringWinnerIndex, 0);
    expect(after.remainingFinalTurns, 1);
  });

  testWidgets('prendre la mise annonce le score encaissé et le nouveau total dans le journal', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A part de 0 : le score encaissé et le nouveau total se confondent ici,
    // le cas où ils diffèrent étant couvert par le test de collision
    // ci-dessus (500 encaissés sur 1500 déjà acquis).
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 0), Player(name: 'B', totalScore: 0)],
      currentPlayerIndex: 0,
      activeTurn: const TurnState(diceToRoll: 1, bankedScore: 500, hasRolledThisTurn: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
          // Le lancer de B, une fois la main refusée, ne craque pas : sans cela,
          // 5 dés au hasard craquent une fois sur treize et la popup couvre l'historique.
          random: ScriptedRandom([1, 2, 3, 4, 6]),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(stopDie);
    await tester.pumpAndSettle();

    expect(find.byType(PassDeviceScreen), findsOneWidget);
    await tester.tap(find.text('Prêt'));
    await tester.pumpAndSettle();

    // B hérite du dé restant : sa fenêtre de reprise de main est ouverte
    // (touchée après le bref verrou des commandes qui suit chaque transition).
    await dismissInheritedHand(tester);
    await expectInHistory(tester, '500 pts sont pris => 500 pts', findsOneWidget);
  });

  testWidgets('reprendre la main héritée l\'annonce dans le journal', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A hérite des 2 dés et des 400 points laissés par le tour précédent.
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 2, inheritedScore: 400);
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await dismissInheritedHand(tester, resume: true);

    await expectInHistory(tester, '400 pts sont repris', findsOneWidget);
  });

  testWidgets('un tour final qui craque (sans égaler 10000) affiche l\'écran de victoire de l\'ancien détenteur',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A a déjà déclenché le tour final en atteignant 10000 ; c'est au tour
    // de B de jouer son unique tour final. S'arrêter sous la cible est
    // désormais interdit pendant le tour final (voir BankFailureReason.
    // mustContinueFinalRound) : B n'a d'autre choix que de relancer, et
    // craque faute de dé marquant.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [
        Player(name: 'A', totalScore: 10000, hasEntered: true),
        Player(name: 'B', totalScore: 3000, hasEntered: true),
      ],
      currentPlayerIndex: 1,
      triggeringWinnerIndex: 0,
      remainingFinalTurns: 1,
      activeTurn: TurnState(
        diceToRoll: 3,
        bankedScore: 200,
        pendingRoll: analyzeRoll([2, 3, 4]), // aucun dé marquant
        busted: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Tour final'), findsOneWidget);

    await revealBust(tester);
    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();

    expect(find.byType(GameOverScreen), findsOneWidget);
    expect(find.textContaining('A gagne'), findsOneWidget);

    final after = container.read(gameProvider)!;
    expect(after.gameOver, isTrue);
    expect(after.winnerIndex, 0, reason: 'A doit gagner malgré le tour final joué par B');
  });

  testWidgets('pendant le tour final, Stop n\'est pas affiché sous la cible, '
      'avec le message dédié', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Comme le test ci-dessus, mais le lancer de B marque (il reste assez de
    // dés pour une décision) : la ligne de contrôle doit refuser Stop,
    // jamais l'activer sur un score sous 10000 en tour final.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [
        Player(name: 'A', totalScore: 10000, hasEntered: true),
        Player(name: 'B', totalScore: 3000, hasEntered: true),
      ],
      currentPlayerIndex: 1,
      triggeringWinnerIndex: 0,
      remainingFinalTurns: 1,
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 200, hasRolledThisTurn: true), // B : 3000 -> 3200
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    expect(_stopEnabled(tester), isFalse, reason: 's\'arrêter sous la cible est interdit en tour final');
    expect(
      find.textContaining('Impossible de s\'arrêter : le tour final exige d\'atteindre 10000 pile.'),
      findsOneWidget,
    );

    // Le moteur n'a pas bougé : aucun banquage silencieux.
    final after = container.read(gameProvider)!;
    expect(after.players[1].totalScore, 3000);
    expect(after.activeTurn!.bankedScore, 200);
  });

  testWidgets(
      'un lancer qui permet d\'atteindre exactement 10000 banque automatiquement, '
      'sans aucun tap, même pour un humain hors mode auto', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A, à 9900, reçoit un lancer de deux 5 (+ un junk) : garder les deux
    // atteint pile 10000 (voir winningDeclineFivesCount) — un vrai choix
    // existerait sinon (garder 1 -> 9950), mais cette cible-là est automatique.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9900, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(diceToRoll: 3, pendingRoll: analyzeRoll([5, 5, 3]), hasRolledThisTurn: true),
    );
    // Pas de autoPlayers : A est un humain ordinaire, jamais en mode auto.
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Aucun tap : seul le temps qui passe (délai d'auto-avancement).
    await tester.pumpAndSettle(const Duration(seconds: 3));

    final after = container.read(gameProvider)!;
    expect(after.players[0].totalScore, 10000);
    expect(after.currentPlayerIndex, 1, reason: 'le tour de A doit être banqué et passé à B');
  });

  testWidgets('AutoRoll de la fiche : le lancer part seul, et le réglage se change en pleine partie', (tester) async {
    final store = FakePlayerStore();
    final profile = PlayerProfile.create(name: 'A');
    await store.write(profile);
    final container = ProviderContainer(overrides: [playerStoreProvider.overrideWithValue(store)]);
    addTearDown(container.dispose);
    // La config ne dit pas « auto » : seule la fiche de A le dit, ou pas.
    container.read(gameProvider.notifier).debugLoadState(
          GameEngine.newGame(['A', 'B']).startTurn(),
          GameSetup(playerNames: const ['A', 'B'], playerIds: {0: profile.id}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(container.read(gameProvider)!.activeTurn!.hasRolledThisTurn, isFalse, reason: 'sans AutoRoll, rien ne part seul');

    // En pleine partie, A active AutoRoll (depuis les réglages) : le lancer part.
    await store.write(profile.copyWith(autoRoll: true));
    container.invalidate(playersProvider);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(container.read(gameProvider)!.activeTurn!.hasRolledThisTurn, isTrue, reason: 'AutoRoll activé en cours de partie');
  });

  testWidgets('le choix de main héritée ouvre une popup dédiée qui relance directement', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(settingsProvider.notifier).setInheritedHandTwoButtons(true);

    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 3); // A hérite de 3 dés d'un tour précédent
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B'], autoPlayers: {0}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Popup dédiée (voir _showInheritedHandDialog), pas d'écran séparé : « Valider » reprend
    // la main héritée, « Nouvelle main » (annuler) repart à 5 dés neufs à la place.
    expect(find.byKey(const ValueKey('inherited-hand-resume')), findsOneWidget);
    expect(find.text('Main reprise'), findsOneWidget, reason: 'la reprise est montrée par défaut, et le sélecteur le dit en toutes lettres');
    expect(find.text('Garder la main'), findsNothing);
    expect(find.byTooltip('Valider'), findsOneWidget);
    expect(find.byTooltip('Nouvelle main'), findsOneWidget);
    expect(container.read(gameProvider)!.activeTurn, isNull, reason: 'rien n\'est encore décidé');

    await dismissInheritedHand(tester, resume: true);

    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.diceToRoll, 3);
    // Valider ne fait que fermer la popup : les dés ne partent seuls qu'en mode AutoRoll
    // (ici le joueur 0 l'est, après le délai d'auto-avancement).
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(container.read(gameProvider)!.activeTurn!.hasRolledThisTurn, isTrue, reason: 'en AutoRoll, les dés partent seuls');
  });

  testWidgets('refuser la main héritée lance directement une main neuve de 5 dés, sans étape intermédiaire', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 3); // A hérite de 3 dés d'un tour précédent
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B'], autoPlayers: {0}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await dismissInheritedHand(tester, resume: false);

    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.diceToRoll, 5);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(container.read(gameProvider)!.activeTurn!.hasRolledThisTurn, isTrue, reason: 'en AutoRoll, les dés partent seuls');
  });

  testWidgets(
      'sans le mode auto, la main héritée n\'est reprise que sur clic manuel et les dés ne partent pas seuls, même après un long délai',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 3);
    // Pas de autoPlayers : le mode auto est désactivé par défaut.
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Un délai bien plus long que l'auto-validation habituelle ne doit rien
    // déclencher tout seul.
    await tester.pump(const Duration(seconds: 30));
    expect(container.read(gameProvider)!.activeTurn, isNull,
        reason: 'sans mode auto, rien ne doit se déclencher sans clic, quel que soit le délai écoulé');

    await dismissInheritedHand(tester, resume: true);
    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.diceToRoll, 3);
    expect(after.activeTurn!.hasRolledThisTurn, isFalse, reason: 'valider ne fait que reprendre la main : le lancer reste au joueur');
    await tester.pump(const Duration(seconds: 30));
    expect(container.read(gameProvider)!.activeTurn!.hasRolledThisTurn, isFalse, reason: 'et rien ne part seul sans AutoRoll');
  });

  testWidgets(
      'continuer une main héritée dont le score dépasse déjà le minimum '
      'lance quand même directement (impossible de s\'arrêter avant d\'avoir relancé)', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A hérite de 3 dés ET d'un score de 500 déjà validé par le joueur
    // précédent : ce score seul dépasserait le minimum requis, mais aucun
    // lancer n'a encore eu lieu ce tour-ci pour A.
    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 3, inheritedScore: 500);
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    expect(stopDie, findsNothing, reason: 'pas encore de tour actif tant que la main n\'est pas reprise');

    await dismissInheritedHand(tester, resume: true);

    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.bankedScore, 500);
    expect(after.activeTurn!.pendingRoll, isNull, reason: 'valider ne lance pas : le joueur lance lui-même');
    expect(after.activeTurn!.hasRolledThisTurn, isFalse,
        reason: 'le score hérité seul ne suffit pas à s\'arrêter : il faut lancer avant');
  });

  testWidgets('après un lancer avec un choix de 5 à garder, "S\'arrêter" banque directement', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // B a déjà 100 pts banqués ce tour ; le lancer en attente propose deux 5
    // déclinables. Garder les deux amène à 200, le minimum requis (entré).
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A'), Player(name: 'B', hasEntered: true)],
      currentPlayerIndex: 1,
      activeTurn: TurnState(
        diceToRoll: 5,
        bankedScore: 100,
        pendingRoll: analyzeRoll([5, 5, 2, 3, 4]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Aucun écran intermédiaire "Valider" : le choix de garde propose
    // directement de continuer ou de s'arrêter.
    expect(find.text('Valider'), findsNothing);
    expect(rollDie, findsOneWidget);
    expect(stopDie, findsOneWidget);
    expect(find.descendant(of: stopDie, matching: find.text('Encaisser')), findsOneWidget);
    expect(find.descendant(of: exchangeDie, matching: find.text('Échanger')), findsOneWidget);
    // Le lecteur d'écran les nomme par ce libellé affiché, pas par leur infobulle.
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('Encaisser'), findsOneWidget);
    expect(find.bySemanticsLabel('Échanger'), findsOneWidget);
    semantics.dispose();

    await tester.ensureVisible(stopDie);
    await tester.tap(stopDie);
    await tester.pumpAndSettle();

    expect(find.byType(PassDeviceScreen), findsOneWidget, reason: 'B a banqué, la main passe à A');
    final after = container.read(gameProvider)!;
    expect(after.players[1].totalScore, 200);
  });

  testWidgets('main pleine pile sur 10000 : pas de Stop trompeur, et lancer mène au craque sans planter',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A est à 9000 et son lancer complète la main avec un brelan d'as
    // (1000) : pile 10000, mais main pleine -- impossible de s'arrêter, et
    // tout relancer dépasserait.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9000, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([1, 1, 1]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Stop est là mais inerte : ce banquage n'est pas une victoire
    // disponible, une main pleine ne peut pas être banquée.
    expect(_stopEnabled(tester), isFalse,
        reason: 'une main pleine ne peut pas être banquée, même pile sur 10000');

    await tester.ensureVisible(rollDie);
    await tester.pump();
    await tester.tap(rollDie);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull, reason: 'relancer un tour déjà craqué ne doit pas lever');
    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.busted, isTrue);
    expect(after.activeTurn!.bustReason, BustReason.fullHandAtTarget);
    expect(find.textContaining('Main pleine à 10000'), findsWidgets,
        reason: 'la raison du craque est expliquée au joueur');
  });

  testWidgets('une main pleine qui tombe pile sur 10000 affiche directement la popup de craque', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Ce que GameEngine.roll produit désormais : A est à 9000 et son lancer
    // complète la main avec un brelan d'as (1000), pile 10000 — le craque est
    // déjà prononcé, sans attendre que le joueur touche « Main pleine ! ».
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9000, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([1, 1, 1]),
        hasRolledThisTurn: true,
        busted: true,
        bustReason: BustReason.fullHandAtTarget,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    await revealBust(tester);

    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Craqué !')),
      findsOneWidget,
      reason: 'la popup de craque, pas une main pleine à relancer',
    );
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.textContaining('Main pleine à 10000')),
        findsOneWidget, reason: 'la raison est expliquée');
  });

  testWidgets('le journal résume chaque lancer : dés gardés, gain, dés restants et total de la main', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      activeTurn: TurnState(
        diceToRoll: 5,
        bankedScore: 300,
        pendingRoll: analyzeRoll([1, 3, 6, 3, 3]),
        hasRolledThisTurn: true,
      ),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // La décision de garde appliquée sur ce lancer est ce qui produit
    // l'entrée : l'as (100) et le brelan de 3 (300) sont obligatoires, il
    // reste 1 dé, et la main passe de 300 à 700.
    notifier.debugLoadState(engine.applyKeep(), const GameSetup(playerNames: ['A', 'B']));
    await tester.pumpAndSettle();

    await openHistory(tester);
    expect(inHistory(find.textContaining("1 as et brelan de 3 : 400, 1 dé => 700 pts")), findsOneWidget);
    expect(inHistory(find.textContaining('à lancer')), findsNothing, reason: 'plus d\'entrée séparée pour les dés à relancer');
    await closeHistory(tester);
  });

  testWidgets('sans décision à prendre, le résumé du lancer est journalisé dès les dés immobilisés',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A n'est pas entré (minimum 500) : ce lancer ne marque que l'as (100),
    // aucun 5 à décliner, et s'arrêter reste illégal. Relancer est donc le
    // seul geste possible -- rien à attendre pour l'annoncer.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    // L'historique reste déroulé : il suit le journal en direct.
    await openHistory(tester);

    // Le lancer arrive écran monté : les dés roulent, rien n'est encore dit.
    engine = engine.copyWith(
      activeTurn: TurnState(
        diceToRoll: 5,
        pendingRoll: analyzeRoll([1, 2, 3, 4, 6]),
        hasRolledThisTurn: true,
      ),
    );
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));
    await tester.pump();
    expect(inHistory(find.textContaining('1 as : 100')), findsNothing, reason: 'les dés roulent encore');

    // Dés immobilisés : le résumé est là, sans qu'aucune action n'ait été
    // faite (le tour n'a pas bougé côté moteur).
    await tester.pump(DieWidget.maxRollDuration);
    expect(inHistory(find.textContaining('1 as : 100, 4 dés => 100 pts')), findsOneWidget);
    expect(container.read(gameProvider)!.activeTurn!.pendingRoll, isNotNull,
        reason: 'le résumé est affiché avant l\'action, pas après');

    // ... et la décision de garde, quand elle finit par être appliquée, ne le
    // journalise pas une seconde fois.
    notifier.applyKeep(declineFivesCount: 0);
    await tester.pumpAndSettle();
    expect(inHistory(find.textContaining('1 as : 100, 4 dés => 100 pts')), findsOneWidget);
  });

  testWidgets('avec une décision à prendre, le résumé du lancer attend l\'action du joueur',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // B est entré et a 100 pts en main : les deux 5 de ce lancer sont
    // déclinables, et s'arrêter deviendrait légal en les gardant -- il y a
    // donc bien un choix à faire, et rien à annoncer tant qu'il n'est pas
    // tranché.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A'), Player(name: 'B', hasEntered: true)],
      currentPlayerIndex: 1,
      activeTurn: const TurnState(diceToRoll: 5, bankedScore: 100, hasRolledThisTurn: true),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    notifier.debugLoadState(
      engine.copyWith(
        activeTurn: TurnState(
          diceToRoll: 5,
          bankedScore: 100,
          pendingRoll: analyzeRoll([5, 5, 2, 3, 4]),
          hasRolledThisTurn: true,
        ),
      ),
      const GameSetup(playerNames: ['A', 'B']),
    );
    await tester.pump();
    await tester.pump(DieWidget.maxRollDuration);

    await expectInHistory(tester, '2 cinq : 100', findsNothing,
        reason: 'le joueur peut encore choisir combien de 5 garder, ou s\'arrêter');

    // L'action tranche le choix : le résumé arrive à ce moment-là.
    await tester.ensureVisible(rollDie);
    await tester.pump();
    await tester.tap(rollDie);
    await tester.pump();
    await expectInHistory(tester, '2 cinq : 100, 3 dés => 200 pts', findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('le journal annonce "main pleine" à la place des dés restants quand tous les dés scorent',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      activeTurn: TurnState(
        diceToRoll: 3,
        pendingRoll: analyzeRoll([1, 1, 1]), // brelan d'as : les 3 dés scorent
        hasRolledThisTurn: true,
      ),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    notifier.debugLoadState(engine.applyKeep(), const GameSetup(playerNames: ['A', 'B']));
    await tester.pumpAndSettle();

    await expectInHistory(tester, "brelan d'as : 1000, main pleine => 1000 pts", findsOneWidget);
    // "Main pleine !" reste le libellé du bouton Lancer, mais n'a plus
    // d'entrée de journal à lui tout seul : le résumé du lancer le dit déjà.
    expect(dieWithCaption('Main pleine !'), findsOneWidget);
    // Le liseré de la main porte le total qu'aurait le joueur en la gardant.
    expect(find.textContaining('→ 1000', findRichText: true), findsOneWidget);
  });

  testWidgets('main pleine en attente : le liseré de la main montre le total potentiel, une fois les dés immobilisés',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 2300, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(diceToRoll: 3, bankedScore: 150, hasRolledThisTurn: true),
    );
    final notifier = container.read(gameProvider.notifier);
    notifier.debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Un brelan de 3 sur les 3 derniers dés : main pleine, la garde n'est pas
    // encore appliquée — le total potentiel est 2300 + 150 + 300.
    notifier.debugLoadState(
      engine.copyWith(activeTurn: engine.activeTurn!.copyWith(pendingRoll: analyzeRoll([3, 3, 3]))),
      const GameSetup(playerNames: ['A', 'B']),
    );
    await tester.pump();
    // Les dés roulent encore : la main en reste à 150, sous le minimum de 200.
    expect(find.textContaining('(<200)', findRichText: true), findsOneWidget, reason: 'les dés roulent encore');
    // L'immobilisation des dés est une minuterie : `pumpAndSettle` seul ne
    // l'attendrait pas.
    await tester.pump(DieWidget.maxRollDuration + const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(dieWithCaption('Main pleine !'), findsOneWidget, reason: 'le bouton reste simple');
    // Les dés sont immobilisés mais pas encore posés dans la main : pas de spoil.
    expect(find.textContaining('→ 2750', findRichText: true), findsNothing, reason: 'dés pas encore dans la main');
    // Puis ils migrent dans la main (délai + fondu) : le total potentiel apparaît.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('→ 2750', findRichText: true), findsOneWidget);
  });

  testWidgets('le bouton Stop reste caché tant que les dés du lancer n\'ont pas fini de rouler', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // B est entré et a déjà de quoi s'arrêter : Stop est donc légal AVANT et
    // APRÈS le lancer qui suit — seule l'animation en cours doit le cacher,
    // et non un changement de légalité.
    final players = [Player(name: 'A'), Player(name: 'B', hasEntered: true)];
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: players,
      currentPlayerIndex: 1,
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 200, hasRolledThisTurn: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();
    expect(_stopEnabled(tester), isTrue, reason: 'au repos, s\'arrêter est déjà légal');

    // Le lancer arrive alors que l'écran est monté : les dés se mettent à
    // rouler (contrairement à un lancer déjà présent au montage, cf.
    // _rollSettled), et leur résultat ne doit pas être trahi par Stop.
    container.read(gameProvider.notifier).debugLoadState(
          engine.copyWith(
            activeTurn: TurnState(
              diceToRoll: 3,
              bankedScore: 200,
              pendingRoll: analyzeRoll([5, 5, 2]),
              hasRolledThisTurn: true,
            ),
          ),
          const GameSetup(playerNames: ['A', 'B']),
        );
    await tester.pump();
    expect(_stopEnabled(tester), isFalse,
        reason: 'les dés roulent encore : un Stop actif révélerait que ce lancer marque');

    await tester.pump(DieWidget.maxRollDuration);
    expect(_stopEnabled(tester), isTrue, reason: 'dés immobilisés : Stop peut enfin devenir actif');

    await tester.pumpAndSettle();
  });

  testWidgets('après un lancer avec un choix de 5 à garder, "Lancer les dés" relance directement', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A'), Player(name: 'B', hasEntered: true)],
      currentPlayerIndex: 1,
      activeTurn: TurnState(
        diceToRoll: 5,
        bankedScore: 100,
        pendingRoll: analyzeRoll([5, 5, 2, 3, 4]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(rollDie);
    await tester.tap(rollDie);
    await tester.pump();

    final after = container.read(gameProvider)!;
    expect(after.activeTurn!.bankedScore, 200, reason: 'le choix de garde a bien été appliqué avant de relancer');
    expect(after.activeTurn!.pendingRoll, isNotNull, reason: 'un nouveau lancer a été déclenché directement');
  });

  testWidgets('choisir de repartir à 5 dés neufs ignore les dés hérités', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']);
    engine = engine.copyWith(nextTurnDice: 2);
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    await dismissInheritedHand(tester, resume: false);

    expect(container.read(gameProvider)!.activeTurn!.diceToRoll, 5);
  });

  group('le dé gris d\'un bot qui vient de choisir sa main', () {
    const ace = KeptDie(value: 1, points: 100, isExtended: false);
    const three = KeptDie(value: 3, points: 100, isExtended: false, rollIndex: 1);

    Future<void> showBotChoice(WidgetTester tester, {required bool useFullHand, Map<String, AvatarLook>? looks}) async {
      final container = ProviderContainer(overrides: [if (looks != null) avatarLooksProvider.overrideWithValue(looks)]);
      addTearDown(container.dispose);
      final engine = GameEngine(
        players: [Player(name: 'Bot', totalScore: 1800, hasEntered: true), Player(name: 'B')],
        currentPlayerIndex: 0,
        nextTurnDice: 1,
        inheritedScore: 400,
        inheritedKeptDice: const [ace, three, three, three],
      ).startTurn(useFullHand: useFullHand);
      container.read(gameProvider.notifier).debugLoadState(
            engine,
            const GameSetup(playerNames: ['Bot', 'B'], aiPlayers: {0: AiDifficulty.prudent}),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
        ),
      );
      await tester.pump();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }

    testWidgets('reprise de la main : « Bot reprend », jusqu\'à son premier lancer', (tester) async {
      await showBotChoice(tester, useFullHand: false);
      expect(dieWithCaption('Bot reprend'), findsOneWidget);
      expect(dieOf(tester, observedDie).onPressed, isNull);
      expect(find.text('Bot joue…'), findsNothing);
      await unmount(tester);
    });

    testWidgets('le libellé lu au lecteur d\'écran donne le pseudo du joueur, s\'il en a un', (tester) async {
      await showBotChoice(tester, useFullHand: false, looks: const {'Bot': AvatarLook(name: 'Robby')});
      expect(dieWithCaption('Robby reprend'), findsOneWidget);
      expect(dieWithCaption('Bot reprend'), findsNothing);
      await unmount(tester);
    });

    testWidgets('main refusée : « Bot nouvelle main »', (tester) async {
      await showBotChoice(tester, useFullHand: true);
      expect(dieWithCaption('Bot nouvelle main'), findsOneWidget);
      expect(dieOf(tester, observedDie).onPressed, isNull);
      await unmount(tester);
    });
  });

  testWidgets('la ligne de contrôle d\'un tour IA ne montre qu\'un bouton Lancer inerte, « <joueur> joue… »',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
      activeTurn: const TurnState(diceToRoll: 3, bankedScore: 300, hasRolledThisTurn: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B'], aiPlayers: {0: AiDifficulty.prudent}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    // Comme pour un joueur distant en ligne : ni Stop, ni choix des 5, et le
    // seul bouton est inerte — le bot joue seul, rien à presser.
    final button = dieOf(tester, dieWithCaption('A joue…'));
    expect(button.onPressed, isNull);
    expect(stopDie, findsNothing, reason: 'pas de bouton Stop pendant le tour d\'un bot');
    expect(exchangeDie, findsNothing);
    // Le bot porte la même icône que le joueur remplacé par un bot en ligne,
    // lui seul : B est humain.
    expect(find.byIcon(Icons.smart_toy_outlined), findsOneWidget);

    // L'IA enchaîne toute seule : on démonte avant que ses temporisations
    // ne fassent diverger l'état mesuré.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('le craque d\'un bot reste affiché, inerte, le temps de la temporisation des messages IA',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var engine = GameEngine.newGame(['Bot', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'Bot', totalScore: 700, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(diceToRoll: 3, pendingRoll: analyzeRoll([2, 3, 4]), busted: true),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['Bot', 'B'], aiPlayers: {0: AiDifficulty.prudent}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    // Avant la révélation : le libellé ordinaire, qui ne trahit rien.
    expect(dieWithCaption('Bot joue…'), findsOneWidget);
    expect(dieWithCaption('Craqué !'), findsNothing);

    // Dés immobilisés : « Craqué ! », inerte, et le tour n'est pas encore fini.
    await tester.pump(GameScreen.bustRevealDelay);
    final busted = dieOf(tester, dieWithCaption('Craqué !'));
    expect(busted.onPressed, isNull);
    expect(container.read(gameProvider)!.currentPlayerIndex, 0);

    // Il reste lisible aussi longtemps que la temporisation des messages IA.
    await tester.pump(const AppSettings().aiMessageDelay - const Duration(milliseconds: 100));
    expect(container.read(gameProvider)!.currentPlayerIndex, 0, reason: 'le craque doit rester visible');

    await tester.pump(const Duration(milliseconds: 200));
    expect(container.read(gameProvider)!.currentPlayerIndex, 1, reason: 'puis la main passe');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('le tour d\'un joueur IA se joue automatiquement à l\'écran, sans interaction', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // De vrais lancers de dés pilotent ce tour (pas d'état pré-construit
    // comme les autres tests) : on vérifie ici le comportement du GameScreen
    // face à un vrai tour IA, dés aléatoires compris.
    var engine = GameEngine.newGame(['Joueur', 'IA']).startTurn();
    engine = engine.copyWith(currentPlayerIndex: 1, activeTurn: TurnState.initial(5));
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(
            playerNames: ['Joueur', 'IA'],
            aiPlayers: {1: AiDifficulty.prudent},
            autoPlayers: {0, 1},
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump(); // premier frame : le postFrameCallback programme le 1er pas IA

    // Dès le premier frame, c'est visiblement le tour de l'IA (en mode
    // auto) : le bouton affiché est le sien, pas un choix réservé à
    // l'humain ("S'arrêter" n'a de sens que dans le dialogue de banque
    // humain à deux boutons, "Valider" n'existe plus du tout).
    expect(stopDie, findsNothing, reason: 'le tour est à l\'IA : rien à arrêter soi-même');
    expect(find.text('Valider'), findsNothing);

    // On laisse le temps s'écouler (délai de "réflexion" de l'IA) jusqu'à ce
    // que la main revienne au joueur humain ou que la partie se termine.
    var iterations = 0;
    while (container.read(gameProvider)!.currentPlayerIndex == 1 && !container.read(gameProvider)!.gameOver) {
      await tester.pump(_aiStepPump);
      iterations++;
      expect(iterations, lessThan(60), reason: 'le tour de l\'IA ne devrait pas s\'éterniser');
    }

    final after = container.read(gameProvider)!;
    if (!after.gameOver) {
      expect(after.currentPlayerIndex, 0, reason: 'la main revient bien au joueur humain');
      await tester.pumpAndSettle();

      if (after.activeTurn == null) {
        // L'IA a laissé des dés hérités : popup dédiée (voir
        // _showInheritedHandDialog) avant que le joueur humain puisse lancer
        // les dés -- le sélecteur sur « Nouvelle main » repart à 5 dés neufs (le joueur
        // est en mode auto, les dés partent donc seuls).
        // Ce lancer-là est fait de vrais dés aléatoires : la suite dépend de
        // ce qu'ils donnent (garde à appliquer, craque...), donc on s'arrête
        // ici plutôt que de deviner. Le détail de ce chemin est couvert, avec
        // des dés déterministes, par "refuser la main héritée lance
        // directement une main neuve de 5 dés".
        await dismissInheritedHand(tester, resume: false);
        expect(container.read(gameProvider)!.activeTurn, isNotNull,
            reason: 'le joueur humain a bien repris la main, sur une main neuve');
        return;
      }

      // Score de tour à 0 : insuffisant pour s'arrêter. Le bouton "Lancer"
      // (icône dé + pourcentage) est affiché immédiatement et se valide
      // seul (joueur humain en mode auto).
      expect(rollDie, findsOneWidget);
      await tester.pump(_autoActionPump);
      expect(container.read(gameProvider)!.activeTurn!.pendingRoll, isNotNull,
          reason: 'le joueur humain reprend la main normalement, avec un lancer automatique');
    }
  });

  testWidgets('reprendre une partie en pause recharge le journal depuis l\'historique déjà persisté',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Journal minimal mais authentique (départage réellement rejoué, voir
    // buildResumableActionLog) : départage + startTurn + un premier roll,
    // puis la garde par défaut sur ce lancer — sans cette décision, un tour
    // à peine entamé ne produit aucune entrée de journal du tout, et il n'y
    // aurait rien à vérifier ici.
    final saved = buildResumableSavedGame(
      seed: 7,
      alias: 'Reprise',
      playerNames: const ['A', 'B'],
      applyKeepAfterRoll: true,
    );
    container.read(gameProvider.notifier).resumeFromSave(saved);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    // Rien n'a encore été joué depuis que l'écran a été monté : cette entrée
    // ne peut venir que du rejeu de l'historique déjà dans le .run (voir
    // GameNotifier.actions/_seedLogFromHistory), pas du suivi en direct. Le
    // lancer rejoué pour cette seed est 3-4-1-3-5 : le 1 (100) et le 5 (50)
    // sont gardés, 3 dés restent à relancer.
    await openHistory(tester);
    expect(inHistory(find.textContaining('1 as et 1 cinq : 150, 3 dés => 150 pts')), findsOneWidget);
    expect(inHistory(find.byType(PlayerAvatarWidget)), findsWidgets);
  });

  testWidgets('un lancer qui ne peut que dépasser 10000 : les dés sont montrés, puis le craque est annoncé',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // État tel que GameEngine.roll le produit désormais : le lancer marque
    // (deux 1 = 200 incompressibles) mais 9900 + 200 dépasserait 10000, donc
    // craque immédiat AVEC le lancer conservé pour l'afficher.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9900, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 2,
        pendingRoll: analyzeRoll([1, 1]),
        busted: true,
        bustReason: BustReason.exceedsTarget,
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Craqué'), findsNothing,
        reason: 'le lancer doit d\'abord être montré, comme pour un craque classique');

    await tester.pumpAndSettle();
    await revealBust(tester);

    expect(find.textContaining('Craqué'), findsWidgets);
    // Visible à deux endroits une fois révélé : le journal ET le contenu de
    // la popup dédiée (voir _showBustDialog).
    expect(find.textContaining('dépasser 10000'), findsWidgets,
        reason: 'le motif du craque est explicité, malgré un lancer en attente');

    await tester.tap(find.byTooltip('Continuer'));
    await tester.pumpAndSettle();

    final after = container.read(gameProvider)!;
    expect(after.currentPlayerIndex, 1);
    expect(after.players[0].totalScore, 9900, reason: 'le craque ne retire pas le score déjà acquis');
  });

  testWidgets('les gardes de 5 qui feraient dépasser 10000 ne sont pas proposées', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // A est à 9850. Le lancer contient un 1 obligatoire (100) et deux 5
    // déclinables : garder un seul 5 amène pile à 10000, en garder deux
    // dépasserait — cette option ne doit pas apparaître.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 9850, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 4,
        pendingRoll: analyzeRoll([1, 5, 5, 2]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    // Le bouton de recyclage boucle entre les gardes légales : ses bornes sont
    // celles du moteur, et la bulle n'apparaît que sur un vrai choix (ici, 10000
    // pile est automatique : plus aucun choix une fois les dés posés).
    final turn = container.read(gameProvider)!.activeTurn!;
    expect(minKeepableFives(turn.pendingRoll!), 0);
    expect(maxKeepableFives(turn, turn.pendingRoll!, currentTotal: 9850), 1,
        reason: 'garder 0 ou 1 cinq reste légal, en garder 2 dépasserait 10000');
  });

  testWidgets('le bouton de recyclage ouvre une bulle avec tous les choix de garde, chacun suivi du total potentiel',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 5,
        pendingRoll: analyzeRoll([1, 5, 5, 2, 3]),
        hasRolledThisTurn: true,
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exchange-bubble')), findsNothing, reason: 'la bulle ne s\'ouvre qu\'au tap');
    await tester.tap(exchangeDie);
    await tester.pumpAndSettle();
    // Tous les choix, du moins au plus de 5 gardés, chacun suivi de son total potentiel.
    expect(find.text('Ignorer tous les cinq · 1100'), findsOneWidget);
    expect(find.text('Garder un seul cinq · 1150'), findsOneWidget);
    expect(find.text('Garder tous les cinq · 1200'), findsOneWidget);

    await tester.tap(find.text('Ignorer tous les cinq · 1100'));
    await tester.pumpAndSettle();
    expect(find.text('Garder un seul cinq · 1150'), findsNothing, reason: 'la bulle se referme sur le choix');
    expect(find.textContaining('(<200)', findRichText: true), findsWidgets, reason: 'sans aucun 5, la main (100) reste sous le minimum');
  });

  testWidgets('les dés d\'un tour d\'IA ont la même taille que ceux d\'un tour joué à la main', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(400, 900));

    Future<double> dieSize({required bool ai}) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var engine = GameEngine.newGame(['A', 'B']).startTurn();
      engine = engine.copyWith(
        activeTurn: TurnState(
          diceToRoll: 5,
          bankedScore: 0,
          hasRolledThisTurn: true,
          pendingRoll: analyzeRoll(const [1, 5, 2, 3, 6]),
        ),
      );
      container.read(gameProvider.notifier).debugLoadState(
            engine,
            GameSetup(
              playerNames: const ['A', 'B'],
              aiPlayers: ai ? const {0: AiDifficulty.prudent} : const {},
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
        ),
      );
      await tester.pump();

      final size = tester.widgetList<DieWidget>(find.byType(DieWidget)).first.size;

      // L'IA enchaîne toute seule : on démonte avant que ses temporisations
      // ne fassent diverger l'état mesuré.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      return size;
    }

    final human = await dieSize(ai: false);
    final ai = await dieSize(ai: true);

    expect(ai, human, reason: 'les dés d\'un tour d\'IA (ou d\'un adversaire) ont la taille de ceux d\'un tour joué à la main');
  });

  testWidgets('le choix de main héritée n\'est pas affiché pour l\'IA', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Main héritée en attente, et c'est à l'IA de jouer : elle tranche seule,
    // le joueur n'a aucune réponse à donner.
    var engine = GameEngine.newGame(['Bot', 'B']);
    engine = engine.copyWith(
      players: [Player(name: 'Bot', totalScore: 1000, hasEntered: true), Player(name: 'B')],
      nextTurnDice: 3,
      inheritedScore: 300,
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['Bot', 'B'], aiPlayers: {0: AiDifficulty.prudent}),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    expect(find.text('Refuser'), findsNothing,
        reason: 'ce choix ne s\'adresse à personne : l\'IA décide seule');
    expect(find.text('Reprendre ?'), findsNothing, reason: 'ni popup pour l\'IA');
    expect(dieWithCaption('Bot joue…'), findsOneWidget,
        reason: 'la ligne garde la forme d\'un tour d\'IA ordinaire');

    // L'IA enchaîne toute seule : on démonte avant que ses temporisations ne
    // fassent diverger l'état.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('ligne de contrôle : Lancer centré, les deux latéraux de part et d\'autre selon la main',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(400, 900));

    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Lancer en attente avec un vrai choix de 5 (deux 5 déclinables) et un
    // score déjà banquable : les deux commandes latérales sont actives.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
      activeTurn: TurnState(
        diceToRoll: 3,
        bankedScore: 300,
        hasRolledThisTurn: true,
        pendingRoll: analyzeRoll([5, 5, 2]),
      ),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pumpAndSettle();

    final stop = tester.getRect(stopDie);
    final roll = tester.getRect(rollDie);
    final exchange = tester.getRect(exchangeDie);

    // Réglage par défaut, droitier : l'échange tombe sous le pouce droit...
    expect(exchange.center.dx, lessThan(roll.left), reason: 'droitier : l\'échange est à gauche');
    expect(stop.center.dx, greaterThan(roll.right), reason: 'droitier : Stop est à droite');

    // ...et le mode gaucher les intervertit, sans toucher au bouton central.
    container.read(settingsProvider.notifier).setRightHanded(false);
    await tester.pumpAndSettle();
    final stopG = tester.getRect(stopDie);
    final exchangeG = tester.getRect(exchangeDie);
    final rollG = tester.getRect(rollDie);
    expect(stopG.center.dx, lessThan(rollG.left), reason: 'gaucher : Stop passe à gauche');
    expect(exchangeG.center.dx, greaterThan(rollG.right), reason: 'gaucher : l\'échange passe à droite');
    expect(rollG.center.dx, roll.center.dx, reason: 'le bouton Lancer ne bouge pas');
    container.read(settingsProvider.notifier).setRightHanded(true);
    await tester.pumpAndSettle();

    // Lancer centré dans la ligne, indépendamment de ce qui l'encadre.
    final row = tester.getRect(find.byType(GameScreen));
    expect((roll.center.dx - row.center.dx).abs(), lessThan(1.0),
        reason: 'le bouton Lancer doit être centré');

    expect(_stopEnabled(tester), isTrue, reason: '300 banqués suffisent pour s\'arrêter');
    expect(
      dieOf(tester, exchangeDie).onPressed,
      isNotNull,
      reason: 'deux 5 déclinables : l\'échange est possible',
    );
  });

  testWidgets('ligne de contrôle : les deux commandes latérales inactives ne sont pas affichées',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Tour tout juste démarré : rien n'a été lancé, donc ni arrêt ni échange.
    var engine = GameEngine.newGame(['A', 'B']).startTurn();
    engine = engine.copyWith(
      players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
      activeTurn: const TurnState(diceToRoll: 5, bankedScore: 0),
    );
    container.read(gameProvider.notifier).debugLoadState(
          engine,
          const GameSetup(playerNames: ['A', 'B']),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ),
    );
    await tester.pump();

    expect(stopDie, findsNothing, reason: 'rien n\'a encore été lancé : pas de Stop');
    expect(exchangeDie, findsNothing, reason: 'aucun 5 à échanger : pas de recyclage');
    expect(rollDie, findsOneWidget, reason: 'Lancer, lui, est toujours là');
    expect(find.byKey(const ValueKey('exchange-bubble')), findsNothing, reason: 'sans choix, pas de bulle');
  });

  testWidgets('le pourcentage de chance de marquer n\'est affiché que si l\'option est activée',
      (tester) async {
    Future<String> rollButtonLabel({required bool showProbabilities}) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      if (showProbabilities) {
        container.read(settingsProvider.notifier).setShowProbabilities(true);
      }

      var engine = GameEngine.newGame(['A', 'B']).startTurn();
      engine = engine.copyWith(
        players: [Player(name: 'A', hasEntered: true), Player(name: 'B')],
        activeTurn: const TurnState(diceToRoll: 3, bankedScore: 300, hasRolledThisTurn: true),
      );
      container.read(gameProvider.notifier).debugLoadState(
            engine,
            const GameSetup(playerNames: ['A', 'B']),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
        ),
      );
      await tester.pump();

      final button = rollDie;
      expect(button, findsOneWidget);
      final label = dieOf(tester, button).caption!;

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      return label;
    }

    expect(await rollButtonLabel(showProbabilities: false), 'Lancer',
        reason: 'option désactivée par défaut : un libellé simple, aucun pourcentage');
    expect(await rollButtonLabel(showProbabilities: true), endsWith('%'),
        reason: 'option activée : le bouton porte la probabilité de marquer');
  });

  group('liseré de la main courante', () {
    Future<ProviderContainer> pumpHand(WidgetTester tester, {required int total, required int banked, Player? other}) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var engine = GameEngine.newGame(['A', 'B']).startTurn();
      engine = engine.copyWith(
        players: [Player(name: 'A', totalScore: total, hasEntered: true), other ?? Player(name: 'B', totalScore: 1000, hasEntered: true)],
        activeTurn: TurnState(diceToRoll: 3, bankedScore: banked, hasRolledThisTurn: true),
      );
      container.read(gameProvider.notifier).debugLoadState(engine, const GameSetup(playerNames: ['A', 'B']));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ));
      await tester.pump();
      return container;
    }

    TextStyle? styleOf(WidgetTester tester, String text) {
      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        TextStyle? found;
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.text == text) found = span.style;
          return found == null;
        });
        if (found != null) return found;
      }
      return null;
    }

    testWidgets('sous le minimum : le minimum seul, pas de total potentiel', (tester) async {
      await pumpHand(tester, total: 1000, banked: 150);
      expect(find.textContaining('(<200)', findRichText: true), findsOneWidget);
      expect(find.textContaining('→', findRichText: true), findsNothing);
    });

    testWidgets('au-delà : le total potentiel, blanc, rouge s\'il finit par 50, vert s\'il barre un joueur', (tester) async {
      await pumpHand(tester, total: 1000, banked: 300);
      expect(find.textContaining('(<200)', findRichText: true), findsNothing);
      expect(styleOf(tester, ' → 1300')?.color, Colors.white);
    });

    testWidgets('un total potentiel en 50 est rouge', (tester) async {
      await pumpHand(tester, total: 1000, banked: 250);
      expect(styleOf(tester, ' → 1250')?.color, Colors.redAccent);
    });

    testWidgets('un total potentiel qui barrerait l\'autre joueur, main prenable, est vert', (tester) async {
      await pumpHand(tester, total: 1000, banked: 400, other: Player(name: 'B', totalScore: 1400, hasEntered: true));
      expect(styleOf(tester, ' → 1400')?.color, Colors.lightGreenAccent);
    });
  });

  group('la barre d\'action garde une seule hauteur', () {
    /// La hauteur de la barre d'action pour [engine], mesurée sur un écran
    /// neuf : celui d'avant est démonté, pour que la hauteur gardée par la
    /// barre (qui ne rétrécit jamais) ne masque pas un écart.
    Future<double> actionRowHeight(WidgetTester tester, GameEngine engine, {bool aiFirst = false}) async {
      await tester.pumpWidget(const SizedBox.shrink());
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(gameProvider.notifier).debugLoadState(
            engine,
            GameSetup(playerNames: const ['A', 'B'], aiPlayers: aiFirst ? const {0: AiDifficulty.prudent} : const {}),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: GameScreen(), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
        ),
      );
      await tester.pump();
      final row = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_StableHeight');
      expect(row, findsOneWidget);
      final height = tester.getSize(row).height;
      // Un bot enchaîne tout seul : on démonte avant ses temporisations.
      await tester.pumpWidget(const SizedBox.shrink());
      return height;
    }

    GameEngine withTurn(TurnState turn, {Player? a}) => GameEngine.newGame(['A', 'B']).startTurn().copyWith(
          players: [a ?? Player(name: 'A', totalScore: 700, hasEntered: true), Player(name: 'B')],
          activeTurn: turn,
        );

    testWidgets('tour humain avec ou sans message, tour d\'un bot, suspense d\'un craque', (tester) async {
      final idle = await actionRowHeight(tester, withTurn(const TurnState(diceToRoll: 5)));
      final withMessage = await actionRowHeight(
        tester,
        withTurn(
          const TurnState(diceToRoll: 3, bankedScore: 300, hasRolledThisTurn: true),
          a: Player(name: 'A'),
        ),
      );
      final bot = await actionRowHeight(tester, withTurn(const TurnState(diceToRoll: 5)), aiFirst: true);
      final bust = await actionRowHeight(
        tester,
        withTurn(TurnState(diceToRoll: 3, pendingRoll: analyzeRoll([2, 3, 4]), busted: true)),
      );
      expect(idle, greaterThan(0));
      expect(withMessage, idle, reason: 'le message prend la ligne déjà réservée');
      expect(bot, idle, reason: 'le tour d\'un bot réserve la même ligne de message');
      expect(bust, idle, reason: 'le suspense d\'un craque réserve la même ligne de message');
    });
  });
}

/// Referme la fenêtre de reprise de main par l'un de ses deux boutons : ✓ (« Valider »)
/// reprend la main si [resume], ✗ (« Nouvelle main ») la refuse sinon — quel que soit l'état
/// du sélecteur, qui n'est qu'informatif. Ses commandes sont brièvement inertes après chaque
/// transition : on retouche tant que la fenêtre est là.
Future<void> dismissInheritedHand(WidgetTester tester, {bool resume = false}) async {
  final selector = find.byKey(const ValueKey('inherited-hand-resume'));
  final twoButtons = find.descendant(of: find.byType(AlertDialog), matching: find.byTooltip('Nouvelle main'));
  // Un seul bouton (réglage par défaut) : ✓ transmet le sélecteur, qu'on règle d'abord.
  final single = twoButtons.evaluate().isEmpty;
  final button = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byTooltip(resume || single ? 'Valider' : 'Nouvelle main'),
  );
  for (var i = 0; i < 5 && selector.evaluate().isNotEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 400));
    if (single && selector.evaluate().isNotEmpty) {
      final switchTile = tester.widget<SwitchListTile>(selector);
      if (switchTile.onChanged != null && switchTile.value != resume) {
        await tester.tap(selector, warnIfMissed: false);
        await tester.pump();
      }
    }
    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();
  }
  expect(selector, findsNothing, reason: 'la fenêtre de reprise de main est refermée');
}
