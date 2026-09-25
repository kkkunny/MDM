import 'package:flutter/material.dart';

// 主色板（取样自 target_ui.png）
const kPrimary = Color(0xFF4A8AFC);
const kPrimaryLight = Color(0xFF5B9CFF);
const kPrimaryDark = Color(0xFF3E7BF0);

const kSuccess = Color(0xFF34C77B);
const kSuccessDark = Color(0xFF2BB86C);
const kWarning = Color(0xFFF5A623);
const kError = Color(0xFFF06A6A);
const kInfo = Color(0xFF4A8AFC);
const kNeutral = Color(0xFF94A3B8);

const kBackground = Color(0xFFEEF3FB);
const kSurface = Color(0xFFFFFFFF);
const kSurfaceLight = Color(0xFFF4F7FC);
const kBorder = Color(0xFFE4EDF9);
const kText = Color(0xFF1F2A44);
const kTextSecondary = Color(0xFF7B8BA5);

const kPrimaryGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [kPrimaryLight, kPrimaryDark],
);

const kSuccessGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF3FD68A), kSuccessDark],
);

const kProgressGradient = LinearGradient(colors: [kPrimaryLight, kSuccess]);

const kCardShadow = [
  BoxShadow(color: Color(0x140B3A80), blurRadius: 18, offset: Offset(0, 6)),
];

const kCardShadowHover = [
  BoxShadow(color: Color(0x1F4A8AFC), blurRadius: 20, offset: Offset(0, 8)),
];

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: kBackground,
    colorScheme: const ColorScheme.light(
      primary: kPrimary,
      secondary: kPrimaryDark,
      surface: kSurface,
      error: kError,
    ),
    cardColor: kSurface,
    dividerColor: kBorder,
    textTheme: _lightTextTheme,
    iconTheme: const IconThemeData(color: kText),
    appBarTheme: const AppBarTheme(
      backgroundColor: kSurface,
      foregroundColor: kText,
      elevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kTextSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurfaceLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimary),
      ),
      labelStyle: const TextStyle(color: kTextSecondary),
      hintStyle: TextStyle(color: kTextSecondary.withValues(alpha: 0.7)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
        color: kText,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      contentTextStyle: const TextStyle(color: kTextSecondary, fontSize: 14),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kPrimary),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kText,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static const TextTheme _lightTextTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.bold, color: kText),
    displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: kText),
    displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: kText),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kText),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kText),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kText),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kText),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kText),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: kText),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: kText),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: kTextSecondary),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: kText),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: kText),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: kTextSecondary),
  );
}
