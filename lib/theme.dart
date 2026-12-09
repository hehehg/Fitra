import 'package:flutter/material.dart';

const gHome = [Color(0xFF0B8F6A), Color(0xFF1677D2), Color(0xFF7B3FE4)];
const gSunnah = [Color(0xFF00C48C), Color(0xFF0B8F6A)];
const gFit = [Color(0xFFFF5F6D), Color(0xFFFF9A44)];
const gFood = [Color(0xFFFFC837), Color(0xFFFF7E00)];
const gWater = [Color(0xFF29C5F6), Color(0xFF2F6BFF)];
const gCare = [Color(0xFFB45CFF), Color(0xFFFF5FA2)];
const gGold = [Color(0xFFF7D774), Color(0xFFD9A441)];

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0FA968),
    brightness: b,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Tajawal',
    scaffoldBackgroundColor:
        dark ? const Color(0xFF0B1220) : const Color(0xFFF2F6F5),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF101828) : Colors.white,
      indicatorColor: scheme.primary.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
