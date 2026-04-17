import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlack = Color(0xFF0F0F0F);
  static const Color darkGrey = Color(0xFF1E1E1E);
  static const Color bloodRed = Color(0xFF8B0000);
  static const Color mysticPurple = Color(0xFF4B0082);

  // --- Medieval Palette ---
  static const Color parchment = Color(0xFFE8D5B7);
  static const Color parchmentDark = Color(0xFFD4C4AE); // Darker tone for others in OOC
  static const Color inkPrimary = Color(0xFF3E2723);
  static const Color inkSecondary = Color(0xFF5D4037);
  static const Color inkSystem = Color(0xFF1A1A1A);
  static const Color woodDark = Color(0xFF1B0F05);
  static const Color woodMedium = Color(0xFF2D1B0D);
  static const Color woodLight = Color(0xFF3E2723);

  static ThemeData darkFantasyTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: primaryGold,
    scaffoldBackgroundColor: woodDark,
    fontFamily: 'Cinzel',
    colorScheme: const ColorScheme.dark(
      primary: primaryGold,
      secondary: parchment,
      surface: woodMedium,
      background: woodDark,
      error: bloodRed,
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.cinzel(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 32),
      titleLarge: GoogleFonts.cinzel(color: primaryGold, fontWeight: FontWeight.w600, fontSize: 20),
      bodyLarge: GoogleFonts.lora(color: Colors.white70, fontSize: 16),
      bodyMedium: GoogleFonts.lora(color: Colors.white60, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: woodLight,
        foregroundColor: parchment,
        textStyle: GoogleFonts.cinzel(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: woodMedium, width: 2),
        ),
        elevation: 8,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: parchment.withOpacity(0.05),
      filled: true,
      labelStyle: const TextStyle(color: primaryGold),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: woodMedium),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: primaryGold, width: 2),
      ),
    ),
  );

  static BoxDecoration cardDecoration = BoxDecoration(
    color: darkGrey,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: primaryGold.withOpacity(0.5), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.5),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  );

  static BoxDecoration parchmentDecoration = BoxDecoration(
    color: parchment,
    borderRadius: BorderRadius.circular(4),
    border: Border.all(color: woodMedium, width: 2),
    boxShadow: [
      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(2, 2)),
    ],
  );

  static BoxDecoration woodenDecoration = BoxDecoration(
    color: woodMedium,
    borderRadius: BorderRadius.circular(4),
    border: Border.all(color: woodDark, width: 3),
    boxShadow: [
      BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4)),
    ],
  );

  static BoxDecoration scrollDecoration = BoxDecoration(
    color: parchment,
    border: Border.symmetric(
      vertical: BorderSide(color: woodMedium.withOpacity(0.6), width: 1),
      horizontal: BorderSide(color: woodMedium, width: 2),
    ),
  );
}

