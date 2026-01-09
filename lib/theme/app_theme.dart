import 'package:flutter/material.dart';

class AppTheme {
  static final Color primaryColor = const Color(0xFF256936);
  static final Color secondaryColor = const Color(0xFF512c1c);
  static final Color thirdColor = const Color(0xFFF1C232);
  static final Color fourColor = const Color(0xFF3A9AD6);
  static final Color backgroundColor = const Color(0xFFF1F8E9);

  static ThemeData get theme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(seedColor: primaryColor).copyWith(
        secondary: secondaryColor,
        tertiary: thirdColor,
        surface: backgroundColor,
      ),
      inputDecorationTheme: const InputDecorationTheme(errorMaxLines: 2),
      useMaterial3: true,
    );
  }
}
