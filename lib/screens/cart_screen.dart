import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/cart_item.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/empty_state.dart';
import 'checkout_screen.dart';

/// Shopping cart screen showing active items, quantity adjustments,
/// comprehensive pricing breakdown, and checkout entry point.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
      ),
      body: ValueListenableBuilder<List<CartItem>>(
        valueListenable: AppStore.instance.cart,
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add items that you want to purchase to your cart.',
              buttonText: 'Continue Shopping',
              onAction: () => AppStore.instance.selectedTab.value = 0,
            );
          }

          final totalMrp = AppStore.instance.cartTotalMrp;
          final discount = AppStore.instance.cartDiscount;
          final deliveryFee = AppStore.instance.cartDeliveryFee;
          final totalAmount = AppStore.instance.cartTotalAmount;
          final itemCount = AppStore.instance.cartCount;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        ...cart.map((item) {
                          final p = item.product;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(AppRadius.input),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      color: AppColors.imageTile,
                                      padding: const EdgeInsets.all(4),
                                      child: ProductImage(imageUrl: p.thumbnail, fit: BoxFit.contain),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppFormat.currency(p.price),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.ink),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            QuantityStepper(
                                              quantity: item.quantity,
                                              onChanged: (newQty) => AppStore.instance.updateQuantity(p.id, newQty),
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              visualDensity: VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
                                              onPressed: () => AppStore.instance.removeFromCart(p.id),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PRICE DETAILS',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5),
                                ),
                                const Divider(height: 20),
                                _priceRow('Price ($itemCount items)', AppFormat.currency(totalMrp)),
                                const SizedBox(height: 8),
                                _priceRow('Discount', '- ${AppFormat.currency(discount)}', valueColor: AppColors.success),
                                const SizedBox(height: 8),
                                _priceRow(
                                  'Delivery Charges',
                                  deliveryFee == 0 ? 'FREE' : AppFormat.currency(deliveryFee),
                                  valueColor: deliveryFee == 0 ? AppColors.success : AppColors.ink,
                                ),
                                const Divider(height: 20),
                                _priceRow('Total Amount', AppFormat.currency(totalAmount), isBold: true),
                                if (discount > 0) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    'You will save ${AppFormat.currency(discount)} on this order',
                                    style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 12),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(top: BorderSide(color: AppColors.divider)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Amount', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    AppFormat.currency(totalAmount),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                              );
                            },
                            child: const Text('Place Order'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppColors.ink : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? AppColors.ink,
          ),
        ),
      ],
    );
  }
}
