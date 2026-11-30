import 'package:app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// The single application theme.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    fontFamily: 'Vazir',
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(backgroundColor: AppColors.appBar),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 16),
      bodyLarge: TextStyle(fontSize: 14),
      bodyMedium: TextStyle(fontSize: 12),
    ),
  );
}
