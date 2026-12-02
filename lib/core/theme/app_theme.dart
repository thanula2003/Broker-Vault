import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final radius = BorderRadius.circular(AppColors.radius);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.g,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.g,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.gpal,
      onPrimaryContainer: AppColors.gdk,
      secondary: AppColors.gold,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.goldp,
      surface: AppColors.white,
      onSurface: AppColors.txt,
      onSurfaceVariant: AppColors.soft,
      outline: AppColors.bdr,
      outlineVariant: AppColors.bdr,
      error: AppColors.danger,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: AppColors.txt),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: AppColors.txt),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: AppColors.txt),
        bodyLarge: TextStyle(color: AppColors.txt),
        bodyMedium: TextStyle(color: AppColors.soft),
        bodySmall: TextStyle(color: AppColors.muted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.g,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.bdr),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.muted),
        labelStyle: const TextStyle(color: AppColors.soft),
        border: border(AppColors.bdr),
        enabledBorder: border(AppColors.bdr),
        focusedBorder: border(AppColors.g, 1.6),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.g,
          foregroundColor: AppColors.white,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.g,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AppColors.gmid),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.g,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.gpal,
        side: const BorderSide(color: AppColors.bdr),
        labelStyle: const TextStyle(color: AppColors.soft, fontWeight: FontWeight.w500),
        secondaryLabelStyle: const TextStyle(color: AppColors.gdk),
        checkmarkColor: AppColors.g,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.gpal,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? AppColors.g : AppColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? AppColors.g : AppColors.muted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.gdk,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.bdr, space: 1),
    );
  }
}
