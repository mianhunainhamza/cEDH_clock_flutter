class Player {
  final String userId;
  final String name;
  final int playerNumber;
  final int timeRemaining;
  final PlayerStatus status;
  final bool isConnected;
  final DateTime joinedAt;

  Player({
    required this.userId,
    required this.name,
    required this.playerNumber,
    required this.timeRemaining,
    this.status = PlayerStatus.waiting,
    this.isConnected = true,
    required this.joinedAt,
  });

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      playerNumber: map['playerNumber'] ?? 0,
      timeRemaining: map['timeRemaining'] ?? 0,
      status: PlayerStatus.values[map['status'] ?? 0],
      isConnected: map['isConnected'] ?? true,
      joinedAt: DateTime.fromMillisecondsSinceEpoch(map['joinedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'playerNumber': playerNumber,
      'timeRemaining': timeRemaining,
      'status': status.index,
      'isConnected': isConnected,
      'joinedAt': joinedAt.millisecondsSinceEpoch,
    };
  }

  Player copyWith({
    String? userId,
    String? name,
    int? playerNumber,
    int? timeRemaining,
    PlayerStatus? status,
    bool? isConnected,
    DateTime? joinedAt,
  }) {
    return Player(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      playerNumber: playerNumber ?? this.playerNumber,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      status: status ?? this.status,
      isConnected: isConnected ?? this.isConnected,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}


enum PlayerStatus {
  waiting,
  active,
  priority,
  eliminated,
}
