import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:flutter/material.dart';

/// The setup questionnaire's names for the shared role colours.
@immutable
class SetupPalette {
  const SetupPalette._(this.app);

  factory SetupPalette.of(BuildContext context) =>
      SetupPalette._(AppPalette.of(context));

  final AppPalette app;

  bool get isDark => app.isDark;
  Color get pageBackground => app.background;
  Color get fieldSurface => app.card;
  Color get primaryText => app.ink;
  Color get secondaryText => app.muted;
  Color get border => app.line;
  Color get controlOutline => app.line;
  Color get accent => app.accent;
  Color get accentSoft => app.soft;
  Color get accentStrong => app.accent;
  Color get onAccent => AppColors.whiteColor;
  Color get actionFill => app.action;
  Color get actionLabel => app.onAction;
  Color get actionDisabledFill => app.soft;
  Color get actionDisabledLabel => app.muted;
  Color get errorText => app.error;
  Color get errorSurface => app.errorSoft;
  Color get progressTrack => app.line;

  /// The row of money no category has taken.
  Color get restSurface =>
      isDark ? AppColors.darkAmberSoft : AppColors.amberBadge;
  Color get restIcon => AppColors.noticeWarning;
  Color get restText => isDark ? AppColors.darkAmber : AppColors.amberBadgeText;
}
