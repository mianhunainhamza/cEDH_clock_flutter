// lib/services/firebase_service.dart
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import '../models/game_room_model.dart';
import '../models/player_model.dart';

class FirebaseService extends GetxService {
  static FirebaseService get to => Get.find();

  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Generate random room code
  String generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random rnd = Random();
    return String.fromCharCodes(
      Iterable.generate(5, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
  }

  // Create a new game room
  Future<GameRoom> createRoom(
      String hostId,
      int totalTime,
      String hostName,
      ) async {
    try {
      String roomCode = generateRoomCode();

      // Check if room code already exists
      while (await _roomExists(roomCode)) {
        roomCode = generateRoomCode();
      }

      // Host automatically joins as player 1
      final hostPlayer = Player(
        userId: hostId,
        name: hostName,
        playerNumber: 1,
        timeRemaining: totalTime,
        joinedAt: DateTime.now(),
      );

      final room = GameRoom(
        id: roomCode,
        hostId: hostId,
        totalTime: totalTime,
        players: {1: hostPlayer},
        status: GameStatus.waiting,
        createdAt: DateTime.now(),
      );

      print('Creating room $roomCode with data: ${room.toMap()}');
      await _database.ref('rooms/$roomCode').set(room.toMap());

      // Verify room was created
      final verifySnapshot = await _database.ref('rooms/$roomCode').get();
      print('Room created verification: ${verifySnapshot.exists}');

      return room;
    } catch (e) {
      throw Exception('Failed to create room: $e');
    }
  }

  // Check if room exists
  Future<bool> _roomExists(String roomCode) async {
    try {
      final snapshot = await _database.ref('rooms/$roomCode').get();
      return snapshot.exists;
    } catch (e) {
      return false;
    }
  }

  // Join a room
  Future<GameRoom> joinRoom(
      String roomCode,
      String userId,
      String userName,
      ) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');
      final snapshot = await roomRef.get();

      if (!snapshot.exists) {
        throw Exception('Room not found');
      }

      final room = GameRoom.fromMap(
        Map<String, dynamic>.from(snapshot.value as Map),
      );

      if (room.status != GameStatus.waiting) {
        throw Exception('Game already started');
      }

      if (room.players.length >= 4) {
        throw Exception('Room is full');
      }

      // Find available player number
      int playerNumber = 1;
      for (int i = 1; i <= 4; i++) {
        if (!room.players.containsKey(i)) {
          playerNumber = i;
          break;
        }
      }

      final player = Player(
        userId: userId,
        name: userName,
        playerNumber: playerNumber,
        timeRemaining: room.totalTime,
        joinedAt: DateTime.now(),
      );

      print('Player $playerNumber joining room $roomCode');
      await roomRef.child('players/$playerNumber').set(player.toMap());

      final updatedSnapshot = await roomRef.get();
      final updatedRoom = GameRoom.fromMap(
        Map<String, dynamic>.from(updatedSnapshot.value as Map),
      );

      print('Player joined successfully. Room now has ${updatedRoom.players.length} players');
      return updatedRoom;
    } catch (e) {
      throw Exception('Failed to join room: $e');
    }
  }

  // Listen to room updates
  Stream<GameRoom> listenToRoom(String roomCode) {
    print('Setting up Firebase listener for room: $roomCode');

    return _database.ref('rooms/$roomCode').onValue.map((event) {
      if (event.snapshot.exists) {
        final roomData = Map<String, dynamic>.from(event.snapshot.value as Map);
        final room = GameRoom.fromMap(roomData);

        print('📡 Firebase data received for room $roomCode:');
        print('   Status: ${room.status}');
        print('   Players: ${room.players.length}');
        print('   Raw status value: ${roomData['status']}');

        return room;
      }
      throw Exception('Room not found');
    });
  }

  // Start the game
  Future<void> startGame(String roomCode) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');

      print('🚀 Starting game for room $roomCode');
      print('   Setting status to: ${GameStatus.started.index}');
      print('   Setting activePlayer to: 1');

      final updateData = {
        'status': GameStatus.started.index,
        'startedAt': DateTime.now().millisecondsSinceEpoch,
        'activePlayer': 1,
      };

      await roomRef.update(updateData);

      print('✅ Game start update sent to Firebase');

      // Verify the update was applied
      final verifySnapshot = await roomRef.get();
      if (verifySnapshot.exists) {
        final verifyData = Map<String, dynamic>.from(verifySnapshot.value as Map);
        print('🔍 Verification - Room status after update: ${verifyData['status']}');
      }

    } catch (e) {
      print('❌ Firebase error starting game: $e');
      throw Exception('Failed to start game: $e');
    }
  }

  // Pass priority
  Future<void> passPriority(String roomCode, int currentPlayer) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');
      final snapshot = await roomRef.get();
      final room = GameRoom.fromMap(
        Map<String, dynamic>.from(snapshot.value as Map),
      );

      int nextPlayer = _getNextPlayer(
        currentPlayer,
        room.players.keys.toList(),
      );

      if (room.isPriorityRun) {
        if (nextPlayer == room.activePlayer) {
          // End priority run
          await roomRef.update({'isPriorityRun': false, 'priorityPlayer': 0});
        } else {
          await roomRef.update({'priorityPlayer': nextPlayer});
        }
      }
    } catch (e) {
      throw Exception('Failed to pass priority: $e');
    }
  }

  // End turn
  Future<void> endTurn(String roomCode, int currentPlayer) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');
      final snapshot = await roomRef.get();
      final room = GameRoom.fromMap(
        Map<String, dynamic>.from(snapshot.value as Map),
      );

      int nextPlayer = _getNextPlayer(
        currentPlayer,
        room.players.keys.toList(),
      );

      await roomRef.update({
        'activePlayer': nextPlayer,
        'isPriorityRun': true,
        'priorityPlayer': _getNextPlayer(
          nextPlayer,
          room.players.keys.toList(),
        ),
      });
    } catch (e) {
      throw Exception('Failed to end turn: $e');
    }
  }

  // Update player time
  Future<void> updatePlayerTime(
      String roomCode,
      int playerNumber,
      int timeRemaining,
      ) async {
    try {
      await _database
          .ref('rooms/$roomCode/players/$playerNumber/timeRemaining')
          .set(timeRemaining);
    } catch (e) {
      throw Exception('Failed to update player time: $e');
    }
  }

  // Eliminate player
  Future<void> eliminatePlayer(String roomCode, int playerNumber) async {
    try {
      await _database
          .ref('rooms/$roomCode/players/$playerNumber/status')
          .set(PlayerStatus.eliminated.index);
    } catch (e) {
      throw Exception('Failed to eliminate player: $e');
    }
  }

  // Pause/Resume timer
  Future<void> togglePause(String roomCode, bool isPaused) async {
    try {
      await _database
          .ref('rooms/$roomCode/status')
          .set(isPaused ? GameStatus.paused.index : GameStatus.started.index);
    } catch (e) {
      throw Exception('Failed to toggle pause: $e');
    }
  }

  // Add these three new methods to your FirebaseService class

// Request pause (active player only)
  Future<void> requestPause(String roomCode, int activePlayerNumber) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');
      final snapshot = await roomRef.get();

      if (!snapshot.exists) {
        throw Exception('Room not found');
      }

      final room = GameRoom.fromMap(
        Map<String, dynamic>.from(snapshot.value as Map),
      );

      // Find the next player in turn order (excluding the active player)
      final availablePlayers = room.players.keys.toList()
        ..sort()
        ..remove(activePlayerNumber);

      if (availablePlayers.isEmpty) {
        // Only one player, pause immediately
        await roomRef.update({
          'status': GameStatus.paused.index,
        });
        return;
      }

      final firstPlayerToApprove = availablePlayers.first;

      final updateData = {
        'status': GameStatus.pauseRequested.index,
        'pauseRequestedBy': activePlayerNumber,
        'pauseApprovals': [], // Reset approvals
        'waitingForApprovalFrom': firstPlayerToApprove,
      };

      await roomRef.update(updateData);
      print('✅ Pause requested by player $activePlayerNumber, waiting for approval from player $firstPlayerToApprove');

    } catch (e) {
      throw Exception('Failed to request pause: $e');
    }
  }

// Approve pause request
  Future<void> approvePauseRequest(String roomCode, int approvingPlayer) async {
    try {
      final roomRef = _database.ref('rooms/$roomCode');
      final snapshot = await roomRef.get();

      if (!snapshot.exists) {
        throw Exception('Room not found');
      }

      final room = GameRoom.fromMap(
        Map<String, dynamic>.from(snapshot.value as Map),
      );

      if (room.status != GameStatus.pauseRequested) {
        throw Exception('No pause request pending');
      }

      if (room.waitingForApprovalFrom != approvingPlayer) {
        throw Exception('Not your turn to approve');
      }

      // Add this player to approvals
      final newApprovals = List<int>.from(room.pauseApprovals)..add(approvingPlayer);

      // Find remaining players who need to approve (excluding the requester and those already approved)
      final allPlayers = room.players.keys.toList()..sort();
      final remainingPlayers = allPlayers
          .where((p) => p != room.pauseRequestedBy && !newApprovals.contains(p))
          .toList();

      Map<String, dynamic> updateData;

      if (remainingPlayers.isEmpty) {
        // All players have approved, pause the game
        updateData = {
          'status': GameStatus.started.index,
          'pauseRequestedBy': null,
          'pauseApprovals': [],
          'waitingForApprovalFrom': null,
        };
        print('✅ All players approved pause request, game is now started');
      } else {
        // Move to next player for approval
        final nextPlayer = remainingPlayers.first;
        updateData = {
          'pauseApprovals': newApprovals,
          'waitingForApprovalFrom': nextPlayer,
        };
        print('✅ Player $approvingPlayer approved pause, waiting for player $nextPlayer');
      }

      await roomRef.update(updateData);

    } catch (e) {
      throw Exception('Failed to approve pause request: $e');
    }
  }

// Resume game (active player only)
  Future<void> resumeGame(String roomCode) async {
    try {
      final updateData = {
        'status': GameStatus.started.index,
        'pauseRequestedBy': null,
        'pauseApprovals': [],
        'waitingForApprovalFrom': null,
      };

      await _database.ref('rooms/$roomCode').update(updateData);
      print('✅ Game resumed');
    } catch (e) {
      throw Exception('Failed to resume game: $e');
    }
  }


  // Get next player in turn order
  int _getNextPlayer(int currentPlayer, List<int> availablePlayers) {
    availablePlayers.sort();
    int currentIndex = availablePlayers.indexOf(currentPlayer);
    return availablePlayers[(currentIndex + 1) % availablePlayers.length];
  }

  // Leave room
  Future<void> leaveRoom(String roomCode, int playerNumber) async {
    try {
      await _database.ref('rooms/$roomCode/players/$playerNumber').remove();
    } catch (e) {
      throw Exception('Failed to leave room: $e');
    }
  }

  // Delete room (host only)
  Future<void> deleteRoom(String roomCode) async {
    try {
      await _database.ref('rooms/$roomCode').remove();
    } catch (e) {
      throw Exception('Failed to delete room: $e');
    }
  }
}