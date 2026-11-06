import 'product.dart';

/// Represents an item selected by the user in their shopping cart.
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Total price for this item line (unit price * quantity)
  int get subtotal => product.price * quantity;

  /// Total MRP for this item line (mrp * quantity)
  int get totalMrp => product.mrp * quantity;
}

