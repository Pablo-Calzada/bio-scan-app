import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../style/colors.dart';

class BioScanDrawer extends StatelessWidget {
  final dynamic userId;
  final String? userName;

  const BioScanDrawer({
    super.key,
    this.userId,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            _Header(userName: userName, userId: userId),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(
                    context,
                    icon: Icons.dashboard,
                    title: 'Inicio',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.home,
                        (_) => false,
                        arguments: {
                          'userId': userId,
                          'userName': userName,
                        },
                      );
                    },
                  ),
                  const Divider(color: Colors.white12),

                  _drawerItem(
                    context,
                    icon: Icons.restaurant_menu,
                    title: 'Nutrición',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.nutritionForm,
                        arguments: {
                          'userId': userId,
                          'userName': userName,
                        },
                      );
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.pets,
                    title: 'Mis Mascotas',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.myPets,
                        arguments: {
                          'userId': userId,
                          'userName': userName,
                        },
                      );
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.biotech,
                    title: 'Análisis Vet',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.vetAnalysis);
                    },
                  ),

                  const Divider(color: Colors.white12),

                  _drawerItem(
                    context,
                    icon: Icons.store,
                    title: 'Catálogo',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.catalog);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.shopping_cart,
                    title: 'Carrito',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.cart);
                    },
                  ),

                  const Divider(color: Colors.white12),

                  _drawerItem(
                    context,
                    icon: Icons.settings,
                    title: 'Ajustes',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.settings);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.support_agent,
                    title: 'Soporte',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.support);
                    },
                  ),

                  const Divider(color: Colors.white12),

                  _drawerItem(
                    context,
                    icon: Icons.logout,
                    title: 'Cerrar sesión',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.login,
                        (_) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Bio-Scan • v1',
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: kGold),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      hoverColor: Colors.white10,
      splashColor: Colors.white12,
    );
  }
}

class _Header extends StatelessWidget {
  final dynamic userId;
  final String? userName;

  const _Header({this.userId, this.userName});

  @override
  Widget build(BuildContext context) {
    final name = (userName ?? '').trim().isEmpty ? 'Usuario' : userName!.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        border: const Border(
          bottom: BorderSide(color: Colors.white12),
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: kGold,
            child: Icon(Icons.pets, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BIO-SCAN',
                  style: TextStyle(
                    color: kGold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$name • ID: ${userId ?? "—"}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}