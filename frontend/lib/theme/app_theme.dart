import 'package:flutter/material.dart';

class AppColors {
  static const putih = Color(0xFFFFFFFF);
  static const hitam = Color(0xFF1C1917);
  static const coklatTua = Color(0xFF5D4037);
  static const coklatSusu = Color(0xFF8D6E63);
  static const cream = Color(0xFFF8F3EF);
  static const pinkLembut = Color(0xFFE8B4B8);
  static const abu = Color(0xFF77716D);
  static const hijau = Color(0xFF5F8D68);
  static const hijauBg = Color(0xFFEAF3EC);
  static const merah = Color(0xFFC95B4F);
  static const merahBg = Color(0xFFF4E9E7);
  static const garis = Color(0xFFE4DDD8);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.coklatTua,
        primary: AppColors.coklatTua,
        onPrimary: AppColors.putih,
        surface: AppColors.putih,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.coklatTua,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.coklatTua,
          fontWeight: FontWeight.bold,
          fontSize: 21,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.coklatTua,
          foregroundColor: AppColors.putih,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.putih,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.putih,
        selectedItemColor: AppColors.coklatTua,
        unselectedItemColor: AppColors.abu,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
    );
  }
}
