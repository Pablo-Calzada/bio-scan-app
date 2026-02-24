import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../data/cart/cart_store.dart';
import '../../data/mock/catalog.dart';
import '../../data/models/product.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final CartStore cart = CartStore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openCart() {
    Navigator.pushNamed(context, AppRoutes.cart).then((_) => setState(() {}));
  }

  void _addToCart(Product product) {
    cart.add(product);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Añadido: ${product.name} (Carrito: ${cart.totalItems})'),
        backgroundColor: kGold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BioScanAppBar(
        title: 'Catálogo',
        showBackButton: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.black,
            child: TabBar(
              controller: _tabController,
              labelColor: kGold,
              unselectedLabelColor: Colors.white54,
              indicatorColor: kGold,
              tabs: const [
                Tab(text: 'Diario'),
                Tab(text: 'Vet'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _CatalogList(
                  title: 'Productos diarios',
                  subtitle: 'Alimentos y suplementos de uso habitual.',
                  items: Catalogs.catalogoDiario,
                  onAdd: _addToCart,
                ),
                _CatalogList(
                  title: 'Productos veterinarios',
                  subtitle: 'Algunos requieren receta o autorización.',
                  items: Catalogs.catalogoVet,
                  onAdd: _addToCart,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGold,
        foregroundColor: Colors.black,
        onPressed: _openCart,
        icon: const Icon(Icons.shopping_cart),
        label: Text('Carrito (${cart.totalItems})'),
      ),
    );
  }
}

class _CatalogList extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Product> items;
  final void Function(Product) onAdd;

  const _CatalogList({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(title: title, subtitle: subtitle),
        const SizedBox(height: 12),
        ...items.map((p) => _ProductCard(product: p, onAdd: () => onAdd(p))),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Text(
              'No hay productos disponibles.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
          ),
        const SizedBox(height: 90),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Header({
    required this.title,
    required this.subtitle,
  });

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
            child: Icon(Icons.store, color: Colors.black),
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
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;

  const _ProductCard({required this.product, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: kSurface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.white.withOpacity(0.06),
              child: Icon(product.icon, color: kGold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${product.price.toStringAsFixed(2)} €',
                        style: TextStyle(color: Colors.white.withOpacity(0.75)),
                      ),
                      const SizedBox(width: 10),
                      if (product.isPrescription)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.red.withOpacity(0.25)),
                          ),
                          child: const Text(
                            'Receta',
                            style: TextStyle(color: Colors.redAccent, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onAdd,
              child: const Text('Añadir'),
            )
          ],
        ),
      ),
    );
  }
}