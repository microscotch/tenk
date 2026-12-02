import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/game/online/emotes.dart';
import 'package:le10000/l10n/generated/app_localizations.dart';
import 'package:le10000/ui/widgets/emotes.dart';

void main() {
  test('toute phrase d\'émotion, retirées comprises, a un texte dans chaque langue', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final emote in Emote.values) {
        for (final phrase in [...emote.phrases, ...emote.retired]) {
          final text = emotePhrase(l10n, phrase);
          expect(text, isNotNull, reason: '$locale ${emote.name}/$phrase');
          expect(text!.trim(), isNotEmpty, reason: '$locale ${emote.name}/$phrase');
        }
      }
    }
  });
}
