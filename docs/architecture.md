# Architecture de Le 10000 (TenK)

![Diagramme de classes](architecture/class-diagram.png)

> Source éditable : [`architecture/class-diagram.drawio`](architecture/class-diagram.drawio).
> Le PNG embarque le diagramme : il se rouvre et se ré-édite directement dans
> draw.io, sans le `.drawio`.

## Trois couches, et pourquoi elles sont étanches

Le découpage n'est pas décoratif : il vient de la nature du jeu. Le règlement du
10000 est régional et truffé de cas limites (main pleine, règle d'extension,
tiret, barrage, victoire à 10000 pile) qu'on ne peut pas vérifier à l'œil dans
une interface. D'où la séparation :

- **`lib/game` — le moteur.** Dart pur, *zéro import Flutter*. C'est ce qui
  permet de le tester exhaustivement en isolation : la quasi-totalité des
  subtilités de règles se prouve par des tests unitaires sans widget.
- **`lib/state` — la couche d'état.** Notifiers Riverpod. Seul pont autorisé
  entre le moteur et l'interface, et seul endroit qui connaît à la fois les deux.
- **`lib/ui` — Flutter.** N'importe jamais d'interne moteur dont il n'a pas
  besoin pour afficher.

Sur le diagramme, aucune flèche ne relie directement l'UI au moteur : elles
passent toutes par les providers. C'est l'invariant à préserver.

Le losange (◆) se lit du côté du **tout** : `GameEngine ◆── Player` veut dire que
le moteur possède ses joueurs.

## Le moteur (bleu)

**Tout y est immuable.** Chaque transition renvoie une nouvelle instance plutôt
que de muter l'existante. Ce n'est pas un réflexe de style : c'est ce qui rend
une partie rejouable à l'identique.

- **`GameEngine`** orchestre la partie : rotation des joueurs, héritage des dés
  entre tours, condition de victoire. Ses transitions (`startTurn`, `roll`,
  `applyKeep`, `bank`, `endBustedTurn`) sont les seules portes d'entrée.
  **`roll` prononce le craque dès le lancer** quand rien ne peut plus le
  sauver — dépassement de 10000, ou main pleine tombant pile sur 10000 — les
  dés restant affichables le temps de les révéler ; `applyKeep` garde les mêmes
  contrôles en filet, pour les journaux enregistrés avant ce changement.
  `inheritedHandCannotBank` (`>=`, pas `>`) écarte une main héritée qui
  atteint déjà 10000 : la reprendre serait un craque certain.
  `bank()` et l'exception de la quinte d'as dans `applyKeep()` (ci-dessous)
  partagent la même conséquence — appliquer le score, barrer les collisions,
  passer la main — factorisée dans `_applySuccessfulBank`, pour qu'un
  banquage réussi se comporte toujours pareil, quel que soit le chemin qui y
  mène. Atteindre exactement 10000 relance toujours un tour final complet
  (`remainingFinalTurns` reparti à `players.length - 1`) plutôt que de
  terminer la partie sur-le-champ — même la première fois : en jeu direct,
  sous la règle stricte par défaut, `gameOver` ne peut donc plus devenir vrai
  depuis un banquage, seulement depuis `endBustedTurn`. `bank({
  enforceFinalRound = true})` n'impose cette rigueur que par défaut,
  désactivable : le rejeu d'un journal archivé avant l'interdiction de
  s'arrêter en tour final (voir `tryBank` ci-dessous) la désactive pour
  retomber sur l'état d'alors — y compris, le cas échéant, une victoire par
  banquage sous la cible, légale à l'époque. L'invariant ne vaut donc que
  pour une partie jouée (ou rejouée) sous la règle actuelle, pas pour
  n'importe quel journal archivé.
- **`Player` porte une grille complète (`List<ScoreEntry>`), pas un score
  scalaire.** C'est délibéré : un tiret ou un barré s'attache à *la ligne* qui
  l'a reçue et y reste, même après des tours réussis. `Player.hasTiret` est
  exactement `currentEntry.hasTiret` — un seul fait, pas deux à synchroniser
  (les avoir dédoublés a déjà produit un bug d'affichage). Chaque `ScoreEntry`
  barrée retient aussi `barredBy`, le nom de l'auteur du barrage — soi-même
  pour un second craque consécutif, l'adversaire dont le tour vient de
  provoquer une collision de score sinon — pour que la grille affiche la bonne
  pastille (`applyBust`/`applyScoreCollisionBarAt` le renseignent ; côté moteur,
  c'est toujours le joueur courant au moment de l'action, self ou non).
- **`TurnState`** modélise un tour sur plusieurs lancers : dés à lancer, score
  en cours, valeurs étendues, dés gardés, main pleine, craque et sa raison.
  Une main pleine qui tombe pile sur 10000 craque toujours (`BustReason.
  fullHandAtTarget`), dès le lancer — sauf la quinte d'as (5 as en un seul
  lancer), seule combinaison capable de totaliser exactement 10000 en un lancer
  de 5 dés, qui gagne la partie sur-le-champ par exception traditionnelle.
- **`RollAnalysis` / `ScoringGroup`** décrivent ce qu'un lancer vaut, en
  distinguant les groupes obligatoires des 5 isolés que le joueur peut décliner.

- **`GameSetup`** décrit une partie avant qu'elle commence : joueurs, IA, mode
  auto — et, pour chaque siège humain, l'**identifiant de sa fiche**
  (`playerIds`). C'est ce lien, jamais le nom, qui rattache une partie à un
  joueur : un renommage ne casse rien. `reordered(ordre)` la réordonne dans
  l'ordre de jeu, chaque joueur gardant son IA, son mode auto et sa fiche.
- **Le radar** (`lib/game/score_radar.dart`) sert la liste des joueurs de l'écran de jeu, statique (ordre de la
  partie), lue depuis un **joueur de référence** : le joueur courant en partie locale (le téléphone passe de main en main),
  moi en partie en ligne (chacun est devant son téléphone ; hors de mon tour, mon potentiel est mon score, rien ne se
  barre) — `GameScreen._referenceIndex`, `ScoreSheet.referenceIndex` ; les grilles (`ScoreGridScreen.reference`) s'en
  servent aussi. En ligne, la ligne de celui qui joue, quand ce n'est pas moi, montre son total potentiel en direct
  à chaque lancer (`ScoreSheet.currentPotentialTotal`), sur tous les écrans, à la place de son score, suivi de l'écart
  avec *mon* potentiel (`radarDifference(..., score:)`) : l'écart de son potentiel au mien, qui suit sa main à chaque lancer. Sur la ligne de ce joueur, `firstEntryBelow` donne le premier score non barré de sa grille, en
  remontant, strictement sous son total potentiel (son score + sa main en cours), affiché en petit **sous** le total.
  Sur celle d'un adversaire, `radarDifference` donne un `RadarGap` : `near`, l'écart signé — son score moins le potentiel quand celui-ci le
  dépasse, sinon la distance au premier score barrable de sa grille (`nextBarrableScore`) — et `far`, le même écart vers
  la ligne non barrée voisine (strictement positive : une ligne à 0 ne compte pas), juste au-dessus de ce score barrable
  devant, juste en dessous de son score derrière (nul s'il n'y en a pas, et toujours nul en direct) ; la ligne l'écrit
  sous le score : « N+1, N devant » / « N, N-1 derrière », ou « N devant » / « N derrière » sans voisine
  (`gridGapAhead` / `gridGapBehind`, selon le signe). Quand
  cet écart est nul, la ligne affiche à sa place ce score barrable, en rouge. La zone de droite de la ligne a une largeur
  fixe pour le score, et la ligne **ne change pas de hauteur** : la pastille est suivie de deux lignes — le nom avec le score
  en face (`_nameLine`), puis, dessous (`_radarLine`), le robot, la médaille et « pas encore entré » à gauche, la valeur du
  radar à droite — qui débordent dans la marge de la ligne, un texte invisible donnant la hauteur d'origine.
  La grille de scores complète (`ScoreGridScreen`) reprend le même écart sur chaque ligne des autres joueurs, lu depuis
  `reference` (le joueur courant avec son total potentiel, le gagnant d'une partie finie), en valeur absolue suivie de
  « devant » / « derrière » (sauf sur une ligne barrée) ; chaque grille y prend la moitié de la largeur, sous un
  en-tête pastille + nom. Avec une `reference`, il y a une page par adversaire : la grille de `reference` à gauche, celle de
  l'adversaire à droite (une seule page pour la grille individuelle d'un adversaire) ; sans `reference`, deux grilles par page.
  Les deux grilles d'une page à `reference` partagent **une même échelle** (`ladderRows`) : une rangée par valeur de score,
  la plus haute en haut, les valeurs égales face à face (un blanc quand l'autre joueur ne l'a jamais eue), les noms fixes
  au-dessus d'un corps qui défile et s'ouvre sur la ligne courante de `reference`, au milieu de l'écran autant que la liste
  le permet (aucun espace ajouté pour forcer le centrage). `barsAnotherPlayer` dit
  si s'arrêter sur le potentiel barrerait quelqu'un (le vert du liseré de la main). Fonctions pures, sans état :
  l'écran les recalcule à chaque changement de main.
- **Le tutoriel** (`lib/game/tutorial.dart`) n'est pas une partie mais sept leçons (`tutorialLessons`), de la
  plus simple à la plus subtile : les bases, la main pleine (et les 5 facultatifs, jamais d'arrêt sur un total en
  50), le craque (trait puis barre), l'extension, la main héritée, la collision, le dernier tour. Chaque
  `TutorialLesson` prépare sa situation (`setup` : scores, grilles, dernier tour), fournit ses dés (`faces`, ceux du
  bot compris : le bot prudent ne tire rien au hasard, ses coups découlent des dés) et décrit ses étapes
  (`TutorialBeat`). L'étape affichée se **déduit de l'état du moteur** et des « Suivant » touchés (`beatFor`),
  jamais d'un compteur. Un test joue chaque leçon sans écran, sur le vrai moteur et le vrai bot. Côté écran, c'est
  le **vrai** `GameScreen` (`GameScreen(tutorial: TutorialGuide)`) : `GameNotifier.startTutorial` pose la leçon
  (sans seed, rien n'est sauvegardé), des bulles (`TutorialOverlay`) partent des vrais éléments — jusque dans les
  fenêtres de craque et de main héritée, qui reçoivent leur propre couche (`TutorialDialogLayer`) — et seule la
  commande de l'étape répond. Comme il écrase l'état du notifier singleton, la liste des leçons n'est offerte que
  depuis l'accueil (`RulesScreen.canReplayTutorial`). Le parcours complet, précédé d'une visite de l'écran d'accueil (le vrai
  `SetupScreen`, inerte, une bulle par jeton), est proposé par `launchScreenFor` tant que le tutoriel n'a jamais été
  affiché sur le téléphone (`AppSettings.tutorialSeen` faux), sautable à tout moment.
- **Le thème** (`AppSettings.themeChoice`, `ThemeChoice.dark` / `light`) est nul tant que
  l'utilisateur n'a rien choisi : l'app reste alors sombre, et `launchScreenFor` fait passer
  `ThemeChoiceScreen` avant le tutoriel et le profil (toucher une vignette applique le thème
  en direct). `themeFor` construit le `ThemeData` ; les couleurs hors `ColorScheme` — le
  feutre du fond et les teintes de sens (gain, perte, alerte, texte discret) — sont dans
  l'extension `TableColors` (`TableColors.of(context)`), jamais en dur dans les écrans. Le
  mode avancé (`advancedMode`, faux par défaut : le mode normal s'appelle « Wonderland ») montre les options avancées
  des réglages : temporisations, probabilités, sauvegarde des données. On l'allume dans le dialogue « À propos » avec le
  code Konami (`KonamiDetector`, `lib/state/konami_code.dart` : ↑ ↑ ↓ ↓ ← → ← → B A Start en moins de 10 s), saisi sur la
  croix de dés (haut ↑, bas ↓, gauche ←, droite →, centre B), l'avatar (A) et le texte « 10K » (Start) ; une fenêtre
  propose alors de l'activer, la refuser laisse le mode normal. La
  musique de fond est coupée par défaut (`musicEnabled` faux) ; la boucle jouée est `musicTrack`
  (`MusicTrack` : `nextToYou` par défaut, ou `original`, l'ancienne), choisie dans les réglages — `SoundEffects`
  relance la musique sur-le-champ si elle change pendant l'écoute.
- **`DiceOffState`** est le tirage au sort qui fixe l'ordre de jeu : tout le
  monde lance son dé en même temps (`rollAll`), le plus faible commence, les
  ex-aequo au plus bas relancent seuls. `playOrder` donne les sièges dans
  l'ordre de jeu : le sens de la liste, sauf quand le dernier round était un
  duel entre voisins (table circulaire) gagné par le second — la partie tourne
  alors à rebours (`reversesOrder`). Les anciens journaux, joués un joueur à la
  fois (`rollFor`), gardent toujours la simple rotation : `simultaneous` les
  distingue, pour qu'une partie archivée ne change jamais de sièges au rejeu.
  Le départage sauvegarde dès son premier round : une partie peut donc être en
  pause avant d'avoir commencé. `DiceOffNotifier.resumeFromSave` reprend un
  départage inachevé là où il en était (même générateur, même journal) ;
  quittée sur son résultat, la partie reprend avec son premier tour lancé
  d'office par `GameNotifier.resumeFromSave`.

Les **fonctions pures** (encarts violets) — `rollDice`, `analyzeRoll`, `rollTurn`,
`applyKeepDecision`, `tryBank`, mais aussi celles qui lisent un journal
(`replayGame`, `replayTurnStarts`, `collectGameStatistics`, `scoreSeriesByPlayer`)
— sont des fonctions de haut niveau, pas des méthodes. Le RNG y est injectable,
ce qui rend les tests déterministes. `tryBank` prend un `isFinalRound`
obligatoire (jamais par défaut, pour qu'aucun appelant ne l'oublie) : pendant
le tour final, il refuse tout arrêt sous la cible
(`BankFailureReason.mustContinueFinalRound`), sauf pile sur 10000, toujours
autorisé. `winningDeclineFivesCount` dit, pour un lancer donné, le nombre de 5
à décliner qui atteint exactement la cible s'il en existe un — forcément le
seul, puisque c'est toujours la garde maximale légale (`maxKeepableFives`,
déjà plafonnée pour ne jamais dépasser 10000) : quand il existe, c'est la
seule prise sensée, imposée par chaque décideur (voir `GameEngine` ci-dessus
et `lib/state`/`server` plus bas) plutôt que par la fonction elle-même, qui
reste neutre. `forcedDeclineFivesCount` généralise ce cas : le nombre de 5 à
écarter quand il n'y a plus de vrai choix (le seul gardable légal, une fois
retirés ceux qui feraient dépasser 10000), 0 sinon ; l'écran de jeu s'en sert
pour valider seul un choix imposé, que ce soit la victoire ou une garde
bornée à un seul nombre.

## Fiches, statistiques et journal (bas du diagramme)

Tout ce qu'on sait d'une partie terminée — sa courbe des scores, ses statistiques,
son rejeu — **se dérive du journal**, rien de plus n'est stocké :

- **`replayGame`** rejoue un journal (`GameAction` + seed) et rend l'état exact,
  ainsi que le générateur de dés là où le journal l'a laissé. C'est ce dernier
  point qui permet de **reprendre en cours de route** (reprise d'une partie mise
  en pause, saut à un tour du rejeu) sans jamais retomber sur d'autres dés.
- **`replayTurnStarts`** repère où commence chaque tour dans le journal : c'est
  ce qui borne le curseur du rejeu.
- **`GameStatisticsCollector`** observe le moteur avant et après chaque action
  (via le callback de `replayGame`) et n'implémente **aucune règle** : il compte.
  `GameStatistics` en rend un `PlayerStats` par siège, dans l'ordre de la config
  d'origine (l'ordre de jeu, lui, est réordonné par le tirage au sort — deux
  espaces d'index qu'il ne faut pas confondre ; `ReplayResult.playOrder` fait le
  pont).
- **`PlayerStats`** cumule les compteurs d'un joueur sur toutes ses parties
  (`operator +`). Il est immuable et tolérant à la lecture : un champ absent d'un
  fichier ancien vaut zéro.
- **`PlayerProfile`** est la fiche d'un joueur (nom, surnom, latéralité,
  « AutoRoll », couleur et animal de la pastille, anciens noms, statistiques). `displayName` est
  le surnom quand il y en a un, le nom sinon : c'est la règle d'affichage partout dans le jeu.
- **La pastille** (`PlayerAvatarWidget`) remplace le blason : un disque de couleur portant la
  première lettre du nom affiché (`avatarLetterFor`), ou l'animal (un emoji) choisi dans la fiche
  (`avatarColor` / `avatarAnimal`, des **identifiants** du catalogue `avatar_catalog.dart`, jamais
  des rangs : le catalogue peut grandir ou se réordonner). `avatarLooksFor(setup, profiles)` décrit,
  pour une partie, ce que montre chaque siège — lié à sa fiche par **identifiant**, comme les noms
  affichés ; un adversaire en ligne, un bot ou une fiche supprimée n'empruntent jamais une fiche
  locale par leur nom. `AvatarSet` regroupe couleurs (`assignAvatarColors` : les couleurs choisies
  d'abord, sans doublon, puis les couleurs attribuées) et apparences pour les écrans.

Conséquence de conception : les statistiques des fiches ne se **migrent** pas, elles
se **recalculent** en entier depuis les parties archivées
(`syncPlayerStatistics`). Corriger une statistique, c'est corriger le code qui la
compte, pas des données.

## L'IA (vert, dans le moteur)

`AiStrategy` est une interface à trois décisions ; quatre profils l'implémentent
(`CautiousAi`, `BalancedAi`, `AggressiveAi`, `ExpertAi`), sélectionnés par `AiDifficulty`.
Les trois premiers ne raisonnent que sur le tour en cours : ils ignorent le score déjà
acquis, donc le plafond de 10000. C'est `ai_turn.dart`, en Dart pur, qui borne
ses réponses, au seul endroit qui connaît les deux : `nextAiMove(engine,
strategy)` rend le prochain coup (démarrer, acquitter un craque, trancher un
lancer, s'arrêter ou relancer), avec `aiDeclineFives`, `aiAcceptsInheritedHand`
et `aiContinues`. `GameNotifier.playAiTurnStep` et ses `previewAi*` (ce que
l'écran affiche d'avance) l'appellent, et le **bot de siège du serveur** aussi :
un bot local et un bot en ligne jouent donc exactement la même règle. Atteindre
exactement 10000 n'est jamais soumis à la stratégie : `aiDeclineFives` impose la
garde gagnante (`winningDeclineFivesCount`) avant même de consulter le profil, et
`nextAiMove` banque sans consulter `decideContinue` dès que ce point est atteint
— un profil « agressif » ne risque donc jamais de relancer depuis une victoire
acquise.

**Tous les bots jouent `ExpertAi`** (`AiDifficulty.expert`) : ceux d'une nouvelle partie et le bot de siège
du serveur. Seul le tutoriel garde le prudent, dont les coups découlent des seuls dés que la leçon prévoit.
L'expert ne suit pas un seuil de risque : c'est une `GameAwareAiStrategy`, à qui `ai_turn.dart` passe le
`GameEngine` entier, et qui **calcule** son coup. `TurnSolver` (`turn_solver.dart`) résout exactement le reste
du tour par programmation dynamique : un tour se résume entre deux lancers à (dés à lancer, valeurs étendues,
score du tour), chaque décision fait monter le score, et les lancers sont énumérés en multi-ensembles pondérés
(252 pour 5 dés). Ce que vaut chaque fin de tour vient de `turnsToFinish` : le nombre moyen de tours qu'il faut
encore, en jouant au mieux, pour finir pile sur 10000 depuis chaque score, avec ou sans tiret — une table
**générée** (`expert_tables.dart`, par `dart run tool/ai_tables.dart`, itération sur les valeurs jusqu'à
stabilité), à régénérer si une règle change. L'expert minimise ces tours, corrigés de deux effets sur les
adversaires mesurés dans la même unité : ce que s'arrêter **offre au joueur suivant** (il peut reprendre les
dés restants et le score du tour) et ce que **barrer un adversaire** (s'arrêter pile sur son score) lui coûte.
Au tour final, il maximise la seule chance de faire pile 10000. Ce qui en ressort, en clair : avec 3 dés ou
moins, s'arrêter dès que c'est permis ; ne jamais laisser 4 dés au suivant ; décliner un 5 quand cela rend
un lancer à 4 dés ; viser juste en fin de partie.

`dart run tool/ai_tournament.dart <parties> <profil>...` fait jouer des parties complètes entre profils, avec
le vrai moteur et `nextAiMove`, et affiche les taux de victoire : c'est là qu'on mesure un changement de
stratégie. L'expert y gagne 57 % de ses tête-à-tête contre le prudent, 95 % contre l'équilibré, 99 % contre
l'agressif, et 41 % des parties à trois contre deux prudents.

## La couche d'état (vert)

- **`GameNotifier`** enveloppe le `GameEngine` et expose les actions à l'UI. Ses
  méthodes `previewAi*` permettent d'afficher à l'avance ce que l'IA fera, sans
  rien modifier. Toute transition passe par `_commit`, qui **journalise l'action
  AVANT de publier le nouvel état**, puis persiste : les écrans écoutent le
  moteur et lisent le journal à l'instant où la partie est gagnée — un journal
  auquel manquerait le coup gagnant décrirait une partie « inachevée » (statistiques
  à zéro, rejeu qui n'atteint jamais la victoire). `gameRecord` est l'unique point
  d'entrée qui dit quelle partie est à l'écran, jouée ou rejouée.
- **`SavedGame` ne stocke pas l'état, mais le journal d'actions** (`GameAction`)
  et la seed. Une partie se reconstruit en rejouant ce journal
  (`replayGame` → `ReplayResult`). Le run d'une partie en ligne (`SavedGame.online`,
  `onlineSeat` non nul) n'a pas de seed : son journal porte les faces, et le champ `seed`
  n'y est qu'un identifiant de fichier (`onlineGameId`, voir plus bas).
- **Le rejeu spectateur** (`startReplay`) démarre directement sur la partie : le
  tirage au sort qui a fixé l'ordre de jeu n'est pas remis en scène, on n'en garde
  que le résultat. `seekReplay(tour)` reconstruit l'état exact au début d'un tour
  (avant comme après le tour actuel) ; `replayProgress` donne le tour à l'écran.
  Les providers du rejeu (vitesse, pause, progression) sont à part. Pendant un
  rejeu, l'écran de la partie jouée éventuellement resté empilé dessous se
  désintéresse du moteur (`isReplay`).
- **`PlayerStore`** persiste les fiches, un fichier par joueur, comme
  `GameSaveStore` le fait des parties.
- **`displayNamesFor`** résout les surnoms **à partir de la config de la partie
  affichée**, pas de la partie en cours : une partie archivée, ouverte quand aucune
  partie n'est en cours, se nomme correctement, et deux parties ayant un joueur du
  même nom ne se prêtent pas leurs surnoms.
- **`GameSaveStore`** lit/écrit les fichiers `.run` ; deux instances coexistent,
  une pour les parties en cours, une pour les archives.
- **`SettingsNotifier` / `AppSettings`** portent les préférences persistées ; la
  latéralité d'un joueur, elle, vient de sa fiche (`currentSeatRightHandedProvider`),
  celle du profil de l'utilisateur servant de repli (puis l'ancien réglage d'appareil,
  tant que le profil n'est pas relu). **« AutoRoll »** (`PlayerProfile.autoRoll`) suit le même
  principe : le mode auto d'un siège rattaché à une fiche est celui de la fiche, relu à chaque action
  (`GameScreen._isAutoSeat`), et non celui de la config de la partie — d'où son interrupteur dans les
  réglages (section « Mon profil »), accessible du ☰ en pleine partie ; la config ne sert plus qu'aux bots
  et aux sièges sans fiche. La puce « AutoRoll » de la nouvelle partie lit et écrit la fiche.
- **Le profil de l'utilisateur est une fiche comme les autres**, désignée par
  `AppSettings.myProfileId` et résolue par `myProfileProvider` : ses parties, locales
  comme en ligne, s'y cumulent, et elle ne se supprime pas. Au lancement,
  `isMyProfileMissing` (qui attend réglages **et** fiches relus, pour ne jamais
  décider sur des valeurs par défaut) envoie vers `MyProfileSetupScreen` quand il n'y
  en a pas : créer sa fiche, ou désigner la sienne parmi les existantes — l'ancien
  « joueur principal » des réglages (`playerName`, toujours relu pour cette migration)
  en tête. Son nom affiché (surnom, sinon nom) est le **pseudo en ligne** : plus rien
  à saisir pour créer ou rejoindre un salon, et `isValidOnlineName`, la règle même du
  serveur, le vérifie dès l'édition du profil. En ligne, la fiche est rattachée à mon
  siège (`OnlineGameLink.myProfileId` → `playerIds`) : ma latéralité à mon tour, et
  une archive comptée pour elle par son identifiant, même jouée sous un surnom.
- **La recherche de mise à jour** (`update_check.dart`) : au lancement, `availableUpdateProvider`
  (`AvailableUpdate`) lit le numéro de build de l'app installée et la route `/latest-build` du serveur de jeu
  (`latestBuildUrlFor`, à côté de `/ws`). Le serveur (`LatestBuildRelay`) y relaie, relu toutes les 10 minutes, le
  `latest.json` que la CI publie sur la branche `store-builds` après un envoi **réussi** vers Google Play ou TestFlight
  (`tool/publish_store_build.sh`). `updateToOffer` décide, sans effet de bord : un build plus récent, déjà
  traité par le store (`availableFrom`), et pas écarté par « Plus tard » (retenu par build, pas pour
  toujours). Tout ce qui touche l'appareil et le réseau passe par `UpdateCheckEnvironment`, que les tests
  remplacent ; un build de debug ou le bureau (`platform` nul) ne vérifie rien. L'accueil l'affiche dans un
  bandeau (`UpdateBanner`), jamais dans une fenêtre qui recouvrirait la reprise ou un lien d'invitation.
- **La sauvegarde des données** (`backup_service.dart`, `backup_archive.dart`) : l'utilisateur exporte ses
  parties (terminées et en pause), ses fiches joueurs et ses réglages dans un fichier, depuis les paramètres
  (`BackupSection`), et le restaure sur ce téléphone ou un autre. `BackupService.collect` lit les fichiers
  **tels qu'ils sont sur le disque** (`game-<seed>.run`, `player-<id>.json`, via `GameSaveStore.directory()` et
  `PlayerStore.directory()`) et les clefs `SharedPreferences` qui commencent par `settings.` — **rien d'autre** : le
  jeton de reconnexion d'une partie en ligne (`online.*`) ne sort jamais, et un fichier illisible n'entre pas dans une
  sauvegarde. `BackupEnvelope` chiffre le tout (JSON compressé, AES-256-GCM, en-tête authentifié) avec une clef
  dérivée du **mot de passe saisi par l'utilisateur** (PBKDF2-HMAC-SHA256, 600 000 itérations, sel aléatoire, calculée
  dans un isolat) : rien ne le garde, qui le perd perd la sauvegarde, d'où le gestionnaire de mots de passe du système
  que l'interface propose. Le nombre d'itérations est écrit dans le fichier (on peut l'augmenter un jour, les tests
  en prennent peu) et borné à la lecture. **Un mauvais mot de passe et un fichier modifié donnent la même erreur**
  (`BackupFailure.wrongPassword`) : le chiffrement authentifié ne distingue pas. À l'import, `check` valide la forme
  du fichier **sans mot de passe**, `open` déchiffre sans rien écrire, puis `restore` applique, selon le choix de
  l'utilisateur (`BackupImportMode`) : `merge` ajoute les fichiers absents (même nom = même partie, même fiche : celle
  du téléphone est gardée) et laisse les réglages du fichier l'emporter ; `replace` échange chaque dossier d'un bloc
  (écrit à côté, puis renommé, pour qu'une erreur laisse l'ancien contenu) et remplace les réglages. Les noms de
  fichier de l'archive sont filtrés à la lecture (`BackupArchive.gameFileName` / `playerFileName`), faute de quoi un nom
  comme `../x` écrirait hors du dossier. L'interface refuse l'import tant qu'une partie est en cours (locale ou en
  ligne) : `GameNotifier` est un singleton dont les fichiers seraient écrasés. Les tests de widgets remplacent
  `backupServiceProvider` (les vraies E/S ne se résolvent pas sous `testWidgets`) ; le vrai service est testé sur
  de vrais dossiers dans `test/state/backup_test.dart`.

## Les parties en ligne (turquoise, zone de droite)

Une partie en ligne se joue à 2 à 6, chacun sur son téléphone, contre un **serveur Dart auto-hébergé**
(`server/`). Le serveur est autoritaire : il détient le générateur aléatoire, joue le départage, valide chaque
coup contre le vrai moteur et diffuse le résultat. Rien n'est réécrit : `GameAuthority` appelle
`GameEngine`, `DiceOffState` et `applyGameAction` de `lib/game`, par import relatif (le package de l'app
dépend du SDK Flutter, il ne peut pas être une dépendance d'un serveur Dart seul ; les fichiers de
`lib/game` n'important rien de Flutter, ils se compilent tels quels côté serveur).

- **Les clients ne connaissent jamais la seed.** Sinon ils prédiraient les dés. `RecordingRandom` note les
  faces que le serveur tire, `GameAction.roll(faces)` et `diceOffRollAll(faces)` les portent dans le
  journal, et `ScriptedRandom` les rend au client, qui rejoue avec le même `applyGameAction` que le jeu
  local. Un journal avec faces se rejoue **sans seed** (`replayGame(setup, 0, actions)`) : c'est aussi ce
  qui fait marcher, tels quels, la grille, la courbe et les statistiques d'une partie en ligne
  (`gameRecord` en rend un). `ScriptedRandom` refuse les faces en trop ou en moins : un désaccord entre
  serveur et client est signalé, pas absorbé.
- **Le protocole** (`lib/game/online/protocol.dart`, partagé par les deux côtés) est du JSON versionné.
  `ClientMessage.fromJson` valide chaque champ et ne laisse jamais un client demander autre chose qu'un coup
  de tour : ni départage, ni lancer, ni faces (elles sont ignorées).
- **`tenkUserAgent()`** (`online_transport.dart`) calcule, une seule fois, le User-Agent envoyé avec le
  WebSocket et `/latest-build` : nom/version/build de l'app (`PackageInfo`) et plateforme/version d'OS
  (`device_info_plus` — jamais `Platform.operatingSystemVersion`, qui donne le noyau Linux sur Android,
  pas la version Android). Appliqué via le setter statique `WebSocket.userAgent` (`dart:io`), pas
  `headers:`/`customClient:` sur `IOWebSocketChannel.connect` : le premier s'ajoute à la valeur par
  défaut plutôt que de la remplacer, le second crée un `HttpClient` qu'intercepte le mock HTTP de
  `flutter_test` (`test/state/online_e2e_test.dart`, une vraie connexion).
- **`OnlineSession`** (`lib/state`) tient la connexion, le salon et le jeton de reprise (gardé dans
  `SharedPreferences`) ; elle reconnecte avec attente croissante — jamais en arrière-plan, où le système coupe souvent le réseau (partage du code), mais aussitôt au retour (`appPaused` / `appResumed`, branchés par `onlineLifecycleProvider`). L'échec d'une reconnexion automatique ne s'affiche pas en erreur : l'état « hors ligne » suffit au bandeau, sinon un « Serveur injoignable » par tentative s'empilerait à l'écran. « Rejoindre » un salon où l'app a déjà une place (app tuée puis rouverte par le lien d'invitation) reprend cette place avec le jeton gardé, et n'entre comme un nouveau joueur que si le serveur ne le reconnaît plus — sinon le serveur verrait un second joueur au même pseudo, suffixé (« Anna 2 »). Une partie finie n'a plus rien à reprendre : le serveur garde son salon, et la session y resterait, l'entrée en ligne proposant alors de « reprendre » une partie qui n'a plus rien à montrer (un écran qui attend sans fin). L'entrée quitte donc ce salon dès qu'elle s'ouvre (`leaveFinishedGame`, vrai quand `inFinishedGame`), comme quand elle y revient par une reprise, et `onlineSavedGameProvider` ne propose aucune place tant que le salon est fini. Elle numérote les actions : un doublon est
  ignoré, un trou ou un désaccord repart du journal complet du serveur. `GameNotifier` a un **mode en ligne**
  (`startOnlineGame`) : ses méthodes d'action ne changent rien en local, elles *demandent* le coup
  (`OnlineGameLink.sendIntent`) et l'état ne bouge que quand le serveur renvoie l'action
  (`applyOnlineAction`). `stopTurn` (le bouton « S'arrêter ») enchaîne garde puis banque : en ligne l'état
  local est en retard sur le serveur, il juge donc la banque sur l'état où la garde est appliquée et envoie
  les deux demandes dans l'ordre. `isObservedTurn` regroupe les tours qui se jouent sans moi (bot ou autre joueur) :
  l'écran n'y propose ni commande ni popup.
- **Le tour d'un autre joueur se suit en direct**, lancer en attente compris : l'écran compte déjà ce lancer dans
  le score de la main, avec le choix de 5 par défaut. Quand le joueur qui a la main change ce choix, son écran
  l'envoie (`GameNotifier.shareKeepSelection` → `ClientMessage.select`), sans rien jouer : le serveur le vérifie
  comme une vraie garde (`GameAuthority.checkSelection`), le relaie aux autres (`ServerMessage.selection`, daté du
  rang de la prochaine action) et le garde pour qui se reconnecte pendant l'hésitation, jusqu'au coup suivant.
  Côté client, `onlineKeepSelectionProvider` le tient ; l'écran ne le suit que s'il date du lancer affiché.
  `checkSelection` ne vérifie que les bornes légales, jamais l'obligation de prendre une garde gagnante sur
  10000 (voir plus haut) : c'est un aperçu, pas un coup, et le curseur reste libre d'explorer — seul le VRAI
  coup (`applyKeep`, dans `_apply`) l'impose, et le refuse sinon.
- **La pastille voyage** : `create`/`join` portent un `avatar` facultatif (la couleur et l'animal de ma fiche, des
  identifiants du catalogue ; la lettre, elle, se dessine sur chaque téléphone depuis le nom affiché). `Room` les garde
  sur le siège et les relaie dans `SeatInfo.color` / `animal`. C'est un **champ de plus dans un message existant** :
  aucune négociation (un ancien serveur ignore les clés en trop, un ancien client aussi). Le serveur écarte, sans
  jamais refuser le joueur, un identifiant inconnu ou mal formé ; un bot qui prend un siège les efface. Côté app,
  `remoteAvatarLooksProvider` alimente `avatarLooksProvider` (le siège lié à ma fiche l'emporte). Une partie en ligne
  archivée n'en garde pas trace : lettre et couleur attribuée.
- **Les émotions** (un chat contrôlé) : six émotions (`Emote`, `lib/game/online/emotes.dart`), chacune avec
  quelques phrases courtes, toutes désignées par des noms stables — jamais de texte libre, rien à modérer, et chaque
  appareil affiche la phrase dans sa langue. `OnlineSession.sendEmote` envoie `ClientMessage.emote` ; le salon (`Room`)
  l'ignore sans réponse avant le départ (sauf dans le salon, pour qui a annoncé `lobbyEmotesFeature` : `OnlineState.lobbyEmotesEnabled`, le bouton « câlin » du salon) ou à moins de `emoteCooldown` (3 s) de la précédente du même siège, et la
  relaie (`ServerMessage.emote`, avec le siège) à tous ceux qui ont annoncé `emotesFeature`, l'envoyeur compris. **Hors
  du journal** : ni `seq`, ni action, rien d'archivé ni de rejoué. Côté app, `onlineEmotesProvider` garde les dernières
  reçues ; l'écran de jeu en fait une bulle partant de la pastille du joueur (siège → index par l'ordre de jeu), dessinée dans l'overlay de la page pour pouvoir s'étendre sur plusieurs lignes sans être rognée par la zone qui défile, et une ligne de
  l'historique — la barre du bas de l'écran de jeu, qui le déroule en panneau (en partie locale aussi). Une émotion illisible (version plus
  récente) est ignorée, pas resynchronisée. Fâché et Soulagé, et les phrases ajoutées ou déplacées avec elles,
  forment une seconde série (`emotes2Feature`) : le salon la relaie telle quelle à qui l'a annoncée, et une version
  rétrogradée aux autres (`downgradeForV1` : les phrases de Fâché repartent sous Dévasté, où les anciennes apps les
  rangent ; une phrase nouvelle se réduit à son émotion ; Soulagé n'est pas envoyé). L'appui long ouvre les phrases
  dans une bulle de bande dessinée posée sur le bouton.
- **Fonctions facultatives négociées** plutôt qu'une nouvelle version du protocole, qui couperait les anciens
  clients : chacun annonce les siennes (`clientFeatures` dans `create`/`join`/`rejoin`, `serverFeatures` dans
  `joined` — deux listes, parce que le serveur se déploie avant l'app) et n'envoie à l'autre que ce qu'il a
  annoncé. Un client d'un serveur plus récent ignore un type de message inconnu (`UnknownServerMessage`) au lieu de
  tout redemander ; en revanche une **valeur d'énumération inconnue dans un message connu** (`RoomPhase`,
  `ErrorCode`, `GameActionType`) le ferait boucler en resynchronisation : on n'en ajoute jamais, et un nouveau
  champ dans un message existant (`SeatInfo.bot`, `room.begun`) ne gêne personne.
- **Une partie en ligne terminée est archivée** dans `over/`, comme une partie locale (`_archiveOnline`, depuis
  `_commit` sur le coup final, ou depuis `startOnlineGame` quand c'est le journal complet du serveur qui apporte la
  fin). Rien n'est écrit en cours de partie : c'est le serveur qui la garde. Le run est tiré du seul journal
  (`SavedGame.online`) : son identifiant condense les joueurs et l'instant de la première action, horodatée par le
  serveur, et sa date aussi en vient. Archivée deux fois, la même partie réécrit donc le même fichier. Le run est
  construit dès la fin, pas à l'écriture : quitter l'écran de fin vide aussitôt le journal. Dans les statistiques,
  **seul mon siège compte** (`onlineSeat`) : les pseudos des adversaires ne créent pas de fiche et ne sont jamais
  rattachés par leur nom à un joueur local.
- **Les liens d'invitation** (`https://tenk.microscotch.net/j/<code>`, joints au message du bouton
  « Partager le code ») ouvrent l'application sur le salon. `roomLinkFor` / `parseRoomLink`
  (`lib/game/online/room_link.dart`) fabriquent et relisent le lien ; `roomLinkListenerProvider`
  (`room_link_providers.dart`, regardé par la racine de l'app pour attraper le lien de démarrage) écoute le
  paquet `app_links` derrière `RoomLinkSource` et dépose le code dans `PendingRoomCode`. L'accueil
  (`SetupScreen`) le prend quand il est l'écran affiché — jamais par-dessus une partie — et ouvre
  `OnlineEntryScreen(initialCode:)` : **un lien ne rejoint jamais seul**, le joueur relit sous quel nom il joue et touche
  « Rejoindre ». Pour que le système ouvre l'app plutôt que le navigateur, le serveur sert les fichiers de
  vérification (`/.well-known/apple-app-site-association`, `assetlinks.json`, à partir de `LinkConfig`) et une
  page statique `/j/<code>` pour qui n'a pas l'app. Cette page n'interroge aucun salon : sinon on pourrait
  sonder les codes en contournant les limites d'essais infructueux. Côté natif : `Runner.entitlements`
  (`applinks:`) et un `intent-filter` `autoVerify` ; la prise en charge des liens de Flutter est coupée
  (`FlutterDeepLinkingEnabled`, `flutter_deeplinking_enabled`), `app_links` s'en charge seul.
- **Un joueur déconnecté garde son siège** ; au-delà de deux minutes la partie est *suspendue* et attend son
  retour. Le salon disparaît après 24 h d'inactivité (30 min avant le départ). **Un joueur qui quitte une partie
  en cours pour de bon** (après confirmation, `OnlineSession.leaveGame`) **cède son siège à un bot du serveur**
  (`seatBotsFeature`) : `Room._convertToBot` efface son jeton, marque le siège (`SeatInfo.bot`, annoncé connecté
  pour les anciennes apps) et le bot joue au niveau expert par `nextAiMove`, au rythme d'un `Scheduler` injecté
  (vraies minuteries en production, horloge avancée par le test sinon). Un bot ne suspend jamais une partie ; un
  salon sans plus aucun humain se ferme de lui-même. Côté app, `GameNotifier.isOnlineBot` marque ces joueurs
  (icône robot dans la liste, entrée d'historique), à part des IA locales : l'IA locale ne joue jamais depuis mon
  siège.
- **Le signal de départ** (`startSignalFeature`) : après le tirage, seul le premier joueur a « Jouer » ; il envoie
  `begin`, le salon diffuse `begun`, et les autres, qui attendaient bouton inactif, entrent dans la partie (ou, à
  défaut, au premier coup reçu).
- **La revanche** (`rematchFeature`), à l'écran de fin d'une partie en ligne (`OnlineGameOverPanel`) : la première
  proposition ouvre un vote de 60 s, qu'un refus, un silence ou une ancienne app valent refus et exclusion. À deux
  au moins, le salon réordonne ses sièges (`rematchSeatOrder` : l'ordre de la partie précédente, à partir du
  meilleur score, sans bots ni refus) et démarre sans tirage : le journal commence par `presetOrder`
  (`DiceOffState.preset`). Sinon chacun rentre et le salon se ferme. L'écran de fin reconnaît la nouvelle partie
  à `gameSerial` et ouvre un écran de jeu neuf sur l'accueil. `OnlineSession` repère
une revanche au premier coup du journal (`_startedWith`, le dernier journal qu'elle a
elle-même démarré), pas à l'état du `GameNotifier` : le joueur a pu y ouvrir un rejeu.
- **Les spectateurs** (`spectateFeature`) : un `join` sur une partie commencée reste refusé (`gameStarted`),
  mais l'erreur dit si elle se regarde (`ServerMessage.watchable` : en cours, pas finie, moins de `maxSpectators`
  spectateurs, client qui a annoncé la fonction). L'écran d'entrée en fait une popup (titre : le message d'origine ;
  Annuler / Valider), et Valider envoie `watch` : le salon répond `watching` (ni siège ni jeton de place, un jeton de spectateur), le journal, la
  sélection de 5 en cours, puis tout ce que reçoivent les joueurs — coups, `room`, émotions, journal d'une revanche —
  sauf le vote de revanche. `Room._spectators` est à part des sièges : un spectateur ne retient pas le salon
  (`isAbandoned`), ne joue pas, n'envoie pas d'émotion, et disparaît de la liste à son départ ou à sa déconnexion ;
  son app revient en renvoyant `watch` (`OnlineSession._watching`, `_reconnection`), sauf après un refus. Il renvoie avec `watch` le jeton de spectateur que `watching` lui a donné (en mémoire seulement) : une reconnexion qui devance la coupure vue par le serveur reprend le même `_Spectator` (même pseudo, ancienne connexion fermée, même si la liste est pleine ou la partie finie) au lieu de le compter deux fois (« Bob 2 ») ; un jeton inconnu fait simplement un nouveau spectateur. Ce jeton-là ne va jamais dans le stockage des places : un spectateur ne touche jamais au jeton rangé (`leave`, fin de partie), qui est celui d'une autre partie, mise en pause. Quand le salon se ferme de lui-même
  (plus aucun humain), les spectateurs reçoivent d'abord `closed` (un type de message qui ne va qu'à eux) :
  `OnlineNotice.spectatedGameClosed` les ramène à l'accueil avec un mot, au lieu d'une partie figée qui chercherait
  le salon disparu ; un `roomNotFound` à la reconnexion d'un spectateur vaut la même chose (il a manqué `closed`).
  Une partie déjà finie reste à l'écran, son résultat s'y lit encore. La liste voyage dans `room`
  (`spectators`, `SpectatorInfo` : pseudo et pastille), un champ de plus qu'une app d'avant ignore. Côté app,
  `OnlineState.spectating`, `OnlineGameLink.mySeat` nul (`isSpectating`, `myEngineIndex` -1) : tous les tours sont
  observés, l'écran se lit depuis le joueur courant, pas de barre d'émotions, la partie n'est pas archivée, et la
  flèche part sans confirmation. Le bandeau en ligne affiche « 👁 N », qui ouvre la liste des spectateurs.
- **Limites** : connexions et créations de salon par adresse, essais de code infructueux (un code de salon ne
  se devine pas), débit et taille des messages. Le serveur n'a aucun état persistant : les parties vivent en
  mémoire.

## L'interface (orange)

Représentée volontairement en couche grossière : les widgets Flutter sont
structurellement uniformes, et les détailler noierait le modèle. À retenir :
`GameScreen` est de loin l'écran le plus dense (il rend des vues différentes
selon l'état du tour, pilote l'avancement automatique et sert aussi de rejeu
spectateur, avec ses commandes fixées en bas). `_scheduleAutoAdvanceIfNeeded`
y déclenche aussi, pour n'importe quel joueur humain (jamais limité au mode
auto, puisque ce n'est pas une facilité mais une règle forcée), la prise
automatique sur exactement 10000 — bouton Lancer et choix des 5 désactivés
le temps que le minuteur s'exécute (ou qu'un tap sur l'écran l'accélère) —
et le même filet pour un tour repris inerte à ce point précis (après garde,
avant banquage). Deux services
vivent à part — `SoundEffects` (singleton observant le cycle de vie) et
`ShakeDetector` (accéléromètre → lancer de dés). Le bruit d'un lancer vient de
vrais lancers enregistrés, plusieurs prises par nombre de dés
(`assets/sounds/dice_roll_<dés>_<prise>.wav`, décompte dans `diceRollTakes`) :
`playDiceRoll(diceCount)` en tire une au hasard, jamais la même deux fois de suite.
C'est le réglage par défaut : `AppSettings.diceSoundMode` (`DiceSoundMode.realistic` /
`synthetic`, section Sons des réglages) peut lui préférer le son synthétique d'origine
(`assets/sounds/synthetic_dice_roll.wav`), le même pour tous les lancers.

## Les autres schémas

Ces schémas complètent le diagramme de classes ; chacun se rouvre et se
ré-édite dans draw.io à partir de son PNG (ou de son `.drawio`). L'ensemble des
diagrammes UML (cas d'utilisation, composants, déploiement, machines à états,
séquences) est présenté dans [`uml.md`](uml.md).

- [`screen-flow.png`](screen-flow.png) — les écrans et les navigations entre eux
  (source : [`screen-flow.drawio`](screen-flow.drawio)). Le retour à l'accueil
  dépile jusqu'à `Setup` (`popToHome`) ; le rejeu spectateur est `Game` en
  `replayMode`, pas un écran à part.
- [`uml/seq-online-game.png`](uml/seq-online-game.png) — du salon au coup joué en ligne (source :
  [`uml/seq-online-game.drawio`](uml/seq-online-game.drawio)).
- [`uml/state-game.png`](uml/state-game.png) — le cycle de vie d'une partie :
  choix de la main héritée, tour final et couronne qui change de main, pause,
  fin de partie et archivage (source : [`uml/state-game.drawio`](uml/state-game.drawio)).
- [`turn-state.png`](turn-state.png) — les états d'un tour, avec les deux
  impasses que `roll` détecte dès le lancer et l'exception de la quinte d'as
  (source : [`turn-state.drawio`](turn-state.drawio)).

## Régénérer le diagramme

Demandez simplement la mise à jour du diagramme d'architecture — par exemple
« mets à jour le diagramme de classes » — ou invoquez explicitement
`/architecture-diagram`.

La procédure est décrite dans
[`.claude/skills/architecture-diagram/SKILL.md`](../.claude/skills/architecture-diagram/SKILL.md) :
relever les classes dans le code, éditer le `.drawio`, exporter via
`.claude/skills/architecture-diagram/export.sh`, **relire le PNG produit**, puis
mettre ce document à jour.
