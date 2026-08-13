import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Naranja Institucional ULima (Acción principal)
  static const Color primaryOrange = Color(0xFFEE7623);
  static const Color primaryOrangeHover = Color(0xFFD96516);
  
  // Naranja Claro Destacado ("Sobre este residuo")
  static const Color softOrangeBg = Color(0xFFFDF0E6);
  
  // Azul Marino Institucional (Encabezados y estructura)
  static const Color primaryNavy = Color(0xFF1F3B5B);
  
  // Superficies y Fondos Neutrales
  static const Color surfaceBg = Color(0xFFF7F8FA);
  static const Color cardBorder = Color(0xFFE2E6EC);
  static const Color textPrimary = Color(0xFF3F4A5A);
  static const Color textSecondary = Color(0xFF6B7688);

  // Estados de Riesgo e Incompatibilidad
  static const Color hazardRed = Color(0xFFC0392B);
  static const Color hazardRedLight = Color(0xFFFADBD8);

  // Estados de Advertencia y Contingencia (No Identificado)
  static const Color warningAmber = Color(0xFFD68910);
  static const Color warningAmberLight = Color(0xFFFCF3CF);

  // Estados de Seguridad y Compatibilidad
  static const Color successGreen = Color(0xFF1E8449);
  static const Color successGreenLight = Color(0xFFD4EFDF);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.surfaceBg,
      primaryColor: AppColors.primaryOrange,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        primary: AppColors.primaryOrange,
        secondary: AppColors.primaryNavy,
        surface: Colors.white,
        error: AppColors.hazardRed,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryNavy,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryNavy,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.textPrimary,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2),
        ),
      ),
    );
  }
}
