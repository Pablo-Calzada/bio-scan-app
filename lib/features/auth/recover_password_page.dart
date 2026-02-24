import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../data/api/api_service.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class RecoverPasswordPage extends StatefulWidget {
  const RecoverPasswordPage({super.key});

  @override
  State<RecoverPasswordPage> createState() => _RecoverPasswordPageState();
}

class _RecoverPasswordPageState extends State<RecoverPasswordPage> {
  final TextEditingController _emailCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRecover() async {
    final email = _emailCtrl.text.trim();

    if (email.isEmpty) {
      _snack('Escribe tu email', kWarning);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _snack('Email no válido', kWarning);
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic> result;
    try {
      result = await ApiService().recoverPassword(email);
    } catch (_) {
      result = {'status': 'error', 'message': 'Error de red. Inténtalo de nuevo.'};
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['status'] == 'success') {
      _snack(
        (result['message'] ?? 'Si el email existe, recibirás instrucciones.') as String,
        kSuccess,
      );
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } else {
      _snack((result['message'] ?? 'Error') as String, kError);
    }
  }

  void _snack(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Recuperar contraseña',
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
                const Icon(Icons.lock_reset, size: 64, color: kGold),
                const SizedBox(height: 10),
                const Text(
                  'Recuperación',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Escribe tu email y te enviaremos instrucciones (si existe en el sistema).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.65)),
                ),
                const SizedBox(height: 22),

                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email, color: kGold),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRecover,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('ENVIAR'),
                  ),
                ),

                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
                  },
                  child: const Text(
                    'Volver a iniciar sesión',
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