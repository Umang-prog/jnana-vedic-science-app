import 'package:material_ui/material_ui.dart';

class JnanaFonts {
  static const display = 'CormorantGaramond';
  static const sans = 'PlusJakartaSans';
  static const devanagari = 'NotoSerifDevanagari';
  static const mono = 'JetBrainsMono';

  static const displayFallback = <String>[devanagari];
  static const sansFallback = <String>[devanagari];
}

class JnanaColors {
  // Refined Museum-Grade Archival Palette
  static const obsidian = Color(0xFF07090D);
  static const surface = Color(0xFF0E131B);
  static const surfaceRaised = Color(0xFF151C28);
  static const surfaceGlass = Color(0xE60D1119);
  static const border = Color(0xFF1F2836);
  static const borderSubtle = Color(0x18FFFFFF);
  static const gold = Color(0xFFD8AE5E);
  static const goldSoft = Color(0x1ED8AE5E);
  static const goldLine = Color(0x4DD8AE5E);
  static const teal = Color(0xFF52B5B2);
  static const tealSoft = Color(0x1C52B5B2);
  static const saffron = Color(0xFFE0804B);
  static const saffronSoft = Color(0x1CE0804B);
  static const sage = Color(0xFF60B88A);
  static const sageSoft = Color(0x1C60B88A);
  static const textPrimary = Color(0xFFF2ECE0);
  static const textMuted = Color(0xFF949DAD);

  // Warm Archival Parchment palette for Reader mode
  static const parchmentBg = Color(0xFFF5EFE2);
  static const parchmentSurface = Color(0xFFEBE1CD);
  static const parchmentBorder = Color(0xFFD4C5A8);
  static const parchmentText = Color(0xFF1F1810);
  static const parchmentMuted = Color(0xFF645643);
  static const parchmentGold = Color(0xFF84570A);
  static const parchmentTeal = Color(0xFF115E5E);

  static Color traditionBg(String tradition) {
    if (tradition == 'Vedic') return goldSoft;
    if (tradition == 'Modern Science') return tealSoft;
    return saffronSoft;
  }

  static Color traditionFg(String tradition) {
    if (tradition == 'Vedic') return gold;
    if (tradition == 'Modern Science') return teal;
    return saffron;
  }

  static (Color bg, Color fg, String label) rigorStyle(String rigor) {
    switch (rigor) {
      case 'Verified':
        return (sageSoft, sage, 'Verified');
      case 'Parallel':
        return (tealSoft, teal, 'Structural Parallel');
      default:
        return (saffronSoft, saffron, 'Philosophical Bridge');
    }
  }
}

class JnanaLayout {
  static double bottomNavClearance(BuildContext context) {
    return MediaQuery.paddingOf(context).bottom + 96;
  }

  static bool isCompact(BuildContext context) {
    return MediaQuery.sizeOf(context).width < 380;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 640;
  }

  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 840) return 32;
    if (w >= 600) return 24;
    return w < 370 ? 16 : 20;
  }
}

class JnanaTheme {
  static ThemeData build() {
    const scheme = ColorScheme.dark(
      primary: JnanaColors.gold,
      onPrimary: Color(0xFF141008),
      secondary: JnanaColors.teal,
      onSecondary: Color(0xFF071616),
      surface: JnanaColors.surface,
      onSurface: JnanaColors.textPrimary,
      outline: JnanaColors.border,
      error: JnanaColors.saffron,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: JnanaColors.obsidian,
      fontFamily: JnanaFonts.sans,
      fontFamilyFallback: JnanaFonts.sansFallback,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 33,
          fontWeight: FontWeight.w600,
          height: 1.12,
          letterSpacing: -0.25,
          color: JnanaColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 25,
          fontWeight: FontWeight.w600,
          height: 1.18,
          color: JnanaColors.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 20.5,
          fontWeight: FontWeight.w600,
          height: 1.22,
          color: JnanaColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 18.5,
          fontWeight: FontWeight.w600,
          height: 1.24,
          color: JnanaColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: JnanaColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 15,
          height: 1.65,
          color: JnanaColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 13.5,
          height: 1.54,
          color: JnanaColors.textMuted,
        ),
        labelSmall: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.15,
          color: JnanaColors.textMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: JnanaColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: JnanaColors.border, width: 0.7),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: JnanaColors.border,
        thickness: 0.6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: JnanaColors.surface,
        hintStyle: const TextStyle(color: JnanaColors.textMuted, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.border, width: 0.7),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.border, width: 0.7),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.gold, width: 1.0),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: JnanaColors.surfaceRaised,
        contentTextStyle: const TextStyle(color: JnanaColors.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: JnanaColors.goldLine, width: 0.7),
        ),
      ),
    );
  }
}
