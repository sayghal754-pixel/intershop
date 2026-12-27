import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const green = Color(0xFF1F5B3A);
  static const red = Color(0xFFC0272D);
  static const text = Color(0xFF222222);
  static const muted = Color(0xFF6B6B6B);
  static const line = Color(0xFFE2E2E2);
  static const photo = Color(0xFFF5F5F5);
}

const _radius = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(6)),
);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    surface: Colors.white,
    onSurface: AppColors.text,
  ),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarThemeData(
    backgroundColor: AppColors.green,
    foregroundColor: Colors.white,
    scrolledUnderElevation: 0,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: _radius,
      minimumSize: const Size(0, 48),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: AppColors.green,
    unselectedItemColor: AppColors.muted,
  ),
);
