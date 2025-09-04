// lib/models/game_room_model.dart
import 'package:cedh_chess_timer/models/player_model.dart';

class GameRoom {
  final String id;
  final String hostId;
  final int totalTime; // in seconds
  final Map<int, Player> players;
  final GameStatus status;
  final int activePlayer;
  final int priorityPlayer;
  final bool isPriorityRun;
  final DateTime createdAt;
  final DateTime? startedAt;

  // Pause consensus system
  final int? pauseRequestedBy; // Which player requested the pause
  final List<int> pauseApprovals; // Players who have approved the pause
  final int? waitingForApprovalFrom; // Current player we're waiting approval from

  GameRoom({
    required this.id,
    required this.hostId,
    required this.totalTime,
    required this.players,
    required this.status,
    this.activePlayer = 1,
    this.priorityPlayer = 0,
    this.isPriorityRun = false,
    required this.createdAt,
    this.startedAt,
    this.pauseRequestedBy,
    this.pauseApprovals = const [],
    this.waitingForApprovalFrom,
  });

  factory GameRoom.fromMap(Map<String, dynamic> map) {
    Map<int, Player> playerMap = {};

    if (map['players'] != null) {
      final rawPlayers = map['players'];

      if (rawPlayers is Map) {
        // Database stored as map { "1": {...}, "2": {...} }
        rawPlayers.forEach((key, value) {
          playerMap[int.parse(key.toString())] =
              Player.fromMap(Map<String, dynamic>.from(value));
        });
      } else if (rawPlayers is List) {
        // Database stored as list [ {...}, {...} ]
        for (var i = 0; i < rawPlayers.length; i++) {
          final value = rawPlayers[i];
          if (value != null) {
            playerMap[i] = Player.fromMap(Map<String, dynamic>.from(value));
          }
        }
      }
    }

    // Handle status safely
    GameStatus parsedStatus;
    if (map['status'] is int) {
      parsedStatus = GameStatus.values[map['status']];
    } else if (map['status'] is String) {
      parsedStatus = GameStatus.values.firstWhere(
            (e) => e.toString().split('.').last == map['status'],
        orElse: () => GameStatus.waiting,
      );
    } else {
      parsedStatus = GameStatus.waiting;
    }

    // Parse pause approvals list
    List<int> approvals = [];
    if (map['pauseApprovals'] != null) {
      if (map['pauseApprovals'] is List) {
        approvals = List<int>.from(map['pauseApprovals']);
      }
    }

    return GameRoom(
      id: map['id'] ?? '',
      hostId: map['hostId'] ?? '',
      totalTime: map['totalTime'] ?? 0,
      players: playerMap,
      status: parsedStatus,
      activePlayer: map['activePlayer'] ?? 0,
      priorityPlayer: map['priorityPlayer'] ?? 0,
      isPriorityRun: map['isPriorityRun'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      startedAt: map['startedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startedAt'])
          : null,
      pauseRequestedBy: map['pauseRequestedBy'],
      pauseApprovals: approvals,
      waitingForApprovalFrom: map['waitingForApprovalFrom'],
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> playersMap = {};
    players.forEach((key, value) {
      playersMap[key.toString()] = value.toMap();
    });

    return {
      'id': id,
      'hostId': hostId,
      'totalTime': totalTime,
      'players': playersMap,
      'status': status.index,
      'activePlayer': activePlayer,
      'priorityPlayer': priorityPlayer,
      'isPriorityRun': isPriorityRun,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'startedAt': startedAt?.millisecondsSinceEpoch,
      'pauseRequestedBy': pauseRequestedBy,
      'pauseApprovals': pauseApprovals,
      'waitingForApprovalFrom': waitingForApprovalFrom,
    };
  }

  GameRoom copyWith({
    String? id,
    String? hostId,
    int? totalTime,
    Map<int, Player>? players,
    GameStatus? status,
    int? activePlayer,
    int? priorityPlayer,
    bool? isPriorityRun,
    DateTime? createdAt,
    DateTime? startedAt,
    int? pauseRequestedBy,
    List<int>? pauseApprovals,
    int? waitingForApprovalFrom,
  }) {
    return GameRoom(
      id: id ?? this.id,
      hostId: hostId ?? this.hostId,
      totalTime: totalTime ?? this.totalTime,
      players: players ?? this.players,
      status: status ?? this.status,
      activePlayer: activePlayer ?? this.activePlayer,
      priorityPlayer: priorityPlayer ?? this.priorityPlayer,
      isPriorityRun: isPriorityRun ?? this.isPriorityRun,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      pauseRequestedBy: pauseRequestedBy ?? this.pauseRequestedBy,
      pauseApprovals: pauseApprovals ?? this.pauseApprovals,
      waitingForApprovalFrom: waitingForApprovalFrom ?? this.waitingForApprovalFrom,
    );
  }

  // Helper methods for pause consensus
  bool get isPauseRequestPending {
    return pauseRequestedBy != null && status == GameStatus.pauseRequested;
  }

  bool get isWaitingForMyApproval {
    return isPauseRequestPending && waitingForApprovalFrom != null;
  }

  String getPlayerName(int playerNumber) {
    return players[playerNumber]?.name ?? 'Player $playerNumber';
  }
}

enum GameStatus {
  waiting,
  started,
  paused,
  ended,
  pauseRequested, // New status for when pause is requested but not yet approved
}