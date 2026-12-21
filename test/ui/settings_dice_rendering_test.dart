import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/l10n/generated/app_localizations.dart';
import 'package:le10000/state/player_store.dart';
import 'package:le10000/state/settings_providers.dart';
import 'package:le10000/ui/screens/settings_screen.dart';
import 'package:le10000/ui/widgets/die_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_helpers/fake_player_store.dart';

/// Le choix du rendu des dés, dans la section Dés des réglages (visible hors
/// mode avancé), et sa transmission aux dés.
void main() {
  testWidgets('« Auto » par défaut ; « 2D » passe les dés en 2D', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(overrides: [playerStoreProvider.overrideWithValue(FakePlayerStore())]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).advancedMode, isFalse);
    expect(find.text('Rendu des dés'), findsOneWidget);
    final selector = find.byKey(const ValueKey('settings-dice-rendering'));
    expect(tester.widget<SegmentedButton<DiceRendering>>(selector).selected, {DiceRendering.auto});

    await tester.ensureVisible(find.text('2D'));
    await tester.tap(find.text('2D'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).diceRendering, DiceRendering.flat);
    expect(tester.widget<SegmentedButton<DiceRendering>>(selector).selected, {DiceRendering.flat});
  });

  testWidgets('FlatDiceScope : lu par les dés du dessous, 3D par défaut sans lui', (tester) async {
    bool? seen;
    Widget probe() => Builder(builder: (context) {
          seen = FlatDiceScope.of(context);
          return const SizedBox();
        });

    await tester.pumpWidget(probe());
    expect(seen, isFalse);

    await tester.pumpWidget(FlatDiceScope(flat: true, child: probe()));
    expect(seen, isTrue);
  });
}
