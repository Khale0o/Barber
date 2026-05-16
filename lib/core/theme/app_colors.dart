import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const lightPrimaryText = Color(0xFF0F172A);
  static const lightSecondaryText = Color(0xFF475569);
  static const darkPrimaryText = Color(0xFFF1F5F9);
  static const darkSecondaryText = Color(0xFFCBD5E1);

  static const lightBackground = Color(0xFFF8FAFC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSidebar = Color(0xFFF1F5F9);
  static const lightCard = Color(0xFFFFFFFF);

  static const darkBackground = Color(0xFF0F172A);
  static const darkSurface = Color(0xFF111827);
  static const darkSidebar = Color(0xFF1E293B);
  static const darkCard = Color(0xFF1E293B);

  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFFDBEAFE);
  static const primaryDark = Color(0xFF1D4ED8);
  static const borderLight = Color(0xFFE2E8F0);
  static const borderDark = Color(0xFF334155);

  static Color primaryText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkPrimaryText
        : lightPrimaryText;
  }

  static Color secondaryText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSecondaryText
        : lightSecondaryText;
  }

  static Color card(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCard
        : lightCard;
  }

  static Color sidebar(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSidebar
        : lightSidebar;
  }

  static Color border(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? borderDark
        : borderLight;
  }
}
