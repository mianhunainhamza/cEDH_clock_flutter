// lib/controllers/game_controller.dart
import 'dart:async';
import 'package:cedh_chess_timer/config/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../config/app_routes.dart';
import '../models/game_room_model.dart';
import '../models/player_model.dart';
import '../screens/game_play_screen.dart';
import '../services/firebase_service.dart';

class GameController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService.to;

  // Observables
  final Rx<GameRoom?> currentRoom = Rx<GameRoom?>(null);
  final RxString currentUserId = ''.obs;
  final RxInt currentPlayerNumber = 0.obs;
  final RxBool isHost = false.obs;
  final RxBool isConnected = true.obs;

  // Timer variables
  Timer? _gameTimer;
  final RxBool isTimerRunning = false.obs;

  // Room subscription
  StreamSubscription? _roomSubscription;

  // Track previous game status to detect changes
  GameStatus? _previousGameStatus;

  @override
  void onInit() {
    super.onInit();
    // Keep screen on during gameplay
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  }

  @override
  void onClose() {
    _gameTimer?.cancel();
    _roomSubscription?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.onClose();
  }

  // Create a new room
  Future<String> createRoom(int totalTimeMinutes) async {
    try {
      currentUserId.value = DateTime.now().millisecondsSinceEpoch.toString();
      final room = await _firebaseService.createRoom(
        currentUserId.value,
        totalTimeMinutes * 60,
        'Host',
      );

      currentRoom.value = room;
      isHost.value = true;
      currentPlayerNumber.value = 1; // Host is always player 1
      _previousGameStatus = room.status;

      print(
        'Room created: ${room.id}, Host: ${isHost.value}, Player: ${currentPlayerNumber.value}',
      );
      _listenToRoom(room.id);

      return room.id;
    } catch (e) {
      throw Exception('Failed to create room: $e');
    }
  }

  // Join an existing room
  Future<void> joinRoom(String roomCode) async {
    try {
      currentUserId.value = DateTime.now().millisecondsSinceEpoch.toString();
      final room = await _firebaseService.joinRoom(
        roomCode,
        currentUserId.value,
        'Player',
      );

      currentRoom.value = room;
      isHost.value = room.hostId == currentUserId.value;
      _previousGameStatus = room.status;

      // Find our player number
      for (var entry in room.players.entries) {
        if (entry.value.userId == currentUserId.value) {
          currentPlayerNumber.value = entry.key;
          break;
        }
      }

      print(
        'Joined room: ${room.id}, Host: ${isHost.value}, Player: ${currentPlayerNumber.value}, Status: ${room.status}',
      );
      _listenToRoom(room.id);
    } catch (e) {
      throw Exception('Failed to join room: $e');
    }
  }

  // Listen to room updates
  void _listenToRoom(String roomCode) {
    print('Starting to listen to room: $roomCode');
    _roomSubscription?.cancel();

    _roomSubscription = _firebaseService
        .listenToRoom(roomCode)
        .listen(
          (room) {
            final previousStatus = _previousGameStatus;
            final currentStatus = room.status;

            print('=== ROOM UPDATE ===');
            print(
              'Player ${currentPlayerNumber.value} (${isHost.value ? "Host" : "Guest"})',
            );
            print('Status change: $previousStatus → $currentStatus');
            print('Players in room: ${room.players.length}');
            print('Current route: ${Get.currentRoute}');
            print('==================');

            // Store previous status
            _previousGameStatus = currentStatus;

            // Update current room
            currentRoom.value = room;

            _handleGameStatusChange(previousStatus, currentStatus, room);

            // Handle pause request notifications
            _handlePauseRequestNotifications(room);

            // Start timer if we're the active player and game is started
            if (room.status == GameStatus.started &&
                room.activePlayer == currentPlayerNumber.value &&
                !room.isPriorityRun) {
              _startTimer();
            } else {
              _stopTimer();
            }
          },
          onError: (error) {
            print('Room subscription error: $error');
            Get.snackbar('Error', 'Connection lost: $error');
            isConnected.value = false;
          },
        );
  }

  // Add this new method after _handleGameStatusChange
  void _handlePauseRequestNotifications(GameRoom room) {
    if (room.status == GameStatus.pauseRequested) {
      // Show notification to the player waiting for approval
      if (room.waitingForApprovalFrom == currentPlayerNumber.value) {
        final requesterName = room.getPlayerName(room.pauseRequestedBy!);
        Get.snackbar(
          'Pause Request',
          '$requesterName has paused the game. Tap thumbs up to continue.',
          duration: Duration(seconds: 5),
          backgroundColor: AppTheme.primaryColor.withOpacity(0.9),
          colorText: AppTheme.primaryTextColor,
        );
        HapticFeedback.mediumImpact();
      }
    }

    // Show notification when game resumes after consensus
    if (_previousGameStatus == GameStatus.paused && room.status == GameStatus.started) {
      Get.snackbar(
        'Game Resumed',
        'All players agreed. Game continues!',
        duration: Duration(seconds: 2),
        backgroundColor: Get.theme.colorScheme.surface.withOpacity(0.9),
      );
    }
  }

  // Handle game status changes
  void _handleGameStatusChange(
    GameStatus? previousStatus,
    GameStatus currentStatus,
    GameRoom room,
  ) {
    print(
      'Handling status change: $previousStatus → $currentStatus for player ${currentPlayerNumber.value}',
    );

    // Navigate to gameplay when game starts
    if (previousStatus == GameStatus.waiting &&
        currentStatus == GameStatus.started) {
      print(
        '🎮 GAME STARTED! Player ${currentPlayerNumber.value} should navigate to gameplay',
      );
      _navigateToGameplay();
    }

    // Handle game ending
    if (currentStatus == GameStatus.ended) {
      _stopTimer();
      Get.snackbar(
        'Game Over',
        'The game has ended',
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Navigate to gameplay screen
  void _navigateToGameplay() {
    print("➡️ Navigating to gameplay...");
    Get.offAllNamed(AppRoutes.gameplay);
  }

  // Start the game (host only)
  Future<void> startGame() async {
    if (!isHost.value || currentRoom.value == null) {
      print(
        '❌ Cannot start game - Host: ${isHost.value}, Room: ${currentRoom.value != null}',
      );
      return;
    }

    final room = currentRoom.value!;
    print('🎯 Host starting game with ${room.players.length} players');

    try {
      await _firebaseService.startGame(room.id);
      print('✅ Game start request sent to Firebase for room ${room.id}');
    } catch (e) {
      print('❌ Error starting game: $e');
      Get.snackbar('Error', 'Failed to start game: $e');
    }
  }

  // Start timer
  void _startTimer() {
    _stopTimer();
    isTimerRunning.value = true;

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final room = currentRoom.value;
      if (room == null) return;

      final player = room.players[currentPlayerNumber.value];
      if (player == null) return;

      if (player.timeRemaining > 0) {
        final newTime = player.timeRemaining - 1;
        _firebaseService.updatePlayerTime(
          room.id,
          currentPlayerNumber.value,
          newTime,
        );

        // Vibrate when time is low
        if (newTime <= 30 && newTime % 10 == 0) {
          HapticFeedback.mediumImpact();
        }

        // Auto eliminate when time runs out
        if (newTime <= 0) {
          eliminatePlayer();
        }
      }
    });
  }

  // Stop timer
  void _stopTimer() {
    _gameTimer?.cancel();
    isTimerRunning.value = false;
  }

  // Pass priority
  Future<void> passPriority() async {
    final room = currentRoom.value;
    if (room == null) return;

    try {
      await _firebaseService.passPriority(room.id, currentPlayerNumber.value);
      HapticFeedback.lightImpact();
    } catch (e) {
      Get.snackbar('Error', 'Failed to pass priority: $e');
    }
  }

  // End turn
  Future<void> endTurn() async {
    final room = currentRoom.value;
    if (room == null) return;

    try {
      await _firebaseService.endTurn(room.id, currentPlayerNumber.value);
      HapticFeedback.mediumImpact();
    } catch (e) {
      Get.snackbar('Error', 'Failed to end turn: $e');
    }
  }

  // Eliminate player
  Future<void> eliminatePlayer() async {
    final room = currentRoom.value;
    if (room == null) return;

    try {
      await _firebaseService.eliminatePlayer(
        room.id,
        currentPlayerNumber.value,
      );
      HapticFeedback.heavyImpact();
      Get.back();
      Get.snackbar('Info', 'Room has been finished');
    } catch (e) {
      Get.snackbar('Error', 'Failed to eliminate player: $e');
    }
  }

  // Toggle pause
  // Future<void> togglePause() async {
  //   final room = currentRoom.value;
  //   if (room == null || room.activePlayer != currentPlayerNumber.value) return;
  //
  //   try {
  //     final isPaused = room.status == GameStatus.paused;
  //     await _firebaseService.togglePause(room.id, !isPaused);
  //     HapticFeedback.lightImpact();
  //   } catch (e) {
  //     Get.snackbar('Error', 'Failed to toggle pause: $e');
  //   }
  // }


// Request pause (active player only)
  Future<void> requestPause() async {
    final room = currentRoom.value;
    if (room == null || room.activePlayer != currentPlayerNumber.value) return;

    try {
      await _firebaseService.requestPause(room.id, currentPlayerNumber.value);
      HapticFeedback.lightImpact();
      Get.snackbar(
        'Pause Requested',
        backgroundColor: AppTheme.primaryColor,
        colorText:AppTheme.primaryTextColor,
        'Waiting for other players to agree...',
        duration: Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to request pause: $e');
    }
  }

  // Add these new getters to your existing GameController class
  bool get canApprovePause {
    final room = currentRoom.value;
    return room != null &&
        room.status == GameStatus.pauseRequested &&
        room.waitingForApprovalFrom == currentPlayerNumber.value;
  }

  bool get isPauseRequestPending {
    final room = currentRoom.value;
    return room?.isPauseRequestPending ?? false;
  }

// Resume game (active player only)
  Future<void> resumeGame() async {
    final room = currentRoom.value;
    if (room == null || room.activePlayer != currentPlayerNumber.value) return;

    try {
      await _firebaseService.resumeGame(room.id);
      HapticFeedback.lightImpact();
    } catch (e) {
      Get.snackbar('Error', 'Failed to resume game: $e');
    }
  }

// Approve pause request
  Future<void> approvePauseRequest() async {
    final room = currentRoom.value;
    if (room == null || !canApprovePause) return;

    try {
      await _firebaseService.approvePauseRequest(room.id, currentPlayerNumber.value);
      HapticFeedback.lightImpact();
      Get.snackbar(
        'Approved',
        backgroundColor: AppTheme.primaryColor,
        colorText:AppTheme.primaryTextColor,
        'You approved the pause request',
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to approve pause: $e');
    }
  }

  // Leave room
  Future<void> leaveRoom() async {
    final room = currentRoom.value;
    if (room == null) return;

    try {
      if (isHost.value) {
        await _firebaseService.deleteRoom(room.id);
      } else {
        await _firebaseService.leaveRoom(room.id, currentPlayerNumber.value);
      }

      _cleanup();
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to leave room: $e');
    }
  }

  // Cleanup
  void _cleanup() {
    _gameTimer?.cancel();
    _roomSubscription?.cancel();
    currentRoom.value = null;
    currentPlayerNumber.value = 0;
    isHost.value = false;
    isTimerRunning.value = false;
    _previousGameStatus = null;
  }

  // Helper methods
  bool get isActivePlayer {
    final room = currentRoom.value;
    return room?.activePlayer == currentPlayerNumber.value;
  }

  bool get isPriorityPlayer {
    final room = currentRoom.value;
    return room?.priorityPlayer == currentPlayerNumber.value;
  }

  bool get isInPriorityRun {
    final room = currentRoom.value;
    return room?.isPriorityRun ?? false;
  }

  Player? get currentPlayer {
    final room = currentRoom.value;
    return room?.players[currentPlayerNumber.value];
  }

  List<Player> get playersInTurnOrder {
    final room = currentRoom.value;
    if (room == null) return [];

    final players = room.players.values.toList();
    players.sort((a, b) => a.playerNumber.compareTo(b.playerNumber));
    return players;
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  bool get canStartGame {
    final room = currentRoom.value;
    return isHost.value &&
        room != null &&
        room.players.length >= 2 &&
        room.status == GameStatus.waiting;
  }

  bool get isGameStarted {
    final room = currentRoom.value;
    return room?.status == GameStatus.started;
  }

  bool get isGamePaused {
    final room = currentRoom.value;
    return room?.status == GameStatus.paused;
  }
}
