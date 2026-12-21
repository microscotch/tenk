import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/state/dice_rendering_providers.dart';
import 'package:le10000/state/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Le réglage « Rendu des dés » : sa persistance, et le choix 2D / 3D qu'il donne.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('isModestAndroidDevice', () {
    test('un téléphone de 4 Go (≈ 3,6 Go rapportés, comme le Samsung A22) est modeste', () {
      expect(isModestAndroidDevice(physicalRamMb: 3640, isLowRamDevice: false), isTrue);
    });

    test('le seuil de 4096 Mo est inclus', () {
      expect(isModestAndroidDevice(physicalRamMb: 4096, isLowRamDevice: false), isTrue);
      expect(isModestAndroidDevice(physicalRamMb: 4097, isLowRamDevice: false), isFalse);
    });

    test('un téléphone de 6 Go ou plus ne l\'est pas', () {
      expect(isModestAndroidDevice(physicalRamMb: 5600, isLowRamDevice: false), isFalse);
    });

    test('un appareil marqué « low RAM » par Android l\'est, quelle que soit sa mémoire', () {
      expect(isModestAndroidDevice(physicalRamMb: 8000, isLowRamDevice: true), isTrue);
    });

    test('une mémoire inconnue (0) ne suffit pas à le rendre modeste', () {
      expect(isModestAndroidDevice(physicalRamMb: 0, isLowRamDevice: false), isFalse);
    });
  });

  Future<ProviderContainer> containerWith(Map<String, Object> prefs, {required bool modest}) async {
    SharedPreferences.setMockInitialValues(prefs);
    final container = ProviderContainer(overrides: [modestDeviceProvider.overrideWith((ref) async => modest)]);
    addTearDown(container.dispose);
    container.read(settingsProvider);
    await container.read(modestDeviceProvider.future);
    await pumpEventQueue();
    return container;
  }

  group('flatDiceProvider', () {
    test('auto (par défaut) : 2D sur un téléphone modeste, 3D sinon', () async {
      final modest = await containerWith({}, modest: true);
      expect(modest.read(settingsProvider).diceRendering, DiceRendering.auto);
      expect(modest.read(flatDiceProvider), isTrue);

      final strong = await containerWith({}, modest: false);
      expect(strong.read(flatDiceProvider), isFalse);
    });

    test('« 3D » et « 2D » s\'imposent quel que soit l\'appareil', () async {
      final forced3d = await containerWith({'settings.diceRendering': 'threeD'}, modest: true);
      expect(forced3d.read(flatDiceProvider), isFalse);

      final forced2d = await containerWith({'settings.diceRendering': 'flat'}, modest: false);
      expect(forced2d.read(flatDiceProvider), isTrue);
    });

    test('le changement de réglage est suivi aussitôt', () async {
      final container = await containerWith({}, modest: false);
      expect(container.read(flatDiceProvider), isFalse);
      container.read(settingsProvider.notifier).setDiceRendering(DiceRendering.flat);
      expect(container.read(flatDiceProvider), isTrue);
    });
  });

  test('le choix est enregistré sous settings.diceRendering et relu au lancement suivant', () async {
    final container = await containerWith({}, modest: false);
    container.read(settingsProvider.notifier).setDiceRendering(DiceRendering.threeD);
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.diceRendering'), 'threeD');

    final relaunched = await containerWith({'settings.diceRendering': 'threeD'}, modest: true);
    expect(relaunched.read(settingsProvider).diceRendering, DiceRendering.threeD);
  });

  test('une valeur inconnue (app plus récente) retombe sur auto', () async {
    final container = await containerWith({'settings.diceRendering': 'hologram'}, modest: false);
    expect(container.read(settingsProvider).diceRendering, DiceRendering.auto);
  });
}
