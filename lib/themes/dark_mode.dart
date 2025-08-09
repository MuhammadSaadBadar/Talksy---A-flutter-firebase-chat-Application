import 'package:flutter/material.dart';

ThemeData darkMode = ThemeData(
  colorScheme: ColorScheme.light(
    background: Color(0xFF080025),
    primary: Colors.white,
    secondary: Colors.grey.shade800,
    tertiary: Colors.grey.shade900,
    inversePrimary: const Color(0xFF212121),    // dark gray/black for readable text
  ),
);

