import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class Brand {
  static const primary = Color(0xFF023047);
  static const teal = Color(0xFF219EBC);
  static const sky = Color(0xFF8ECAE6);
  static const accent = Color(0xFFFB8500);
  static const page = Color(0xFFF0F7FA);
  static const pageDark = Color(0xFF011F2C);
  static const ink = Color(0xFF023047);
  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFFFB703);
  static const danger = Color(0xFFB91C1C);

  /// Status / nav bar chrome matched to scaffold background.
  static SystemUiOverlayStyle systemOverlay({required bool dark}) {
    final background = dark ? pageDark : page;
    final iconBrightness = dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: background,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: background,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarContrastEnforced: false,
    );
  }
  static const spaceXs = 4.0;
  static const spaceSm = 8.0;
  static const spaceMd = 12.0;
  static const spaceLg = 16.0;
  static const spaceXl = 24.0;
  static const radiusSm = 8.0;
  static const radiusMd = 12.0;
  static const radiusLg = 16.0;
  static const radiusXl = 24.0;
}

@immutable
class BrandTokens extends ThemeExtension<BrandTokens> {
  const BrandTokens({
    required this.success,
    required this.warning,
    required this.danger,
    required this.ink,
  });

  final Color success, warning, danger, ink;

  static const light = BrandTokens(
    success: Brand.success,
    warning: Brand.warning,
    danger: Brand.danger,
    ink: Brand.ink,
  );

  static const dark = BrandTokens(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFFB703),
    danger: Color(0xFFF87171),
    ink: Color(0xFFE8EEF7),
  );

  @override
  BrandTokens copyWith({
    Color? success,
    Color? warning,
    Color? danger,
    Color? ink,
  }) => BrandTokens(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    ink: ink ?? this.ink,
  );

  @override
  BrandTokens lerp(ThemeExtension<BrandTokens>? other, double t) {
    if (other is! BrandTokens) return this;
    return BrandTokens(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
    );
  }
}

ThemeData appTheme({bool dark = false, bool highContrast = false}) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Brand.primary,
        brightness: dark ? Brightness.dark : Brightness.light,
        contrastLevel: highContrast ? 1 : 0,
      ).copyWith(
        primary: dark ? Brand.sky : Brand.primary,
        secondary: Brand.teal,
      );
  final scaffoldBackground = dark ? Brand.pageDark : Brand.page;
  final overlay = Brand.systemOverlay(dark: dark);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: scaffoldBackground,
    extensions: [dark ? BrandTokens.dark : BrandTokens.light],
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
    iconTheme: const IconThemeData(fill: 0, weight: 400, opticalSize: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: Brand.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      toolbarHeight: 64,
      elevation: 0,
      systemOverlayStyle: overlay,
      iconTheme: const IconThemeData(
        color: Colors.white,
        fill: 0,
        weight: 400,
        opticalSize: 24,
      ),
      actionsIconTheme: const IconThemeData(
        color: Colors.white,
        fill: 0,
        weight: 400,
        opticalSize: 24,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Brand.radiusLg),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Brand.radiusMd),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusMd),
        ),
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: .18),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: .55),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusMd),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Brand.radiusSm + 2),
      ),
    ),
  );
}
