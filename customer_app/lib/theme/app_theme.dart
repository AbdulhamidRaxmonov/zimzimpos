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

  static const bgLight      = Color(0xFFF8F9FA);
  static const bgWhite      = Color(0xFFFFFFFF);
  static const cardBg       = Color(0xFFFFFFFF);

  static const textPrimary   = Color(0xFF1A1D23);
  static const textSecondary = Color(0xFF6B7280);
  static const textHint      = Color(0xFFBDC3C7);
  static const divider       = Color(0xFFEEEEEE);

  // Order status
  static const statusPending    = Color(0xFFF39C12);
  static const statusConfirmed  = Color(0xFF3498DB);
  static const statusCooking    = Color(0xFFE74C3C);
  static const statusReady      = Color(0xFF27AE60);
  static const statusDelivering = Color(0xFF9B59B6);
  static const statusCompleted  = Color(0xFF2ECC71);
  static const statusCancelled  = Color(0xFFE74C3C);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      background: AppColors.bgLight,
    ),
    scaffoldBackgroundColor: AppColors.bgLight,
    fontFamily: 'Nunito',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bgWhite,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: 'Nunito',
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.bgWhite,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size(double.infinity, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Nunito'),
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
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}

// Text Styles
class AppText {
  static const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static const h2 = TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static const h3 = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary);
  static const h4 = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static const body = TextStyle(fontSize: 14, color: AppColors.textPrimary);
  static const bodySecondary = TextStyle(fontSize: 14, color: AppColors.textSecondary);
  static const small = TextStyle(fontSize: 12, color: AppColors.textSecondary);
  static const price = TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary);
  static const priceOld = TextStyle(fontSize: 13, color: AppColors.textSecondary, decoration: TextDecoration.lineThrough);
}
