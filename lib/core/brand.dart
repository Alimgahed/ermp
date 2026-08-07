import 'package:flutter/material.dart';

import 'design_system/enterprise_tokens.dart';

class Brand {
  static const navy = Color(0xff111a46);
  static const blue = Color(0xff007fac);
  static const teal = Color(0xff009b9d);
  static const gold = Color(0xffffb300);
  static const mist = Color(0xfff3f8fa);
  static const ink = Color(0xff152631);
  static const success = Color(0xff177a4d);
  static const danger = Color(0xffb42318);
  static const warning = Color(0xffa86400);
  static const canvas = Color(0xfff6f8fa);
  static const border = Color(0xffd9e1e7);
  static const slate = Color(0xff52616b);
}

ThemeData buildBrandTheme(Brightness brightness, {bool arabic = false}) {
  final isDark = brightness == Brightness.dark;
  final tokens = isDark ? EnterpriseTokens.dark : EnterpriseTokens.light;
  final colors = ColorScheme(
    brightness: brightness,
    primary: isDark ? const Color(0xff54c8ef) : Brand.blue,
    onPrimary: isDark ? const Color(0xff002f40) : Colors.white,
    primaryContainer: isDark
        ? const Color(0xff123e50)
        : const Color(0xffd9f1fa),
    onPrimaryContainer: tokens.textPrimary,
    secondary: isDark ? const Color(0xffffc65b) : Brand.gold,
    onSecondary: const Color(0xff352000),
    secondaryContainer: isDark
        ? const Color(0xff493713)
        : const Color(0xfffff0c2),
    onSecondaryContainer: tokens.textPrimary,
    tertiary: isDark ? const Color(0xff5fd4d2) : Brand.teal,
    onTertiary: const Color(0xff003737),
    tertiaryContainer: isDark
        ? const Color(0xff174747)
        : const Color(0xffd5f4f2),
    onTertiaryContainer: tokens.textPrimary,
    error: tokens.danger,
    onError: isDark ? const Color(0xff460100) : Colors.white,
    errorContainer: isDark ? const Color(0xff55231f) : const Color(0xffffe2df),
    onErrorContainer: tokens.textPrimary,
    surface: tokens.surfaceBase,
    onSurface: tokens.textPrimary,
    surfaceContainerLowest: tokens.canvas,
    surfaceContainerLow: tokens.surfaceSubtle,
    surfaceContainer: tokens.surfaceBase,
    surfaceContainerHigh: tokens.surfaceRaised,
    surfaceContainerHighest: tokens.surfaceStrong,
    onSurfaceVariant: tokens.textSecondary,
    outline: tokens.borderStrong,
    outlineVariant: tokens.borderSubtle,
    shadow: const Color(0xff07131a),
    scrim: const Color(0xff07131a),
    inverseSurface: isDark ? const Color(0xffedf3f5) : const Color(0xff21333c),
    onInverseSurface: isDark ? const Color(0xff17252e) : Colors.white,
    inversePrimary: isDark ? Brand.blue : const Color(0xff65c9eb),
  );
  final baseText = isDark
      ? Typography.whiteCupertino
      : Typography.blackCupertino;
  final textTheme = baseText.copyWith(
    displayMedium: TextStyle(
      fontSize: arabic ? 40 : 42,
      height: arabic ? 1.28 : 1.14,
      fontWeight: FontWeight.w700,
      letterSpacing: arabic ? 0 : -1.1,
    ),
    headlineMedium: TextStyle(
      fontSize: arabic ? 27 : 28,
      height: arabic ? 1.38 : 1.22,
      fontWeight: FontWeight.w700,
      letterSpacing: arabic ? 0 : -.35,
    ),
    headlineSmall: TextStyle(
      fontSize: arabic ? 23 : 24,
      height: arabic ? 1.4 : 1.28,
      fontWeight: FontWeight.w700,
      letterSpacing: arabic ? 0 : -.2,
    ),
    titleLarge: TextStyle(
      fontSize: arabic ? 19 : 20,
      height: arabic ? 1.48 : 1.35,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: arabic ? 15 : 16,
      height: arabic ? 1.5 : 1.35,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: arabic ? 1.72 : 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: arabic ? 1.68 : 1.45),
    bodySmall: TextStyle(fontSize: 12, height: arabic ? 1.62 : 1.4),
    labelLarge: TextStyle(
      fontSize: 14,
      height: arabic ? 1.55 : 1.3,
      fontWeight: FontWeight.w600,
    ),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    extensions: [tokens],
    scaffoldBackgroundColor: tokens.canvas,
    // Use a deliberate system-safe family for the self-contained web demo.
    // This avoids network font loading and presentation-machine variance.
    fontFamily: 'Arial',
    fontFamilyFallback: const [
      'Segoe UI',
      'Tahoma',
      'Helvetica Neue',
      'Roboto',
      'sans-serif',
    ],
    textTheme: textTheme.apply(
      bodyColor: tokens.textPrimary,
      displayColor: tokens.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: tokens.surfaceBase,
      foregroundColor: tokens.textPrimary,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: tokens.surfaceBase,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: tokens.borderSubtle),
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.surfaceSubtle,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        borderSide: BorderSide(color: tokens.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        borderSide: BorderSide(color: tokens.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        borderSide: BorderSide(color: tokens.focusRing, width: 2),
      ),
    ),
    focusColor: tokens.focusRing.withValues(alpha: .18),
    hoverColor: colors.primary.withValues(alpha: .07),
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Brand.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      side: BorderSide(color: tokens.borderSubtle),
    ),
    dividerColor: tokens.borderSubtle,
    dividerTheme: DividerThemeData(color: tokens.borderSubtle, thickness: 1),
    drawerTheme: DrawerThemeData(
      backgroundColor: tokens.navCanvas,
      scrimColor: colors.scrim.withValues(alpha: .56),
      shape: const RoundedRectangleBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.prominent),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.surfaceRaised,
      modalBackgroundColor: tokens.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(EnterpriseRadius.prominent),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: tokens.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
        side: BorderSide(color: tokens.borderSubtle),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      textStyle: TextStyle(color: colors.onInverseSurface, fontSize: 12),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      minTileHeight: 42,
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(tokens.surfaceSubtle),
      headingTextStyle: TextStyle(
        color: tokens.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      dataTextStyle: TextStyle(color: tokens.textPrimary, fontSize: 14),
      dividerThickness: 1,
    ),
    visualDensity: VisualDensity.standard,
  );
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 48, this.showBorder = true});
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) => Container(
    height: size,
    width: size,
    padding: EdgeInsets.all(size * .06),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * .24),
      border: showBorder
          ? Border.all(color: Brand.gold.withValues(alpha: .52))
          : null,
      boxShadow: [
        BoxShadow(
          color: Brand.navy.withValues(alpha: .10),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Image.asset(
      'assets/branding/cchf_57357_logo.jpeg',
      fit: BoxFit.contain,
    ),
  );
}
