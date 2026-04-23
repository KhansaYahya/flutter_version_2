// lib/utils/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // ── FeedEcho Brand Colors ──────────────────────────────────────────────
  static const Color primary      = Color(0xFF6B2D5E);
  static const Color primaryDark  = Color(0xFF4A1F42);
  static const Color primaryLight = Color(0xFF8B4A7A);
  static const Color accent       = Color(0xFFA0522D);
  static const Color background   = Color(0xFFF5F2EE);
  static const Color surface      = Color(0xFFFFFFFF);
  static const Color cardBg       = Color(0xFFFAF7F4);
  static const Color textDark     = Color(0xFF1A1A2E);
  static const Color textMedium   = Color(0xFF4A4A6A);
  static const Color textLight    = Color(0xFF8A8AA8);
  static const Color success      = Color(0xFF2E7D52);
  static const Color error        = Color(0xFFD32F2F);
  static const Color warning      = Color(0xFFF57C00);
  static const Color divider      = Color(0xFFE8E4E0);

  // ── Live Chat specific colors ──────────────────────────────────────────
  // Note: live_chat_screen.dart uses these instead of its own local constants
  static const Color liveChatPrimary  = Color(0xFF7B2D8B);
  static const Color liveChatBg       = Color(0xFFF2EFE9);
  static const Color liveChatDivider  = Color(0xFFEEEEEE);
  static const Color liveChatTextLight= Color(0xFF9E9E9E);

  // ── ThemeData ──────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        onPrimary: Colors.white,
        secondary: accent,
        surface: background,
        error: error,
      ),
      scaffoldBackgroundColor: background,
      fontFamily: 'Poppins',

      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
        iconTheme: IconThemeData(color: textDark),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider),
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textLight,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}