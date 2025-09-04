// lib/screens/main_screen.dart
import 'package:cedh_chess_timer/config/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/app_font.dart';
import '../config/app_theme.dart';
import 'host_game_screen.dart';
import 'join_game_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Title
                Text(
                  'cEDH Clock',
                  style: AppFonts.displayMediumStyle.copyWith(
                    color: AppTheme.primaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Multiplayer Timer App',
                  style: AppFonts.titleMediumStyle.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 80),

                // Host Game Button
                _buildMainButton(
                  title: 'Host a game',
                  subtitle: 'Create a new timer session',
                  icon: Icons.add_circle_outline,
                  onTap: () => Get.toNamed(AppRoutes.host),
                  gradient: AppTheme.primaryGradient,
                ),
                const SizedBox(height: 24),

                // Join Game Button
                _buildMainButton(
                  title: 'Join a game',
                  subtitle: 'Enter a room code to join',
                  icon: Icons.login,
                  onTap: () => Get.toNamed(AppRoutes.join),

                  gradient: const LinearGradient(
                    colors: [AppTheme.secondaryColor, AppTheme.surfaceColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                const SizedBox(height: 60),

                // Footer
                Text(
                  'Up to 4 players can join each session',
                  style: AppFonts.bodySmallStyle.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required Gradient gradient,
  }) {
    return Container(
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 30, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: AppFonts.titleLargeStyle.copyWith(
                          color: Colors.white,
                          fontWeight: AppFonts.semiBold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppFonts.bodyMediumStyle.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
