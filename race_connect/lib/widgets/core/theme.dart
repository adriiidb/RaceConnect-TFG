import 'package:flutter/material.dart';
import 'colors.dart';

class RCTheme {
  RCTheme._();

  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: RCColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: RCColors.red,
      surface: RCColors.surface,
    ),
    inputDecorationTheme: const InputDecorationTheme(border: InputBorder.none),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: RCColors.textPrimary),
    ),
  );
}
