import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:flutter/material.dart';

class SetupText {
  const SetupText._();

  static TextStyle _style(
    Color color,
    double size,
    FontWeight weight,
    double height,
  ) => TextStyle(
    fontFamily: 'Roboto',
    color: color,
    fontSize: size.dp,
    fontWeight: weight,
    height: height,
  );

  static TextStyle question(SetupPalette palette) =>
      _style(palette.primaryText, 24, FontWeight.w700, 1.25);

  static TextStyle description(SetupPalette palette) =>
      _style(palette.secondaryText, 15, FontWeight.w400, 1.4);

  static TextStyle optionTitle(SetupPalette palette) =>
      _style(palette.primaryText, 16, FontWeight.w700, 1.3);

  static TextStyle optionBody(SetupPalette palette) =>
      _style(palette.secondaryText, 14, FontWeight.w400, 1.4);

  static TextStyle sectionTitle(SetupPalette palette) =>
      _style(palette.primaryText, 16, FontWeight.w700, 1.35);

  static TextStyle amount(SetupPalette palette) =>
      _style(palette.primaryText, 30, FontWeight.w700, 1.2);

  static TextStyle fieldLabel(SetupPalette palette) =>
      _style(palette.secondaryText, 13, FontWeight.w500, 1.4);

  static TextStyle ledgerLabel(SetupPalette palette) =>
      _style(palette.secondaryText, 14, FontWeight.w400, 1.4);

  static TextStyle ledgerValue(SetupPalette palette) =>
      _style(palette.primaryText, 14, FontWeight.w500, 1.4);

  static TextStyle stepCounter(SetupPalette palette) =>
      _style(palette.secondaryText, 14, FontWeight.w500, 1.4);

  static TextStyle validation(SetupPalette palette) =>
      _style(palette.errorText, 13, FontWeight.w500, 1.4);

  static TextStyle button(Color color) =>
      _style(color, 16, FontWeight.w700, 1.4);
}
