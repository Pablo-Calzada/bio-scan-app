import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';
import '../../shared/widgets/bioscan_drawer.dart';

class HomePage extends StatelessWidget {
  final dynamic userId;
  final String? userName;

  const HomePage({
    super.key,
    this.userId,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = (userName ?? '').trim().isEmpty ? 'Usuario' : userName!.trim();

    return Scaffold(
      appBar: const BioScanAppBar(title: 'BIO-SCAN'),
      drawer: BioScanDrawer(userId: userId, userName: userName),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(displayName: displayName, userId: userId),
            const SizedBox(height: 16),
            const _SectionTitle(title: 'Accesos rápidos'),
            const SizedBox(height: 10),
            _QuickGrid(
              onTapNutrition: () => Navigator.pushNamed(
                context,
                AppRoutes.nutritionForm,
                arguments: {'userId': userId, 'userName': userName},
              ),
              onTapPets: () => Navigator.pushNamed(
                context,
                AppRoutes.myPets,
                arguments: {'userId': userId, 'userName': userName},
              ),
              onTapVet: () => Navigator.pushNamed(context, AppRoutes.vetAnalysis),
              onTapStore: () => Navigator.pushNamed(context, AppRoutes.catalog),
            ),
            const SizedBox(height: 22),
            const _SectionTitle(title: 'Resumen'),
            const SizedBox(height: 10),
            const _SummaryCard(
              title: 'Estado',
              subtitle: 'Navegación conectada.',
              icon: Icons.verified,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String displayName;
  final dynamic userId;

  const _Header({
    required this.displayName,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: kGold,
            child: Icon(Icons.pets, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, $displayName',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userId == null ? 'ID: —' : 'ID: $userId',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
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
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

class _QuickGrid extends StatelessWidget {
  final VoidCallback onTapNutrition;
  final VoidCallback onTapPets;
  final VoidCallback onTapVet;
  final VoidCallback onTapStore;

  const _QuickGrid({
    required this.onTapNutrition,
    required this.onTapPets,
    required this.onTapVet,
    required this.onTapStore,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _QuickCard(
          title: 'Nutrición',
          subtitle: 'Formulario + BARF',
          icon: Icons.restaurant_menu,
          onTap: onTapNutrition,
        ),
        _QuickCard(
          title: 'Mis Mascotas',
          subtitle: 'Altas y fichas',
          icon: Icons.pets,
          onTap: onTapPets,
        ),
        _QuickCard(
          title: 'Análisis Vet',
          subtitle: 'Informe borrador',
          icon: Icons.biotech,
          onTap: onTapVet,
        ),
        _QuickCard(
          title: 'Productos',
          subtitle: 'Catálogo y carrito',
          icon: Icons.shopping_cart,
          onTap: onTapStore,
        ),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.25),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: kGold, size: 28),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: kGold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}