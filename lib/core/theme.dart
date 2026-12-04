import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.black,
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    colorScheme: const ColorScheme.dark(primary: Colors.white, surface: Colors.black),
  );
}
