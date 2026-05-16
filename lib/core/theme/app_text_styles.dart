import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const fontFamilyFallback = <String>['Segoe UI', 'Tahoma', 'Arial'];

  static TextTheme textTheme(Brightness brightness) {
    final primary = brightness == Brightness.dark
        ? AppColors.darkPrimaryText
        : AppColors.lightPrimaryText;
    final secondary = brightness == Brightness.dark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;

    return TextTheme(
      displayLarge: _style(57, FontWeight.w700, primary),
      displayMedium: _style(45, FontWeight.w700, primary),
      displaySmall: _style(36, FontWeight.w700, primary),
      headlineLarge: _style(32, FontWeight.w700, primary),
      headlineMedium: _style(28, FontWeight.w700, primary),
      headlineSmall: _style(24, FontWeight.w700, primary),
      titleLarge: _style(22, FontWeight.w700, primary),
      titleMedium: _style(16, FontWeight.w700, primary),
      titleSmall: _style(14, FontWeight.w700, primary),
      bodyLarge: _style(16, FontWeight.w400, primary),
      bodyMedium: _style(14, FontWeight.w400, primary),
      bodySmall: _style(14, FontWeight.w400, secondary),
      labelLarge: _style(14, FontWeight.w700, primary),
      labelMedium: _style(14, FontWeight.w600, primary),
      labelSmall: _style(14, FontWeight.w600, secondary),
    );
  }

  static TextStyle pageTitle(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
      color: AppColors.primaryText(context),
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle sectionTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(
      color: AppColors.primaryText(context),
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle cardTitle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: AppColors.secondaryText(context),
      fontSize: 14,
    );
  }

  static TextStyle cardValue(BuildContext context) {
    return Theme.of(context).textTheme.headlineSmall!.copyWith(
      color: AppColors.primaryText(context),
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle secondary(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: AppColors.secondaryText(context),
      fontSize: 14,
    );
  }

  static TextStyle _style(double size, FontWeight weight, Color color) {
    return TextStyle(
      fontSize: size < 14 ? 14 : size,
      fontWeight: weight,
      color: color,
      fontFamilyFallback: fontFamilyFallback,
      letterSpacing: 0,
    );
  }
}
