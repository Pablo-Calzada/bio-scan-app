import 'package:flutter/material.dart';

import 'core/routes.dart';
import 'shared/style/colors.dart';

void main() {
  runApp(const BioScanApp());
}

class BioScanApp extends StatelessWidget {
  const BioScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // ✅ Rutas centralizadas
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRoutes.onGenerateRoute,

      // ✅ Tema
      theme: BioScanTheme.darkTheme,
    );
  }
}