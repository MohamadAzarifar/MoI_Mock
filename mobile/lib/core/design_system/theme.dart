import 'package:flutter/material.dart';

abstract final class Brand {
  static const primary = Color(0xFF173B68);
  static const teal = Color(0xFF0D9488);
  static const page = Color(0xFFF6F8FB);
  static const ink = Color(0xFF18283D);
}

ThemeData appTheme({bool dark = false, bool highContrast = false}) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Brand.primary,
        brightness: dark ? Brightness.dark : Brightness.light,
        contrastLevel: highContrast ? 1 : 0,
      ).copyWith(
        primary: dark ? const Color(0xFFA8CAFF) : Brand.primary,
        secondary: dark ? const Color(0xFF70DBCE) : Brand.teal,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: dark ? const Color(0xFF101D2B) : Brand.page,
    textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
        .textTheme
        .apply(fontFamily: 'Vazirmatn')
        .copyWith(
          bodyMedium: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            height: 1.6,
            color: scheme.onSurface,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            height: 1.55,
            color: scheme.onSurface,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Brand.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      toolbarHeight: 64,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
    ),
  );
}
