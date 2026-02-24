import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _emailUpdates = false;

  void _logout() {
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  void _notReady(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aún no conectado: $feature'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Ajustes',
        showBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            icon: Icons.tune,
            title: 'Preferencias',
            subtitle: 'Configura la app a tu gusto.',
          ),
          const SizedBox(height: 12),

          _Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _notifications,
                  activeColor: kGold,
                  title: const Text('Notificaciones', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Avisos y recordatorios dentro de la app.',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onChanged: (v) => setState(() => _notifications = v),
                ),
                const Divider(color: Colors.white12),
                SwitchListTile(
                  value: _emailUpdates,
                  activeColor: kGold,
                  title: const Text('Emails', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Novedades y mensajes por correo.',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onChanged: (v) => setState(() => _emailUpdates = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionHeader(
            icon: Icons.security,
            title: 'Cuenta y seguridad',
            subtitle: 'Acciones relacionadas con tu cuenta.',
          ),
          const SizedBox(height: 12),

          _Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock, color: kGold),
                  title: const Text('Cambiar contraseña', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Requiere backend (PHP) o flujo de recuperación.',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onTap: () => _notReady('Cambiar contraseña'),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(Icons.privacy_tip, color: kGold),
                  title: const Text('Privacidad', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Términos y política de privacidad.',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onTap: () => _notReady('Privacidad'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionHeader(
            icon: Icons.info,
            title: 'Información',
            subtitle: 'Datos de la app.',
          ),
          const SizedBox(height: 12),

          _Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified, color: kGold),
                  title: const Text('Versión', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Bio-Scan v1',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(Icons.support_agent, color: kGold),
                  title: const Text('Soporte', style: TextStyle(color: Colors.white)),
                  subtitle: Text(
                    'Contacta con soporte si tienes dudas.',
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onTap: () => _notReady('Soporte'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text(
                'CERRAR SESIÓN',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Nota: cuando conectemos backend, guardaremos estas preferencias.',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: kGold,
          child: Icon(icon, color: Colors.black),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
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