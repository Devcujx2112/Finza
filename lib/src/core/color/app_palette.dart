import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/material.dart';

/// The role based colours of the shared UI, resolved for the current theme.
@immutable
class AppPalette {
  const AppPalette._({
    required this.isDark,
    required this.background,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.accent,
    required this.error,
    required this.errorSoft,
    required this.warning,
    required this.warningSoft,
  });

  static const AppPalette light = AppPalette._(
    isDark: false,
    background: AppColors.homeLightBackground,
    card: AppColors.homeSurface,
    ink: AppColors.setupPrimaryText,
    muted: AppColors.mutedText,
    line: AppColors.homeBudgetTrack,
    soft: AppColors.softAction,
    accent: AppColors.setupAction,
    error: AppColors.setupErrorText,
    errorSoft: AppColors.errorSoft,
    warning: AppColors.amber,
    warningSoft: AppColors.amberSoft,
  );

  static const AppPalette dark = AppPalette._(
    isDark: true,
    background: AppColors.homeDarkBackground,
    card: AppColors.homeDarkSurface,
    ink: AppColors.darkInk,
    muted: AppColors.homeDarkMutedText,
    line: AppColors.darkLine,
    soft: AppColors.homeDarkSoftSurface,
    accent: AppColors.profileDarkIconGreen,
    error: AppColors.darkError,
    errorSoft: AppColors.darkErrorSoft,
    warning: AppColors.darkAmber,
    warningSoft: AppColors.darkAmberSoft,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  final bool isDark;
  final Color background;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color soft;

  /// Links and highlights.
  final Color accent;
  final Color error;
  final Color errorSoft;
  final Color warning;
  final Color warningSoft;

  /// Fill of the main button, the same in both themes.
  Color get action => AppColors.setupAction;
  Color get onAction => AppColors.whiteColor;
  Color get mint => AppColors.profileDarkIconGreen;

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.homeHeroStart, AppColors.homeHeroEnd],
  );

  TextStyle text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: 'Roboto',
    fontSize: size.dp,
    fontWeight: weight,
    color: color ?? ink,
    height: height,
  );
}
