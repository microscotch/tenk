import 'dart:convert';
import 'dart:math';

import 'package:test/test.dart';

import '../../lib/game/avatar_catalog.dart';
import '../../lib/game/game_recording.dart';
import '../../lib/game/online/protocol.dart';
import '../src/limits.dart';
import '../src/room.dart';
import '../src/room_manager.dart';
import 'fake_connection.dart';
import 'fake_scheduler.dart';

/// Des dés choisis : [prefix] d'abord (faces de 1 à 6), puis toujours des as.
class _Dice implements Random {
  final List<int> prefix;
  var _i = 0;
  _Dice(this.prefix);

  @override
  int nextInt(int max) {
    if (_i >= prefix.length) return 0;
    final value = prefix[_i++] - 1;
    if (value >= max) throw StateError('face ${value + 1} hors de 1..$max');
    return value;
  }

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

void main() {
  late DateTime clock;
  late FakeScheduler scheduler;
  late RoomManager manager;
  late List<int> dicePrefix;

  /// Le scénario d'une partie de [count] joueurs : le tirage donne la main au
  /// siège 0, qui fait une quinte d'as (10000 pile) ; chaque autre joueur craque
  /// ensuite son dernier tour — la partie est finie.
  List<int> quickGame(int count) => [
        for (var i = 0; i < count; i++) 2 + i,
        1, 1, 1, 1, 1,
        for (var i = 1; i < count; i++) ...[2, 3, 4, 6, 2],
      ];

  setUp(() {
    clock = DateTime(2026, 10, 11, 12);
    scheduler = FakeScheduler(onAdvance: (d) => clock = clock.add(d));
    dicePrefix = quickGame(2);
    manager = RoomManager(
      config: const ServerConfig(),
      now: () => clock,
      secure: Random(99),
      authorityRandom: () => _Dice(dicePrefix),
      scheduler: scheduler,
    );
  });

  // Une adresse par connexion : les limites par adresse ne sont pas ce qu'on teste ici.
  var nextIp = 0;
  (FakeConnection, Session) open() {
    final connection = FakeConnection();
    return (connection, manager.connect(connection, '10.0.${nextIp ~/ 200}.${nextIp++ % 200}')!);
  }

  void send(Session session, ClientMessage message) => manager.onMessage(session, jsonEncode(message.toJson()));

  /// Un salon de [count] joueurs ; [features] dit ce que chacun annonce (par
  /// défaut, tout ce que le serveur connaît).
  (String, List<(FakeConnection, Session)>) lobby(int count, {List<List<String>>? features}) {
    List<String> f(int i) => features?[i] ?? serverFeatures;
    final host = open();
    send(host.$2, ClientMessage.create(name: 'J1', features: f(0)));
    final code = host.$1.of(ServerMessageType.joined).last.roomCode;
    final players = [host];
    for (var i = 1; i < count; i++) {
      final p = open();
      send(p.$2, ClientMessage.join(code: code, name: 'J${i + 1}', features: f(i)));
      players.add(p);
    }
    return (code, players);
  }

  (String, List<(FakeConnection, Session)>) started(int count, {List<List<String>>? features}) {
    final (code, players) = lobby(count, features: features);
    send(players.first.$2, ClientMessage.start());
    return (code, players);
  }

  /// Un spectateur du salon [code] : sa connexion, sa session.
  (FakeConnection, Session) watcher(
    String code, {
    String name = 'Zoé',
    List<String> features = clientFeatures,
    AvatarLook? avatar,
    String? token,
  }) {
    final w = open();
    send(w.$2, ClientMessage.watch(code: code, name: name, features: features, avatar: avatar, token: token));
    return w;
  }

  /// Joue la partie de [room] jusqu'au bout (voir [quickGame]) : la quinte d'as
  /// du premier joueur, puis le craque des autres.
  void playToEnd(Room room, List<(FakeConnection, Session)> players) {
    send(players[room.authority!.currentSeat!].$2, ClientMessage.begin());
    for (var step = 0; room.phase != RoomPhase.over; step++) {
      // Une boucle synchrone échapperait au délai de package:test : un coup refusé
      // la ferait tourner sans fin.
      if (step > 100) fail('la partie ne finit pas (coup refusé ?)');
      final seat = room.authority!.currentSeat!;
      final turn = room.authority!.engine!.activeTurn;
      final intent = turn == null
          ? GameActionType.startTurn
          : turn.busted
              ? GameActionType.endBustedTurn
              : turn.pendingRoll != null
                  ? GameActionType.applyKeep
                  : GameActionType.roll;
      send(players[seat].$2, ClientMessage.play(intent, params: switch (intent) {
        GameActionType.applyKeep => const {'declineFivesCount': 0},
        GameActionType.startTurn => const {'useFullHand': true},
        _ => const {},
      }));
    }
  }

  group('spectateurs', () {
    test('rejoindre une partie commencée : refusé, mais regardable pour un client qui sait regarder', () {
      final (code, _) = started(2);
      final late = open();
      send(late.$2, ClientMessage.join(code: code, name: 'Zoé'));
      final error = late.$1.of(ServerMessageType.error).last;
      expect(error.errorCode, ErrorCode.gameStarted);
      expect(error.watchable, isTrue);

      final old = open();
      send(old.$2, ClientMessage.join(code: code, name: 'Vieux', features: const [keepSelectionFeature]));
      expect(old.$1.of(ServerMessageType.error).last.watchable, isFalse, reason: 'une app d\'avant ne saurait pas regarder');
    });

    test('regarder : watching, le journal entier, puis la liste des spectateurs chez tous', () {
      final (code, players) = started(2);
      final (conn, _) = watcher(code, avatar: const AvatarLook(color: 'blue', animal: 'cat'));
      expect(conn.of(ServerMessageType.watching).single.roomCode, code);
      expect(conn.of(ServerMessageType.joined), isEmpty, reason: 'ni siège ni jeton');
      expect(conn.of(ServerMessageType.snapshot).single.actions, hasLength(manager.room(code)!.authority!.actions.length));
      final spectators = players[0].$1.lastRoom.spectators;
      expect(spectators.single.name, 'Zoé');
      expect(spectators.single.animal, 'cat');
      expect(conn.lastRoom.spectators, spectators);
      expect(manager.room(code)!.seatCount, 2, reason: 'un spectateur ne prend pas de siège');
    });

    test('le spectateur reçoit les coups joués, mais ne peut pas jouer', () {
      final (code, players) = started(2);
      final (conn, session) = watcher(code);
      final room = manager.room(code)!;
      final starter = room.authority!.currentSeat!;
      send(players[starter].$2, ClientMessage.begin());
      send(players[starter].$2, ClientMessage.play(GameActionType.roll));
      expect(conn.of(ServerMessageType.action).single.action.type, GameActionType.roll);

      final before = room.authority!.actions.length;
      send(session, ClientMessage.play(GameActionType.applyKeep, params: const {'declineFivesCount': 0}));
      expect(conn.lastError, ErrorCode.badRequest);
      expect(room.authority!.actions.length, before);
    });

    test('il voit le choix de 5 en cours, à son arrivée comme ensuite', () {
      final (code, players) = started(2);
      final room = manager.room(code)!;
      final starter = players[room.authority!.currentSeat!].$2;
      send(starter, ClientMessage.begin());
      send(starter, ClientMessage.play(GameActionType.roll));
      send(starter, ClientMessage.select(declineFivesCount: 0));
      final (early, _) = watcher(code);
      final seq = room.authority!.actions.length;
      expect(early.of(ServerMessageType.selection).single.seq, seq, reason: 'la sélection déjà faite');
      send(starter, ClientMessage.select(declineFivesCount: 0));
      expect(early.of(ServerMessageType.selection), hasLength(2), reason: 'puis chaque nouvelle');
    });

    test('il voit les émotions des joueurs, sans pouvoir en envoyer', () {
      final (code, players) = started(2);
      final (conn, session) = watcher(code);
      // Le spectateur d'abord : après l'émotion d'un joueur, le délai entre deux
      // émotions d'un même siège masquerait une fuite sous ce siège.
      send(session, ClientMessage.emote(Emote.joyful));
      expect(conn.lastError, ErrorCode.badRequest);
      expect(players[1].$1.of(ServerMessageType.emote), isEmpty);
      send(players[0].$2, ClientMessage.emote(Emote.joyful));
      expect(conn.of(ServerMessageType.emote).single.seat, 0);
    });

    test('partir, ou perdre sa connexion, le retire de la liste', () {
      final (code, players) = started(2);
      final (_, s1) = watcher(code, name: 'Zoé');
      final (_, s2) = watcher(code, name: 'Yann');
      expect(players[0].$1.lastRoom.spectators, hasLength(2));
      send(s1, ClientMessage.leave());
      expect(players[0].$1.lastRoom.spectators.single.name, 'Yann');
      manager.disconnect(s2);
      expect(players[0].$1.lastRoom.spectators, isEmpty);
    });

    test('un spectateur ne retient pas le salon : partis tous les joueurs, il se ferme', () {
      final (code, players) = started(2);
      final (conn, _) = watcher(code);
      send(players[0].$2, ClientMessage.leave());
      send(players[1].$2, ClientMessage.leave());
      expect(manager.room(code), isNull);
      expect(conn.received.last.type, ServerMessageType.closed, reason: 'prévenu avant la coupure');
      expect(conn.closed, isTrue);
      for (final (playerConn, _) in players) {
        expect(playerConn.of(ServerMessageType.closed), isEmpty, reason: 'réservé aux spectateurs');
      }
    });

    test('un pseudo déjà pris (joueur ou spectateur) est suffixé', () {
      final (code, players) = started(2);
      watcher(code, name: 'J1');
      watcher(code, name: 'J1');
      expect([for (final s in players[0].$1.lastRoom.spectators) s.name], ['J1 2', 'J1 3']);
    });

    test('pas de spectateur dans le salon d\'avant le départ, ni au-delà du nombre maximal', () {
      final (code, _) = lobby(2);
      expect(watcher(code).$1.lastError, ErrorCode.badRequest);

      final (code2, players) = started(2);
      for (var i = 0; i < maxSpectators; i++) {
        expect(watcher(code2, name: 'S$i').$1.lastError, isNull);
      }
      expect(watcher(code2, name: 'Trop').$1.lastError, ErrorCode.roomFull);
      final late = open();
      send(late.$2, ClientMessage.join(code: code2, name: 'Zoé'));
      expect(late.$1.of(ServerMessageType.error).last.watchable, isFalse, reason: 'plus de place pour regarder');
      expect(players[0].$1.lastRoom.spectators, hasLength(maxSpectators));
    });

    test('une partie suspendue se regarde encore', () {
      final (code, players) = started(2);
      manager.disconnect(players[1].$2);
      clock = clock.add(const Duration(minutes: 3));
      manager.sweep();
      expect(manager.room(code)!.phase, RoomPhase.suspended);
      final late = open();
      send(late.$2, ClientMessage.join(code: code, name: 'Zoé'));
      expect(late.$1.of(ServerMessageType.error).last.watchable, isTrue);
      expect(watcher(code).$1.lastError, isNull);
      expect(players[0].$1.lastRoom.spectators, hasLength(1));
    });

    test('un code inconnu : salon introuvable', () {
      expect(watcher('ZZZZZ').$1.lastError, ErrorCode.roomNotFound);
    });

    test('une partie finie ne se regarde plus', () {
      final (code, players) = started(2);
      final room = manager.room(code)!;
      playToEnd(room, players);
      final late = open();
      send(late.$2, ClientMessage.join(code: code, name: 'Zoé'));
      expect(late.$1.of(ServerMessageType.error).last.watchable, isFalse);
      expect(watcher(code).$1.lastError, ErrorCode.gameStarted);
    });

    test('une revanche : le spectateur reçoit le journal de la nouvelle partie', () {
      // Partie finie (playToEnd), puis revanche acceptée par les deux.
      final (code, players) = started(2);
      final (conn, _) = watcher(code);
      final room = manager.room(code)!;
      playToEnd(room, players);
      send(players[0].$2, ClientMessage.rematch(RematchAnswer.propose));
      send(players[1].$2, ClientMessage.rematch(RematchAnswer.accept));
      expect(room.phase, RoomPhase.playing);
      expect(conn.of(ServerMessageType.rematch), isEmpty, reason: 'le vote ne le regarde pas');
      expect(conn.of(ServerMessageType.snapshot), hasLength(2));
      expect(conn.of(ServerMessageType.snapshot).last.actions.first.type, GameActionType.presetOrder);
      expect(conn.of(ServerMessageType.joined), isEmpty, reason: 'toujours ni siège ni jeton');
      expect(players[0].$1.lastRoom.spectators.single.name, 'Zoé');
    });

    group('reconnexion d\'un spectateur', () {
      test('watching donne un jeton ; revenir avec lui avant que la coupure soit vue rend la même place', () {
        final (code, players) = started(2);
        final (first, _) = watcher(code);
        final token = first.of(ServerMessageType.watching).single.spectatorToken;
        expect(token, isNotNull);

        // La nouvelle connexion arrive alors que le serveur croit l'ancienne encore là.
        final (second, _) = watcher(code, token: token);
        expect(first.closed, isTrue, reason: 'l\'ancienne connexion est fermée');
        expect(second.of(ServerMessageType.watching).single.spectatorToken, token);
        expect(second.of(ServerMessageType.snapshot), hasLength(1));
        expect([for (final s in players[0].$1.lastRoom.spectators) s.name], ['Zoé'], reason: 'ni « Zoé 2 », ni deux places');
      });

      test('la vieille connexion qui tombe ensuite ne retire pas le spectateur revenu', () {
        final (code, players) = started(2);
        final (first, firstSession) = watcher(code);
        final token = first.of(ServerMessageType.watching).single.spectatorToken;
        final (second, _) = watcher(code, token: token);
        manager.disconnect(firstSession);
        expect(players[0].$1.lastRoom.spectators.single.name, 'Zoé');

        // Et il reçoit toujours la suite.
        final room = manager.room(code)!;
        send(players[room.authority!.currentSeat!].$2, ClientMessage.begin());
        send(players[room.authority!.currentSeat!].$2, ClientMessage.play(GameActionType.roll));
        expect(second.of(ServerMessageType.action), hasLength(1));
      });

      test('un jeton inconnu (la coupure a déjà été vue) : il entre comme un nouveau spectateur, même pseudo', () {
        final (code, players) = started(2);
        final (first, firstSession) = watcher(code);
        final token = first.of(ServerMessageType.watching).single.spectatorToken;
        manager.disconnect(firstSession);
        expect(players[0].$1.lastRoom.spectators, isEmpty);

        final (second, _) = watcher(code, token: token);
        expect(second.lastError, isNull);
        expect(players[0].$1.lastRoom.spectators.single.name, 'Zoé');
        final (stranger, _) = watcher(code, token: 'ffffffffffffffffffffffffffffffff');
        expect(stranger.lastError, isNull);
        expect(players[0].$1.lastRoom.spectators, hasLength(2), reason: 'un jeton inconnu ne prend la place de personne');
      });

      test('revenir avec son jeton passe même quand la liste est pleine entre-temps', () {
        final (code, _) = started(2);
        final (first, _) = watcher(code);
        final token = first.of(ServerMessageType.watching).single.spectatorToken;
        for (var i = 1; i < maxSpectators; i++) {
          watcher(code, name: 'S$i');
        }
        expect(watcher(code, name: 'Trop').$1.lastError, ErrorCode.roomFull);
        expect(watcher(code, token: token).$1.lastError, isNull);
      });
    });
  });
}
