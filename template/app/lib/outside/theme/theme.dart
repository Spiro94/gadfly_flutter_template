import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

part 'tokens/extensions.dart';
part 'tokens/icon_size.dart';
part 'tokens/radius.dart';
part 'tokens/spacing.dart';

class OutsideTheme {
  OutsideTheme({required this.materialThemeData, required this.foruiThemeData});

  final ThemeData materialThemeData;
  final FThemeData foruiThemeData;
}

class OutsideThemes {
  static OutsideTheme get lightTheme => OutsideTheme(
    materialThemeData: _materialThemeData_light,
    foruiThemeData: _foruiThemeData_light,
  );
  static OutsideTheme get darkTheme => OutsideTheme(
    materialThemeData: _materialThemeData_dark,
    foruiThemeData: _foruiThemeData_dark,
  );
}

final _foruiThemeData_light = FTheme.neutral.light.desktop;

final _foruiThemeData_dark = FTheme.neutral.dark.desktop;

// Snackbars only host an FAlert, which draws its own surface.
const _snackBarTheme = SnackBarThemeData(
  backgroundColor: Colors.transparent,
  elevation: 0,
);

final _materialThemeData_light = _foruiThemeData_light
    .toApproximateMaterialTheme()
    .copyWith(
      extensions: const [_tokenExtensions],
      snackBarTheme: _snackBarTheme,
    );

final _materialThemeData_dark = _foruiThemeData_dark
    .toApproximateMaterialTheme()
    .copyWith(
      extensions: const [_tokenExtensions],
      snackBarTheme: _snackBarTheme,
    );
