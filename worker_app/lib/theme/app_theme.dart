import 'package:flutter/material.dart';

class AppColors {
  static const primary      = Color(0xFFE8A838);
  static const primaryDark  = Color(0xFFD4921E);
  static const primaryLight = Color(0xFFFFF3DC);
  static const secondary    = Color(0xFF2C3E50);
  static const accent       = Color(0xFF27AE60);
  static const error        = Color(0xFFE74C3C);
  static const warning      = Color(0xFFF39C12);
  static const info         = Color(0xFF3498DB);

  // Worker role colors
  static const waiterColor  = Color(0xFF3498DB);
  static const chefColor    = Color(0xFFE74C3C);
  static const courierColor = Color(0xFF9B59B6);

  // Order status
  static const pending    = Color(0xFFF39C12);
  static const confirmed  = Color(0xFF3498DB);
  static const cooking    = Color(0xFFE74C3C);
  static const ready      = Color(0xFF27AE60);
  static const delivering = Color(0xFF9B59B6);
  static const completed  = Color(0xFF2ECC71);

  // Backgrounds
  static const bgLight    = Color(0xFFF5F6FA);
  static const bgWhite    = Color(0xFFFFFFFF);
  static const bgDark     = Color(0xFF1A1D23);
  static const card       = Color(0xFFFFFFFF);
  static const divider    = Color(0xFFEEEEEE);

  static const textPrimary   = Color(0xFF1A1D23);
  static const textSecondary = Color(0xFF6B7280);
  static const textHint      = Color(0xFFBDC3C7);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary),
    scaffoldBackgroundColor: AppColors.bgLight,
    fontFamily: 'Nunito',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bgWhite,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Nunito'),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(double.infinity, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontFamily: 'Nunito'),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgLight,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
