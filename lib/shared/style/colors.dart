import 'package:flutter/material.dart';

/// 🎨 COLORES PRINCIPALES BIO-SCAN

// Dorado principal (marca)
const Color kGold = Color(0xFFD4AF37);

// Fondo principal oscuro
const Color kBackground = Color(0xFF121212);

// Negro elevado (cards / containers)
const Color kSurface = Color(0xFF1E1E1E);

// Gris para texto secundario
const Color kTextSecondary = Color(0xFFB0B0B0);

// Verde éxito
const Color kSuccess = Color(0xFF2ECC71);

// Rojo error
const Color kError = Color(0xFFE74C3C);

// Naranja advertencia
const Color kWarning = Color(0xFFF39C12);


/// 🎨 THEME (opcional, pero recomendable)
class BioScanTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    primaryColor: kGold,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      elevation: 0,
      iconTheme: IconThemeData(color: kGold),
      titleTextStyle: TextStyle(
        color: kGold,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: kGold,
      secondary: kGold,
      background: kBackground,
      surface: kSurface,
      error: kError,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: kGold),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: kGold),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: kGold, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kGold,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
  );
}