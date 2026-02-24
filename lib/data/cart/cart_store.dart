import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class CartStore {
  CartStore._();
  static final CartStore instance = CartStore._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get totalItems => _items.fold(0, (sum, i) => sum + i.quantity);

  double get totalPrice => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  void add(Product product, {int qty = 1}) {
    if (qty <= 0) return;

    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity += qty;
    } else {
      _items.add(CartItem(product: product, quantity: qty));
    }
  }

  void remove(Product product) {
    _items.removeWhere((i) => i.product.id == product.id);
  }

  void increment(Product product) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) _items[index].quantity += 1;
  }

  void decrement(Product product) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity -= 1;
      if (_items[index].quantity <= 0) {
        _items.removeAt(index);
      }
    }
  }

  void clear() {
    _items.clear();
  }
}