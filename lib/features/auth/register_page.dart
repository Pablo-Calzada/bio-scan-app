import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../data/api/api_service.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _dniCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _apellido1Ctrl = TextEditingController();
  final TextEditingController _apellido2Ctrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _pass2Ctrl = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _dniCtrl.dispose();
    _nameCtrl.dispose();
    _apellido1Ctrl.dispose();
    _apellido2Ctrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  void _snack(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: color),
    );
  }

  Future<void> _handleRegister() async {
    final dni = _dniCtrl.text.trim();
    final nombre = _nameCtrl.text.trim();
    final apellido1 = _apellido1Ctrl.text.trim();
    final apellido2 = _apellido2Ctrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final pass2 = _pass2Ctrl.text;

    if (dni.isEmpty ||
        nombre.isEmpty ||
        apellido1.isEmpty ||
        apellido2.isEmpty ||
        email.isEmpty ||
        pass.isEmpty ||
        pass2.isEmpty) {
      _snack('Rellena todos los campos', kWarning);
      return;
    }

    if (dni.length < 5) {
      _snack('DNI/NIF no válido', kWarning);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _snack('Email no válido', kWarning);
      return;
    }

    if (pass.length < 6) {
      _snack('La contraseña debe tener al menos 6 caracteres', kWarning);
      return;
    }

    if (pass != pass2) {
      _snack('Las contraseñas no coinciden', kWarning);
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic> result;
    try {
      result = await ApiService().register(
        dni: dni,
        nombre: nombre,
        apellido1: apellido1,
        apellido2: apellido2,
        email: email,
        password: pass,
      );
    } catch (_) {
      result = {'status': 'error', 'message': 'Error de red. Inténtalo de nuevo.'};
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['status'] == 'success') {
      _snack('Cuenta creada. Inicia sesión.', kSuccess);
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } else {
      _snack((result['message'] ?? 'Error') as String, kError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Registro',
        showBackButton: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                const Icon(Icons.pets, size: 64, color: kGold),
                const SizedBox(height: 10),
                const Text(
                  'Crear cuenta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),

                TextField(
                  controller: _dniCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'DNI / NIF',
                    prefixIcon: Icon(Icons.badge, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: Icon(Icons.person, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _apellido1Ctrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Apellido 1',
                    prefixIcon: Icon(Icons.person_outline, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _apellido2Ctrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Apellido 2',
                    prefixIcon: Icon(Icons.person_outline, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock, color: kGold),
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _pass2Ctrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Repite contraseña',
                    prefixIcon: Icon(Icons.lock_outline, color: kGold),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('CREAR CUENTA'),
                  ),
                ),

                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
                  },
                  child: const Text(
                    '¿Ya tienes cuenta? Inicia sesión',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}