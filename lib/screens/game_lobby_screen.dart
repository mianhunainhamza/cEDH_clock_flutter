// lib/screens/game_lobby_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../config/app_font.dart';
import '../config/app_theme.dart';
import '../controllers/game_controller.dart';
import '../models/game_room_model.dart';
import '../models/player_model.dart';
import 'game_play_screen.dart';

class GameLobbyScreen extends StatelessWidget {
  const GameLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GameController controller = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isHost.value ? 'Host Lobby' : 'Game Lobby',
          style: AppFonts.titleLargeStyle.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        backgroundColor: AppTheme.surfaceColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => controller.leaveRoom(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Obx(() {
            final room = controller.currentRoom.value;
            if (room == null) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Room Code Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Room Code',
                          style: AppFonts.titleMediumStyle.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _copyToClipboard(room.id),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                room.id,
                                style: AppFonts.codeTextStyle.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.copy,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to copy',
                          style: AppFonts.bodySmallStyle.copyWith(
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Players Section
                  Text(
                    'Players (${room.players.length}/4)',
                    style: AppFonts.headlineSmallStyle.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Player Grid
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        final playerNumber = index + 1;
                        final player = room.players[playerNumber];

                        return _buildPlayerCard(
                          playerNumber: playerNumber,
                          player: player,
                          totalTime: room.totalTime,
                          isCurrentPlayer: controller.currentPlayerNumber.value == playerNumber,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Game Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accentColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer,
                          color: AppTheme.accentColor,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Timer: ${controller.formatTime(room.totalTime)} per player',
                          style: AppFonts.bodyMediumStyle.copyWith(
                            color: AppTheme.primaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons - Only show if game hasn't started
                  if (controller.isHost.value) ...[
                    // Start Game Button (Host only)
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: controller.canStartGame
                            ? AppTheme.primaryGradient
                            : LinearGradient(
                          colors: [
                            AppTheme.buttonDisabledColor,
                            AppTheme.buttonDisabledColor.withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: controller.canStartGame
                            ? [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                            : null,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: controller.canStartGame ? () {
                            print('Start game button pressed - Players: ${room.players.length}');
                            controller.startGame();
                          } : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            alignment: Alignment.center,
                            child: Text(
                              room.players.length < 2
                                  ? 'Waiting for players...'
                                  : 'Start Game',
                              style: AppFonts.buttonLargeStyle.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    // Waiting for Host
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppTheme.waitingColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.waitingColor.withOpacity(0.5),
                        ),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: AppTheme.waitingColor,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Waiting for Host...',
                              style: AppFonts.buttonMediumStyle.copyWith(
                                color: AppTheme.waitingColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPlayerCard({
    required int playerNumber,
    Player? player,
    required int totalTime,
    required bool isCurrentPlayer,
  }) {
    final playerColor = AppTheme.getPlayerColor(playerNumber);
    final bool isEmpty = player == null;

    return Container(
      decoration: BoxDecoration(
        color: isEmpty
            ? AppTheme.surfaceColor.withOpacity(0.5)
            : playerColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEmpty
              ? AppTheme.secondaryTextColor.withOpacity(0.3)
              : isCurrentPlayer
              ? AppTheme.accentColor
              : playerColor.withOpacity(0.5),
          width: isCurrentPlayer ? 3 : 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Player Number
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isEmpty
                    ? AppTheme.secondaryTextColor.withOpacity(0.3)
                    : playerColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  playerNumber.toString(),
                  style: AppFonts.playerNumberStyle.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Player Status
            if (isEmpty) ...[
              Text(
                'Empty',
                style: AppFonts.bodyMediumStyle.copyWith(
                  color: AppTheme.disabledTextColor,
                ),
              ),
            ] else ...[
              Text(
                isCurrentPlayer ? 'You' : 'Player',
                style: AppFonts.bodyMediumStyle.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: isCurrentPlayer ? AppFonts.semiBold : AppFonts.regular,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                GameController().formatTime(totalTime),
                style: AppFonts.bodySmallStyle.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
              ),
            ],

            // Connection Status
            if (!isEmpty && player!.isConnected) ...[
              const SizedBox(height: 4),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.activeColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(
      'Copied!',
      'Room code copied to clipboard',
      backgroundColor: AppTheme.activeColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}