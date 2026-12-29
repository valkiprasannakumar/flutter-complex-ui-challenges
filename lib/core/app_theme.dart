import 'package:material_ui/material_ui.dart';

/// Shared dark editorial design tokens used across all 8 UI challenges.
abstract final class AppTheme {
  static const Color bg = Color(0xFF090B10);
  static const Color surface = Color(0xFF121621);
  static const Color surfaceAlt = Color(0xFF1A2030);
  static const Color border = Color(0xFF252D40);
  static const Color textPrimary = Color(0xFFF3F6FC);
  static const Color textSecondary = Color(0xFF9AA5BA);

  static const Color cyan = Color(0xFF22D3EE);
  static const Color indigo = Color(0xFF818CF8);
  static const Color coral = Color(0xFFFB7185);
  static const Color emerald = Color(0xFF34D399);
  static const Color amber = Color(0xFFFBBF24);
  static const Color violet = Color(0xFFC084FC);
  static const Color sky = Color(0xFF38BDF8);
  static const Color lime = Color(0xFFA3E635);

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: indigo,
      brightness: Brightness.dark,
      surface: surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: cyan,
        thumbColor: cyan,
        inactiveTrackColor: border,
      ),
    );
  }
}
