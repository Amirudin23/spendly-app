import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  static const screenHorizontal = lg;
  static const cardRadius = 16.0;
  static const buttonRadius = 12.0;
  static const inputRadius = 12.0;
  static const dialogRadius = 16.0;
  static const bottomSheetRadius = 24.0;
  static const buttonHeight = 52.0;
  static const inputHeight = 56.0;
  static const touchTarget = 48.0;
  static const floatingActionListPadding = 88.0;
  static const summaryIconRadius = 16.0;

  static const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
  );
}
