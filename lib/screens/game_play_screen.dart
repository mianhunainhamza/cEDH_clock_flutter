// lib/screens/gameplay_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/app_font.dart';
import '../config/app_theme.dart';
import '../controllers/game_controller.dart';
import '../models/game_room_model.dart';
import '../models/player_model.dart';

class GameplayScreen extends StatelessWidget {
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GameController controller = Get.find<GameController>();
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = screenWidth > screenHeight;

    return WillPopScope(
      onWillPop: () async {
        final result = await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Leave Game?',
              style: AppFonts.titleLargeStyle.copyWith(
                color: AppTheme.primaryTextColor,
              ),
            ),
            content: Text(
              'Are you sure you want to leave the game?',
              style: AppFonts.bodyMediumStyle.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.secondaryTextColor,
                ),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.eliminatedColor,
                ),
                child: const Text('Leave'),
              ),
            ],
          ),
        );

        if (result == true) {
          controller.leaveRoom();
          return true;
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Obx(() {
          final room = controller.currentRoom.value;
          if (room == null) {
            return Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.backgroundGradient,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Loading game...',
                      style: AppFonts.bodyMediumStyle.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final currentPlayer = controller.currentPlayerNumber.value;
          final playerColor = AppTheme.getPlayerColor(currentPlayer);

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  playerColor.withOpacity(0.08),
                  AppTheme.backgroundColor,
                  AppTheme.backgroundColor,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.3, 1.0],
              ),
            ),
            child: SafeArea(
              child:
                  isLandscape
                      ? _buildLandscapeLayout(
                        context,
                        controller,
                        room,
                        currentPlayer,
                        playerColor,
                      )
                      : _buildPortraitLayout(
                        context,
                        controller,
                        room,
                        currentPlayer,
                        playerColor,
                        isLandscape,
                      ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    GameController controller,
    GameRoom room,
    int currentPlayer,
    Color playerColor,
    bool isLandscape,
  ) {
    return Column(
      children: [
        // Top Section - Other Players (Adaptive)
        _buildOtherPlayersSection(room, controller, false),

        // Middle Section - Current Player
        Expanded(
          child: _buildCurrentPlayerSection(
            context,
            controller,
            room,
            currentPlayer,
            playerColor,
            false,
          ),
        ),

        // Bottom Section - Controls
        _buildControlsSection(context, controller, room, false),
        // Pause Request Indicator
        if (room.status == GameStatus.pauseRequested) ...[
          _buildPauseRequestIndicator(room, controller, isLandscape),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    GameController controller,
    GameRoom room,
    int currentPlayer,
    Color playerColor,
  ) {
    return Row(
      children: [
        // Left - Other players
        SizedBox(
          width: 200,
          child: Column(
            children: [
              Expanded(
                child: _buildOtherPlayersSection(room, controller, true),
              ),
              _buildControlsSection(context, controller, room, true),
            ],
          ),
        ),

        // Right - Current player
        Expanded(
          child: _buildCurrentPlayerSection(
            context,
            controller,
            room,
            currentPlayer,
            playerColor,
            true,
          ),
        ),
      ],
    );
  }

  Widget _buildOtherPlayersSection(
    GameRoom room,
    GameController controller,
    bool isLandscape,
  ) {
    final activePlayers = <int>[];

    // Get all players except current one
    for (int i = 1; i <= 4; i++) {
      if (i != controller.currentPlayerNumber.value &&
          room.players.containsKey(i)) {
        activePlayers.add(i);
      }
    }

    if (activePlayers.isEmpty) {
      return SizedBox(
        height: isLandscape ? null : 100,
        child: Center(
          child: Text(
            'Waiting for other players...',
            style: AppFonts.bodySmallStyle.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child:
          isLandscape
              ? Column(
                children:
                    activePlayers
                        .map(
                          (player) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildPlayerCard(
                              player,
                              room,
                              controller,
                              true,
                            ),
                          ),
                        )
                        .toList(),
              )
              : _buildAdaptivePlayerGrid(activePlayers, room, controller),
    );
  }

  Widget _buildAdaptivePlayerGrid(
    List<int> players,
    GameRoom room,
    GameController controller,
  ) {
    if (players.length == 1) {
      return Row(
        children: [
          Expanded(
            child: _buildPlayerCard(players[0], room, controller, false),
          ),
        ],
      );
    } else if (players.length == 2) {
      return Row(
        children:
            players
                .map(
                  (player) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _buildPlayerCard(player, room, controller, false),
                    ),
                  ),
                )
                .toList(),
      );
    } else {
      return Row(
        children:
            players
                .map(
                  (player) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _buildPlayerCard(player, room, controller, false),
                    ),
                  ),
                )
                .toList(),
      );
    }
  }

  Widget _buildPlayerCard(
    int playerNumber,
    GameRoom room,
    GameController controller,
    bool isLandscape,
  ) {
    final player = room.players[playerNumber];
    final playerColor = AppTheme.getPlayerColor(playerNumber);
    final bool isActive = room.activePlayer == playerNumber;
    final bool hasPriority = room.priorityPlayer == playerNumber;
    final bool isEmpty = player == null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: EdgeInsets.all(isLandscape ? 4 : 2),
      padding: EdgeInsets.all(isLandscape ? 16 : 12),
      decoration: BoxDecoration(
        color:
            isEmpty
                ? AppTheme.surfaceColor.withOpacity(0.3)
                : playerColor.withOpacity(isActive ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isEmpty
                  ? AppTheme.secondaryTextColor.withOpacity(0.3)
                  : isActive
                  ? AppTheme.accentColor
                  : hasPriority
                  ? AppTheme.priorityHighColor
                  : playerColor.withOpacity(0.4),
          width: isActive || hasPriority ? 2 : 1.5,
        ),
        boxShadow: [
          if (isActive || hasPriority)
            BoxShadow(
              color: (isActive
                      ? AppTheme.accentColor
                      : AppTheme.priorityHighColor)
                  .withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child:
          isLandscape
              ? _buildLandscapePlayerContent(
                room,
                playerNumber,
                player,
                playerColor,
                isEmpty,
                controller,
                isActive,
                hasPriority,
              )
              : _buildPortraitPlayerContent(
                room,
                playerNumber,
                player,
                playerColor,
                isEmpty,
                controller,
              ),
    );
  }

  Widget _buildPortraitPlayerContent(
    GameRoom room,
    int playerNumber,
    Player? player,
    Color playerColor,
    bool isEmpty,
    GameController controller,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Player Number Circle
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color:
                isEmpty
                    ? AppTheme.secondaryTextColor.withOpacity(0.5)
                    : playerColor,
            shape: BoxShape.circle,
            boxShadow: [
              if (!isEmpty)
                BoxShadow(
                  color: playerColor.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Center(
            child: Text(
              playerNumber.toString(),
              style: AppFonts.bodyMediumStyle.copyWith(
                color: Colors.white,
                fontWeight: AppFonts.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Timer
        if (!isEmpty) ...[
          Text(
            controller.formatTime(player!.timeRemaining),
            style: AppFonts.bodySmallStyle.copyWith(
              color: AppTheme.primaryTextColor,
              fontSize: 12,
              fontWeight: AppFonts.semiBold,
            ),
          ),
        ] else ...[
          Text(
            'Empty',
            style: AppFonts.bodySmallStyle.copyWith(
              color: AppTheme.disabledTextColor,
              fontSize: 10,
            ),
          ),
        ],

        if (!isEmpty) ...[
          const SizedBox(height: 4),
          _buildStatusIndicator(player!, room, playerNumber),
        ],
      ],
    );
  }

  Widget _buildLandscapePlayerContent(
    GameRoom room,
    int playerNumber,
    Player? player,
    Color playerColor,
    bool isEmpty,
    GameController controller,
    bool isActive,
    bool hasPriority,
  ) {
    return Row(
      children: [
        // Player Number Circle
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color:
                isEmpty
                    ? AppTheme.secondaryTextColor.withOpacity(0.5)
                    : playerColor,
            shape: BoxShape.circle,
            boxShadow: [
              if (!isEmpty)
                BoxShadow(
                  color: playerColor.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Center(
            child: Text(
              playerNumber.toString(),
              style: AppFonts.bodyMediumStyle.copyWith(
                color: Colors.white,
                fontWeight: AppFonts.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Timer
              if (!isEmpty) ...[
                Text(
                  controller.formatTime(player!.timeRemaining),
                  style: AppFonts.bodyMediumStyle.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontSize: 16,
                    fontWeight: AppFonts.semiBold,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusIndicator(player, room, playerNumber),
              ] else ...[
                Text(
                  'Empty Slot',
                  style: AppFonts.bodySmallStyle.copyWith(
                    color: AppTheme.disabledTextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(Player player, GameRoom room, int playerNumber) {
    final isActive = room.activePlayer == playerNumber;
    final hasPriority = room.priorityPlayer == playerNumber;

    Color statusColor;
    String statusText;

    if (isActive) {
      statusColor = AppTheme.activeColor;
      statusText = 'Active';
    } else if (hasPriority) {
      statusColor = AppTheme.priorityHighColor;
      statusText = 'Priority';
    } else if (player.status == PlayerStatus.eliminated) {
      statusColor = AppTheme.eliminatedColor;
      statusText = 'Eliminated';
    } else {
      statusColor = AppTheme.waitingColor;
      statusText = 'Waiting';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText,
        style: AppFonts.bodySmallStyle.copyWith(
          color: statusColor,
          fontSize: 8,
          fontWeight: AppFonts.semiBold,
        ),
      ),
    );
  }

  Widget _buildCurrentPlayerSection(
    BuildContext context,
    GameController controller,
    GameRoom room,
    int currentPlayer,
    Color playerColor,
    bool isLandscape,
  ) {
    return GestureDetector(
      onTap: () => _onScreenTap(controller, room),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.all(isLandscape ? 16 : 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              playerColor.withOpacity(0.1),
              playerColor.withOpacity(0.05),
              Colors.transparent,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color:
                controller.isActivePlayer
                    ? AppTheme.accentColor
                    : playerColor.withOpacity(0.3),
            width: controller.isActivePlayer ? 3 : 2,
          ),
          boxShadow: [
            if (controller.isActivePlayer)
              BoxShadow(
                color: AppTheme.accentColor.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Player Number with enhanced design
            Container(
              width: isLandscape ? 80 : 100,
              height: isLandscape ? 80 : 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [playerColor, playerColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: playerColor.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  currentPlayer.toString(),
                  style: AppFonts.playerNumberStyle.copyWith(
                    color: Colors.white,
                    fontSize: isLandscape ? 36 : 42,
                    fontWeight: AppFonts.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: isLandscape ? 16 : 32),

            // Timer Display with improved styling
            Text(
              controller.formatTime(
                room.players[currentPlayer]?.timeRemaining ?? 0,
              ),
              style: AppFonts.timerLargeStyle.copyWith(
                color: AppTheme.primaryTextColor,
                fontSize: isLandscape ? 56 : 72,
                fontWeight: AppFonts.extraBold,
                letterSpacing: 2,
              ),
            ),

            SizedBox(height: isLandscape ? 8 : 16),

            // Status Text
            Text(
              _getStatusText(controller, room),
              style: AppFonts.titleMediumStyle.copyWith(
                color: _getStatusColor(controller, room),
                fontSize: isLandscape ? 18 : 20,
                fontWeight: AppFonts.semiBold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            // Instruction Text
            Text(
              _getInstructionText(controller, room),
              style: AppFonts.bodyMediumStyle.copyWith(
                color: AppTheme.secondaryTextColor,
                fontSize: isLandscape ? 14 : 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsSection(
    BuildContext context,
    GameController controller,
    GameRoom room,
    bool isLandscape,
  ) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 16 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Priority Indicator
          if (room.isPriorityRun) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.priorityHighColor.withOpacity(0.2),
                    AppTheme.priorityHighColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.priorityHighColor.withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.priority_high,
                    color: AppTheme.priorityHighColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'PRIORITY RUN',
                    style: AppFonts.labelMediumStyle.copyWith(
                      color: AppTheme.priorityHighColor,
                      fontWeight: AppFonts.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Action Buttons
          Row(
            children: [
              // Pause/Resume Button
              // if (controller.isActivePlayer) ...[
              //   Expanded(
              //     child: _buildModernActionButton(
              //       icon: room.status == GameStatus.paused
              //           ? Icons.play_arrow
              //           : Icons.pause,
              //       label: room.status == GameStatus.paused
              //           ? 'Resume'
              //           : 'Pause',
              //       onTap: controller.togglePause,
              //       color: AppTheme.waitingColor,
              //       isCompact: isLandscape,
              //     ),
              //   ),
              //   const SizedBox(width: 12),
              // ],
              // Pause/Resume Button (Active player only)
              if (controller.isActivePlayer) ...[
                Expanded(
                  child: _buildModernActionButton(
                    icon:
                        room.status == GameStatus.paused
                            ? Icons.play_arrow
                            : Icons.pause,
                    label:
                        room.status == GameStatus.paused ? 'Resume' : 'Pause',
                    onTap:
                        room.status == GameStatus.paused
                            ? controller.resumeGame
                            : controller.requestPause,
                    color: AppTheme.waitingColor,
                    isCompact: isLandscape,
                  ),
                ),
                const SizedBox(width: 12),
              ],

              // Thumbs Up Button (For pause approval)
              if (controller.canApprovePause) ...[
                Expanded(child: _buildApprovalButton(controller, isLandscape)),
                const SizedBox(width: 12),
              ],

              // Pass/End Turn Button
              Expanded(
                child: _buildModernActionButton(
                  icon: room.isPriorityRun ? Icons.skip_next : Icons.swipe_up,
                  label: room.isPriorityRun ? 'Pass' : 'End Turn',
                  onTap:
                      room.isPriorityRun
                          ? controller.passPriority
                          : controller.endTurn,
                  color: AppTheme.accentColor,
                  isEnabled: _canTakeAction(controller, room),
                  isCompact: isLandscape,
                ),
              ),

              const SizedBox(width: 12),

              // Eliminate Button
              Expanded(child: _buildEliminateButton(controller, isLandscape)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
    bool isEnabled = true,
    bool isCompact = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: isCompact ? 44 : 56,
      decoration: BoxDecoration(
        gradient:
            isEnabled
                ? LinearGradient(
                  colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
                : null,
        color:
            !isEnabled ? AppTheme.buttonDisabledColor.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isEnabled
                  ? color.withOpacity(0.6)
                  : AppTheme.buttonDisabledColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          if (isEnabled)
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isEnabled ? color : AppTheme.disabledTextColor,
                size: isCompact ? 18 : 22,
              ),
              SizedBox(height: isCompact ? 2 : 4),
              Text(
                label,
                style: AppFonts.bodySmallStyle.copyWith(
                  color: isEnabled ? color : AppTheme.disabledTextColor,
                  fontSize: isCompact ? 9 : 11,
                  fontWeight: AppFonts.semiBold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Add these methods to your GameplayScreen class

  Widget _buildPauseRequestIndicator(
    GameRoom room,
    GameController controller,
    bool isLandscape,
  ) {
    final requesterName = room.getPlayerName(room.pauseRequestedBy!);
    final waitingForName =
        room.waitingForApprovalFrom != null
            ? room.getPlayerName(room.waitingForApprovalFrom!)
            : '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.waitingColor.withOpacity(0.2),
            AppTheme.waitingColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.waitingColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.pause_circle_outline,
            color: AppTheme.waitingColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PAUSE REQUESTED',
                  style: AppFonts.labelMediumStyle.copyWith(
                    color: AppTheme.waitingColor,
                    fontWeight: AppFonts.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.canApprovePause
                      ? '$requesterName paused the game. Tap thumbs up to continue.'
                      : 'Waiting for $waitingForName to approve...',
                  style: AppFonts.bodySmallStyle.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalButton(GameController controller, bool isCompact) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: isCompact ? 44 : 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.3),
            Colors.green.withOpacity(0.2),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.6), width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: controller.approvePauseRequest,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.thumb_up,
                color: Colors.green,
                size: isCompact ? 20 : 24,
              ),
              SizedBox(height: isCompact ? 2 : 4),
              Text(
                isCompact ? 'Approve' : 'Thumbs Up',
                style: AppFonts.bodySmallStyle.copyWith(
                  color: Colors.green,
                  fontSize: isCompact ? 10 : 12,
                  fontWeight: AppFonts.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEliminateButton(GameController controller, bool isCompact) {
    return GestureDetector(
      onLongPress: () => _showEliminateDialog(controller),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: isCompact ? 44 : 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.eliminatedColor.withOpacity(0.2),
              AppTheme.eliminatedColor.withOpacity(0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.eliminatedColor.withOpacity(0.6),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.close,
              color: AppTheme.eliminatedColor,
              size: isCompact ? 18 : 20,
            ),
            SizedBox(height: isCompact ? 1 : 2),
            Text(
              isCompact ? 'Hold to\nElim.' : 'Hold to\nEliminate',
              style: AppFonts.bodySmallStyle.copyWith(
                color: AppTheme.eliminatedColor,
                fontSize: isCompact ? 7 : 9,
                fontWeight: AppFonts.semiBold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _onScreenTap(GameController controller, GameRoom room) {
    if (controller.isActivePlayer && !room.isPriorityRun) {
      controller.passPriority();
    } else if (controller.isPriorityPlayer) {
      controller.passPriority();
    }
  }

  String _getStatusText(GameController controller, GameRoom room) {
    if (room.status == GameStatus.paused) {
      return 'Game Paused';
    }

    if (controller.isActivePlayer && !room.isPriorityRun) {
      return 'Your Turn';
    } else if (controller.isPriorityPlayer) {
      return 'Priority';
    } else if (room.isPriorityRun) {
      return 'Waiting...';
    } else {
      return 'Waiting for Turn';
    }
  }

  Color _getStatusColor(GameController controller, GameRoom room) {
    if (room.status == GameStatus.paused) {
      return AppTheme.waitingColor;
    }

    if (controller.isActivePlayer || controller.isPriorityPlayer) {
      return AppTheme.activeColor;
    } else {
      return AppTheme.secondaryTextColor;
    }
  }

  String _getInstructionText(GameController controller, GameRoom room) {
    if (room.status == GameStatus.paused) {
      return 'Tap pause to resume';
    }

    if (controller.isActivePlayer && !room.isPriorityRun) {
      return 'Tap to respond';
    } else if (controller.isPriorityPlayer) {
      return 'Tap to pass priority';
    } else {
      return 'Wait for your turn';
    }
  }

  bool _canTakeAction(GameController controller, GameRoom room) {
    return controller.isActivePlayer || controller.isPriorityPlayer;
  }

  void _showEliminateDialog(GameController controller) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: AppTheme.eliminatedColor, size: 24),
            const SizedBox(width: 8),
            Text(
              'Eliminate Player?',
              style: AppFonts.titleLargeStyle.copyWith(
                color: AppTheme.primaryTextColor,
              ),
            ),
          ],
        ),
        content: Text(
          'This will remove you from the game permanently. This action cannot be undone.',
          style: AppFonts.bodyMediumStyle.copyWith(
            color: AppTheme.secondaryTextColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.secondaryTextColor,
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.eliminatePlayer();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.eliminatedColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Eliminate'),
          ),
        ],
      ),
    );
  }
}
