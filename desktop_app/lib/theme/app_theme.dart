import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;

class AppColors {
  // ZimZim Brand Colors
  static const primary = Color(0xFFE8A838);      // Oltin sariq
  static const primaryDark = Color(0xFFD4921E);
  static const primaryLight = Color(0xFFF5C96A);
  static const secondary = Color(0xFF2C3E50);     // Qorong'u ko'k
  static const accent = Color(0xFF27AE60);        // Yashil

  // Status Colors
  static const pending = Color(0xFFF39C12);
  static const confirmed = Color(0xFF3498DB);
  static const cooking = Color(0xFFE74C3C);
  static const ready = Color(0xFF27AE60);
  static const delivering = Color(0xFF9B59B6);
  static const completed = Color(0xFF2ECC71);
  static const cancelled = Color(0xFFE74C3C);

  // Table Status
  static const tableAvailable = Color(0xFF27AE60);
  static const tableOccupied = Color(0xFFE74C3C);
  static const tableReserved = Color(0xFFF39C12);
  static const tableCleaning = Color(0xFF3498DB);

  // Background
  static const bgLight = Color(0xFFF5F6FA);
  static const bgDark = Color(0xFF1A1D23);
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF252830);
  static const sidebarDark = Color(0xFF1E2128);

  // Text
  static const textPrimary = Color(0xFF2C3E50);
  static const textSecondary = Color(0xFF7F8C8D);
  static const textLight = Color(0xFFFFFFFF);
}

class AppTheme {
  static FluentThemeData get lightTheme => FluentThemeData(
    brightness: Brightness.light,
    accentColor: const AccentColor.swatch({
      'darkest': Color(0xFFB8821A),
      'darker': Color(0xFFCC9120),
      'dark': Color(0xFFD4921E),
      'normal': Color(0xFFE8A838),
      'light': Color(0xFFF0BA5A),
      'lighter': Color(0xFFF5C96A),
      'lightest': Color(0xFFFADC8C),
    }),
    fontFamily: 'Segoe UI',
    scaffoldBackgroundColor: AppColors.bgLight,
    cardColor: AppColors.cardLight,
    shadowColor: Colors.black.withOpacity(0.08),
    typography: const Typography.raw(
      body: TextStyle(color: AppColors.textPrimary, fontSize: 14),
      bodyLarge: TextStyle(color: AppColors.textPrimary, fontSize: 16),
      subtitle: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600),
      title: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
      caption: TextStyle(color: AppColors.textSecondary, fontSize: 12),
    ),
  );

  static FluentThemeData get darkTheme => FluentThemeData(
    brightness: Brightness.dark,
    accentColor: const AccentColor.swatch({
      'darkest': Color(0xFFB8821A),
      'darker': Color(0xFFCC9120),
      'dark': Color(0xFFD4921E),
      'normal': Color(0xFFE8A838),
      'light': Color(0xFFF0BA5A),
      'lighter': Color(0xFFF5C96A),
      'lightest': Color(0xFFFADC8C),
    }),
    fontFamily: 'Segoe UI',
    scaffoldBackgroundColor: AppColors.bgDark,
    cardColor: AppColors.cardDark,
    typography: const Typography.raw(
      body: TextStyle(color: Colors.white, fontSize: 14),
      bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
      subtitle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      title: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
      caption: TextStyle(color: Color(0xFFAAAAAA), fontSize: 12),
    ),
  );
}
