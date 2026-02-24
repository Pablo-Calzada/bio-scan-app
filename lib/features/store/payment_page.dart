import 'package:flutter/material.dart';

import '../../data/cart/cart_store.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final CartStore cart = CartStore.instance;

  bool _paying = false;

  Future<void> _pay() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El carrito está vacío'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _paying = true);

    // Simulación de proceso de pago
    await Future<void>.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _paying = false);

    cart.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Pago realizado (simulado). Gracias.'),
        backgroundColor: kGold,
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Pago',
        showBackButton: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: cart.isEmpty
            ? Center(
                child: Text(
                  'No hay nada que pagar.',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
                ),
              )
            : Column(
                children: [
                  _SummaryCard(
                    totalItems: cart.totalItems,
                    totalPrice: cart.totalPrice,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: cart.items.length,
                      itemBuilder: (ctx, i) {
                        final item = cart.items[i];
                        return Card(
                          color: kSurface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.white.withOpacity(0.06),
                              child: Icon(item.product.icon, color: kGold),
                            ),
                            title: Text(
                              item.product.name,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${item.quantity} × ${item.product.price.toStringAsFixed(2)} €',
                              style: TextStyle(color: Colors.white.withOpacity(0.7)),
                            ),
                            trailing: Text(
                              '${item.subtotal.toStringAsFixed(2)} €',
                              style: const TextStyle(color: kGold, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _paying ? null : _pay,
                      icon: _paying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : const Icon(Icons.lock),
                      label: const Text('PAGAR (SIMULADO)'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Esto es un pago simulado. Si quieres, lo conectamos con Stripe Test o tu sistema PHP.',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int totalItems;
  final double totalPrice;

  const _SummaryCard({
    required this.totalItems,
    required this.totalPrice,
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
            child: Icon(Icons.payment, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resumen de pago',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalItems artículos',
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),
          Text(
            '${totalPrice.toStringAsFixed(2)} €',
            style: const TextStyle(
              color: kGold,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}