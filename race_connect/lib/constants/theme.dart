import 'package:flutter/material.dart';

class Theme {
  static const Color red = Colors.red;
  static const Color black = Colors.black;

  static LinearGradient redToBlackGradient = LinearGradient(
    colors: [red, black],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}