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
    required this.warningText,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.neutralContainer,
    required this.onNeutralContainer,
  });

  final Color success, warning, danger, ink;
  final Color warningText, warningContainer, onWarningContainer;
  final Color successContainer, onSuccessContainer;
  final Color dangerContainer, onDangerContainer;
  final Color neutralContainer, onNeutralContainer;

  static const light = BrandTokens(
    success: Brand.success,
    warning: Brand.warning,
    danger: Brand.danger,
    ink: Brand.ink,
    warningText: Color(0xFF92400E),
    warningContainer: Color(0xFFFFF3C4),
    onWarningContainer: Color(0xFF78350F),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF166534),
    dangerContainer: Color(0xFFFEE2E2),
    onDangerContainer: Color(0xFFB91C1C),
    neutralContainer: Color(0xFFE8EEF2),
    onNeutralContainer: Color(0xFF023047),
  );

  static const dark = BrandTokens(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFFB703),
    danger: Color(0xFFF87171),
    ink: Color(0xFFE8EEF7),
    warningText: Color(0xFFFFD56A),
    warningContainer: Color(0xFF3A2F0B),
    onWarningContainer: Color(0xFFFFE08A),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFBBF7D0),
    dangerContainer: Color(0xFF7F1D1D),
    onDangerContainer: Color(0xFFFECACA),
    neutralContainer: Color(0xFF1E3A47),
    onNeutralContainer: Color(0xFFE8EEF7),
  );

  @override
  BrandTokens copyWith({
    Color? success,
    Color? warning,
    Color? danger,
    Color? ink,
    Color? warningText,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? dangerContainer,
    Color? onDangerContainer,
    Color? neutralContainer,
    Color? onNeutralContainer,
  }) => BrandTokens(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    ink: ink ?? this.ink,
    warningText: warningText ?? this.warningText,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    onDangerContainer: onDangerContainer ?? this.onDangerContainer,
    neutralContainer: neutralContainer ?? this.neutralContainer,
    onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
  );

  @override
  BrandTokens lerp(ThemeExtension<BrandTokens>? other, double t) {
    if (other is! BrandTokens) return this;
    return BrandTokens(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      onDangerContainer: Color.lerp(
        onDangerContainer,
        other.onDangerContainer,
        t,
      )!,
      neutralContainer: Color.lerp(
        neutralContainer,
        other.neutralContainer,
        t,
      )!,
      onNeutralContainer: Color.lerp(
        onNeutralContainer,
        other.onNeutralContainer,
        t,
      )!,
    );
  }
}

ThemeData appTheme({bool dark = false, bool highContrast = false}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.primary,
    brightness: dark ? Brightness.dark : Brightness.light,
    contrastLevel: highContrast ? 1 : 0,
  ).copyWith(primary: dark ? Brand.sky : Brand.primary, secondary: Brand.teal);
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
    // Avoid Material Symbols variable-font axes app-wide (Android raster cost).
    iconTheme: const IconThemeData(),
    appBarTheme: AppBarTheme(
      backgroundColor: Brand.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      toolbarHeight: 64,
      elevation: 0,
      systemOverlayStyle: overlay,
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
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
