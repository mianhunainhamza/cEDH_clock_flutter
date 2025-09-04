// lib/screens/host_game_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/app_font.dart';
import '../config/app_theme.dart';
import '../controllers/game_controller.dart';
import 'game_lobby_screen.dart';

class HostGameScreen extends StatelessWidget {
  const HostGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GameController gameController = Get.put(GameController(), permanent: true);
    final RxInt selectedMinutes = 8.obs;
    final RxBool isCreating = false.obs;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Host a game',
          style: AppFonts.titleLargeStyle.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        backgroundColor: AppTheme.surfaceColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Time Selection
                Text(
                  'Time',
                  style: AppFonts.headlineSmallStyle.copyWith(
                    color: AppTheme.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 24),

                // Timer Display
                Obx(() => Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.accentColor.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${selectedMinutes.value}:00',
                        style: AppFonts.timerLargeStyle.copyWith(
                          color: AppTheme.primaryTextColor,
                          fontSize: 56,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'minutes per player',
                        style: AppFonts.bodyMediumStyle.copyWith(
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                )),

                const SizedBox(height: 24),

                // Time Adjustment Buttons
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildTimeButton(
                      label: '-1',
                      onTap: () {
                        if (selectedMinutes.value > 1) {
                          selectedMinutes.value--;
                        }
                      },
                      enabled: selectedMinutes.value > 1,
                    ),
                    _buildTimeButton(
                      label: '-5',
                      onTap: () {
                        if (selectedMinutes.value > 5) {
                          selectedMinutes.value -= 5;
                        } else {
                          selectedMinutes.value = 1;
                        }
                      },
                      enabled: selectedMinutes.value > 1,
                    ),
                    _buildTimeButton(
                      label: '+5',
                      onTap: () {
                        if (selectedMinutes.value < 60) {
                          selectedMinutes.value += 5;
                        }
                      },
                      enabled: selectedMinutes.value < 60,
                    ),
                    _buildTimeButton(
                      label: '+1',
                      onTap: () {
                        if (selectedMinutes.value < 60) {
                          selectedMinutes.value++;
                        }
                      },
                      enabled: selectedMinutes.value < 60,
                    ),
                  ],
                )),

                const Spacer(),

                // Instructions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accentColor.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.accentColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'How it works',
                            style: AppFonts.titleSmallStyle.copyWith(
                              color: AppTheme.accentColor,
                              fontWeight: AppFonts.semiBold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Each player gets the selected time\n• Players take turns in order (1→2→3→4)\n• Priority passes can interrupt turns\n• Timer pauses when screen is tapped',
                        style: AppFonts.bodySmallStyle.copyWith(
                          color: AppTheme.secondaryTextColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Start Button
                Obx(() => Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isCreating.value ? null : () => _createRoom(gameController, selectedMinutes.value, isCreating),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        alignment: Alignment.center,
                        child: isCreating.value
                            ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          'Create Room',
                          style: AppFonts.buttonLargeStyle.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButton({
    required String label,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: enabled ? AppTheme.surfaceColor : AppTheme.surfaceColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: enabled
              ? AppTheme.accentColor.withOpacity(0.3)
              : AppTheme.secondaryTextColor.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(30),
          child: Center(
            child: Text(
              label,
              style: AppFonts.titleMediumStyle.copyWith(
                color: enabled
                    ? AppTheme.primaryTextColor
                    : AppTheme.disabledTextColor,
                fontWeight: AppFonts.semiBold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _createRoom(GameController controller, int minutes, RxBool isCreating) async {
    isCreating.value = true;
    try {
      final roomCode = await controller.createRoom(minutes);
      Get.off(() => const GameLobbyScreen());
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create room: $e',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isCreating.value = false;
    }
  }
}