// lib/config/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Player Colors
  static const Color player1Color = Color(0xFF2196F3); // Blue
  static const Color player2Color = Color(0xFF4CAF50); // Green
  static const Color player3Color = Color(0xFFFF9800); // Orange
  static const Color player4Color = Color(0xFFE91E63); // Pink

  // Common Colors
  static const Color primaryColor = Color(0xFF1976D2);
  static const Color secondaryColor = Color(0xFF424242);
  static const Color backgroundColor = Color(0xFF121212);
  static const Color surfaceColor = Color(0xFF1E1E1E);
  static const Color onSurfaceColor = Colors.white;
  static const Color accentColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFCF6679);

  // Text Colors
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Color(0xFFB0BEC5);
  static const Color disabledTextColor = Color(0xFF616161);

  // Button Colors
  static const Color buttonPrimaryColor = Color(0xFF1976D2);
  static const Color buttonSecondaryColor = Color(0xFF424242);
  static const Color buttonDisabledColor = Color(0xFF616161);

  // Priority Colors
  static const Color priorityHighColor = Color(0xFFFF5722);
  static const Color priorityMediumColor = Color(0xFFFF9800);
  static const Color priorityLowColor = Color(0xFF4CAF50);

  // Status Colors
  static const Color activeColor = Color(0xFF4CAF50);
  static const Color waitingColor = Color(0xFFFF9800);
  static const Color eliminatedColor = Color(0xFFCF6679);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Get player color by index
  static Color getPlayerColor(int playerIndex) {
    switch (playerIndex) {
      case 1:
        return player1Color;
      case 2:
        return player2Color;
      case 3:
        return player3Color;
      case 4:
        return player4Color;
      default:
        return primaryColor;
    }
  }

  // Get player color with opacity
  static Color getPlayerColorWithOpacity(int playerIndex, double opacity) {
    return getPlayerColor(playerIndex).withOpacity(opacity);
  }

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        background: backgroundColor,
        error: errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: onSurfaceColor,
        onBackground: onSurfaceColor,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonPrimaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: secondaryTextColor),
      ),
      cardTheme: CardTheme(
        color: surfaceColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}