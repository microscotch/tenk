import 'package:flutter_test/flutter_test.dart';
import 'package:le10000/game/avatar_catalog.dart';
import 'package:le10000/game/game_recording.dart';
import 'package:le10000/game/online/protocol.dart';

ClientMessage roundTrip(ClientMessage m) => ClientMessage.fromJson(m.toJson());

void main() {
  group('messages du client', () {
    test('chaque message survit à un aller-retour JSON', () {
      expect(roundTrip(ClientMessage.create(name: 'Anna')).params, {'name': 'Anna', 'features': clientFeatures});
      expect(roundTrip(ClientMessage.join(code: 'ab3cd', name: 'Bob')).params,
          {'code': 'AB3CD', 'name': 'Bob', 'features': clientFeatures});
      expect(roundTrip(ClientMessage.rejoin(token: 'a' * 32)).params, {'token': 'a' * 32, 'features': clientFeatures});
      expect(roundTrip(ClientMessage.reorder([1, 0, 2])).params, {'order': [1, 0, 2]});
      expect(roundTrip(ClientMessage.start()).type, ClientMessageType.start);
      expect(roundTrip(ClientMessage.leave()).type, ClientMessageType.leave);
      expect(roundTrip(ClientMessage.play(GameActionType.roll)).intent, GameActionType.roll);
      final keep = roundTrip(ClientMessage.play(GameActionType.applyKeep, params: {'declineFivesCount': 2}));
      expect(keep.params['declineFivesCount'], 2);
      final select = roundTrip(ClientMessage.select(declineFivesCount: 1));
      expect((select.type, select.params['declineFivesCount']), (ClientMessageType.select, 1));
    });

    test('les fonctions annoncées : absentes (client d\'avant), elles sont vides ; démesurées, refusées', () {
      final legacy = ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'create', 'params': {'name': 'Anna'}});
      expect(legacy.features, isEmpty);
      expect(roundTrip(ClientMessage.create(name: 'Anna')).features, contains(keepSelectionFeature));
      expect(roundTrip(ClientMessage.create(name: 'Anna', features: const ['plusTard'])).features, ['plusTard'],
          reason: 'un nom inconnu passe : c\'est au serveur de l\'ignorer');
      expect(() => roundTrip(ClientMessage.create(name: 'Anna', features: List.filled(17, 'x'))), throwsFormatException);
      expect(() => roundTrip(ClientMessage.create(name: 'Anna', features: ['x' * 33])), throwsFormatException);
    });

    test('une sélection hors de 0 à 5 est refusée', () {
      for (final bad in [-1, 6]) {
        expect(() => roundTrip(ClientMessage.select(declineFivesCount: bad)), throwsFormatException);
      }
    });

    test('un pseudo est rogné, et refusé s\'il est vide, trop long ou contient un caractère de contrôle', () {
      expect(roundTrip(ClientMessage.create(name: '  Anna  ')).params['name'], 'Anna');
      for (final bad in ['', '   ', 'x' * (maxPlayerNameLength + 1), 'Ann\na', 'Ann\u0000a']) {
        expect(() => roundTrip(ClientMessage.create(name: bad)), throwsFormatException, reason: JsonName(bad).toString());
      }
    });

    test('un pseudo ne peut pas se cacher derrière des caractères invisibles ou un sens d\'écriture renversé', () {
      for (final bad in ['An\u200Bna', '\u202EAnna', 'Anna\u2066', 'An\uFEFFna', 'A\u2028nna', 'An\u200Fna']) {
        expect(() => roundTrip(ClientMessage.create(name: bad)), throwsFormatException, reason: bad.runes.toList().toString());
      }
      // Un BOM en bordure part avec les espaces : le pseudo gardé est le pseudo propre.
      expect(roundTrip(ClientMessage.create(name: '\uFEFFAnna')).params['name'], 'Anna');
      // Les lettres accentuées, les émojis et d'autres écritures restent permis.
      for (final ok in ['Chloé', 'Zoë', 'Åse', 'Мария', 'こんにちは', 'Bob 🎲']) {
        expect(roundTrip(ClientMessage.create(name: ok)).params['name'], ok);
      }
    });

    test('un code de salon mal formé est refusé', () {
      for (final bad in ['ABCD', 'ABCDEF', 'ABC0D', 'ABCIO', 'ab cd', '']) {
        expect(() => roundTrip(ClientMessage.join(code: bad, name: 'Bob')), throwsFormatException, reason: bad);
      }
    });

    test('le serveur ne laisse pas un client jouer le départage ou un lancer truqué', () {
      for (final intent in [GameActionType.diceOffRollAll, GameActionType.diceOffResolveRound, GameActionType.resume]) {
        expect(
          () => ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'play', 'params': {'intent': intent.name}}),
          throwsFormatException,
          reason: intent.name,
        );
      }
      // Les faces d'un lancer sont ignorées : un client ne peut pas les imposer.
      final roll = ClientMessage.fromJson({
        'v': onlineProtocolVersion,
        'type': 'play',
        'params': {'intent': 'roll', 'faces': [1, 1, 1, 1, 1]},
      });
      expect(roll.params.containsKey('faces'), isFalse);
    });

    test('des paramètres hors bornes ou mal typés sont refusés', () {
      Object play(Map<String, dynamic> params) => {'v': onlineProtocolVersion, 'type': 'play', 'params': params};
      expect(() => ClientMessage.fromJson(play({'intent': 'applyKeep', 'declineFivesCount': 6})), throwsFormatException);
      expect(() => ClientMessage.fromJson(play({'intent': 'applyKeep', 'declineFivesCount': -1})), throwsFormatException);
      expect(() => ClientMessage.fromJson(play({'intent': 'applyKeep', 'declineFivesCount': '1'})), throwsFormatException);
      expect(() => ClientMessage.fromJson(play({'intent': 'startTurn', 'useFullHand': 1})), throwsFormatException);
      expect(() => ClientMessage.fromJson(play({'intent': 'nope'})), throwsFormatException);
      expect(() => roundTrip(ClientMessage.reorder([0])), throwsFormatException);
      expect(() => roundTrip(ClientMessage.reorder([0, 1, 2, 3, 4, 5, 6])), throwsFormatException);
      expect(() => ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'reorder', 'params': {'order': ['a', 'b']}}),
          throwsFormatException);
    });

    test('un message qui n\'est pas un objet, sans type ou d\'une autre version est refusé', () {
      expect(() => ClientMessage.fromJson('start'), throwsFormatException);
      expect(() => ClientMessage.fromJson(null), throwsFormatException);
      expect(() => ClientMessage.fromJson({'v': onlineProtocolVersion}), throwsFormatException);
      expect(() => ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'hack'}), throwsFormatException);
      expect(() => ClientMessage.fromJson({'v': 99, 'type': 'start'}), throwsA(isA<UnsupportedVersion>()));
    });
  });

  group('pastille', () {
    test('create et join portent la couleur et l\'animal, et les gardent à l\'aller-retour', () {
      const look = AvatarLook(color: 'teal', animal: 'fox');
      final create = roundTrip(ClientMessage.create(name: 'Anna', avatar: look));
      expect(create.avatar, look);
      expect(create.params['avatar'], {'color': 'teal', 'animal': 'fox'});
      expect(roundTrip(ClientMessage.join(code: 'AB3CD', name: 'Bob', avatar: look)).avatar, look);
      expect(roundTrip(ClientMessage.create(name: 'Anna', avatar: const AvatarLook(animal: 'owl'))).avatar,
          const AvatarLook(animal: 'owl'));
    });

    test('sans pastille, le message est celui d\'avant (aucun champ en plus)', () {
      expect(ClientMessage.create(name: 'Anna').params.containsKey('avatar'), isFalse);
      expect(ClientMessage.create(name: 'Anna', avatar: const AvatarLook()).params.containsKey('avatar'), isFalse);
      expect(roundTrip(ClientMessage.create(name: 'Anna')).avatar, isNull);
    });

    test('un identifiant inconnu, trop long ou d\'un autre type est écarté, jamais refusé', () {
      ClientMessage create(Object? avatar) => ClientMessage.fromJson({
            'v': onlineProtocolVersion,
            'type': 'create',
            'params': {'name': 'Anna', 'avatar': avatar},
          });

      expect(create({'color': 'mauve-fluo', 'animal': 'fox'}).avatar, const AvatarLook(animal: 'fox'));
      expect(create({'color': 'x' * 40, 'animal': 7}).avatar, isNull);
      expect(create('rouge').avatar, isNull);
      expect(create([1, 2]).avatar, isNull);
      expect(create(null).avatar, isNull);
    });

    test('un siège porte sa pastille ; sans choix, il s\'écrit comme avant', () {
      const withLook = SeatInfo(name: 'Anna', connected: true, color: 'rose', animal: 'cat');
      expect(SeatInfo.fromJson(withLook.toJson()), withLook);
      expect(withLook.avatar, const AvatarLook(color: 'rose', animal: 'cat'));

      const plain = SeatInfo(name: 'Anna', connected: true);
      expect(plain.toJson().keys, ['name', 'connected']);
      expect(plain.avatar, isNull);
      expect(plain == withLook, isFalse, reason: 'la pastille compte dans l\'égalité : un changement redessine');
    });

    test('un salon lu avec un animal que ce code ne connaît pas reste lisible', () {
      final seat = SeatInfo.fromJson({'name': 'Anna', 'connected': true, 'color': 'brick', 'animal': 'dragon'});
      expect((seat.color, seat.animal), ('brick', null));
    });
  });

  group('messages du serveur', () {
    ServerMessage roundTripServer(ServerMessage m) => ServerMessage.fromJson(m.toJson());

    test('joined, room, action, snapshot et error survivent à un aller-retour JSON', () {
      final joined = roundTripServer(ServerMessage.joined(code: 'ABCDE', token: 'a' * 32, seat: 2));
      expect((joined.roomCode, joined.token, joined.seat), ('ABCDE', 'a' * 32, 2));
      expect(joined.features, serverFeatures);
      final legacyJoined = ServerMessage.fromJson({
        'v': onlineProtocolVersion,
        'type': 'joined',
        'params': {'code': 'ABCDE', 'token': 'a' * 32, 'seat': 0},
      });
      expect(legacyJoined.features, isEmpty, reason: 'un serveur d\'avant n\'annonce rien');

      final selection = roundTripServer(ServerMessage.selection(seq: 12, declineFivesCount: 1));
      expect((selection.type, selection.seq, selection.declineFivesCount), (ServerMessageType.selection, 12, 1));
      expect(
        () => ServerMessage.fromJson({'v': onlineProtocolVersion, 'type': 'plusTard', 'params': {}}),
        throwsA(isA<UnknownServerMessage>()),
        reason: 'un type inconnu se distingue d\'un message abîmé, pour être ignoré',
      );

      final room = roundTripServer(ServerMessage.room(
        code: 'ABCDE',
        phase: RoomPhase.playing,
        seats: const [SeatInfo(name: 'Anna', connected: true), SeatInfo(name: 'Bob', connected: false)],
        hostSeat: 0,
      ));
      expect(room.phase, RoomPhase.playing);
      expect(room.seats, const [SeatInfo(name: 'Anna', connected: true), SeatInfo(name: 'Bob', connected: false)]);
      expect(room.hostSeat, 0);

      final action = roundTripServer(ServerMessage.action(seq: 7, action: GameAction.roll(faces: [1, 2, 3])));
      expect(action.seq, 7);
      expect(action.action.faces, [1, 2, 3]);

      final snapshot = roundTripServer(ServerMessage.snapshot(
        names: ['Anna', 'Bob'],
        actions: [GameAction.diceOffRollAll(faces: [3, 4]), GameAction.diceOffResolveRound()],
      ));
      expect(snapshot.names, ['Anna', 'Bob']);
      expect(snapshot.actions.map((a) => a.type), [GameActionType.diceOffRollAll, GameActionType.diceOffResolveRound]);

      expect(roundTripServer(ServerMessage.error(ErrorCode.notYourTurn)).errorCode, ErrorCode.notYourTurn);
    });

    test('un client refuse ce qui ne suit pas le protocole', () {
      expect(() => ServerMessage.fromJson({'v': 99, 'type': 'room'}), throwsA(isA<UnsupportedVersion>()));
      expect(() => ServerMessage.fromJson({'v': onlineProtocolVersion, 'type': 'boom'}), throwsFormatException);
      final bad = ServerMessage.fromJson({
        'v': onlineProtocolVersion,
        'type': 'room',
        'params': {'code': 'AB', 'phase': 'nope', 'seats': 'x', 'hostSeat': 99},
      });
      expect(() => bad.roomCode, throwsFormatException);
      expect(() => bad.phase, throwsFormatException);
      expect(() => bad.seats, throwsFormatException);
      expect(() => bad.hostSeat, throwsFormatException);
    });
  });

  test('l\'alphabet des codes évite les caractères ambigus', () {
    for (final c in ['0', 'O', '1', 'I']) {
      expect(roomCodeAlphabet.contains(c), isFalse, reason: c);
    }
    expect(isValidRoomCode('ABCDE'), isTrue);
    expect(isValidRoomCode('abcde'), isFalse, reason: 'le serveur normalise en majuscules avant de valider');
  });

  group('émotions', () {
    test('le catalogue : six émotions, chacune avec ses phrases, sous des noms stables', () {
      expect(Emote.values.map((e) => e.name), ['thoughtful', 'mocking', 'devastated', 'angry', 'relieved', 'joyful']);
      expect(Emote.mocking.phrases,
          ['stickyFive', 'fullHandEmptyHand', 'neverTakeA1000', 'tooGreedy', 'allByFives', 'withPanache', 'smallPlayer', 'haha']);
      expect(Emote.thoughtful.phrases,
          ['tooLucky', 'dryTenThousand', 'strangeChoice', 'allThatForThis', 'anyoneThere', 'endlessGame']);
      expect(Emote.devastated.phrases, ['noWay', 'unfair', 'argh']);
      expect(Emote.angry.phrases, ['coincidence', 'lucky']);
      expect(Emote.relieved.phrases, ['phew', 'atLast', 'closeCall', 'noRefuse', 'worthTrying']);
      expect(Emote.joyful.phrases, ['hello', 'goodLuck', 'thanks', 'sorryMustGo', 'wellPlayed', 'sorry']);
      expect(clientFeatures, contains(emotesFeature));
      expect(serverFeatures, containsAll([emotesFeature, emotes2Feature]));
    });

    test('une émotion, seule ou avec l\'une de ses phrases, fait l\'aller-retour dans les deux sens', () {
      final alone = roundTrip(ClientMessage.emote(Emote.joyful));
      expect((alone.type, alone.params['emote'], alone.params.containsKey('phrase')), (ClientMessageType.emote, 'joyful', false));
      expect(roundTrip(ClientMessage.emote(Emote.mocking, phrase: 'stickyFive')).params['phrase'], 'stickyFive');

      final relayed = ServerMessage.fromJson(ServerMessage.emote(seat: 2, emote: Emote.devastated, phrase: 'argh').toJson());
      expect((relayed.type, relayed.seat, relayed.emote), (ServerMessageType.emote, 2, (Emote.devastated, 'argh')));
    });

    test('une phrase retirée du menu reste acceptée : une app plus ancienne peut encore l\'envoyer', () {
      expect(Emote.thoughtful.retired, ['coincidence']);
      expect(Emote.joyful.retired, ['yes']);
      for (final emote in Emote.values) {
        expect(emote.phrases.toSet().intersection(emote.retired.toSet()), isEmpty, reason: emote.name);
      }
      expect(roundTrip(ClientMessage.emote(Emote.joyful, phrase: 'yes')).params['phrase'], 'yes');
      expect(roundTrip(ClientMessage.emote(Emote.thoughtful, phrase: 'coincidence')).params['phrase'], 'coincidence');
    });

    test('une émotion inconnue, ou la phrase d\'une autre émotion, est refusée', () {
      ClientMessage parse(Map<String, Object?> params) =>
          ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'emote', 'params': params});
      expect(() => parse({'emote': 'furieux'}), throwsFormatException);
      expect(() => parse({'emote': 'joyful', 'phrase': 'stickyFive'}), throwsFormatException);
      expect(() => parse({'emote': 'joyful', 'phrase': 1}), throwsFormatException);
      expect(() => ServerMessage.fromJson({'v': onlineProtocolVersion, 'type': 'emote', 'params': {'seat': 0, 'emote': 'x'}}).emote,
          throwsFormatException);
    });
  });

  group('seconde série du protocole (bots, départ, revanche)', () {
    ServerMessage serverRoundTrip(ServerMessage m) => ServerMessage.fromJson(m.toJson());

    test('un siège de bot : le champ voyage, et un message d\'avant (sans lui) se lit encore', () {
      const bot = SeatInfo(name: 'Anna', connected: true, bot: true);
      expect(SeatInfo.fromJson(bot.toJson()), bot);
      expect(SeatInfo.fromJson({'name': 'Bob', 'connected': true}).bot, isFalse);
      expect(const SeatInfo(name: 'Bob', connected: true).toJson().containsKey('bot'), isFalse);
    });

    test('`room` annonce le lancement de la partie, et ne l\'écrit que s\'il a eu lieu', () {
      final room = ServerMessage.room(code: 'AB3CD', phase: RoomPhase.playing, seats: const [], hostSeat: 0, begun: true);
      expect(serverRoundTrip(room).begun, isTrue);
      expect(ServerMessage.room(code: 'AB3CD', phase: RoomPhase.playing, seats: const [], hostSeat: 0).params.containsKey('begun'), isFalse);
    });

    test('`room` lit ses spectateurs avec indulgence : jamais d\'erreur sur ce champ facultatif', () {
      const zoe = SpectatorInfo(name: 'Zoé', color: 'rose', animal: 'cat');
      final room = ServerMessage.room(code: 'AB3CD', phase: RoomPhase.playing, seats: const [], hostSeat: 0, spectators: const [zoe]);
      expect(serverRoundTrip(room).spectators, [zoe]);
      expect(ServerMessage.room(code: 'AB3CD', phase: RoomPhase.playing, seats: const [], hostSeat: 0).spectators, isEmpty);

      ServerMessage withSpectators(Object? spectators) => ServerMessage.fromJson({
            'v': onlineProtocolVersion,
            'type': 'room',
            'params': {'code': 'AB3CD', 'phase': 'playing', 'seats': [], 'hostSeat': 0, 'spectators': spectators},
          });
      expect(withSpectators('?').spectators, isEmpty);
      expect(withSpectators([{'name': ''}, 42, {'name': 'Zoé'}]).spectators.map((s) => s.name), ['Zoé'],
          reason: 'une entrée illisible est sautée');
      expect(withSpectators([for (var i = 0; i < maxSpectators + 3; i++) {'name': 'S$i'}]).spectators, hasLength(maxSpectators),
          reason: 'un serveur plus récent peut en accepter davantage');
    });

    test('le jeton de spectateur : facultatif dans watch, borné, et lu avec indulgence dans watching', () {
      final token = 'f' * 32;
      expect(roundTrip(ClientMessage.watch(code: 'ab3cd', name: 'Zoé')).params.containsKey('token'), isFalse);
      expect(roundTrip(ClientMessage.watch(code: 'ab3cd', name: 'Zoé', token: token)).params['token'], token);
      expect(() => roundTrip(ClientMessage.watch(code: 'ab3cd', name: 'Zoé', token: 'court')), throwsFormatException);
      expect(() => roundTrip(ClientMessage.watch(code: 'ab3cd', name: 'Zoé', token: 'x' * 129)), throwsFormatException);

      expect(serverRoundTrip(ServerMessage.watching(code: 'AB3CD', token: token)).spectatorToken, token);
      expect(serverRoundTrip(ServerMessage.watching(code: 'AB3CD')).spectatorToken, isNull,
          reason: 'un serveur d\'avant n\'en donne pas');
      ServerMessage watching(Object? token) => ServerMessage.fromJson({
            'v': onlineProtocolVersion,
            'type': 'watching',
            'params': {'code': 'AB3CD', 'token': token, 'features': <String>[]},
          });
      expect(watching(42).spectatorToken, isNull);
      expect(watching('court').spectatorToken, isNull);
    });

    test('`begin` et `rematch` côté client', () {
      expect(roundTrip(ClientMessage.begin()).type, ClientMessageType.begin);
      expect(roundTrip(ClientMessage.rematch(RematchAnswer.refuse)).rematchAnswer, RematchAnswer.refuse);
      expect(() => ClientMessage.fromJson({'v': onlineProtocolVersion, 'type': 'rematch', 'params': {'answer': 'maybe'}}),
          throwsFormatException);
    });

    test('`rematch` côté serveur : étape, proposeur, temps restant, réponses', () {
      final m = serverRoundTrip(ServerMessage.rematch(
        status: RematchStatus.pending,
        proposerSeat: 2,
        remainingMs: 45000,
        answers: const {2: true, 0: false},
      ));
      expect(m.rematchStatus, RematchStatus.pending);
      expect(m.proposerSeat, 2);
      expect(m.remaining, const Duration(seconds: 45));
      expect(m.rematchAnswers, {2: true, 0: false});
      final bare = serverRoundTrip(ServerMessage.rematch(status: RematchStatus.cancelled));
      expect((bare.proposerSeat, bare.remaining, bare.rematchAnswers), (null, null, const <int, bool>{}));
    });

    test('le serveur annonce plus que l\'app : l\'app n\'annonce que ce qu\'elle gère', () {
      expect(serverFeatures, containsAll([seatBotsFeature, startSignalFeature, rematchFeature, emotes2Feature]));
      expect(serverFeatures, containsAll(clientFeatures));
    });
  });

  group('pseudo : ce que le serveur refuse', () {
    test('une moitié de paire de substitution isolée est refusée, un emoji entier non', () {
      expect(isValidOnlineName('A\u{d800}B'), isFalse);
      expect(isValidOnlineName('Lolo🎲'), isTrue);
      expect(isValidOnlineName('Lolo❤️'), isTrue, reason: 'le sélecteur FE0F fait partie des emoji courants');
    });

    test('les caractères invisibles qui font passer un joueur pour un autre sont refusés', () {
      for (final sneaky in ['An\u00adna', 'An\u034fna', 'An\u061cna', 'Anna\u3164', '\u2800', 'An\u180ena']) {
        expect(isValidOnlineName(sneaky), isFalse, reason: sneaky.runes.map((r) => r.toRadixString(16)).join(' '));
      }
    });
  });
}

class JsonName {
  final String value;
  const JsonName(this.value);
  @override
  String toString() => 'pseudo ${value.replaceAll('\n', r'\n').replaceAll('\u0000', r'\0')}';

}
