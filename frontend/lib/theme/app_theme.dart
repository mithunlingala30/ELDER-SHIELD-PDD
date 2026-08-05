import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Backgrounds - Ultra Dark Premium
  static const bg1 = Color(0xFF030712); // Deepest Navy
  static const bg2 = Color(0xFF0F172A); // Slate 900
  static const bg3 = Color(0xFF1E293B); // Slate 800
  static const bgGlass = Color(0x22FFFFFF); // Translucent for glass effects
  static const bgOverlay = Color(0x99030712);

  // Accents - Hyper Vibrant
  static const primary = Color(0xFF6366F1); // Indigo 500
  static const secondary = Color(0xFF06B6D4); // Cyan 500
  static const accent = Color(0xFFD946EF); // Fuchsia 500
  static const tertiary = Color(0xFFF59E0B); // Amber 500

  // Semantic
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  // Text
  static const textWhite = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const meshGradient = [
    Color(0xFF1E1B4B), // Deep Indigo
    Color(0xFF0F172A), // Slate 900
    Color(0xFF172554), // Deep Blue
  ];

  // Glows
  static const primaryGlow = Color(0x446366F1);
  static const accentGlow = Color(0x44D946EF);
  static const successGlow = Color(0x4410B981);

  // Legacy Aliases (pointing to new palette)
  static const cyan = secondary;
  static const cyanDim = Color(0x3306B6D4);
  static const purple = primary;
  static const red = error;
  static const redDark = Color(0x22EF4444);
  static const green = success;
  static const greenDark = Color(0x2210B981);
  static const amber = warning;
  static const amberDark = Color(0x22F59E0B);
  static const bg4 = bg2;
  static const bg5 = bg3;
  static const border = Color(0x3394A3B8);
}

class AppTextStyles {
  static TextStyle heading(double size, {Color color = AppColors.textWhite, FontWeight weight = FontWeight.w700}) {
    return GoogleFonts.outfit(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: -0.5,
    );
  }

  static TextStyle body(double size, {Color color = AppColors.textWhite, FontWeight weight = FontWeight.w400}) {
    return GoogleFonts.inter(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: 0,
    );
  }

  static TextStyle mono(double size, {Color color = AppColors.textSecondary, FontWeight weight = FontWeight.w500}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: -0.2,
    );
  }

  // Legacy support for orbitron (now redirected to outfit for better legibility)
  static TextStyle orbitron(double size, {Color color = AppColors.textWhite, FontWeight weight = FontWeight.w600}) {
    return heading(size, color: color, weight: weight);
  }
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg1,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.bg2,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textWhite),
        titleTextStyle: AppTextStyles.heading(20),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bg2,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x3394A3B8), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: AppTextStyles.body(14, color: AppColors.textSecondary),
        hintStyle: AppTextStyles.body(14, color: AppColors.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          elevation: 8,
          shadowColor: AppColors.primaryGlow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: AppTextStyles.heading(16, weight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bg2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x11FFFFFF), width: 1),
        ),
      ),
    );
  }
}
