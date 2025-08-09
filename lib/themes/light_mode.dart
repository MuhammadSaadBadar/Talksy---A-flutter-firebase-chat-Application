// import 'package:flutter/material.dart';

// ThemeData lightMode = ThemeData(
//   colorScheme: ColorScheme.light(
//     background: const Color(0xFFF5F9FF),        // very light bluish background
//     primary: const Color(0xFF1976D2),           // strong blue (used most)
//     secondary: const Color(0xFFBBDEFB),         // lighter blue, great for cards/containers
//     tertiary: Colors.white,                     // clean white surface
//     inversePrimary: const Color(0xFF0D47A1),    // dark navy blue for contrast
//   ),
// );
// import 'package:flutter/material.dart';

// ThemeData lightMode = ThemeData(
//   colorScheme: ColorScheme.light(
//     background: const Color(0xFFF9FAFB),        // soft neutral background (off-white)
//     primary: const Color(0xFF4F8EF7),           // fresh accent blue for buttons/headers
//     secondary: const Color(0xFFE0E0E0),         // light gray for cards, subtle surfaces
//     tertiary: const Color(0xFFFFFFFF),          // white, for clean sections (e.g. tiles)
//     inversePrimary: const Color(0xFF212121),    // almost black for text/icons on light
//   ),
// );

import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  colorScheme: ColorScheme.light(
    background: const Color(0xFF155F91),        // deep blue background
    primary: const Color(0xFFFFFFFF),           // white for buttons and text on blue
    secondary: const Color(0xFFE0E0E0),         // light gray for cards/containers
    tertiary: const Color.fromARGB(255, 126, 161, 249),           // soft gray-white for inner sections
    inversePrimary: const Color(0xFF212121),    // dark gray/black for readable text
  ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF155F91),         // matching app bar color
      foregroundColor: Colors.white,              // white text on app bar
    ),
  );