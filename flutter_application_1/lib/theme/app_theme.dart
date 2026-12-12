import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const coffee = Color(0xFF553A2B);
  static const coffeeDark = Color(0xFF30231C);
  static const cream = Color(0xFFFAF7F1);
  static const muted = Color(0xFF8A8178);
  static const accent = Color(0xFFC78952);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: coffee,
      primary: coffee,
      secondary: accent,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      fontFamily: 'Georgia',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: 'Arial', height: 1.5),
        bodyMedium: TextStyle(fontFamily: 'Arial', height: 1.5),
        bodySmall: TextStyle(fontFamily: 'Arial', height: 1.4),
        labelLarge: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: coffeeDark,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFECE5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: coffee, width: 1.5),
        ),
      ),
    );
  }
}
