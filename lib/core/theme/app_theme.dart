import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      // Kantumruy Pro has Khmer and Latin letters
      fontFamily: 'Kantumruy Pro',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.deepPurple,
        border: _fieldBorder(BorderSide.none),
        enabledBorder: _fieldBorder(BorderSide.none),
        focusedBorder: _fieldBorder(
          const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: _fieldBorder(const BorderSide(color: AppColors.danger)),
        focusedErrorBorder: _fieldBorder(
          const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: side,
    );
  }
}
