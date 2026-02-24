import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final String supportEmail = 'soporte@bioscan.app';
  final String supportPhone = '+34 600 000 000'; // placeholder (cámbialo si tienes uno)

  void _copyToClipboard(String text, {String? okMessage}) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(okMessage ?? 'Copiado al portapapeles'),
        backgroundColor: kGold,
      ),
    );
  }

  void _copyEmail() {
    _copyToClipboard(
      supportEmail,
      okMessage: 'Email copiado: $supportEmail',
    );
  }

  void _copyIssueTemplate() {
    final template = '''
BIO-SCAN — Reporte de problema

• Qué ha pasado:
(Describe el problema)

• Pasos para reproducir:
1)
2)
3)

• Resultado esperado:
(Qué esperabas)

• Resultado actual:
(Qué ha ocurrido)

• Dispositivo:
(Android/iOS)

• Versión app:
(Bio-Scan v1)

• Capturas:
(Si puedes, adjunta)
''';
    _copyToClipboard(template, okMessage: 'Plantilla copiada. Pégala en tu mensaje.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Soporte',
        showBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(email: supportEmail),
          const SizedBox(height: 12),

          _Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email, color: kGold),
                  title: const Text('Email de soporte', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    supportEmail,
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                  trailing: const Icon(Icons.copy, color: Colors.white54),
                  onTap: _copyEmail,
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(Icons.phone, color: kGold),
                  title: const Text('Teléfono (opcional)', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    supportPhone,
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                  trailing: const Icon(Icons.copy, color: Colors.white54),
                  onTap: () => _copyToClipboard(
                    supportPhone,
                    okMessage: 'Teléfono copiado: $supportPhone',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const _SectionTitle(title: 'Preguntas frecuentes'),
          const SizedBox(height: 10),

          _Card(
            child: Column(
              children: const [
                _FaqTile(
                  q: 'No puedo iniciar sesión',
                  a: 'Verifica email/contraseña y que el servidor esté accesible. '
                      'Si estás en red local con XAMPP, comprueba IP y que Apache esté encendido.',
                ),
                Divider(color: Colors.white12),
                _FaqTile(
                  q: 'La app va lenta o no carga datos',
                  a: 'Suele ser por red o por servidor local (XAMPP). '
                      'Prueba en la misma WiFi, revisa firewall, y prueba la URL del backend en el navegador.',
                ),
                Divider(color: Colors.white12),
                _FaqTile(
                  q: '¿Qué es el constructor BARF?',
                  a: 'Es una herramienta para montar una dieta por ingredientes y ver estimaciones '
                      'de macros/minerales en tiempo real.',
                ),
                Divider(color: Colors.white12),
                _FaqTile(
                  q: '¿Los pagos son reales?',
                  a: 'De momento el pago está simulado. Se puede conectar a Stripe en modo test o a un backend real.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const _SectionTitle(title: 'Reportar un problema'),
          const SizedBox(height: 10),

          _Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bug_report, color: kGold),
                  title: const Text('Copiar plantilla de reporte', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Cópiala y pégala en tu email o WhatsApp.',
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                  trailing: const Icon(Icons.copy, color: Colors.white54),
                  onTap: _copyIssueTemplate,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          Text(
            'Tip: si puedes, adjunta una captura de pantalla del error.',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String email;

  const _Header({required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: kGold,
            child: Icon(Icons.support_agent, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Soporte Bio-Scan',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Contacta en: $email',
                  style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: child,
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String q;
  final String a;

  const _FaqTile({required this.q, required this.a});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      collapsedIconColor: Colors.white54,
      iconColor: kGold,
      title: Text(
        q,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      children: [
        Text(
          a,
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }
}