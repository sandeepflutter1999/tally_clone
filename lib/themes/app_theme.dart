import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isRetroTheme = false; // Default to modern theme for a striking first impression!

  bool get isRetroTheme => _isRetroTheme;

  void toggleTheme() {
    _isRetroTheme = !_isRetroTheme;
    notifyListeners();
  }

  // --- Theme Color Tokens ---
  
  // Primary background
  Color get bgPrimary => _isRetroTheme ? const Color(0xFF030A07) : const Color(0xFF070810);
  
  // Secondary background
  Color get bgSecondary => _isRetroTheme ? const Color(0xFF091A13) : const Color(0xFF0F1123);
  
  // Surface panels (for cards)
  Color get bgSurface => _isRetroTheme ? const Color(0xFF04140E) : const Color(0xFF141933);
  
  // Border colors
  Color get borderPrimary => _isRetroTheme ? const Color(0xFF00FF66).withOpacity(0.5) : const Color(0xFF282E5A);
  
  // Primary text
  Color get textPrimary => _isRetroTheme ? const Color(0xFF33FF33) : const Color(0xFFFFFFFF);
  
  // Secondary text
  Color get textSecondary => _isRetroTheme ? const Color(0xFF00B344) : const Color(0xFF8A93BA);
  
  // Accent colors
  Color get accentColor => _isRetroTheme ? const Color(0xFF33FF33) : const Color(0xFF00F2FE);
  
  // Danger/Warning colors
  Color get warningColor => _isRetroTheme ? const Color(0xFFFF3333) : const Color(0xFFFF2A85);
  
  // Success colors
  Color get successColor => _isRetroTheme ? const Color(0xFF33FF33) : const Color(0xFF00E676);
  
  // Highlight backgrounds for focus / selected states
  Color get highlightBg => _isRetroTheme ? const Color(0xFF005511) : const Color(0xFF2E3B85);
  Color get highlightText => _isRetroTheme ? const Color(0xFFFFFFFF) : const Color(0xFFFFFFFF);
  
  // Retro Tally Menu specific colors
  Color get menuHeaderBg => const Color(0xFF003311);
  Color get menuBorder => const Color(0xFF00FF66);
  Color get hotkeyColor => _isRetroTheme ? const Color(0xFFFF3333) : const Color(0xFFF27121);

  ThemeData getThemeData() {
    if (_isRetroTheme) {
      // Cyberpunk/Terminal Green Mono Styling
      return ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF030A07),
        primaryColor: const Color(0xFF091A13),
        fontFamily: 'Courier',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF33FF33), fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.8),
          bodyMedium: TextStyle(color: Color(0xFF33FF33), fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.8),
          titleLarge: TextStyle(color: Color(0xFF33FF33), fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
          titleMedium: TextStyle(color: Color(0xFF33FF33), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF030A07),
          shadowColor: Colors.transparent,
        ),
      );
    } else {
      // Premium Galactic Space / Glassmorphic Dark Theme
      return ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070810),
        primaryColor: const Color(0xFF0F1123),
        fontFamily: 'system-ui',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFFFFFFFF), fontSize: 14, letterSpacing: 0.2),
          bodyMedium: TextStyle(color: Color(0xFF8A93BA), fontSize: 13, letterSpacing: 0.1),
          titleLarge: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 0.4),
          titleMedium: TextStyle(color: Color(0xFF00F2FE), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF0F1123).withOpacity(0.6),
          shadowColor: Colors.black.withOpacity(0.5),
        ),
      );
    }
  }
}
