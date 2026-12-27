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
  static const obsidian = Color(0xFF080B10);
  static const surface = Color(0xFF10151F);
  static const surfaceRaised = Color(0xFF17202E);
  static const surfaceGlass = Color(0xDC0F141D);
  static const border = Color(0xFF253042);
  static const borderSubtle = Color(0x26FFFFFF);
  static const gold = Color(0xFFE5B85C);
  static const goldSoft = Color(0x28E5B85C);
  static const goldLine = Color(0x6BE5B85C);
  static const teal = Color(0xFF4CC4C0);
  static const tealSoft = Color(0x244CC4C0);
  static const saffron = Color(0xFFF0844A);
  static const saffronSoft = Color(0x24F0844A);
  static const sage = Color(0xFF5DC48F);
  static const sageSoft = Color(0x245DC48F);
  static const textPrimary = Color(0xFFF4EFE4);
  static const textMuted = Color(0xFFA2AAB8);

  // Warm Parchment / Sepia palette for Reader mode toggle
  static const parchmentBg = Color(0xFFF6EFE1);
  static const parchmentSurface = Color(0xFFECE2CE);
  static const parchmentBorder = Color(0xFFD6C7AA);
  static const parchmentText = Color(0xFF241D14);
  static const parchmentMuted = Color(0xFF665845);
  static const parchmentGold = Color(0xFF8B5E0A);
  static const parchmentTeal = Color(0xFF0E6464);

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
  /// Bottom padding so scrollable content clears the floating navigation capsule + Android gesture/3-button bar.
  static double bottomNavClearance(BuildContext context) {
    return MediaQuery.paddingOf(context).bottom + 98;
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
      fontFamily: JnanaFonts.sans,
      fontFamilyFallback: JnanaFonts.sansFallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: JnanaColors.obsidian,
      canvasColor: JnanaColors.obsidian,
      cardColor: JnanaColors.surface,
      dividerColor: JnanaColors.border,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: JnanaColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 34,
          fontWeight: FontWeight.w600,
          height: 1.08,
          letterSpacing: -0.2,
          color: JnanaColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 27,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: -0.1,
          color: JnanaColors.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 23,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: JnanaColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: JnanaFonts.display,
          fontFamilyFallback: JnanaFonts.displayFallback,
          fontSize: 19.5,
          fontWeight: FontWeight.w600,
          height: 1.22,
          color: JnanaColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: JnanaColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 15,
          height: 1.62,
          color: JnanaColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 13.5,
          height: 1.54,
          color: JnanaColors.textMuted,
        ),
        labelLarge: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
          color: JnanaColors.textPrimary,
        ),
        labelSmall: TextStyle(
          fontFamily: JnanaFonts.sans,
          fontFamilyFallback: JnanaFonts.sansFallback,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
          color: JnanaColors.textMuted,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: JnanaColors.surface,
        hintStyle: const TextStyle(color: JnanaColors.textMuted, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: JnanaColors.gold, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: JnanaColors.surfaceRaised,
        contentTextStyle: const TextStyle(color: JnanaColors.textPrimary, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: JnanaColors.goldLine),
        ),
      ),
    );
  }
}
