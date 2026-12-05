import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Palette {
  static const paper = Color(0xFFF7F5F2);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF111111);
  static const inkSoft = Color(0xFF333333);
  static const muted = Color(0xFF6F6F6F);
  static const line = Color(0xFFE6E3DF);
  static const accent = Color(0xFF5B2E91);
  static const accentSoft = Color(0xFFEFE7F8);
  static const accentOnDark = Color(0xFFCDB6EE);
  static const sampleBackground = Color(0xFFFFF4D6);
  static const sampleText = Color(0xFF5C4300);
}

TextStyle display(double size, {FontWeight weight = FontWeight.w700, Color color = Palette.ink, double? height}) =>
    GoogleFonts.sourceSerif4(
      fontSize: size,
      fontWeight: weight.index > FontWeight.w600.index ? FontWeight.w600 : weight,
      color: color,
      letterSpacing: -0.012 * size,
      height: height,
    );

TextStyle wordmarkStyle(double size, Color color) =>
    GoogleFonts.interTight(fontSize: size, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.04 * size);

TextStyle body(double size, {FontWeight weight = FontWeight.w400, Color color = Palette.ink, double? height}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color, height: height, letterSpacing: -0.1);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Palette.paper,
    colorScheme: ColorScheme.fromSeed(seedColor: Palette.accent, surface: Palette.surface, primary: Palette.ink),
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    dividerColor: Palette.line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Palette.line)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Palette.line)),
      focusedBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Palette.ink, width: 1.5)),
      labelStyle: body(14, color: Palette.muted),
    ),
  );
}
