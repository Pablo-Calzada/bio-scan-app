import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens.dart';

// --- GESTIÓN DE ESTADO GLOBAL ---
// ValueNotifier permite notificar a la aplicación cuando el tema cambia (Claro/Oscuro).
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  // Punto de entrada principal de la aplicación de Flutter.
  runApp(const BioScanApp());
}

/// Widget raíz de la aplicación.
/// Define la configuración global, el tema visual y la pantalla de inicio.
class BioScanApp extends StatelessWidget {
  const BioScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // --- DEFINICIÓN DE PALETA DE COLORES CORPORATIVOS ---
    const kGold = Color(0xFFD4AF37);     
    const kDeepBlack = Color(0xFF000000); 
    const kCardColor = Color(0xFF1E1E1E); 

    // ValueListenableBuilder "escucha" cambios en themeNotifier para reconstruir la app
    // si el usuario decide cambiar el modo visual.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Nutricione BIO-SCAN',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.dark,         

          // --- CONFIGURACIÓN DEL TEMA VISUAL (Modo Oscuro) ---
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: kGold,
            scaffoldBackgroundColor: kDeepBlack,
            cardColor: kCardColor,              
            
            // Definición de esquema de colores para componentes modernos
            colorScheme: const ColorScheme.dark(
              primary: kGold,
              secondary: kGold,
              surface: kCardColor,
              onPrimary: Colors.black,         
              onSurface: Color(0xFFE0E0E0), 
            ),

            // Personalización global de la barra superior (AppBar)
            appBarTheme: const AppBarTheme(
              backgroundColor: kDeepBlack,
              elevation: 0,                      
              iconTheme: IconThemeData(color: kGold),
              titleTextStyle: TextStyle(
                color: kGold, 
                fontSize: 22, 
                fontWeight: FontWeight.bold
              ),
            ),

            // Estilo global para todos los botones elevados (ElevatedButton)
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: kGold,
                foregroundColor: Colors.black,  
                textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Configuración estética de los campos de texto e inputs
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF2C2C2C), // Fondo ligeramente más claro que el scaffold
              labelStyle: const TextStyle(color: kGold),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,      // Sin borde por defecto
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: kGold), // Borde dorado al hacer clic
              ),
            ),
          ),

          // Define la pantalla que se cargará al abrir la aplicación
          home: const LoginPage(), 
        );
      },
    );
  }
}