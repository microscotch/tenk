import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/generated/app_localizations.dart';
import 'state/dice_rendering_providers.dart';
import 'state/online_providers.dart';
import 'state/room_link_providers.dart';
import 'state/settings_providers.dart';
import 'ui/full_screen.dart';
import 'ui/route_observer.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/sound_effects.dart';
import 'ui/theme.dart';
import 'ui/widgets/casino_felt_background.dart';
import 'ui/widgets/die_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Le jeu n'est pensé que pour le portrait : la rotation vers le paysage
  // casserait la mise en page (zones bordurées, ligne de contrôle) sans
  // apporter de bénéfice.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Plein écran sur Android et iOS (voir [applyFullScreen]), à chaque retour au premier plan
  // aussi : Android peut avoir rendu les barres pendant l'absence. Écouteur gardé pour
  // toute la durée de l'application.
  applyFullScreen();
  _fullScreenOnResume = AppLifecycleListener(onResume: applyFullScreen);
  runApp(const ProviderScope(child: Le10000App()));
}

// ignore: unused_element
AppLifecycleListener? _fullScreenOnResume;

class Le10000App extends ConsumerWidget {
  const Le10000App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Démarre/arrête la musique de fond et active/désactive les effets
    // sonores dès que les préférences changent (y compris au tout premier
    // build, avec les valeurs par défaut) : ce build se refait à chaque
    // changement, un `ref.listen` en plus l'appliquerait deux fois.
    SoundEffects.instance.applySettings(ref.watch(settingsProvider));
    // Écoute les liens d'invitation dès le premier build : c'est ce qui attrape
    // celui qui lance l'application.
    ref.watch(roomLinkListenerProvider);
    // Pas de reconnexion en arrière-plan ; reconnexion immédiate au retour.
    ref.watch(onlineLifecycleProvider);

    final languageOverride = ref.watch(settingsProvider).languageOverride;
    final themeChoice = ref.watch(settingsProvider.select((s) => s.themeChoice));
    // Dés 2D ou 3D (réglage « Rendu des dés ») : transmis à tous les dés par
    // [FlatDiceScope], sous les routes comme dans les dialogues.
    final flatDice = ref.watch(flatDiceProvider);

    return MaterialApp(
      title: 'TenK',
      theme: themeFor(themeChoice),
      locale: languageOverride == null ? null : Locale(languageOverride),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Le français est la langue d'origine du jeu : c'est le repli si la
      // langue de l'appareil (ou aucune de ses préférences) ne fait partie
      // des langues supportées, plutôt que la première de la liste triée
      // alphabétiquement (le bulgare, sinon).
      localeListResolutionCallback: (locales, supportedLocales) {
        if (locales != null) {
          for (final locale in locales) {
            for (final supported in supportedLocales) {
              if (supported.languageCode == locale.languageCode) {
                return supported;
              }
            }
          }
        }
        return const Locale('fr');
      },
      builder: (context, child) => withPlatformTextScale(
        context,
        FlatDiceScope(
          flat: flatDice,
          child: Stack(children: [const CasinoFeltBackground(), ?child]),
        ),
      ),
      navigatorObservers: [routeObserver],
      home: const SplashScreen(),
    );
  }
}
