import 'package:flutter/material.dart';

@immutable
class EnterpriseTokens extends ThemeExtension<EnterpriseTokens> {
  const EnterpriseTokens({
    required this.canvas,
    required this.surfaceBase,
    required this.surfaceRaised,
    required this.surfaceSubtle,
    required this.surfaceStrong,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.focusRing,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.documentPaper,
    required this.documentInk,
    required this.navCanvas,
    required this.navSelected,
  });

  final Color canvas;
  final Color surfaceBase;
  final Color surfaceRaised;
  final Color surfaceSubtle;
  final Color surfaceStrong;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color focusRing;
  final Color info;
  final Color success;
  final Color warning;
  final Color danger;
  final Color documentPaper;
  final Color documentInk;
  final Color navCanvas;
  final Color navSelected;

  static const light = EnterpriseTokens(
    canvas: Color(0xfff3f6f8),
    surfaceBase: Color(0xffffffff),
    surfaceRaised: Color(0xffffffff),
    surfaceSubtle: Color(0xfff7f9fa),
    surfaceStrong: Color(0xffeaf0f3),
    borderSubtle: Color(0xffdce4e8),
    borderStrong: Color(0xffbac8cf),
    textPrimary: Color(0xff17252e),
    textSecondary: Color(0xff455964),
    textTertiary: Color(0xff667983),
    focusRing: Color(0xff0086b3),
    info: Color(0xff006f99),
    success: Color(0xff137348),
    warning: Color(0xff8f5c00),
    danger: Color(0xffb42318),
    documentPaper: Color(0xffffffff),
    documentInk: Color(0xff17252e),
    navCanvas: Color(0xff08112C),
    navSelected: Color(0xff1D4ED8),
  );

  static const dark = EnterpriseTokens(
    canvas: Color(0xff08151d),
    surfaceBase: Color(0xff10232e),
    surfaceRaised: Color(0xff162d39),
    surfaceSubtle: Color(0xff0d1e27),
    surfaceStrong: Color(0xff203844),
    borderSubtle: Color(0xff2a414d),
    borderStrong: Color(0xff46606c),
    textPrimary: Color(0xfff2f6f8),
    textSecondary: Color(0xffc4d1d7),
    textTertiary: Color(0xff9eb0b9),
    focusRing: Color(0xff54c8ef),
    info: Color(0xff68c9ec),
    success: Color(0xff65d19a),
    warning: Color(0xffffc65b),
    danger: Color(0xffff8f87),
    documentPaper: Color(0xffffffff),
    documentInk: Color(0xff17252e),
    navCanvas: Color(0xff07122f),
    navSelected: Color(0xff193662),
  );

  @override
  EnterpriseTokens copyWith({
    Color? canvas,
    Color? surfaceBase,
    Color? surfaceRaised,
    Color? surfaceSubtle,
    Color? surfaceStrong,
    Color? borderSubtle,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? focusRing,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? documentPaper,
    Color? documentInk,
    Color? navCanvas,
    Color? navSelected,
  }) => EnterpriseTokens(
    canvas: canvas ?? this.canvas,
    surfaceBase: surfaceBase ?? this.surfaceBase,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
    surfaceStrong: surfaceStrong ?? this.surfaceStrong,
    borderSubtle: borderSubtle ?? this.borderSubtle,
    borderStrong: borderStrong ?? this.borderStrong,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    focusRing: focusRing ?? this.focusRing,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    documentPaper: documentPaper ?? this.documentPaper,
    documentInk: documentInk ?? this.documentInk,
    navCanvas: navCanvas ?? this.navCanvas,
    navSelected: navSelected ?? this.navSelected,
  );

  @override
  EnterpriseTokens lerp(EnterpriseTokens? other, double t) {
    if (other == null) return this;
    return EnterpriseTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surfaceBase: Color.lerp(surfaceBase, other.surfaceBase, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      info: Color.lerp(info, other.info, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      documentPaper: Color.lerp(documentPaper, other.documentPaper, t)!,
      documentInk: Color.lerp(documentInk, other.documentInk, t)!,
      navCanvas: Color.lerp(navCanvas, other.navCanvas, t)!,
      navSelected: Color.lerp(navSelected, other.navSelected, t)!,
    );
  }
}

extension EnterpriseThemeContext on BuildContext {
  EnterpriseTokens get tokens => Theme.of(this).extension<EnterpriseTokens>()!;
}

abstract final class EnterpriseSpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
}

abstract final class EnterpriseRadius {
  static const control = 8.0;
  static const panel = 12.0;
  static const prominent = 16.0;
}

abstract final class EnterpriseMotion {
  static const fast = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);
}
