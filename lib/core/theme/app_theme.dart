import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: Color(0xFF0891B2),
      onSecondary: Colors.white,
      error: Color(0xFFDC2626),
      onError: Colors.white,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightPrimaryText,
      onSurfaceVariant: AppColors.lightSecondaryText,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.borderLight,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: Color(0xFF1E3A8A),
      secondaryContainer: Color(0xFFCFFAFE),
      onSecondaryContainer: Color(0xFF164E63),
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF60A5FA),
      onPrimary: Color(0xFF0F172A),
      secondary: Color(0xFF22D3EE),
      onSecondary: Color(0xFF083344),
      error: Color(0xFFFCA5A5),
      onError: Color(0xFF450A0A),
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkPrimaryText,
      onSurfaceVariant: AppColors.darkSecondaryText,
      outline: AppColors.borderDark,
      outlineVariant: AppColors.borderDark,
      primaryContainer: Color(0xFF1E3A8A),
      onPrimaryContainer: AppColors.darkPrimaryText,
      secondaryContainer: Color(0xFF164E63),
      onSecondaryContainer: AppColors.darkPrimaryText,
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final textTheme = AppTextStyles.textTheme(colorScheme.brightness);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamilyFallback: AppTextStyles.fontFamilyFallback,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colorScheme.onSurface),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
        selectedColor: colorScheme.onPrimaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkCard : AppColors.lightSurface,
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(120, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
