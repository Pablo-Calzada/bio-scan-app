import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens.dart'; 

// Variable global para el tema
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const BioScanApp());
}

class BioScanApp extends StatelessWidget {
  const BioScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // COLORES CORPORATIVOS (Negro y Dorado)
    const kGold = Color(0xFFD4AF37); 
    const kDeepBlack = Color(0xFF000000); 
    const kCardColor = Color(0xFF1E1E1E); 

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Nutricione BIO-SCAN',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.dark, // Siempre oscuro

          // CONFIGURACIÓN DEL TEMA
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: kGold,
            scaffoldBackgroundColor: kDeepBlack,
            cardColor: kCardColor,
            
            colorScheme: const ColorScheme.dark(
              primary: kGold,
              secondary: kGold,
              surface: kCardColor,
              onPrimary: Colors.black,
              onSurface: Color(0xFFE0E0E0),
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: kDeepBlack,
              elevation: 0,
              iconTheme: IconThemeData(color: kGold),
              titleTextStyle: TextStyle(color: kGold, fontSize: 22, fontWeight: FontWeight.bold),
            ),

            // --- AQUÍ ESTABA EL ERROR, YA CORREGIDO ---
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: kGold,
                foregroundColor: Colors.black,
                // fontWeight va DENTRO de textStyle
                textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF2C2C2C),
              labelStyle: const TextStyle(color: kGold),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGold)),
            ),
          ),
          
          home: const HomePage(),
        );
      },
    );
  }
}