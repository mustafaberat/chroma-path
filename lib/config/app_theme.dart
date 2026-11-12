import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static ThemeData get current {
    final scheme = ColorScheme.light(
      primary: AppColors.berry,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.gold,
      onSecondary: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        headlineLarge: CafeFonts.paytone(size: 40, color: AppColors.berry),
        titleLarge: CafeFonts.paytone(size: 22),
        titleMedium: CafeFonts.baloo(size: 16),
        bodyMedium: CafeFonts.baloo(size: 15, weight: FontWeight.w600, color: AppColors.muted),
        bodySmall: CafeFonts.baloo(size: 13, weight: FontWeight.w600, color: AppColors.faint),
        labelLarge: CafeFonts.baloo(size: 18, color: AppColors.onAccent),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.berry,
          foregroundColor: AppColors.onAccent,
          minimumSize: const Size(64, AppDimens.buttonHeight),
          shape: shape,
          textStyle: CafeFonts.baloo(size: 18),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(64, AppDimens.buttonHeight),
          side: const BorderSide(color: AppColors.line),
          shape: shape,
          textStyle: CafeFonts.baloo(size: 18),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink,
          textStyle: CafeFonts.baloo(size: 16),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.ink),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: CafeFonts.paytone(size: 22),
        contentTextStyle: CafeFonts.baloo(size: 15, weight: FontWeight.w600, color: AppColors.muted),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: CafeFonts.baloo(size: 14, color: AppColors.onAccent),
      ),
    );
  }
}
