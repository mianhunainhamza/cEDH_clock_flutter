// lib/screens/join_game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../config/app_font.dart';
import '../config/app_theme.dart';
import '../controllers/game_controller.dart';
import 'game_lobby_screen.dart';

class JoinGameScreen extends StatelessWidget {
  const JoinGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GameController gameController = Get.put(
      GameController(),
      permanent: true,
    );
    final TextEditingController codeController = TextEditingController();
    final RxBool isJoining = false.obs;
    final RxString roomCode = ''.obs;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Join a game',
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
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),

                      // Instructions
                      Text(
                        'Code:',
                        style: AppFonts.headlineSmallStyle.copyWith(
                          color: AppTheme.primaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter the 5-character room code provided by the host. '
                        'Only capital letters or numbers',
                        style: AppFonts.bodyMediumStyle.copyWith(
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Code Input
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.accentColor.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: TextField(
                          controller: codeController,
                          onChanged: (value) {
                            // if (value != value.toUpperCase()) {
                            //   ScaffoldMessenger.of(context).showSnackBar(
                            //     SnackBar(
                            //       content: const Text(
                            //         'Only uppercase letters and numbers are allowed',
                            //       ),
                            //       backgroundColor: AppTheme.errorColor,
                            //       duration: const Duration(seconds: 2),
                            //     ),
                            //   );
                            // }
                            roomCode.value = value.toUpperCase();
                          },
                          style: AppFonts.codeTextStyle.copyWith(
                            color: AppTheme.primaryTextColor,
                          ),
                          textAlign: TextAlign.center,
                          maxLength: 5,
                          // inputFormatters: [
                          //   FilteringTextInputFormatter.allow(
                          //     RegExp(r'[A-Z0-9]'),
                          //   ),
                          //   UpperCaseTextFormatter(),
                          // ],
                          decoration: InputDecoration(
                            hintText: '_ _ _ _ _',
                            hintStyle: AppFonts.codeTextStyle.copyWith(
                              color: AppTheme.secondaryTextColor,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 24,
                            ),
                            counterText: '',
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Join Button
                      Obx(
                        () => Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient:
                                roomCode.value.length == 5 && !isJoining.value
                                    ? AppTheme.primaryGradient
                                    : LinearGradient(
                                      colors: [
                                        AppTheme.buttonDisabledColor,
                                        AppTheme.buttonDisabledColor
                                            .withOpacity(0.8),
                                      ],
                                    ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow:
                                roomCode.value.length == 5 && !isJoining.value
                                    ? [
                                      BoxShadow(
                                        color: AppTheme.primaryColor
                                            .withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap:
                                  roomCode.value.length == 5 && !isJoining.value
                                      ? () => _joinRoom(
                                        gameController,
                                        roomCode.value,
                                        isJoining,
                                      )
                                      : null,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                alignment: Alignment.center,
                                child:
                                    isJoining.value
                                        ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : Text(
                                          'Join',
                                          style: AppFonts.buttonLargeStyle
                                              .copyWith(color: Colors.white),
                                        ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Fixed Help Section at Bottom ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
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
                          Icons.help_outline,
                          color: AppTheme.accentColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Need help?',
                          style: AppFonts.titleSmallStyle.copyWith(
                            color: AppTheme.accentColor,
                            fontWeight: AppFonts.semiBold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Ask the host for the 5-character room code\n'
                      '• Code contains letters and numbers only\n'
                      '• Make sure you\'re connected to the internet',
                      style: AppFonts.bodySmallStyle.copyWith(
                        color: AppTheme.secondaryTextColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _joinRoom(
    GameController controller,
    String code,
    RxBool isJoining,
  ) async {
    // validate input
    if (!RegExp(r'^[A-Z0-9]{5}$').hasMatch(code)) {
      Get.snackbar(
        'Invalid Code',
        'Room code must be 5 characters, uppercase letters or numbers only.',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
      return;
    }

    isJoining.value = true;
    try {
      await controller.joinRoom(code);
      Get.off(() => const GameLobbyScreen());
    } catch (e) {
      Get.snackbar(
        'Oops',
        'Room not found.',
        backgroundColor: AppTheme.primaryColor,
        colorText:AppTheme.primaryTextColor,
      );
    } finally {
      isJoining.value = false;
    }
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
