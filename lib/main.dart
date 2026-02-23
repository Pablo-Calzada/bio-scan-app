import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

// --- GESTIÓN DE ESTADO GLOBAL ---
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
final ValueNotifier<Map<String, dynamic>?> activePetNotifier = ValueNotifier(null);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Cargamos las preferencias guardadas
  final prefs = await SharedPreferences.getInstance();
  int? savedUserId = prefs.getInt("userId");
  String? savedUserName = prefs.getString("userName");
  String? lastActiveStr = prefs.getString("lastActive");

  // 2. Comprobamos si la sesión expiró mientras la pestaña estaba cerrada 
  if (lastActiveStr != null && savedUserId != null) {
    final lastActive = DateTime.parse(lastActiveStr);
    if (DateTime.now().difference(lastActive).inMinutes > 5) {
      await prefs.clear(); // Limpiamos la sesión caducada
      savedUserId = null;
      savedUserName = null;
    }
  }

  runApp(BioScanApp(initialUserId: savedUserId, initialUserName: savedUserName));
}

class BioScanApp extends StatefulWidget {
  final int? initialUserId;
  final String? initialUserName;
  
  const BioScanApp({super.key, this.initialUserId, this.initialUserName});

  @override
  State<BioScanApp> createState() => _BioScanAppState();
}

class _BioScanAppState extends State<BioScanApp> {
  Timer? _inactivityTimer;
  DateTime? _lastTimestampUpdate;
  final int _timeoutMinutes = 5; // Tiempo máximo de inactividad
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    if (widget.initialUserId != null) {
      _startInactivityTimer();
    }
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(Duration(minutes: _timeoutMinutes), _logoutDueToInactivity);
  }

  void _resetInactivityTimer() {
    if (widget.initialUserId != null || _inactivityTimer?.isActive == true) {
      _startInactivityTimer();
      
      // Guardamos la última interacción, pero solo cada 30 seg. para no saturar la memoria
      final now = DateTime.now();
      if (_lastTimestampUpdate == null || now.difference(_lastTimestampUpdate!).inSeconds > 30) {
        _lastTimestampUpdate = now;
        SharedPreferences.getInstance().then((prefs) => prefs.setString("lastActive", now.toIso8601String()));
      }
    }
  }

  Future<void> _logoutDueToInactivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    activePetNotifier.value = null;
    
    // Usamos el navigatorKey para forzar el salto al Login desde cualquier pantalla
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()), 
      (route) => false
    );
    
    ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
      const SnackBar(content: Text("Sesión cerrada por inactividad", style: TextStyle(color: Colors.white)), backgroundColor: Colors.orange)
    );
  }

  @override
  Widget build(BuildContext context) {
    const kGold = Color(0xFFD4AF37);     
    const kDeepBlack = Color(0xFF000000); 
    const kCardColor = Color(0xFF1E1E1E); 

    return Listener(
      // Detecta cualquier clic, toque, movimiento de ratón o tecla
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetInactivityTimer(),
      onPointerMove: (_) => _resetInactivityTimer(),
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, currentMode, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Nutricione BIO-SCAN',
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,         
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
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  foregroundColor: Colors.black,  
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
            // Si hay usuario guardado, vamos directos a HomePage, si no, al Login
            home: widget.initialUserId != null 
                ? HomePage(userId: widget.initialUserId!, userName: widget.initialUserName!)
                : const LoginPage(),
          );
        },
      ),
    );
  }
}