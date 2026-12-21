import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bg'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('it'),
    Locale('nb'),
    Locale('pt'),
    Locale('ro'),
    Locale('sv'),
  ];

  /// Mot affiché sous l'avatar sur l'écran d'introduction ("[Auteur] présente").
  ///
  /// In fr, this message translates to:
  /// **'présente'**
  String get splashPresents;

  /// Bouton de validation d'un dialogue.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validateButton;

  /// Libellé du bouton de l'écran d'accueil qui ouvre les paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTooltip;

  /// Libellé du bouton de l'écran d'accueil qui ouvre les règles du jeu.
  ///
  /// In fr, this message translates to:
  /// **'Règles du jeu'**
  String get helpTooltip;

  /// Libellé du bouton de l'écran d'accueil qui ouvre le dialogue "À propos".
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get aboutTooltip;

  /// Ligne affichant le numéro de version et le code de version (versionCode Android / CFBundleVersion iOS) dans le dialogue "À propos".
  ///
  /// In fr, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String aboutVersionLabel(String version, String buildNumber);

  /// Bouton générique pour fermer un dialogue.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeButton;

  /// Titre de la liste des joueurs sur l'écran de configuration, avec leur nombre.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs ({count})'**
  String playersCountTitle(int count);

  /// Libellé du bouton à bascule activant le mode automatique d'un joueur.
  ///
  /// In fr, this message translates to:
  /// **'AutoRoll'**
  String get autoChipLabel;

  /// Sous-titre de l'interrupteur AutoRoll des réglages (section Mon profil) : le lancer se déclenche seul quand le joueur n'a aucun choix à faire. Se règle en pleine partie.
  ///
  /// In fr, this message translates to:
  /// **'Vos lancers se déclenchent seuls quand il n\'y a aucun choix à faire.'**
  String get settingsAutoRollSubtitle;

  /// Bouton pour démarrer la partie (écran de configuration et écran de tirage au sort).
  ///
  /// In fr, this message translates to:
  /// **'Commencer la partie'**
  String get startGameButton;

  /// Bouton de l'écran d'accueil ouvrant la création d'une partie, et titre de cet écran de création.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle partie'**
  String get newGameSectionLabel;

  /// Bouton de l'écran d'accueil ouvrant la liste des parties interrompues ; inerte tant qu'il n'y en a aucune.
  ///
  /// In fr, this message translates to:
  /// **'Reprise de parties'**
  String get resumeGamesButton;

  /// Bouton de l'écran d'accueil ouvrant la base des joueurs humains (création, édition, suppression).
  ///
  /// In fr, this message translates to:
  /// **'Gestion des joueurs'**
  String get managePlayersButton;

  /// Bouton de l'écran d'accueil ouvrant la liste des parties terminées, rejouables en mode spectateur.
  ///
  /// In fr, this message translates to:
  /// **'Dernières parties terminées'**
  String get finishedGamesButton;

  /// Bouton de l'écran d'accueil ouvrant la consultation des statistiques des joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statisticsButton;

  /// Titre de l'écran de gestion des joueurs, avec le nombre de fiches en base.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs ({count})'**
  String playersScreenTitle(int count);

  /// Infobulle du bouton de création d'une fiche joueur.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un joueur'**
  String get addPlayerTooltip;

  /// Message affiché quand la base de joueurs est vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur enregistré pour l\'instant.'**
  String get noPlayersMessage;

  /// Titre de l'écran de création d'une fiche joueur.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau joueur'**
  String get newPlayerTitle;

  /// Titre de l'écran d'édition d'une fiche joueur existante.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le joueur'**
  String get editPlayerTitle;

  /// Libellé du champ de nom d'une fiche joueur (obligatoire, unique).
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get playerNameLabel;

  /// Libellé du champ de surnom d'une fiche joueur.
  ///
  /// In fr, this message translates to:
  /// **'Surnom (facultatif)'**
  String get playerNicknameLabel;

  /// Titre de la section du profil où l'on choisit la pastille du joueur (couleur et animal).
  ///
  /// In fr, this message translates to:
  /// **'Pastille'**
  String get avatarSectionTitle;

  /// Libellé de la rangée de couleurs de la pastille d'un joueur.
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get avatarColorLabel;

  /// Libellé de la grille d'animaux de la pastille d'un joueur.
  ///
  /// In fr, this message translates to:
  /// **'Animal'**
  String get avatarAnimalLabel;

  /// Choix « couleur attribuée par la partie » dans la rangée de couleurs de la pastille.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get avatarAutomatic;

  /// Choix « la première lettre du nom » (pas d'animal) dans la grille d'animaux de la pastille.
  ///
  /// In fr, this message translates to:
  /// **'Lettre'**
  String get avatarLetter;

  /// Erreur affichée quand le champ de nom d'une fiche joueur est vide.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get playerNameRequiredError;

  /// Erreur affichée quand le nom saisi correspond à une fiche existante (casse et accents ignorés).
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est déjà utilisé par un autre joueur.'**
  String get playerNameTakenError;

  /// Titre de la boîte de dialogue confirmant la suppression d'une fiche joueur.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce joueur ?'**
  String get deletePlayerConfirmTitle;

  /// Message de la boîte de dialogue confirmant la suppression d'une fiche joueur.
  ///
  /// In fr, this message translates to:
  /// **'La fiche de « {name} » et ses statistiques seront définitivement supprimées. Les parties déjà jouées, elles, sont conservées.'**
  String deletePlayerConfirmMessage(String name);

  /// Titre de la section des statistiques de durée.
  ///
  /// In fr, this message translates to:
  /// **'Temps de jeu'**
  String get statsSectionTime;

  /// Titre de la section des statistiques de parties jouées, gagnées, perdues.
  ///
  /// In fr, this message translates to:
  /// **'Parties'**
  String get statsSectionGames;

  /// Titre de la section des statistiques de combinaisons (brelans, carrés, quintes, suites).
  ///
  /// In fr, this message translates to:
  /// **'Figures'**
  String get statsSectionFigures;

  /// Titre de la section des statistiques de volume de jeu : tours joués, lancers, lancers par tour.
  ///
  /// In fr, this message translates to:
  /// **'Tours et lancers'**
  String get statsSectionRolls;

  /// Nombre de tours joués, banqués comme craqués. Pour un joueur, ou au total pour une partie.
  ///
  /// In fr, this message translates to:
  /// **'Tours joués'**
  String get statsTurns;

  /// Nombre de lancers de dés, y compris celui qui fait craquer et les relances de main pleine.
  ///
  /// In fr, this message translates to:
  /// **'Lancers'**
  String get statsRolls;

  /// Nombre moyen de lancers par tour : le total des lancers rapporté au total des tours.
  ///
  /// In fr, this message translates to:
  /// **'Lancers par tour'**
  String get statsRollsPerTurn;

  /// Titre de la section des statistiques diverses : meilleur tour, mains pleines, craquages, barrés.
  ///
  /// In fr, this message translates to:
  /// **'Faits d\'armes'**
  String get statsSectionMisc;

  /// Libellé du temps de jeu cumulé.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get statsTotalTime;

  /// Libellé de la durée moyenne d'une partie.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne par partie'**
  String get statsAverageTime;

  /// Libellé de la partie la plus courte.
  ///
  /// In fr, this message translates to:
  /// **'La plus courte'**
  String get statsShortestTime;

  /// Libellé de la partie la plus longue.
  ///
  /// In fr, this message translates to:
  /// **'La plus longue'**
  String get statsLongestTime;

  /// Libellé du nombre de parties jouées.
  ///
  /// In fr, this message translates to:
  /// **'Jouées'**
  String get statsGamesPlayed;

  /// Libellé du nombre de parties gagnées.
  ///
  /// In fr, this message translates to:
  /// **'Gagnées'**
  String get statsGamesWon;

  /// Libellé du nombre de parties perdues.
  ///
  /// In fr, this message translates to:
  /// **'Perdues'**
  String get statsGamesLost;

  /// Libellé du nombre d'as isolés gardés.
  ///
  /// In fr, this message translates to:
  /// **'As isolés gardés'**
  String get statsLoneAces;

  /// Libellé du nombre de 5 isolés gardés.
  ///
  /// In fr, this message translates to:
  /// **'5 isolés gardés'**
  String get statsLoneFives;

  /// Libellé du nombre de brelans.
  ///
  /// In fr, this message translates to:
  /// **'Brelans'**
  String get statsBrelans;

  /// Libellé du nombre de carrés.
  ///
  /// In fr, this message translates to:
  /// **'Carrés'**
  String get statsCarres;

  /// Libellé du nombre de quintes.
  ///
  /// In fr, this message translates to:
  /// **'Quintes'**
  String get statsQuintes;

  /// Libellé du nombre de suites (petites et grandes).
  ///
  /// In fr, this message translates to:
  /// **'Suites'**
  String get statsSuites;

  /// Libellé du nombre de petites suites (1-2-3-4-5).
  ///
  /// In fr, this message translates to:
  /// **'dont petites'**
  String get statsSmallSuites;

  /// Libellé du nombre de grandes suites (2-3-4-5-6).
  ///
  /// In fr, this message translates to:
  /// **'dont grandes'**
  String get statsBigSuites;

  /// Libellé du nombre de quintes d'as (10000 d'un coup).
  ///
  /// In fr, this message translates to:
  /// **'Quintes d\'as'**
  String get statsAceQuints;

  /// Libellé du nombre de quintes d'as tombées pile sur la cible.
  ///
  /// In fr, this message translates to:
  /// **'dont gagnantes'**
  String get statsAceQuintsWon;

  /// Libellé du meilleur score banqué en un tour.
  ///
  /// In fr, this message translates to:
  /// **'Meilleur tour'**
  String get statsBestTurn;

  /// Libellé de la plus longue série de mains pleines dans un tour.
  ///
  /// In fr, this message translates to:
  /// **'Mains pleines d\'affilée'**
  String get statsHotDiceRun;

  /// Libellé du nombre total de craquages.
  ///
  /// In fr, this message translates to:
  /// **'Craquages'**
  String get statsBusts;

  /// Libellé de la plus longue série de craquages consécutifs.
  ///
  /// In fr, this message translates to:
  /// **'dont série la plus longue'**
  String get statsLongestBustStreak;

  /// Libellé du nombre de lignes barrées par son propre second craque consécutif.
  ///
  /// In fr, this message translates to:
  /// **'Auto-barrés'**
  String get statsSelfBars;

  /// Libellé du nombre de lignes barrées chez un adversaire par collision de score.
  ///
  /// In fr, this message translates to:
  /// **'Barrés infligés'**
  String get statsBarsInflicted;

  /// Titre de l'écran montrant la courbe des scores de chaque joueur, et infobulle de l'icône qui l'ouvre depuis l'écran de jeu.
  ///
  /// In fr, this message translates to:
  /// **'Évolution des scores'**
  String get scoreChartTitle;

  /// Titre de l'écran des statistiques d'UNE partie, terminée ou en cours, et libellé des boutons qui l'ouvrent (fin de partie, barre de l'écran de jeu, popups de reprise de main et de craque).
  ///
  /// In fr, this message translates to:
  /// **'Statistiques de la partie'**
  String get gameStatsTitle;

  /// Titre de la section, en tête des statistiques d'une partie, qui donne ce qui vaut pour toute la table : durée, nombre de tours.
  ///
  /// In fr, this message translates to:
  /// **'Partie'**
  String get gameStatsGameSection;

  /// Titre de la section, en tête des statistiques d'une partie, qui totalise les figures sorties chez tous les joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Figures de la partie'**
  String get gameStatsFiguresSection;

  /// Durée active de la partie terminée, hors temps passé en pause.
  ///
  /// In fr, this message translates to:
  /// **'Durée de jeu'**
  String get gameStatsDuration;

  /// Résumé sous le nom d'un joueur dans les statistiques d'une partie, lisible sans déplier son détail : ses tours joués, son meilleur tour banqué, ses craques.
  ///
  /// In fr, this message translates to:
  /// **'{turns, plural, one{{turns} tour} other{{turns} tours}} · meilleur {best} · {busts, plural, one{{busts} craque} other{{busts} craques}}'**
  String gameStatsPlayerSummary(int turns, int best, int busts);

  /// Résumé sous le nom d'un joueur dans les statistiques générales, lisible sans déplier son détail : ses parties jouées et gagnées, son meilleur tour banqué, tous cumulés.
  ///
  /// In fr, this message translates to:
  /// **'{games, plural, one{{games} partie} other{{games} parties}} · {won, plural, one{{won} gagnée} other{{won} gagnées}} · meilleur {best}'**
  String statsPlayerSummary(int games, int won, int best);

  /// Message affiché quand la courbe des scores n'a aucun point, faute de tour achevé.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour terminé pour l\'instant : il n\'y a encore rien à tracer.'**
  String get scoreChartEmpty;

  /// Message affiché quand on demande le rejeu d'une partie archivée dont le journal ne permet pas de la reconstruire.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie ne peut pas être rejouée : son journal est incomplet.'**
  String get replayUnavailable;

  /// Infobulle du bouton qui relance le rejeu quand il est en pause.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get replayPlay;

  /// Infobulle du bouton qui met le rejeu en pause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get replayPause;

  /// Position du curseur du rejeu : le nombre de tours de joueur déjà joués, sur le total de la partie.
  ///
  /// In fr, this message translates to:
  /// **'{turn} / {count}'**
  String replayTurnOf(int turn, int count);

  /// Titre de l'infobulle de la courbe des scores : le tour que le curseur désigne.
  ///
  /// In fr, this message translates to:
  /// **'Tour {turn}'**
  String scoreChartTurn(int turn);

  /// Légende de l'axe horizontal de la courbe des scores : le numéro de tour de chaque joueur.
  ///
  /// In fr, this message translates to:
  /// **'Tours joués'**
  String get scoreChartXAxis;

  /// Préfixe d'une ligne de ventilation d'une figure par valeur de dé, suivi du dé concerné (ex. « dont ⚃ »).
  ///
  /// In fr, this message translates to:
  /// **'dont'**
  String get statsBreakdownRow;

  /// Titre de la section listant les meilleures performances tous joueurs confondus.
  ///
  /// In fr, this message translates to:
  /// **'Records'**
  String get statsRecordsTitle;

  /// Message affiché quand aucune partie n'a encore été jouée.
  ///
  /// In fr, this message translates to:
  /// **'Aucun record pour l\'instant.'**
  String get statsNoRecordYet;

  /// Une ligne de record : la valeur, puis le ou les joueurs qui la détiennent.
  ///
  /// In fr, this message translates to:
  /// **'{value} — {holders}'**
  String statsValueWithHolder(String value, String holders);

  /// Titre de l'écran de sélection multiple de joueurs pour une nouvelle partie.
  ///
  /// In fr, this message translates to:
  /// **'Choisir des joueurs'**
  String get pickPlayersTitle;

  /// Infobulle de l'icône ajoutant des joueurs humains à la partie en préparation.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un joueur'**
  String get addHumanTooltip;

  /// Infobulle de l'icône ajoutant un adversaire IA à la partie en préparation.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un bot'**
  String get addBotTooltip;

  /// Bouton de l'écran de sélection ouvrant la création d'une fiche, pour un joueur absent de la base.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau joueur'**
  String get createPlayerButton;

  /// Message de l'écran de sélection quand la base de joueurs est vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur en base. Créez-en un pour commencer.'**
  String get noPlayersToPickMessage;

  /// Étiquette d'un adversaire IA dans la liste des joueurs d'une partie en préparation.
  ///
  /// In fr, this message translates to:
  /// **'Bot'**
  String get botLabel;

  /// Infobulle du bouton retirant un joueur de la partie en préparation.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la partie'**
  String get removeSeatTooltip;

  /// Message affiché quand on tente de démarrer une partie à moins de deux joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins deux joueurs.'**
  String get notEnoughPlayersMessage;

  /// Résumé sous le nom d'un joueur dans la liste : son nombre de parties jouées.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune partie jouée} one{{count} partie jouée} other{{count} parties jouées}}'**
  String playerGamesSummary(int count);

  /// Libellé de la zone de l'écran d'accueil listant les parties en pause reprenables, avec leur nombre.
  ///
  /// In fr, this message translates to:
  /// **'Runs interrompues ({count})'**
  String pausedGamesSectionLabel(int count);

  /// Libellé de la zone de l'écran d'accueil listant les runs terminés, rejouables en mode spectateur, avec leur nombre.
  ///
  /// In fr, this message translates to:
  /// **'Runs terminées ({count})'**
  String finishedRunsSectionLabel(int count);

  /// Message affiché quand la liste des parties en pause est vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie en pause pour l\'instant.'**
  String get noPausedGamesMessage;

  /// Message affiché quand la liste des runs terminés est vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune run terminée pour l\'instant.'**
  String get noFinishedRunsMessage;

  /// Sépare les participants d'une partie dans la liste des runs (« Marie vs Bob vs HAL »).
  ///
  /// In fr, this message translates to:
  /// **' vs '**
  String get gameRunParticipantsSeparator;

  /// Titre de la boîte de dialogue confirmant la suppression d'une partie en pause.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette partie ?'**
  String get deleteGameConfirmTitle;

  /// Message de la boîte de dialogue confirmant la suppression d'une partie en pause.
  ///
  /// In fr, this message translates to:
  /// **'La partie « {alias} » sera définitivement supprimée.'**
  String deleteGameConfirmMessage(String alias);

  /// Bouton générique pour annuler une action en cours (ex: boîte de dialogue de confirmation).
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelButton;

  /// Bouton générique pour confirmer une suppression (ex: boîte de dialogue de confirmation).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteButton;

  /// Titre de la boîte de dialogue proposant de reprendre la dernière partie interrompue, affichée à l'ouverture de l'écran d'accueil.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la partie ?'**
  String get resumeLastGameDialogTitle;

  /// Message de la boîte de dialogue proposant de reprendre la dernière partie interrompue.
  ///
  /// In fr, this message translates to:
  /// **'Une partie « {alias} » est en cours. Voulez-vous la reprendre ?'**
  String resumeLastGameDialogMessage(String alias);

  /// Bouton pour confirmer la reprise de la dernière partie interrompue.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resumeGameButton;

  /// Bouton de l'écran de fin de partie qui relance le rejeu spectateur de la partie, départage compris.
  ///
  /// In fr, this message translates to:
  /// **'Revoir la partie'**
  String get gameOverReplayButton;

  /// Bouton de l'écran de fin d'une partie locale qui en relance une avec les mêmes joueurs, départage compris.
  ///
  /// In fr, this message translates to:
  /// **'Relancer une partie'**
  String get gameOverRestartButton;

  /// Titre/infobulle de l'écran affichant la grille complète des scores de tous les joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Grille des scores'**
  String get scoreGridLabel;

  /// Bandeau affiché quand un joueur a atteint 10000 et que les autres jouent leur dernier tour.
  ///
  /// In fr, this message translates to:
  /// **'Tour final : un joueur a atteint 10000 !'**
  String get finalRoundBanner;

  /// Libellé de la zone bordurée affichant le lancer de dés en attente de décision, sans lancer en attente.
  ///
  /// In fr, this message translates to:
  /// **'Piste'**
  String get currentRollZoneLabel;

  /// Libellé de la zone "Piste" quand un lancer est en attente de décision, avec son score entre parenthèses.
  ///
  /// In fr, this message translates to:
  /// **'Piste ({points})'**
  String currentRollZoneLabelWithScore(int points);

  /// Préfixe du libellé de la zone bordurée affichant les dés gardés ce tour, suivi du score du tour et du minimum requis (colorés en Dart, voir game_screen.dart).
  ///
  /// In fr, this message translates to:
  /// **'Main courante'**
  String get currentHandZoneLabel;

  /// Entrée du journal de partie quand un lancer déclenche des dés chauds (tous les dés ont scoré).
  ///
  /// In fr, this message translates to:
  /// **'Main pleine !'**
  String get logHotDiceMessage;

  /// Entrée du journal de partie quand le score d'un autre joueur est barré par collision (score identique nouvellement marqué) ; suivi du score barré et du blason du joueur concerné.
  ///
  /// In fr, this message translates to:
  /// **'Score barré :'**
  String get logScoreCollisionMessage;

  /// Entrée du journal de partie résumant un lancer résolu : dés gardés, points marqués sur ce lancer, dés restant à relancer, puis total de la main en cours.
  ///
  /// In fr, this message translates to:
  /// **'{kept} : {gain}, {count, plural, one{{count} dé} other{{count} dés}} => {total} pts'**
  String logRollGainMessage(String kept, int gain, int count, int total);

  /// Variante de logRollGainMessage quand le lancer complète la main (tous les dés scorent) : la main repart pleine au lieu d'annoncer des dés restants.
  ///
  /// In fr, this message translates to:
  /// **'{kept} : {gain}, main pleine => {total} pts'**
  String logRollGainHotDiceMessage(String kept, int gain, int total);

  /// Entrée du journal de partie résumant le lancer qui fait dépasser 10000, juste avant l'annonce du craque : dés que le joueur aurait dû garder au minimum, points de ce lancer, total de la main, puis le total qu'il aurait atteint.
  ///
  /// In fr, this message translates to:
  /// **'{kept} : {gain} => {total} pts, soit {score} au total'**
  String logRollOvershootMessage(String kept, int gain, int total, int score);

  /// Entrée du journal de partie quand le joueur prend la mise (banque sa main) : score encaissé, puis son nouveau score total.
  ///
  /// In fr, this message translates to:
  /// **'{score} pts sont pris => {total} pts'**
  String logBankedMessage(int score, int total);

  /// Entrée du journal de partie quand le joueur reprend la main laissée par le joueur précédent, avec le score déjà acquis dessus qui lui sert de base.
  ///
  /// In fr, this message translates to:
  /// **'{score} pts sont repris'**
  String logResumedHandMessage(int score);

  /// Entrée du journal pour un craque sans conséquence sur la grille (score à 0) : les points perdus ({lost}, comme dans la popup de craque), puis « Craqué ! ».
  ///
  /// In fr, this message translates to:
  /// **'{lost} : Craqué !'**
  String logBustMessage(int lost);

  /// Entrée du journal pour un craque qui marque un petit trait (tiret) sur la ligne courante : le score acquis ne bouge pas.
  ///
  /// In fr, this message translates to:
  /// **'{lost} : Craqué ! => {score} petit trait'**
  String logBustTiretMessage(int lost, int score);

  /// Début de l'entrée du journal pour un craque qui barre la ligne courante, précédé des points perdus ({lost}, comme dans la popup de craque) ; suivi du score barré, puis de logBustBarredReturnMessage.
  ///
  /// In fr, this message translates to:
  /// **'{lost} : Craqué ! =>'**
  String logBustBarredPrefix(int lost);

  /// Fin de l'entrée du journal pour un craque qui barre la ligne courante : score sur lequel le joueur retombe.
  ///
  /// In fr, this message translates to:
  /// **'retour à {score}'**
  String logBustBarredReturnMessage(int score);

  /// Message expliquant pourquoi la main héritée ne peut pas être reprise.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre cette main atteindrait déjà 10000 : impossible de banquer.'**
  String get inheritedHandExceedsWinning;

  /// Bouton pour lancer les dés, quand l'affichage des probabilités est désactivé (sinon le bouton porte le pourcentage).
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get rollButton;

  /// Réglage activant l'affichage du pourcentage de chance de marquer sur les boutons de lancer.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les probabilités'**
  String get showProbabilitiesSetting;

  /// Explication du réglage d'affichage des probabilités.
  ///
  /// In fr, this message translates to:
  /// **'Affiche sur le bouton \"Lancer\" la chance de marquer au moins un point'**
  String get showProbabilitiesSettingSubtitle;

  /// Bouton pour arrêter son tour et banquer le score.
  ///
  /// In fr, this message translates to:
  /// **'S\'arrêter'**
  String get stopButton;

  /// Titre affiché quand le joueur craque (bust).
  ///
  /// In fr, this message translates to:
  /// **'Craqué !'**
  String get bustedTitle;

  /// Explique un craque déclenché par un dépassement de 10000 points.
  ///
  /// In fr, this message translates to:
  /// **'Ce lancer ferait dépasser 10000.'**
  String get bustExceedsTarget;

  /// Explique un craque déclenché par une main pleine tombant pile sur 10000 : la main pleine oblige à relancer, et tout relancer marquant dépasserait la cible.
  ///
  /// In fr, this message translates to:
  /// **'Main pleine à 10000 : impossible de s\'arrêter, et tout relancer dépasserait.'**
  String get bustFullHandAtTarget;

  /// Bouton de la popup de craque pour l'acquitter et passer la main.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get bustContinueButton;

  /// Titre de la popup proposant de reprendre ou non la main laissée par le joueur précédent : posé en question, les deux réponses étant les icônes valider/refuser qu'elle affiche.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre ?'**
  String get inheritedHandDialogTitle;

  /// Message de la popup de main héritée : score déjà acquis sur cette main, suivi du nombre de dés hérités.
  ///
  /// In fr, this message translates to:
  /// **'{score}, {count, plural, one{{count} dé} other{{count} dés}}'**
  String inheritedHandDialogMessage(int score, int count);

  /// Infobulle de l'icône "valider" de la popup de main héritée, qui reprend la main du joueur précédent.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la main'**
  String get resumeHandButton;

  /// Infobulle de l'icône "refuser" de la popup de main héritée, qui repart avec 5 dés neufs.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle main'**
  String get newHandButton;

  /// Valeur de l'interrupteur informatif de la popup de reprise de main quand il est activé : le radar des scores se lit comme si le joueur reprenait la main laissée par le précédent. Il ne décide de rien : ce sont les boutons valider (reprendre) et annuler (nouvelle main) qui tranchent.
  ///
  /// In fr, this message translates to:
  /// **'Main reprise'**
  String get inheritedHandKeep;

  /// Valeur de l'interrupteur informatif de la popup de reprise de main quand il est désactivé : le radar des scores se lit comme si le joueur repartait d'une main neuve.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle main'**
  String get inheritedHandFresh;

  /// Raison pour laquelle le joueur ne peut pas encore s'arrêter : score sous le minimum requis.
  ///
  /// In fr, this message translates to:
  /// **'Score insuffisant pour s\'arrêter.'**
  String get failureBelowMinimum;

  /// Raison pour laquelle le joueur ne peut pas s'arrêter : le score se terminerait par 50.
  ///
  /// In fr, this message translates to:
  /// **'Interdit de s\'arrêter sur un score finissant par 50.'**
  String get failureEndsIn50;

  /// Raison pour laquelle le joueur ne peut pas s'arrêter : main pleine, relance obligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez relancer.'**
  String get failureMustContinueHotDice;

  /// Raison pour laquelle le joueur ne peut pas s'arrêter : tour final, seul un score de 10000 pile est autorisé.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de s\'arrêter : le tour final exige d\'atteindre 10000 pile.'**
  String get failureMustContinueFinalRound;

  /// Raison pour laquelle le joueur ne peut pas s'arrêter : aucun lancer effectué ce tour.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez lancer les dés avant de pouvoir vous arrêter.'**
  String get failureNotRolledYet;

  /// Raison pour laquelle le joueur ne peut pas s'arrêter : le score obtenu serait trop proche de 10000 pour qu'un futur tour (minimum 200) puisse encore l'atteindre exactement.
  ///
  /// In fr, this message translates to:
  /// **'S\'arrêter rendrait la victoire à 10000 inatteignable.'**
  String get failureWouldMakeWinningImpossible;

  /// Titre de la section réglages consacrée aux délais d'auto-validation.
  ///
  /// In fr, this message translates to:
  /// **'Temporisations'**
  String get settingsDelaysTitle;

  /// Explication de la section temporisations.
  ///
  /// In fr, this message translates to:
  /// **'Délai avant qu\'une action automatique ne se déclenche seule. 0 pour désactiver.'**
  String get settingsDelaysDescription;

  /// Libellé du champ réglant le délai d'auto-validation des actions IA.
  ///
  /// In fr, this message translates to:
  /// **'Messages IA (ms)'**
  String get settingsAiDelayLabel;

  /// Libellé du champ réglant le délai d'auto-validation des actions du joueur humain.
  ///
  /// In fr, this message translates to:
  /// **'Actions automatiques du joueur humain (ms)'**
  String get settingsAutoActionDelayLabel;

  /// Champ des options avancées : durée en secondes du minuteur de la popup de craque, qui la ferme toute seule (0 : pas de minuteur).
  ///
  /// In fr, this message translates to:
  /// **'Minuteur de la popup de craque (s, 0 = aucun)'**
  String get settingsBustPopupTimerLabel;

  /// Titre de la section réglages consacrée à l'apparence des dés.
  ///
  /// In fr, this message translates to:
  /// **'Dés'**
  String get settingsDiceTitle;

  /// Mode de couleur des dés : une seule couleur pour tous.
  ///
  /// In fr, this message translates to:
  /// **'Uniforme'**
  String get settingsDiceUniform;

  /// Mode de couleur des dés : une couleur différente par dé.
  ///
  /// In fr, this message translates to:
  /// **'Panachée'**
  String get settingsDiceVaried;

  /// Réglage choisissant le rendu des dés, 3D ou 2D (section Dés).
  ///
  /// In fr, this message translates to:
  /// **'Rendu des dés'**
  String get settingsDiceRenderingLabel;

  /// Rendu des dés : 2D sur un téléphone modeste, 3D sinon.
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get settingsDiceRenderingAuto;

  /// Rendu des dés : toujours en 3D.
  ///
  /// In fr, this message translates to:
  /// **'3D'**
  String get settingsDiceRendering3d;

  /// Rendu des dés : toujours en 2D, plus économe en batterie.
  ///
  /// In fr, this message translates to:
  /// **'2D'**
  String get settingsDiceRenderingFlat;

  /// Explication sous le choix du rendu des dés.
  ///
  /// In fr, this message translates to:
  /// **'La 2D économise la batterie. Auto la choisit sur les téléphones modestes.'**
  String get settingsDiceRenderingHint;

  /// Titre de la section réglages consacrée au son.
  ///
  /// In fr, this message translates to:
  /// **'Sons'**
  String get settingsSoundsTitle;

  /// Interrupteur activant/désactivant la musique de fond.
  ///
  /// In fr, this message translates to:
  /// **'Musique de fond'**
  String get settingsMusicLabel;

  /// Titre du choix de la boucle de musique de fond, sous l'interrupteur de la musique.
  ///
  /// In fr, this message translates to:
  /// **'Boucle de la musique'**
  String get settingsMusicTrackLabel;

  /// Nom de la boucle de musique d'origine de l'app, à côté de « Next to You » (un titre, non traduit).
  ///
  /// In fr, this message translates to:
  /// **'Originale'**
  String get settingsMusicTrackOriginal;

  /// Titre de la section des options avancées des réglages, visible seulement en mode admin.
  ///
  /// In fr, this message translates to:
  /// **'Options avancées'**
  String get settingsAdvancedTitle;

  /// Interrupteur du mode avancé, dans les options avancées des réglages : l'éteindre les cache et ramène au mode normal (Wonderland).
  ///
  /// In fr, this message translates to:
  /// **'Mode avancé'**
  String get settingsAdvancedModeLabel;

  /// No description provided for @settingsAdvancedModeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactivez-le pour revenir au mode normal (Wonderland).'**
  String get settingsAdvancedModeSubtitle;

  /// Titre de la fenêtre proposée une fois le code Konami saisi dans le dialogue À propos.
  ///
  /// In fr, this message translates to:
  /// **'Activer le mode avancé ?'**
  String get advancedModePromptTitle;

  /// No description provided for @advancedModePromptBody.
  ///
  /// In fr, this message translates to:
  /// **'Le mode avancé affiche des options réservées aux curieux : temporisations, probabilités, sauvegarde des données. Vous pourrez revenir au mode normal (Wonderland) à tout moment.'**
  String get advancedModePromptBody;

  /// No description provided for @advancedModeEnableButton.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get advancedModeEnableButton;

  /// Interrupteur activant/désactivant les effets sonores.
  ///
  /// In fr, this message translates to:
  /// **'Effets sonores'**
  String get settingsSoundEffectsLabel;

  /// Réglage choisissant de quel côté se placent les commandes Stop et échange des 5, autour du bouton Lancer.
  ///
  /// In fr, this message translates to:
  /// **'Disposition des boutons'**
  String get settingsHandednessLabel;

  /// Disposition pour droitier : échange des 5 à gauche, Stop à droite.
  ///
  /// In fr, this message translates to:
  /// **'Droitier'**
  String get settingsHandednessRight;

  /// Disposition pour gaucher : Stop à gauche, échange des 5 à droite.
  ///
  /// In fr, this message translates to:
  /// **'Gaucher'**
  String get settingsHandednessLeft;

  /// Titre de la section réglages consacrée aux contrôles de jeu (au-delà des boutons à l'écran).
  ///
  /// In fr, this message translates to:
  /// **'Contrôles'**
  String get settingsControlsTitle;

  /// Interrupteur activant/désactivant le lancer de dés en secouant le téléphone, en plus du bouton Lancer.
  ///
  /// In fr, this message translates to:
  /// **'Secouer pour lancer les dés'**
  String get settingsShakeToRollLabel;

  /// Interrupteur des réglages (Contrôles) : la popup de reprise de main a deux boutons.
  ///
  /// In fr, this message translates to:
  /// **'Popup de reprise : deux boutons'**
  String get settingsInheritedHandTwoButtonsLabel;

  /// Explication de ce réglage.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé : un seul bouton de validation, le sélecteur décide de la reprise. Activé : un bouton pour reprendre, un pour refuser.'**
  String get settingsInheritedHandTwoButtonsSubtitle;

  /// Titre de la section réglages consacrée aux parties en pause.
  ///
  /// In fr, this message translates to:
  /// **'Parties en pause'**
  String get settingsPausedGamesTitle;

  /// Interrupteur activant/désactivant la confirmation avant de purger une partie en pause par balayage.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer avant de supprimer une partie'**
  String get settingsConfirmBeforeDeleteGameLabel;

  /// Titre de la section réglages consacrée à la langue de l'application.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguageTitle;

  /// Option du sélecteur de langue qui suit automatiquement la langue de l'appareil.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get settingsLanguageSystemOption;

  /// Aide sous la liste des joueurs d'une nouvelle partie : l'ordre se change en glissant les lignes.
  ///
  /// In fr, this message translates to:
  /// **'Glissez un joueur par sa poignée pour changer l\'ordre autour de la table.'**
  String get reorderPlayersHint;

  /// Libellé d'accessibilité de la poignée qui déplace un joueur dans la liste.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer ce joueur'**
  String get reorderPlayerHandleLabel;

  /// Titre de l'écran de tirage au sort de l'ordre de jeu.
  ///
  /// In fr, this message translates to:
  /// **'Qui commence ?'**
  String get diceOffTitle;

  /// Explication de la règle du tirage au sort.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde lance son dé en même temps : le plus faible commence. En cas d\'égalité, les ex-aequo relancent.'**
  String get diceOffInstructions;

  /// Annonce d'une égalité au tirage au sort ; noms déjà joints par des virgules.
  ///
  /// In fr, this message translates to:
  /// **'Égalité : {names} relancent.'**
  String diceOffTieBreak(String names);

  /// Annonce du joueur qui commence la partie, à l'issue du tirage au sort.
  ///
  /// In fr, this message translates to:
  /// **'{playerName} commence la partie !'**
  String diceOffWinnerAnnouncement(String playerName);

  /// Titre de l'écran de fin de partie.
  ///
  /// In fr, this message translates to:
  /// **'Fin de la partie'**
  String get gameOverTitle;

  /// Annonce du vainqueur sur l'écran de fin de partie.
  ///
  /// In fr, this message translates to:
  /// **'{playerName} gagne !'**
  String winnerAnnouncement(String playerName);

  /// Ligne "Nom : Score" dans le classement final.
  ///
  /// In fr, this message translates to:
  /// **'{name} : {score}'**
  String playerScoreLine(String name, int score);

  /// Instruction affichée entre deux tours, avant le nom du joueur suivant.
  ///
  /// In fr, this message translates to:
  /// **'Passez l\'appareil à'**
  String get passDeviceInstruction;

  /// Bouton confirmant que l'appareil a été passé au joueur suivant.
  ///
  /// In fr, this message translates to:
  /// **'Prêt'**
  String get readyButton;

  /// Indique qu'un joueur n'a pas encore atteint le score d'entrée en jeu.
  ///
  /// In fr, this message translates to:
  /// **'(pas entré)'**
  String get notEnteredLabel;

  /// Infobulle : le joueur peut barrer son voisin du dessus au tour suivant.
  ///
  /// In fr, this message translates to:
  /// **'À 200 points de barrer le joueur juste au-dessus !'**
  String get opportunityTooltip;

  /// Infobulle : le joueur risque d'être barré par son voisin du dessous au tour suivant.
  ///
  /// In fr, this message translates to:
  /// **'Danger : le joueur juste en dessous n\'est qu\'à 200 points, risque de vous barrer'**
  String get dangerTooltip;

  /// Infobulle expliquant la sanction "tiret" sur la ligne de score courante.
  ///
  /// In fr, this message translates to:
  /// **'Tiret : un second craque barrera le score'**
  String get tiretTooltip;

  /// Infobulle du radar d'un adversaire dans la liste des joueurs : ses lignes de score que le joueur courant barrerait en s'arrêtant sur elles.
  ///
  /// In fr, this message translates to:
  /// **'Scores que la main en cours permettrait de barrer'**
  String get radarTargetsTooltip;

  /// Infobulle de l'écart affiché pour un adversaire quand le joueur courant ne peut plus barrer aucune de ses lignes (son score − total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Écart avec le total de la main en cours'**
  String get radarGapTooltip;

  /// Grille de scores, ligne d'un adversaire : de combien son score devance le total potentiel du joueur courant.
  ///
  /// In fr, this message translates to:
  /// **'{points} devant'**
  String gridGapAhead(int points);

  /// Grille de scores, ligne d'un adversaire : de combien son score est derrière le total potentiel du joueur courant.
  ///
  /// In fr, this message translates to:
  /// **'{points} derrière'**
  String gridGapBehind(int points);

  /// Infobulle indiquant que la ligne de score précédente portait un tiret.
  ///
  /// In fr, this message translates to:
  /// **'Le score précédent portait un tiret'**
  String get previousScoreHadTiretTooltip;

  /// Infobulle de la médaille d'or, sur la ligne du joueur en tête des scores.
  ///
  /// In fr, this message translates to:
  /// **'En tête'**
  String get rankFirstTooltip;

  /// Infobulle de la médaille d'argent, sur la ligne du deuxième joueur au score.
  ///
  /// In fr, this message translates to:
  /// **'2e au score'**
  String get rankSecondTooltip;

  /// Infobulle de la médaille de bronze, sur la ligne du troisième joueur au score.
  ///
  /// In fr, this message translates to:
  /// **'3e au score'**
  String get rankThirdTooltip;

  /// Titre de l'écran expliquant les règles du jeu.
  ///
  /// In fr, this message translates to:
  /// **'Règles du jeu'**
  String get rulesScreenTitle;

  /// Tutoriel du premier lancement : tutorialTitle
  ///
  /// In fr, this message translates to:
  /// **'Tutoriel'**
  String get tutorialTitle;

  /// Tutoriel du premier lancement : tutorialSkip
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get tutorialSkip;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'L\'écran d\'accueil'**
  String get tutorialLessonHome;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Voici l\'écran d\'accueil. Chaque jeton ouvre un écran ; un appui long sur un jeton affiche son nom. Faisons-en le tour.'**
  String get tutorialHomeIntro;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle partie : choisissez les joueurs, humains ou bots, et leur ordre autour de la table, pour jouer sur ce téléphone.'**
  String get tutorialHomeNewGame;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Jouer en ligne : créez un salon et partagez son code, ou rejoignez celui d\'un ami ; chacun joue sur son téléphone.'**
  String get tutorialHomeOnline;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Reprendre : les parties en pause, reprises là où vous les avez laissées. Ce jeton reste inactif tant qu\'il n\'y en a pas.'**
  String get tutorialHomeResume;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Joueurs : les fiches des joueurs, avec leur surnom et leur main (droitier ou gaucher).'**
  String get tutorialHomePlayers;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Parties terminées : revoyez-les coup par coup, avec leur grille, leur courbe et leurs statistiques.'**
  String get tutorialHomeFinished;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Statistiques : les records et le bilan de chaque joueur.'**
  String get tutorialHomeStatistics;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Règles : la règle du jeu, et les leçons de ce tutoriel, à rejouer une à une.'**
  String get tutorialHomeRules;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Paramètres : langue, sons, couleurs des dés, délais et autres réglages.'**
  String get tutorialHomeSettings;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'À propos : la version de l\'application et ses informations.'**
  String get tutorialHomeAbout;

  /// Visite de l'écran d'accueil, première étape du tutoriel au premier affichage (une bulle par jeton, sans ouvrir son écran).
  ///
  /// In fr, this message translates to:
  /// **'Place au jeu : la leçon suivante vous fait jouer votre premier tour.'**
  String get tutorialHomeOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le bot est barré et doit à son tour tenter les 10 000. Vous connaissez maintenant toutes les règles : bonne partie !'**
  String get tutorialFinalOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un brelan de 4 : 10 000 pile ! La prise est automatique.'**
  String get tutorialFinalExact;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'100 : 9600. Dans le dernier tour, pas d\'arrêt possible : relancez.'**
  String get tutorialFinalNoStop;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le bot a atteint 10 000 : c\'est le dernier tour. Pour gagner, il faut l\'égaler, ce qui le barre. S\'arrêter avant est interdit.'**
  String get tutorialFinalIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le bot est barré et retombe à 1500. Atteindre une ligne, même ancienne, d\'un autre joueur la barre aussi.'**
  String get tutorialCollisionOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Deux as : 200. Vous seriez à 2000, le score du bot, en rouge dans son radar. Arrêtez-vous pour le barrer.'**
  String get tutorialCollisionCollide;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Sur la ligne du bot, le radar montre ses scores que vous pourriez barrer : atteindre le même total le fait reculer.'**
  String get tutorialCollisionIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Après un craque, on repart toujours à 5 dés neufs. Une main qui ne pourrait plus être encaissée n\'est jamais proposée.'**
  String get tutorialInheritOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un as : la main vaut 1100. Arrêtez-vous.'**
  String get tutorialInheritStop;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le bot s\'est arrêté à 1000 en laissant 2 dés. Touchez ✓ pour reprendre sa main : vous partez de ses 1000 points.'**
  String get tutorialInheritTake;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Quand un joueur s\'arrête en laissant des dés, le suivant peut les reprendre, avec ses points comme base.'**
  String get tutorialInheritIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'L\'extension vaut pour tout le tour, même pour un 5 (100 au lieu de 50), et s\'efface à la main pleine.'**
  String get tutorialExtensionOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un 2 seul ne vaut rien… sauf ici : après votre brelan de 2, il vaut 100 (en rouge). La main fait 300 : arrêtez-vous.'**
  String get tutorialExtensionExtended;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un brelan de 2 : 200. Relancez les 2 derniers dés.'**
  String get tutorialExtensionBrelan;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Après un brelan d\'une valeur, un dé seul de la même valeur, plus tard dans le tour, vaut 100 points.'**
  String get tutorialExtensionIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un craque marque la ligne d\'un trait ; un second la barre. À 0, un craque ne coûte rien.'**
  String get tutorialBustOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Second craque : la ligne 1500 est barrée, vous retombez à 500, votre score précédent. Appuyez sur ✓.'**
  String get tutorialBustBarred;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Votre ligne porte un trait : un second craque la barrerait. Lancez quand même.'**
  String get tutorialBustRollAgain;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Craqué ! La main est perdue, et votre ligne de 1500 reçoit un petit trait. Appuyez sur ✓.'**
  String get tutorialBustTiret;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un lancer qui ne rapporte rien est un craque : la main en cours est perdue. Vous avez 1500 points.'**
  String get tutorialBustIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Retenez : jamais d\'arrêt sur un total qui finit par 50, et une main pleine se relance toujours.'**
  String get tutorialHotDiceOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'500 : assez pour entrer, et pas de 50 à la fin. Arrêtez-vous.'**
  String get tutorialHotDiceStop;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Deux 5, mais facultatifs : ce bouton propose d\'en garder 0, 1 ou 2, avec le total que vous auriez. Avec les deux, 550 finirait en 50 : impossible de s\'arrêter. Gardez-en un seul.'**
  String get tutorialHotDiceFives;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Un brelan de 3 : 300, la main monte à 450. Tous les dés ont servi : main pleine ! Le liseré de la main montre le total que vous auriez ; on relance les 5 dés, sans pouvoir s\'arrêter.'**
  String get tutorialHotDiceFullHand;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'L\'as et le 5 sont gardés : la main vaut 150. Relancez les 3 autres dés.'**
  String get tutorialHotDiceKept;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Quand tous les dés rapportent, c\'est la main pleine : on relance les 5. Et un 5 seul est parfois facultatif.'**
  String get tutorialHotDiceIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'700 points encaissés : vous êtes dans la partie ! Ensuite, chaque tour devra rapporter au moins 200 points.'**
  String get tutorialBasicsOutro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Trois 6 : un brelan vaut 100 fois sa valeur, ici 600 (trois as : 1000). La main vaut 700, assez pour entrer : appuyez sur la main pour vous arrêter.'**
  String get tutorialBasicsBrelan;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Seuls l\'as (100) et le 5 (50) rapportent seuls : l\'as est mis de côté. Pour entrer dans la partie, il faut 500 points en un tour : relancez les 4 autres dés.'**
  String get tutorialBasicsAce;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans Le 10000 ! Le but : atteindre exactement 10 000 points. À chaque tour, on lance 5 dés et on met de côté ceux qui rapportent.'**
  String get tutorialBasicsIntro;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le dernier tour'**
  String get tutorialLessonFinalRound;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Barrer un joueur'**
  String get tutorialLessonCollision;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'La main héritée'**
  String get tutorialLessonInheritedHand;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'L\'extension'**
  String get tutorialLessonExtension;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Le craque'**
  String get tutorialLessonBust;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'La main pleine'**
  String get tutorialLessonHotDice;

  /// Leçon du tutoriel : titre ou texte d'une bulle (voir lib/game/tutorial.dart).
  ///
  /// In fr, this message translates to:
  /// **'Les bases'**
  String get tutorialLessonBasics;

  /// Bulle du tutoriel pendant que le bot joue.
  ///
  /// In fr, this message translates to:
  /// **'Au tour du bot : il joue seul.'**
  String get tutorialBotTurn;

  /// Bulle du tutoriel sur le bouton de lancer.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur le bouton de lancer.'**
  String get tutorialRollPrompt;

  /// Premier choix de la liste des leçons : tout le parcours, leçon après leçon.
  ///
  /// In fr, this message translates to:
  /// **'Tout le parcours'**
  String get tutorialWholePath;

  /// Titre de la liste des leçons du tutoriel.
  ///
  /// In fr, this message translates to:
  /// **'Leçons du tutoriel'**
  String get tutorialLessonsTitle;

  /// Bouton de la bulle de fin d'une leçon, quand une autre suit.
  ///
  /// In fr, this message translates to:
  /// **'Leçon suivante'**
  String get tutorialNextLesson;

  /// Titre de l'écran de jeu pendant une leçon du tutoriel.
  ///
  /// In fr, this message translates to:
  /// **'Leçon {number}/{total} : {title}'**
  String tutorialLessonCounter(int number, int total, String title);

  /// No description provided for @tutorialPlayerName.
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get tutorialPlayerName;

  /// Tutoriel du premier lancement : tutorialNext
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get tutorialNext;

  /// Tutoriel du premier lancement : tutorialFinish
  ///
  /// In fr, this message translates to:
  /// **'Commencer à jouer'**
  String get tutorialFinish;

  /// Tutoriel du premier lancement : tutorialReplayButton
  ///
  /// In fr, this message translates to:
  /// **'Leçons du tutoriel'**
  String get tutorialReplayButton;

  /// Titre de la section "but du jeu" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'But du jeu'**
  String get rulesGoalTitle;

  /// Texte de la section "but du jeu" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Atteindre exactement 10 000 points. Dépasser ne compte pas.'**
  String get rulesGoalBody;

  /// Titre de la section "déroulement d'un tour" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Comment se joue un tour'**
  String get rulesTurnTitle;

  /// Texte de la section "déroulement d'un tour" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Vous lancez 5 dés, mettez de côté au moins un dé qui rapporte, puis vous relancez les dés restants ou vous vous arrêtez et encaissez. Si un lancer ne rapporte rien, c\'est un craque : vous perdez ce que vous aviez accumulé pendant ce tour.'**
  String get rulesTurnBody;

  /// Titre de la section "ce qui rapporte des points" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui rapporte des points'**
  String get rulesScoringTitle;

  /// Texte de la section "ce qui rapporte des points" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'• Un as isolé : 100 points. Un 5 isolé : 50 points. Les autres valeurs isolées (2, 3, 4, 6) ne rapportent rien.\n• Un brelan : la valeur du dé × 100 (trois 6 valent 600), sauf trois as qui valent 1000.\n• Un carré : 1000 points de plus que le brelan correspondant (quatre 6 valent 1600, quatre as 2000).\n• Cinq dés identiques valent la valeur × 1000. Cinq as (la quinte d\'as) valent directement 10 000 points : la victoire immédiate.\n• Une suite de 5 (as-2-3-4-5 ou 2-3-4-5-6) vaut 500 points.'**
  String get rulesScoringBody;

  /// Titre de la section "craque" (bust) de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Craque et barré'**
  String get rulesBustTitle;

  /// Texte de la section "craque" (bust) de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Un craque met un tiret sur votre ligne de score. S\'il y en avait déjà un, la ligne est barrée et vous retombez à votre score précédent. Si vous atteignez le même total qu\'un autre joueur, c\'est lui qui est barré.'**
  String get rulesBustBody;

  /// Titre de la section "seuil d'entrée" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Pour s\'arrêter'**
  String get rulesEntryTitle;

  /// Texte de la section "seuil d'entrée" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'• Il faut au moins 500 points pour entrer dans la partie, puis au moins 200 par tour.\n• Vous ne pouvez jamais vous arrêter sur un total de tour qui finit par 50 (250, 450…).\n• Si tous vos dés comptent (« dés chauds »), vous devez relancer les 5.'**
  String get rulesEntryBody;

  /// Titre de la section "règle d'extension" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'La règle d\'extension'**
  String get rulesExtensionTitle;

  /// Texte de la section "règle d'extension" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Une fois un brelan ou un carré encaissé, tout dé isolé de la même valeur plus tard dans le tour vaut 100, y compris un 5. Cela disparaît aux dés chauds.'**
  String get rulesExtensionBody;

  /// Titre de la section "héritage des dés" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Hériter des dés du joueur précédent'**
  String get rulesInheritTitle;

  /// Texte de la section "héritage des dés" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Si vous vous arrêtez avec des dés non lancés, le joueur suivant peut reprendre ces dés et votre score comme base, ou repartir à 5 dés neufs. Après un craque, il repart toujours à 5 dés neufs.'**
  String get rulesInheritBody;

  /// Titre de la section "victoire" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'10 000 pile et dernier tour'**
  String get rulesVictoryTitle;

  /// Texte de la section "victoire" de l'écran des règles.
  ///
  /// In fr, this message translates to:
  /// **'Dès qu\'un lancer permet d\'atteindre exactement 10 000, la prise est automatique et le tour s\'arrête. Les autres joueurs ont alors un dernier tour pour égaler ce score : on ne peut plus s\'y arrêter sous 10 000, il faut l\'égaler ou craquer. Si un autre joueur atteint aussi 10 000 pile, il barre le premier et un nouveau dernier tour recommence autour de lui.\nCas particulier : une main pleine qui tombe pile sur 10 000 est un craque, car elle oblige à relancer. Seule la quinte d\'as gagne.'**
  String get rulesVictoryBody;

  /// Bouton de l'accueil qui ouvre les parties en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Jouer en ligne'**
  String get onlinePlayButton;

  /// Bouton de l'accueil, affiché quand une partie en ligne est en cours : on y retrouve sa place.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la partie en ligne'**
  String get onlineResumeButton;

  /// Titre de l'écran d'entrée des parties en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Partie en ligne'**
  String get onlineTitle;

  /// Bouton qui crée un salon de partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Créer un salon'**
  String get onlineCreateButton;

  /// Bouton qui rejoint le salon dont on a saisi le code.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get onlineJoinButton;

  /// Champ où l'on saisit le code d'un salon, et titre du code affiché dans le salon.
  ///
  /// In fr, this message translates to:
  /// **'Code du salon'**
  String get onlineCodeLabel;

  /// Séparateur entre « créer un salon » et « rejoindre un salon ».
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get onlineOrDivider;

  /// Aide sous le code du salon.
  ///
  /// In fr, this message translates to:
  /// **'Donnez ce code aux autres joueurs pour qu\'ils vous rejoignent.'**
  String get onlineShareHint;

  /// Bouton du salon qui ouvre la feuille de partage du système pour envoyer le code.
  ///
  /// In fr, this message translates to:
  /// **'Partager le code'**
  String get onlineShareButton;

  /// Texte envoyé par la feuille de partage (WhatsApp, SMS...) ; code = code du salon, link = lien d'invitation qui ouvre l'application.
  ///
  /// In fr, this message translates to:
  /// **'Petite partie de 10 000 rapide ?\n\n* Code du salon pour rejoindre ma partie: {code}\n\n{link}'**
  String onlineShareMessage(String code, String link);

  /// Titre de la liste des joueurs d'un salon ; count = présents, max = places.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs ({count}/{max})'**
  String onlinePlayersHeader(int count, int max);

  /// Étiquette du joueur qui a créé le salon : lui seul règle l'ordre et lance la partie.
  ///
  /// In fr, this message translates to:
  /// **'Hôte'**
  String get onlineHostBadge;

  /// Étiquette d'un joueur dont la connexion est coupée.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecté'**
  String get onlineDisconnectedBadge;

  /// Explication sous le bouton de lancement désactivé, dans un salon.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 2 joueurs, tous connectés.'**
  String get onlineNeedTwoPlayers;

  /// Message d'un joueur qui n'est pas l'hôte, dans un salon.
  ///
  /// In fr, this message translates to:
  /// **'En attente du lancement par l\'hôte…'**
  String get onlineWaitingForHost;

  /// Titre de la popup d'accueil qui propose de rejoindre la partie en ligne en cours.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la partie en ligne ?'**
  String get onlineResumeDialogTitle;

  /// Texte de la popup d'accueil qui propose de rejoindre la partie en ligne en cours.
  ///
  /// In fr, this message translates to:
  /// **'Une partie en ligne est en cours. Voulez-vous la rejoindre ?'**
  String get onlineResumeDialogMessage;

  /// Troisième choix de la confirmation de sortie d'une partie en ligne : garder sa place et y revenir plus tard.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get onlinePauseButton;

  /// Bouton qui quitte le salon ou la partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get onlineLeaveButton;

  /// Titre de la confirmation avant de quitter.
  ///
  /// In fr, this message translates to:
  /// **'Quitter la partie en ligne ?'**
  String get onlineLeaveConfirmTitle;

  /// Corps de la confirmation avant de quitter.
  ///
  /// In fr, this message translates to:
  /// **'Dans une partie commencée, votre place restera vide et la partie attendra votre retour.'**
  String get onlineLeaveConfirmBody;

  /// Corps de la confirmation de départ d'une partie en ligne en cours, quand le serveur fait reprendre le siège par un bot.
  ///
  /// In fr, this message translates to:
  /// **'Vous quittez le salon : un bot jouera à votre place jusqu\'à la fin de la partie.'**
  String get onlineLeaveGameBody;

  /// Bouton inactif du résultat du tirage en ligne, pour les joueurs qui ne commencent pas : ils attendent que le premier joueur lance la partie.
  ///
  /// In fr, this message translates to:
  /// **'En attente du début de la partie'**
  String get onlineDiceOffWaitingStart;

  /// Entrée de l'historique quand un joueur en ligne quitte la partie et qu'un bot du serveur le remplace (précédée du blason du joueur).
  ///
  /// In fr, this message translates to:
  /// **'a quitté la partie : un bot joue à sa place'**
  String get logPlayerReplacedByBot;

  /// Infobulle de l'icône robot sur la ligne d'un joueur en ligne parti, remplacé par un bot.
  ///
  /// In fr, this message translates to:
  /// **'Joué par un bot (joueur parti)'**
  String get botSeatTooltip;

  /// Bouton de l'écran de fin d'une partie en ligne : proposer une revanche aux autres joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get rematchButton;

  /// Carte de vote de l'écran de fin : qui propose la revanche.
  ///
  /// In fr, this message translates to:
  /// **'{name} propose une revanche'**
  String rematchProposal(String name);

  /// Carte de vote de l'écran de fin, après ma proposition ou mon acceptation.
  ///
  /// In fr, this message translates to:
  /// **'En attente des autres joueurs…'**
  String get rematchWaiting;

  /// Temps restant pour répondre à la revanche, en secondes.
  ///
  /// In fr, this message translates to:
  /// **'{seconds} s'**
  String rematchSecondsLeft(int seconds);

  /// Bouton : accepter la revanche.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get rematchAccept;

  /// Bouton : refuser la revanche (on quitte alors le salon).
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get rematchRefuse;

  /// Message à l'accueil après avoir refusé la revanche ou ne pas y avoir répondu à temps.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez quitté le salon : pas de revanche pour vous.'**
  String get rematchExcludedNotice;

  /// Message à l'accueil quand la revanche n'a pas eu lieu, faute d'au moins deux joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Pas de revanche : il faut au moins deux joueurs.'**
  String get rematchCancelledNotice;

  /// Affiché pendant l'ouverture de la connexion.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au serveur…'**
  String get onlineConnecting;

  /// Bandeau affiché quand la connexion au serveur est coupée.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue, reconnexion…'**
  String get onlineReconnecting;

  /// Bandeau affiché quand un joueur n'est pas revenu à temps.
  ///
  /// In fr, this message translates to:
  /// **'Partie suspendue : un joueur est absent depuis trop longtemps.'**
  String get onlineSuspended;

  /// Affiché à la place des commandes pendant le tour d'un autre joueur, en ligne.
  ///
  /// In fr, this message translates to:
  /// **'{playerName} joue…'**
  String onlineWaitingFor(String playerName);

  /// Sous le dé de lancer, quand un autre joueur (bot, joueur en ligne) vient de reprendre la main héritée et n'a pas encore lancé.
  ///
  /// In fr, this message translates to:
  /// **'{playerName} reprend'**
  String actionTakesOver(String playerName);

  /// Sous le dé de lancer, quand un autre joueur (bot, joueur en ligne) vient de refuser la main héritée et repart avec cinq dés neufs.
  ///
  /// In fr, this message translates to:
  /// **'{playerName} nouvelle main'**
  String actionNewHand(String playerName);

  /// Sous le dé Stop de la barre d'action : s'arrêter et encaisser les points de la main courante.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser'**
  String get actionBank;

  /// Sous le dé de recyclage de la barre d'action : choisir combien de 5 garder.
  ///
  /// In fr, this message translates to:
  /// **'Échanger'**
  String get actionExchange;

  /// Bouton qui passe du résultat du tirage au sort à la partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get onlineDiceOffContinue;

  /// Erreur : la connexion n'a pas pu s'ouvrir.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable.'**
  String get onlineErrorUnreachable;

  /// Erreur : code de salon inconnu.
  ///
  /// In fr, this message translates to:
  /// **'Aucun salon avec ce code.'**
  String get onlineErrorRoomNotFound;

  /// Erreur : plus de place dans le salon.
  ///
  /// In fr, this message translates to:
  /// **'Ce salon est complet.'**
  String get onlineErrorRoomFull;

  /// Erreur : on ne rejoint pas une partie commencée.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie a déjà commencé.'**
  String get onlineErrorGameStarted;

  /// Erreur : le serveur limite le rythme des demandes.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives : réessayez dans un instant.'**
  String get onlineErrorRateLimited;

  /// Erreur : le jeton de reprise n'est plus valable.
  ///
  /// In fr, this message translates to:
  /// **'Votre place dans ce salon n\'existe plus.'**
  String get onlineErrorBadToken;

  /// Erreur : version du protocole incompatible.
  ///
  /// In fr, this message translates to:
  /// **'Mettez l\'application à jour pour jouer en ligne.'**
  String get onlineErrorUnsupportedVersion;

  /// Erreur de repli des parties en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get onlineErrorGeneric;

  /// Titre de l'écran et de la section du profil de l'utilisateur de l'appareil (sa fiche joueur).
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfileTitle;

  /// Titre de l'écran de création du profil, au premier lancement.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get myProfileWelcomeTitle;

  /// Explication de l'écran de création du profil, au premier lancement.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre profil : votre nom, un surnom si vous voulez, et la main avec laquelle vous jouez. En ligne, les autres joueurs verront votre surnom, ou votre nom si vous n\'en avez pas.'**
  String get myProfileWelcomeMessage;

  /// Invite à choisir sa fiche parmi les joueurs existants, sur l'écran de création du profil.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déjà dans la liste des joueurs ? Touchez votre nom.'**
  String get myProfileExistingPrompt;

  /// Bouton qui ouvre la création de la fiche de l'utilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon profil'**
  String get myProfileCreateButton;

  /// Bouton qui ouvre l'édition du profil de l'utilisateur (réglages, jeu en ligne).
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get myProfileEditButton;

  /// Marque posée sur la fiche de l'utilisateur dans la liste des joueurs.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get myProfileBadge;

  /// Nom sous lequel l'utilisateur apparaît en ligne (surnom de son profil, sinon son nom).
  ///
  /// In fr, this message translates to:
  /// **'Vous jouez sous le nom « {name} »'**
  String onlinePlayingAs(String name);

  /// Erreur : le nom du profil ne passe pas les règles du serveur pour un pseudo en ligne.
  ///
  /// In fr, this message translates to:
  /// **'En ligne, votre surnom (ou votre nom) doit faire 20 caractères au plus, sans caractère invisible.'**
  String get onlineNameInvalidError;

  /// Réglage choisissant le bruit d'un lancer de dés (section Sons).
  ///
  /// In fr, this message translates to:
  /// **'Bruit des dés'**
  String get settingsDiceSoundLabel;

  /// Bruit des dés : de vrais lancers enregistrés, selon le nombre de dés.
  ///
  /// In fr, this message translates to:
  /// **'Réaliste'**
  String get settingsDiceSoundRealistic;

  /// Bruit des dés : le son synthétique d'origine, le même pour tous les lancers.
  ///
  /// In fr, this message translates to:
  /// **'Synthétique'**
  String get settingsDiceSoundSynthetic;

  /// Nom de l'émotion « songeur » (bouton d'émotion en ligne, lu par les lecteurs d'écran).
  ///
  /// In fr, this message translates to:
  /// **'Songeur'**
  String get emoteThoughtful;

  /// Nom de l'émotion « mort de rire » (identifiant `mocking`, gardé pour le protocole).
  ///
  /// In fr, this message translates to:
  /// **'Mort de rire'**
  String get emoteMocking;

  /// Nom de l'émotion « dévasté ».
  ///
  /// In fr, this message translates to:
  /// **'Dévasté'**
  String get emoteDevastated;

  /// Nom de l'émotion « câlin » (identifiant `joyful`, gardé pour le protocole).
  ///
  /// In fr, this message translates to:
  /// **'Câlin'**
  String get emoteJoyful;

  /// Phrase de l'émotion fâché (d'abord songeur, puis dévasté ; identifiant gardé) : on soupçonne un coup de chance trop beau.
  ///
  /// In fr, this message translates to:
  /// **'Comme de par hasard...'**
  String get emotePhraseCoincidence;

  /// Phrase moqueuse : un 5 seul qu'on est obligé de garder.
  ///
  /// In fr, this message translates to:
  /// **'Cinq qui colle !'**
  String get emotePhraseStickyFive;

  /// Phrase moqueuse : une main pleine qui ne rapporte finalement rien (jeu de mots).
  ///
  /// In fr, this message translates to:
  /// **'Main pleine, main vaine !'**
  String get emotePhraseFullHandEmptyHand;

  /// Phrase moqueuse : dicton du jeu, on ne reprend jamais une main de 1000.
  ///
  /// In fr, this message translates to:
  /// **'On ne reprend jamais sur un 1000 !'**
  String get emotePhraseNeverTakeA1000;

  /// Phrase de l'émotion dévasté.
  ///
  /// In fr, this message translates to:
  /// **'Juste pas possible !'**
  String get emotePhraseNoWay;

  /// Cri de dépit de l'émotion dévasté.
  ///
  /// In fr, this message translates to:
  /// **'Aaaaaarg !'**
  String get emotePhraseArgh;

  /// Salutation de l'émotion câlin.
  ///
  /// In fr, this message translates to:
  /// **'Salut !'**
  String get emotePhraseHello;

  /// Cri de joie de l'émotion câlin, retiré du menu : seulement affiché quand une app plus ancienne l'envoie.
  ///
  /// In fr, this message translates to:
  /// **'Yes !'**
  String get emotePhraseYes;

  /// Phrase de l'émotion mort de rire : l'autre a trop tenté sa chance et a tout perdu.
  ///
  /// In fr, this message translates to:
  /// **'La gourmandise est un vilain défaut !'**
  String get emotePhraseTooGreedy;

  /// Phrase de l'émotion songeur : on soupçonne une chance trop belle.
  ///
  /// In fr, this message translates to:
  /// **'Un peu trop de chance...'**
  String get emotePhraseTooLucky;

  /// Phrase de l'émotion songeur : l'autre semble foncer droit sur les 10000 (« sec » : d'un coup, sans détour).
  ///
  /// In fr, this message translates to:
  /// **'En mode 10000 sec'**
  String get emotePhraseDryTenThousand;

  /// Phrase de l'émotion fâché (d'abord dévasté, identifiant gardé) : « veinard, va ! », dit d'un adversaire chanceux.
  ///
  /// In fr, this message translates to:
  /// **'Veinard va !'**
  String get emotePhraseLucky;

  /// Souhait de l'émotion câlin.
  ///
  /// In fr, this message translates to:
  /// **'Bonne chance !'**
  String get emotePhraseGoodLuck;

  /// Remerciement de l'émotion câlin.
  ///
  /// In fr, this message translates to:
  /// **'Merci'**
  String get emotePhraseThanks;

  /// Phrase de l'émotion câlin : on s'excuse de devoir quitter la partie.
  ///
  /// In fr, this message translates to:
  /// **'Désolé mais je dois partir'**
  String get emotePhraseSorryMustGo;

  /// Nom de l'émotion « fâché » (seconde série, identifiant `angry`).
  ///
  /// In fr, this message translates to:
  /// **'Fâché'**
  String get emoteAngry;

  /// Nom de l'émotion « soulagé » (seconde série, identifiant `relieved`).
  ///
  /// In fr, this message translates to:
  /// **'Soulagé'**
  String get emoteRelieved;

  /// Phrase de l'émotion songeur : on ne comprend pas le coup que l'autre vient de jouer.
  ///
  /// In fr, this message translates to:
  /// **'Mais quel est ce choix étrange ?'**
  String get emotePhraseStrangeChoice;

  /// Phrase de l'émotion songeur : beaucoup d'efforts (ou de lancers) pour un bien maigre résultat.
  ///
  /// In fr, this message translates to:
  /// **'Tout ça pour ça !'**
  String get emotePhraseAllThatForThis;

  /// Phrase de l'émotion songeur : le joueur qui a la main tarde à jouer.
  ///
  /// In fr, this message translates to:
  /// **'Y a quelqu\'un ?'**
  String get emotePhraseAnyoneThere;

  /// Phrase de l'émotion songeur : la partie traîne en longueur.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie est interminable...'**
  String get emotePhraseEndlessGame;

  /// Phrase de l'émotion mort de rire : l'autre ne marque qu'avec des 5.
  ///
  /// In fr, this message translates to:
  /// **'Tout par les cinq !'**
  String get emotePhraseAllByFives;

  /// Phrase de l'émotion mort de rire : un coup joué avec panache (souvent ironique).
  ///
  /// In fr, this message translates to:
  /// **'Avec panache !'**
  String get emotePhraseWithPanache;

  /// Phrase de l'émotion mort de rire : on se moque d'un adversaire timide.
  ///
  /// In fr, this message translates to:
  /// **'Petit joueur !'**
  String get emotePhraseSmallPlayer;

  /// Phrase de l'émotion mort de rire : un simple éclat de rire.
  ///
  /// In fr, this message translates to:
  /// **'Haha !'**
  String get emotePhraseHaha;

  /// Phrase de l'émotion dévasté : c'est vraiment trop injuste.
  ///
  /// In fr, this message translates to:
  /// **'C\'est vraiment trop injuste'**
  String get emotePhraseUnfair;

  /// Phrase de l'émotion soulagé.
  ///
  /// In fr, this message translates to:
  /// **'Ouf !'**
  String get emotePhrasePhew;

  /// Phrase de l'émotion soulagé : enfin !
  ///
  /// In fr, this message translates to:
  /// **'Enfin !'**
  String get emotePhraseAtLast;

  /// Phrase de l'émotion soulagé : on l'a échappé belle.
  ///
  /// In fr, this message translates to:
  /// **'C\'était chaud !'**
  String get emotePhraseCloseCall;

  /// Phrase de l'émotion soulagé : une offre qu'on ne refuse pas.
  ///
  /// In fr, this message translates to:
  /// **'Ça ne se refuse pas'**
  String get emotePhraseNoRefuse;

  /// Phrase de l'émotion soulagé : ça vaut le coup d'essayer.
  ///
  /// In fr, this message translates to:
  /// **'Ça se tente'**
  String get emotePhraseWorthTrying;

  /// Phrase de l'émotion câlin : bien joué.
  ///
  /// In fr, this message translates to:
  /// **'Bien joué'**
  String get emotePhraseWellPlayed;

  /// Phrase de l'émotion câlin : on s'excuse (sans devoir partir).
  ///
  /// In fr, this message translates to:
  /// **'Désolé'**
  String get emotePhraseSorry;

  /// Barre qui ouvre l'historique (le journal) d'une partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get gameHistoryBar;

  /// Bandeau de l'accueil quand un build plus récent est arrivé sur le store (Google Play ou TestFlight).
  ///
  /// In fr, this message translates to:
  /// **'Une nouvelle version est disponible ({version}, build {build}).'**
  String updateAvailableMessage(String version, int build);

  /// Bouton du bandeau de mise à jour : ouvre Google Play ou TestFlight.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get updateNowButton;

  /// Bouton du bandeau de mise à jour : n'en reparle plus pour ce build.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get updateLaterButton;

  /// Titre de la section des réglages qui choisit l'apparence (thème sombre ou clair).
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get settingsThemeTitle;

  /// Le thème sombre (feutre vert profond).
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// Le thème clair (feutre sauge pâle).
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// Titre de l'écran proposé au premier lancement pour choisir le thème.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre thème'**
  String get themeChoiceTitle;

  /// Sous-titre de cet écran : le choix reste modifiable dans les réglages.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez le modifier plus tard dans les réglages.'**
  String get themeChoiceMessage;

  /// Bouton qui valide le thème choisi et poursuit le lancement.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get themeChoiceContinue;

  /// Infobulle du bouton de recyclage : chaque tap rend un 5 de plus au lieu de le garder.
  ///
  /// In fr, this message translates to:
  /// **'Choisir combien de 5 garder'**
  String get exchangeFivesTooltip;

  /// Entrée de la bulle du bouton de recyclage : combien de 5 garder (suivie du total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Ignorer le cinq'**
  String get exchangeIgnoreOne;

  /// Entrée de la bulle du bouton de recyclage : combien de 5 garder (suivie du total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Ignorer tous les cinq'**
  String get exchangeIgnoreAll;

  /// Entrée de la bulle du bouton de recyclage : combien de 5 garder (suivie du total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Garder le cinq'**
  String get exchangeKeepOne;

  /// Entrée de la bulle du bouton de recyclage : combien de 5 garder (suivie du total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Garder un seul cinq'**
  String get exchangeKeepSingle;

  /// Entrée de la bulle du bouton de recyclage : combien de 5 garder (suivie du total potentiel).
  ///
  /// In fr, this message translates to:
  /// **'Garder tous les cinq'**
  String get exchangeKeepAll;

  /// Entrée de la bulle du bouton de recyclage : garder {count} des 5 (plus de deux 5 déclinables, rare).
  ///
  /// In fr, this message translates to:
  /// **'Garder {count} cinq'**
  String exchangeKeepCount(int count);

  /// Titre de la section de sauvegarde des données, dans les paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde des données'**
  String get backupSectionTitle;

  /// Phrase d'explication sous le titre de la section de sauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Exportez vos parties, vos joueurs et vos paramètres dans un fichier protégé par un mot de passe, puis restaurez-le sur ce téléphone ou sur un autre.'**
  String get backupSectionHint;

  /// Bouton qui lance l'export des données.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get backupExportButton;

  /// Bouton qui lance la restauration d'une sauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Importer une sauvegarde'**
  String get backupImportButton;

  /// Titre de la boîte de dialogue où l'on choisit le mot de passe de l'export.
  ///
  /// In fr, this message translates to:
  /// **'Protéger la sauvegarde'**
  String get backupExportTitle;

  /// Explique que le mot de passe est la seule clef du fichier, n'est enregistré nulle part, et qu'il vaut mieux le garder dans le gestionnaire de mots de passe.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe : c\'est la seule clef du fichier. Il n\'est enregistré nulle part, et sans lui la sauvegarde est irrécupérable. Enregistrez-le dans le gestionnaire de mots de passe de votre téléphone quand il vous le propose.'**
  String get backupExportExplain;

  /// Libellé du champ d'identifiant (fixe, "TenK") : il sert au gestionnaire de mots de passe à ranger le mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get backupAccountLabel;

  /// Libellé du champ de mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get backupPasswordLabel;

  /// Libellé du champ de confirmation du mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get backupPasswordConfirmLabel;

  /// Erreur : mot de passe trop court, {min} est le minimum de caractères.
  ///
  /// In fr, this message translates to:
  /// **'Au moins {min} caractères.'**
  String backupPasswordTooShort(int min);

  /// Erreur : la confirmation ne correspond pas au mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe sont différents.'**
  String get backupPasswordMismatch;

  /// Bouton qui valide le mot de passe et exporte.
  ///
  /// In fr, this message translates to:
  /// **'Exporter'**
  String get backupExportConfirm;

  /// Titre de la boîte de dialogue de restauration (mot de passe et mode).
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get backupImportTitle;

  /// Choix de restauration : fusionner avec les données actuelles.
  ///
  /// In fr, this message translates to:
  /// **'Fusionner'**
  String get backupImportModeMerge;

  /// Explication du mode fusion.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute les parties et les joueurs qui manquent. Les paramètres du fichier remplacent les actuels.'**
  String get backupImportModeMergeHint;

  /// Choix de restauration : tout remplacer.
  ///
  /// In fr, this message translates to:
  /// **'Tout remplacer'**
  String get backupImportModeReplace;

  /// Explication du mode remplacement (destructif).
  ///
  /// In fr, this message translates to:
  /// **'Efface les parties, les joueurs et les paramètres actuels pour installer ceux du fichier.'**
  String get backupImportModeReplaceHint;

  /// Bouton qui valide le mot de passe et restaure.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer'**
  String get backupImportConfirm;

  /// Erreur : le mot de passe ne déchiffre pas le fichier (ou le fichier a été modifié).
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect, ou fichier modifié.'**
  String get backupWrongPassword;

  /// Erreur : le fichier choisi n'est pas une sauvegarde de l'app.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une sauvegarde de TenK.'**
  String get backupNotABackup;

  /// Erreur : sauvegarde faite par une version de l'app plus récente.
  ///
  /// In fr, this message translates to:
  /// **'Cette sauvegarde vient d\'une version plus récente de TenK. Mettez l\'application à jour.'**
  String get backupTooNew;

  /// Erreur : sauvegarde déchiffrée mais illisible.
  ///
  /// In fr, this message translates to:
  /// **'La sauvegarde est illisible.'**
  String get backupCorrupted;

  /// Erreur : la restauration est refusée tant qu'une partie est en cours.
  ///
  /// In fr, this message translates to:
  /// **'Terminez ou quittez la partie en cours avant de restaurer une sauvegarde.'**
  String get backupBlockedByGame;

  /// Message après un export réussi.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde exportée.'**
  String get backupExported;

  /// Bilan d'une restauration : nombre de parties ({games}) et de joueurs ({profiles}) ajoutés.
  ///
  /// In fr, this message translates to:
  /// **'Données restaurées : {games} parties, {profiles} joueurs.'**
  String backupRestored(int games, int profiles);

  /// Erreur générique d'export ou de restauration.
  ///
  /// In fr, this message translates to:
  /// **'L\'opération a échoué.'**
  String get backupFailed;

  /// Texte d'attente pendant le calcul du chiffrement (plusieurs secondes).
  ///
  /// In fr, this message translates to:
  /// **'Calcul en cours…'**
  String get backupWorking;

  /// Bouton OK du bilan de restauration.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get backupOk;

  /// Bouton du dialogue "À propos" qui ouvre l'écran des remerciements, et titre de cet écran.
  ///
  /// In fr, this message translates to:
  /// **'Remerciements'**
  String get acknowledgementsButton;

  /// Bouton du dialogue "À propos" qui ouvre la fenêtre des crédits (les bibliothèques utilisées), et titre de cette fenêtre.
  ///
  /// In fr, this message translates to:
  /// **'Crédits'**
  String get creditsButton;

  /// Texte de l'écran des remerciements, avant la liste des pseudos des beta-testeurs de la première heure (les noms eux-mêmes ne se traduisent pas).
  ///
  /// In fr, this message translates to:
  /// **'Un grand merci à tous les bêta-testeurs de la première heure pour leurs remarques et conseils, en particulier :'**
  String get acknowledgementsIntro;

  /// Texte de la popup qui s'ouvre quand on rejoint un salon dont la partie a déjà commencé (son titre est onlineErrorGameStarted) : propose de la regarder en spectateur.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous regarder la partie en cours ?'**
  String get onlineWatchPrompt;

  /// Titre de la fenêtre qui liste les spectateurs d'une partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Spectateurs'**
  String get onlineSpectatorsTitle;

  /// Nom accessible (et info-bulle) du compteur « 👁 N » des spectateurs d'une partie en ligne.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} spectateur} other{{count} spectateurs}}'**
  String onlineSpectatorsCount(int count);

  /// Bandeau de l'écran de jeu quand on regarde une partie en ligne sans y jouer.
  ///
  /// In fr, this message translates to:
  /// **'Vous regardez cette partie.'**
  String get onlineSpectatingBanner;

  /// Message à l'accueil quand la partie qu'on regardait en spectateur s'arrête : tous ses joueurs l'ont quittée.
  ///
  /// In fr, this message translates to:
  /// **'Tous les joueurs ont quitté la partie.'**
  String get onlineSpectatedGameClosedNotice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'de',
    'en',
    'es',
    'fi',
    'fr',
    'it',
    'nb',
    'pt',
    'ro',
    'sv',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nb':
      return AppLocalizationsNb();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
