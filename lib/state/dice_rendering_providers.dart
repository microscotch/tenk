import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_providers.dart';

/// Mémoire totale (en Mo, telle qu'Android la rapporte : un peu moins que la
/// capacité vendue) jusqu'à laquelle un téléphone Android est jugé modeste.
/// 4 Go couvre les modèles d'entrée de gamme comme le Samsung A22, qu'Android
/// ne classe pas « low RAM » et dont la batterie fondait avec les dés 3D.
const modestDeviceRamMb = 4096;

/// Vrai si un appareil Android de [physicalRamMb] Mo de mémoire est modeste :
/// marqué « low RAM » par le système, ou sous [modestDeviceRamMb]. C'est ce
/// qui fait passer `DiceRendering.auto` aux dés 2D.
bool isModestAndroidDevice({required int physicalRamMb, required bool isLowRamDevice}) =>
    isLowRamDevice || (physicalRamMb > 0 && physicalRamMb <= modestDeviceRamMb);

/// Vrai si cet appareil est modeste (voir [isModestAndroidDevice]). Faux sur
/// iOS et sur desktop, et si la lecture échoue (pas de plugin sous
/// `flutter test`) : on garde alors le rendu par défaut.
final modestDeviceProvider = FutureProvider<bool>((ref) async {
  try {
    if (!Platform.isAndroid) return false;
    final info = await DeviceInfoPlugin().androidInfo;
    return isModestAndroidDevice(physicalRamMb: info.physicalRamSize, isLowRamDevice: info.isLowRamDevice);
  } catch (_) {
    return false;
  }
});

/// Vrai si les dés doivent être dessinés en 2D plutôt qu'en 3D : le réglage
/// `AppSettings.diceRendering`, et pour `auto` ce que dit
/// [modestDeviceProvider] (3D tant que la réponse n'est pas arrivée).
final flatDiceProvider = Provider<bool>((ref) {
  return switch (ref.watch(settingsProvider.select((s) => s.diceRendering))) {
    DiceRendering.flat => true,
    DiceRendering.threeD => false,
    DiceRendering.auto => ref.watch(modestDeviceProvider).value ?? false,
  };
});
