import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => _theme(Brightness.dark, AppPalette.dark);

  static ThemeData get light => _theme(Brightness.light, AppPalette.light);

  static ThemeData _theme(Brightness brightness, AppPalette colors) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          error: colors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      // Kantumruy Pro has Khmer and Latin letters
      fontFamily: 'Kantumruy Pro',
      colorScheme: scheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      // Icons have the same color as the text next to them
      iconTheme: IconThemeData(color: colors.textPrimary),
      listTileTheme: ListTileThemeData(iconColor: colors.textPrimary),
      // The back and menu buttons look like the other icons
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(CupertinoIcons.back),
        drawerButtonIconBuilder: (_) =>
            const Icon(CupertinoIcons.line_horizontal_3),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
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
        fillColor: colors.fill,
        border: _fieldBorder(BorderSide.none),
        enabledBorder: _fieldBorder(BorderSide.none),
        focusedBorder: _fieldBorder(
          const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: _fieldBorder(BorderSide(color: colors.danger)),
        focusedErrorBorder: _fieldBorder(
          BorderSide(color: colors.danger, width: 2),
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
