import 'package:material_ui/material_ui.dart';

class JnanaColors {
  static const obsidian = Color(0xFF090C11);
  static const surface = Color(0xFF11161F);
  static const surfaceRaised = Color(0xFF18202D);
  static const surfaceGlass = Color(0xD811161F);
  static const border = Color(0xFF263143);
  static const gold = Color(0xFFE3B45A);
  static const goldSoft = Color(0x28E3B45A);
  static const goldLine = Color(0x66E3B45A);
  static const teal = Color(0xFF4CC0BC);
  static const tealSoft = Color(0x244CC0BC);
  static const saffron = Color(0xFFEF8248);
  static const saffronSoft = Color(0x24EF8248);
  static const sage = Color(0xFF5BC28D);
  static const sageSoft = Color(0x245BC28D);
  static const textPrimary = Color(0xFFF3EEE3);
  static const textMuted = Color(0xFF9EA6B3);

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
          fontFamily: 'serif',
          fontSize: 32,
          fontWeight: FontWeight.w600,
          height: 1.12,
          letterSpacing: -0.3,
          color: JnanaColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 25,
          fontWeight: FontWeight.w600,
          height: 1.18,
          color: JnanaColors.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'serif',
          fontSize: 21,
          fontWeight: FontWeight.w600,
          height: 1.24,
          color: JnanaColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 1.25,
          color: JnanaColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: JnanaColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.58,
          color: JnanaColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          height: 1.52,
          color: JnanaColors.textMuted,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: JnanaColors.textPrimary,
        ),
        labelSmall: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
          color: JnanaColors.textMuted,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: JnanaColors.surface,
        hintStyle: const TextStyle(color: JnanaColors.textMuted, fontSize: 14),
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
