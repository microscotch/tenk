import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


/// Rendu des dés : une seule couleur pour tous, ou une couleur différente
/// par dé (façon set de dés de casino).
enum DiceColorMode { uniform, varied }

/// Bruit d'un lancer de dés : de vrais lancers enregistrés sur une table,
/// choisis selon le nombre de dés (défaut), ou le son synthétique d'origine,
/// le même pour tous les lancers.
enum DiceSoundMode { realistic, synthetic }

/// Le rendu des dés : en vrai 3D (flutter_scene), dessiné en 2D (la même
/// animation, plus sobre, beaucoup moins gourmande en batterie), ou au choix
/// de l'appareil (`auto` : la 2D sur un téléphone modeste, voir
/// `isModestAndroidDevice`). Écrites par leur nom dans les préférences : ne
/// pas les renommer.
enum DiceRendering { auto, threeD, flat }

/// La boucle jouée en musique de fond. Les valeurs sont écrites par leur nom
/// dans les préférences : ne pas les renommer.
enum MusicTrack {
  /// « Next to You » (défaut).
  nextToYou('sounds/next_to_you.mp3'),

  /// La boucle d'origine de l'application.
  original('sounds/background_music.wav');

  const MusicTrack(this.asset);

  /// Chemin de l'asset, relatif à `assets/`.
  final String asset;
}

/// L'apparence de l'application : la table sombre d'origine, ou sa variante
/// claire.
enum ThemeChoice { dark, light }

/// Préférences utilisateur persistées localement (indépendantes de toute
/// partie en cours). Chargées de façon best-effort au démarrage : en cas
/// d'échec (plateforme sans backend, tests) on reste sur les valeurs par
/// défaut plutôt que de bloquer ou de faire planter l'app.
class AppSettings {
  /// Ancien « nom du joueur principal », remplacé par la fiche de
  /// l'utilisateur ([myProfileId]). Toujours relu : il présélectionne la fiche
  /// de ce nom, ou préremplit la création du profil, au premier lancement qui
  /// suit la mise à jour.
  final String playerName;

  /// Identifiant de la fiche de l'utilisateur de l'appareil, son « profil »
  /// (voir `myProfileProvider`) : c'est elle qui donne son pseudo en ligne et
  /// la latéralité par défaut. Nul tant que le profil n'a pas été choisi ou
  /// créé — l'app le demande alors au lancement.
  final String? myProfileId;
  final int aiMessageDelayMs;

  /// Durée, en secondes, du bouton minuteur de la popup de craque : à son terme la popup
  /// se ferme toute seule, comme si le joueur avait validé. 0 : pas de minuteur.
  final int bustPopupTimerSeconds;
  final int autoActionDelayMs;
  final DiceColorMode diceColorMode;
  final DiceSoundMode diceSoundMode;

  /// Le rendu des dés ; `auto` par défaut (voir [DiceRendering]).
  final DiceRendering diceRendering;

  /// Désactivée par défaut : la musique n'est lancée que si l'utilisateur la
  /// demande.
  final bool musicEnabled;

  /// La boucle jouée quand la musique est activée.
  final MusicTrack musicTrack;
  final bool soundEffectsEnabled;

  /// Le mode admin : il montre les options avancées des réglages (temporisations,
  /// probabilités, sauvegarde des données). Éteint par défaut ; on l'allume en
  /// touchant sept fois la version dans le dialogue « À propos », comme le mode
  /// développeur d'Android, et on l'éteint depuis les options avancées.
  final bool advancedMode;

  /// La popup de reprise de main héritée : faux (par défaut), un seul bouton de validation
  /// et c'est le sélecteur « Main reprise » qui décide ; vrai, deux boutons (✗ nouvelle
  /// main, ✓ reprendre) qui décident chacun, le sélecteur ne réglant plus que le radar.
  final bool inheritedHandTwoButtons;

  /// Le thème choisi ; nul tant qu'il n'a jamais été choisi — l'app le propose
  /// alors au lancement (voir `launchScreenFor`) et reste sombre en attendant.
  final ThemeChoice? themeChoice;

  /// Demande confirmation avant de purger une partie en pause (swipe sur
  /// l'écran d'accueil). Désactivable pour une suppression immédiate.
  final bool confirmBeforeDeleteGame;


  /// Autorise le lancer de dés en secouant le téléphone (voir
  /// `ShakeDetector`), en plus du bouton "Lancer". Désactivé par défaut : un
  /// geste physique déclenché malgré lui (transport, poche...) resterait
  /// sans conséquence, mais reste une surprise pour qui ne l'a pas demandée.
  final bool shakeToRollEnabled;

  /// Affiche sur les boutons "Lancer" la probabilité de marquer au moins un
  /// point sur le prochain lancer. Désactivé par défaut : c'est une aide au
  /// calcul, qui retire au jeu une part de son pari.
  final bool showProbabilities;

  /// Vrai une fois le tutoriel vu (ou passé) : il n'est proposé qu'au tout
  /// premier lancement (voir `launchScreenFor`), puis seulement à la demande,
  /// depuis l'écran des règles.
  final bool tutorialSeen;

  /// Code de langue forcé (ex. "en", "es") ; null = suit la langue de
  /// l'appareil.
  final String? languageOverride;

  /// Disposition des deux commandes latérales de la ligne de contrôle :
  /// vrai (défaut) place l'échange des 5 à gauche et Stop à droite, sous le
  /// pouce d'un droitier ; faux les échange. "Lancer" reste centré dans les
  /// deux cas.
  final bool rightHanded;

  /// Vrai une fois les préférences persistées relues — ou leur lecture
  /// abandonnée faute de backend. Tant que c'est faux, les valeurs exposées
  /// ne sont que les défauts : agir dessus démarrerait la musique juste pour
  /// la couper une fraction de seconde plus tard, et ça s'entend (voir
  /// `SoundEffects.applySettings`).
  final bool loaded;

  const AppSettings({
    this.playerName = '',
    this.myProfileId,
    this.aiMessageDelayMs = 1000,
    this.bustPopupTimerSeconds = 7,
    this.autoActionDelayMs = 2000,
    this.diceColorMode = DiceColorMode.uniform,
    this.diceSoundMode = DiceSoundMode.realistic,
    this.diceRendering = DiceRendering.auto,
    this.musicEnabled = false,
    this.musicTrack = MusicTrack.nextToYou,
    this.soundEffectsEnabled = true,
    this.advancedMode = false,
    this.inheritedHandTwoButtons = false,
    this.themeChoice,
    this.confirmBeforeDeleteGame = true,
    this.shakeToRollEnabled = false,
    this.showProbabilities = false,
    this.tutorialSeen = false,
    this.languageOverride,
    this.rightHanded = true,
    this.loaded = false,
  });

  Duration get aiMessageDelay => Duration(milliseconds: aiMessageDelayMs);
  Duration get autoActionDelay => Duration(milliseconds: autoActionDelayMs);

  AppSettings copyWith({
    String? playerName,
    String? myProfileId,
    int? aiMessageDelayMs,
    int? bustPopupTimerSeconds,
    int? autoActionDelayMs,
    DiceColorMode? diceColorMode,
    DiceSoundMode? diceSoundMode,
    DiceRendering? diceRendering,
    bool? musicEnabled,
    MusicTrack? musicTrack,
    bool? soundEffectsEnabled,
    bool? advancedMode,
    bool? inheritedHandTwoButtons,
    ThemeChoice? themeChoice,
    bool? confirmBeforeDeleteGame,
    bool? shakeToRollEnabled,
    bool? showProbabilities,
    bool? tutorialSeen,
    Object? languageOverride = _unset,
    bool? rightHanded,
    bool? loaded,
  }) {
    return AppSettings(
      playerName: playerName ?? this.playerName,
      myProfileId: myProfileId ?? this.myProfileId,
      aiMessageDelayMs: aiMessageDelayMs ?? this.aiMessageDelayMs,
      bustPopupTimerSeconds: bustPopupTimerSeconds ?? this.bustPopupTimerSeconds,
      autoActionDelayMs: autoActionDelayMs ?? this.autoActionDelayMs,
      diceColorMode: diceColorMode ?? this.diceColorMode,
      diceSoundMode: diceSoundMode ?? this.diceSoundMode,
      diceRendering: diceRendering ?? this.diceRendering,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicTrack: musicTrack ?? this.musicTrack,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      advancedMode: advancedMode ?? this.advancedMode,
      inheritedHandTwoButtons: inheritedHandTwoButtons ?? this.inheritedHandTwoButtons,
      themeChoice: themeChoice ?? this.themeChoice,
      confirmBeforeDeleteGame: confirmBeforeDeleteGame ?? this.confirmBeforeDeleteGame,
      shakeToRollEnabled: shakeToRollEnabled ?? this.shakeToRollEnabled,
      showProbabilities: showProbabilities ?? this.showProbabilities,
      tutorialSeen: tutorialSeen ?? this.tutorialSeen,
      languageOverride: identical(languageOverride, _unset) ? this.languageOverride : languageOverride as String?,
      rightHanded: rightHanded ?? this.rightHanded,
      loaded: loaded ?? this.loaded,
    );
  }
}

/// Sentinelle distincte de `null` : permet à [AppSettings.copyWith] de
/// distinguer "ne pas toucher à ce champ" de "le remettre à null" (suivre la
/// langue de l'appareil), pour un champ nullable.
const Object _unset = Object();

const _keyPlayerName = 'settings.playerName';
const _keyMyProfileId = 'settings.myProfileId';
const _keyAiMessageDelayMs = 'settings.aiMessageDelayMs';
const _keyBustPopupTimerSeconds = 'settings.bustPopupTimerSeconds';
const _keyAutoActionDelayMs = 'settings.autoActionDelayMs';
const _keyDiceColorMode = 'settings.diceColorMode';
const _keyDiceSoundMode = 'settings.diceSoundMode';
const _keyDiceRendering = 'settings.diceRendering';
const _keyMusicEnabled = 'settings.musicEnabled';
const _keyMusicTrack = 'settings.musicTrack';
const _keySoundEffectsEnabled = 'settings.soundEffectsEnabled';
const _keyAdvancedMode = 'settings.advancedMode';
const _keyInheritedHandTwoButtons = 'settings.inheritedHandTwoButtons';
const _keyThemeChoice = 'settings.themeChoice';
const _keyConfirmBeforeDeleteGame = 'settings.confirmBeforeDeleteGame';
// `settings.aiDifficulty` n'est plus lue : tous les bots jouent au niveau
// prudent. La clé peut rester sur les appareils déjà installés, elle est
// simplement ignorée.
const _keyShakeToRollEnabled = 'settings.shakeToRollEnabled';
const _keyShowProbabilities = 'settings.showProbabilities';
const _keyTutorialSeen = 'settings.tutorialSeen';
const _keyRightHanded = 'settings.rightHanded';
const _keyLanguageOverride = 'settings.languageOverride';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    // Valeurs par défaut synchrones : l'UI n'attend jamais après le disque,
    // les préférences sauvegardées sont appliquées dès qu'elles arrivent.
    _load();
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Le conteneur a pu disparaître pendant la lecture (fin d'un test, app
      // fermée) : écrire l'état lèverait.
      if (!ref.mounted) return;
      state = AppSettings(
        playerName: prefs.getString(_keyPlayerName) ?? '',
        myProfileId: prefs.getString(_keyMyProfileId),
        aiMessageDelayMs: prefs.getInt(_keyAiMessageDelayMs) ?? 1000,
        bustPopupTimerSeconds: prefs.getInt(_keyBustPopupTimerSeconds) ?? 7,
        autoActionDelayMs: prefs.getInt(_keyAutoActionDelayMs) ?? 2000,
        diceColorMode: prefs.getString(_keyDiceColorMode) == 'varied' ? DiceColorMode.varied : DiceColorMode.uniform,
        diceSoundMode: prefs.getString(_keyDiceSoundMode) == 'synthetic' ? DiceSoundMode.synthetic : DiceSoundMode.realistic,
        diceRendering: DiceRendering.values.where((r) => r.name == prefs.getString(_keyDiceRendering)).firstOrNull ??
            DiceRendering.auto,
        musicEnabled: prefs.getBool(_keyMusicEnabled) ?? false,
        musicTrack: MusicTrack.values.where((t) => t.name == prefs.getString(_keyMusicTrack)).firstOrNull ??
            MusicTrack.nextToYou,
        soundEffectsEnabled: prefs.getBool(_keySoundEffectsEnabled) ?? true,
        advancedMode: prefs.getBool(_keyAdvancedMode) ?? false,
        inheritedHandTwoButtons: prefs.getBool(_keyInheritedHandTwoButtons) ?? false,
        themeChoice: ThemeChoice.values.where((t) => t.name == prefs.getString(_keyThemeChoice)).firstOrNull,
        confirmBeforeDeleteGame: prefs.getBool(_keyConfirmBeforeDeleteGame) ?? true,
        shakeToRollEnabled: prefs.getBool(_keyShakeToRollEnabled) ?? false,
        showProbabilities: prefs.getBool(_keyShowProbabilities) ?? false,
        tutorialSeen: prefs.getBool(_keyTutorialSeen) ?? false,
        languageOverride: prefs.getString(_keyLanguageOverride),
        rightHanded: prefs.getBool(_keyRightHanded) ?? true,
        loaded: true,
      );
    } catch (_) {
      // Pas de backend de persistance disponible (tests, plateforme non
      // supportée) : on reste sur les valeurs par défaut en mémoire, mais
      // elles sont désormais définitives — il n'y a plus rien à attendre.
      if (ref.mounted) state = state.copyWith(loaded: true);
    }
  }

  Future<void> _save(String key, Object value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      switch (value) {
        case String s:
          await prefs.setString(key, s);
        case int i:
          await prefs.setInt(key, i);
        case bool b:
          await prefs.setBool(key, b);
      }
    } catch (_) {
      // Idem : la session en cours garde la valeur en mémoire.
    }
  }

  void setPlayerName(String name) {
    state = state.copyWith(playerName: name);
    _save(_keyPlayerName, name);
  }

  /// Fait de la fiche [id] le profil de l'utilisateur.
  Future<void> setMyProfileId(String id) async {
    state = state.copyWith(myProfileId: id);
    await _save(_keyMyProfileId, id);
  }

  void setAiMessageDelayMs(int ms) {
    final clamped = ms < 0 ? 0 : ms;
    state = state.copyWith(aiMessageDelayMs: clamped);
    _save(_keyAiMessageDelayMs, clamped);
  }

  void setBustPopupTimerSeconds(int seconds) {
    final clamped = seconds < 0 ? 0 : seconds;
    state = state.copyWith(bustPopupTimerSeconds: clamped);
    _save(_keyBustPopupTimerSeconds, clamped);
  }

  void setAutoActionDelayMs(int ms) {
    final clamped = ms < 0 ? 0 : ms;
    state = state.copyWith(autoActionDelayMs: clamped);
    _save(_keyAutoActionDelayMs, clamped);
  }

  void setDiceColorMode(DiceColorMode mode) {
    state = state.copyWith(diceColorMode: mode);
    _save(_keyDiceColorMode, mode == DiceColorMode.varied ? 'varied' : 'uniform');
  }

  void setDiceSoundMode(DiceSoundMode mode) {
    state = state.copyWith(diceSoundMode: mode);
    _save(_keyDiceSoundMode, mode.name);
  }

  void setDiceRendering(DiceRendering rendering) {
    state = state.copyWith(diceRendering: rendering);
    _save(_keyDiceRendering, rendering.name);
  }

  void setMusicEnabled(bool enabled) {
    state = state.copyWith(musicEnabled: enabled);
    _save(_keyMusicEnabled, enabled);
  }

  void setMusicTrack(MusicTrack track) {
    state = state.copyWith(musicTrack: track);
    _save(_keyMusicTrack, track.name);
  }

  void setThemeChoice(ThemeChoice choice) {
    state = state.copyWith(themeChoice: choice);
    _save(_keyThemeChoice, choice.name);
  }

  void setInheritedHandTwoButtons(bool enabled) {
    state = state.copyWith(inheritedHandTwoButtons: enabled);
    _save(_keyInheritedHandTwoButtons, enabled);
  }

  void setAdvancedMode(bool enabled) {
    state = state.copyWith(advancedMode: enabled);
    _save(_keyAdvancedMode, enabled);
  }

  void setSoundEffectsEnabled(bool enabled) {
    state = state.copyWith(soundEffectsEnabled: enabled);
    _save(_keySoundEffectsEnabled, enabled);
  }

  void setConfirmBeforeDeleteGame(bool enabled) {
    state = state.copyWith(confirmBeforeDeleteGame: enabled);
    _save(_keyConfirmBeforeDeleteGame, enabled);
  }

  void setShakeToRollEnabled(bool enabled) {
    state = state.copyWith(shakeToRollEnabled: enabled);
    _save(_keyShakeToRollEnabled, enabled);
  }

  void setShowProbabilities(bool enabled) {
    state = state.copyWith(showProbabilities: enabled);
    _save(_keyShowProbabilities, enabled);
  }

  void markTutorialSeen() {
    state = state.copyWith(tutorialSeen: true);
    _save(_keyTutorialSeen, true);
  }

  void setRightHanded(bool rightHanded) {
    state = state.copyWith(rightHanded: rightHanded);
    _save(_keyRightHanded, rightHanded);
  }

  /// [code] est un code de langue supporté (ex. "en"), ou null pour suivre à
  /// nouveau la langue de l'appareil.
  Future<void> setLanguageOverride(String? code) async {
    state = state.copyWith(languageOverride: code);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (code == null) {
        await prefs.remove(_keyLanguageOverride);
      } else {
        await prefs.setString(_keyLanguageOverride, code);
      }
    } catch (_) {
      // Idem : la session en cours garde la valeur en mémoire.
    }
  }
}
