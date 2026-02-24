import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../data/cart/cart_store.dart';
import '../../data/models/product.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartStore cart = CartStore.instance;

  void _inc(Product p) => setState(() => cart.increment(p));
  void _dec(Product p) => setState(() => cart.decrement(p));
  void _remove(Product p) => setState(() => cart.remove(p));
  void _clear() => setState(() => cart.clear());

  Future<void> _goToPayment() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El carrito está vacío'), backgroundColor: Colors.orange),
      );
      return;
    }

    await Navigator.pushNamed(context, AppRoutes.payment);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BioScanAppBar(
        title: 'Carrito',
        showBackButton: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: cart.isEmpty
            ? Center(
                child: Text(
                  'Tu carrito está vacío.',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
                ),
              )
            : _CartList(
                cart: cart,
                onInc: _inc,
                onDec: _dec,
                onRemove: _remove,
              ),
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : _BottomBar(
              totalItems: cart.totalItems,
              totalPrice: cart.totalPrice,
              onClear: _clear,
              onPay: _goToPayment,
            ),
    );
  }
}

class _CartList extends StatelessWidget {
  final CartStore cart;
  final void Function(Product) onInc;
  final void Function(Product) onDec;
  final void Function(Product) onRemove;

  const _CartList({
    required this.cart,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: cart.items.length,
      itemBuilder: (ctx, i) {
        final item = cart.items[i];
        final p = item.product;

        return Card(
          color: kSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white.withOpacity(0.06),
                  child: Icon(p.icon, color: kGold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.price.toStringAsFixed(2)} € / ud',
                        style: TextStyle(color: Colors.white.withOpacity(0.7)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Subtotal: ${item.subtotal.toStringAsFixed(2)} €',
                        style: const TextStyle(color: kGold, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => onDec(p),
                          icon: const Icon(Icons.remove_circle_outline),
                          color: Colors.white70,
                        ),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => onInc(p),
                          icon: const Icon(Icons.add_circle_outline),
                          color: Colors.white70,
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => onRemove(p),
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      label: const Text('Quitar', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int totalItems;
  final double totalPrice;
  final VoidCallback onClear;
  final VoidCallback onPay;

  const _BottomBar({
    required this.totalItems,
    required this.totalPrice,
    required this.onClear,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$totalItems artículos',
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total: ${totalPrice.toStringAsFixed(2)} €',
                    style: const TextStyle(
                      color: kGold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onClear,
              child: const Text('Vaciar', style: TextStyle(color: Colors.white54)),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onPay,
                icon: const Icon(Icons.payment),
                label: const Text('Pagar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}