import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../game/player_profile.dart';
import '../../state/player_providers.dart';
import '../../state/player_store.dart';
import '../../state/settings_providers.dart';
import '../widgets/app_title.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/backup_section.dart';
import '../widgets/player_avatar.dart';
import 'player_edit_screen.dart';

/// Nom natif de chaque langue supportée, tel qu'un locuteur de cette langue
/// le reconnaît — affiché tel quel dans le sélecteur, indépendamment de la
/// langue actuelle de l'app (voir [AppLocalizations.supportedLocales]).
const Map<String, String> _languageNativeNames = {
  'fr': 'Français',
  'en': 'English',
  'es': 'Español',
  'de': 'Deutsch',
  'it': 'Italiano',
  'pt': 'Português',
  'bg': 'Български',
  'ro': 'Română',
  'nb': 'Norsk bokmål',
  'sv': 'Svenska',
  'fi': 'Suomi',
};

/// Écran de configuration : préférences persistées indépendamment de toute
/// partie en cours (profil de l'utilisateur, temporisations, couleur des
/// dés, sons).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _aiDelayController;
  late final TextEditingController _autoActionDelayController;
  late final TextEditingController _bustTimerController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _aiDelayController = TextEditingController(text: settings.aiMessageDelayMs.toString());
    _autoActionDelayController = TextEditingController(text: settings.autoActionDelayMs.toString());
    _bustTimerController = TextEditingController(text: settings.bustPopupTimerSeconds.toString());
  }

  @override
  void dispose() {
    _aiDelayController.dispose();
    _autoActionDelayController.dispose();
    _bustTimerController.dispose();
    super.dispose();
  }

  Future<void> _setAutoRoll(PlayerProfile me, bool value) async {
    await ref.read(playerStoreProvider).write(me.copyWith(autoRoll: value));
    ref.invalidate(playersProvider);
  }

  Future<void> _editProfile(PlayerProfile me) async {
    await Navigator.of(context).push<PlayerProfile>(
      MaterialPageRoute(builder: (_) => PlayerEditScreen(existing: me, isMyProfile: true)),
    );
    ref.invalidate(playersProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final me = ref.watch(myProfileProvider);

    return Scaffold(
      appBar: AppTopBar(title: const AppTitle()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.myProfileTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              // Nom, surnom (le pseudo en ligne) et latéralité : c'est la fiche de
              // l'utilisateur qui les porte, on la modifie comme toute fiche.
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: me == null ? const PlayerAvatarWidget(name: '?') : PlayerAvatarWidget.profile(me),
                title: Text(me?.displayName ?? ''),
                subtitle: me?.nickname == null ? null : Text(me!.name),
                trailing: const Icon(Icons.edit),
                onTap: me == null ? null : () => _editProfile(me),
              ),
              // « AutoRoll » : un réglage de la fiche, qui joue dès la partie en cours
              // (voir [PlayerProfile.autoRoll]) — d'où sa place ici, accessible du ☰ de la partie.
              SwitchListTile(
                key: const ValueKey('settings-auto-roll'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.autoChipLabel),
                subtitle: Text(l10n.settingsAutoRollSubtitle),
                value: me?.autoRoll ?? false,
                onChanged: me == null ? null : (value) => _setAutoRoll(me, value),
              ),
              const SizedBox(height: 28),
              Text(l10n.settingsLanguageTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: settings.languageOverride,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.settingsLanguageSystemOption)),
                  for (final code in AppLocalizations.supportedLocales.map((l) => l.languageCode))
                    DropdownMenuItem(value: code, child: Text(_languageNativeNames[code] ?? code)),
                ],
                onChanged: notifier.setLanguageOverride,
              ),
              const SizedBox(height: 28),
              Text(l10n.settingsThemeTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<ThemeChoice>(
                segments: [
                  ButtonSegment(value: ThemeChoice.dark, icon: const Icon(Icons.dark_mode), label: Text(l10n.themeDark)),
                  ButtonSegment(value: ThemeChoice.light, icon: const Icon(Icons.light_mode), label: Text(l10n.themeLight)),
                ],
                selected: {settings.themeChoice ?? ThemeChoice.dark},
                onSelectionChanged: (s) => notifier.setThemeChoice(s.first),
              ),
              const SizedBox(height: 28),
              Text(l10n.settingsDiceTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<DiceColorMode>(
                segments: [
                  ButtonSegment(value: DiceColorMode.uniform, label: Text(l10n.settingsDiceUniform)),
                  ButtonSegment(value: DiceColorMode.varied, label: Text(l10n.settingsDiceVaried)),
                ],
                selected: {settings.diceColorMode},
                onSelectionChanged: (s) => notifier.setDiceColorMode(s.first),
              ),
              const SizedBox(height: 12),
              Text(l10n.settingsDiceRenderingLabel, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              SegmentedButton<DiceRendering>(
                key: const ValueKey('settings-dice-rendering'),
                segments: [
                  ButtonSegment(value: DiceRendering.auto, label: Text(l10n.settingsDiceRenderingAuto)),
                  ButtonSegment(value: DiceRendering.threeD, label: Text(l10n.settingsDiceRendering3d)),
                  ButtonSegment(value: DiceRendering.flat, label: Text(l10n.settingsDiceRenderingFlat)),
                ],
                selected: {settings.diceRendering},
                onSelectionChanged: (s) => notifier.setDiceRendering(s.first),
              ),
              const SizedBox(height: 4),
              Text(l10n.settingsDiceRenderingHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 28),
              Text(l10n.settingsSoundsTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsMusicLabel),
                value: settings.musicEnabled,
                onChanged: notifier.setMusicEnabled,
              ),
              Text(l10n.settingsMusicTrackLabel, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              SegmentedButton<MusicTrack>(
                segments: [
                  // Un titre est un nom propre : jamais traduit.
                  const ButtonSegment(value: MusicTrack.nextToYou, label: Text('Next to You')),
                  ButtonSegment(value: MusicTrack.original, label: Text(l10n.settingsMusicTrackOriginal)),
                ],
                selected: {settings.musicTrack},
                // Sans musique, le choix n'a rien à faire entendre : grisé.
                onSelectionChanged: settings.musicEnabled ? (s) => notifier.setMusicTrack(s.first) : null,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsSoundEffectsLabel),
                value: settings.soundEffectsEnabled,
                onChanged: notifier.setSoundEffectsEnabled,
              ),
              const SizedBox(height: 4),
              Text(l10n.settingsDiceSoundLabel, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              SegmentedButton<DiceSoundMode>(
                segments: [
                  ButtonSegment(value: DiceSoundMode.realistic, label: Text(l10n.settingsDiceSoundRealistic)),
                  ButtonSegment(value: DiceSoundMode.synthetic, label: Text(l10n.settingsDiceSoundSynthetic)),
                ],
                selected: {settings.diceSoundMode},
                // Sans effets sonores, le choix n'a rien à faire entendre : grisé.
                onSelectionChanged: settings.soundEffectsEnabled ? (s) => notifier.setDiceSoundMode(s.first) : null,
              ),
              const SizedBox(height: 28),
              Text(l10n.settingsControlsTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsShakeToRollLabel),
                value: settings.shakeToRollEnabled,
                onChanged: notifier.setShakeToRollEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsInheritedHandTwoButtonsLabel),
                subtitle: Text(l10n.settingsInheritedHandTwoButtonsSubtitle),
                value: settings.inheritedHandTwoButtons,
                onChanged: notifier.setInheritedHandTwoButtons,
              ),
              const SizedBox(height: 28),
              Text(l10n.settingsPausedGamesTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsConfirmBeforeDeleteGameLabel),
                value: settings.confirmBeforeDeleteGame,
                onChanged: notifier.setConfirmBeforeDeleteGame,
              ),
              const SizedBox(height: 28),
              // Les options avancées n'existent qu'en mode admin (voir
              // [AppSettings.advancedMode]).
              if (settings.advancedMode) ...[
                const Divider(),
                const SizedBox(height: 12),
                Text(l10n.settingsAdvancedTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Text(l10n.settingsDelaysTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  l10n.settingsDelaysDescription,
                  style: TextStyle(color: TableColors.of(context).muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _DelayField(
                  label: l10n.settingsAiDelayLabel,
                  controller: _aiDelayController,
                  onChanged: (ms) => notifier.setAiMessageDelayMs(ms),
                ),
                const SizedBox(height: 12),
                _DelayField(
                  label: l10n.settingsAutoActionDelayLabel,
                  controller: _autoActionDelayController,
                  onChanged: (ms) => notifier.setAutoActionDelayMs(ms),
                ),
                const SizedBox(height: 12),
                _DelayField(
                  label: l10n.settingsBustPopupTimerLabel,
                  controller: _bustTimerController,
                  onChanged: (seconds) => notifier.setBustPopupTimerSeconds(seconds),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.showProbabilitiesSetting),
                  subtitle: Text(l10n.showProbabilitiesSettingSubtitle),
                  value: settings.showProbabilities,
                  onChanged: notifier.setShowProbabilities,
                ),
                const SizedBox(height: 28),
                // Après une restauration, cet écran affiche des valeurs lues avant (les
                // champs de délais) : on le referme, l'accueil se relit.
                BackupSection(onRestored: () => Navigator.of(context).pop()),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsAdvancedModeLabel),
                  subtitle: Text(l10n.settingsAdvancedModeSubtitle),
                  value: settings.advancedMode,
                  onChanged: notifier.setAdvancedMode,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DelayField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<int> onChanged;

  const _DelayField({required this.label, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      onChanged: (text) {
        final ms = int.tryParse(text);
        if (ms != null && ms >= 0) onChanged(ms);
      },
    );
  }
}
