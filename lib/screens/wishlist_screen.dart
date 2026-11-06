import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';
import '../widgets/price_text.dart';
import '../widgets/empty_state.dart';
import 'product_details_screen.dart';

/// Wishlist tab allowing users to review saved items, move them to cart, or remove.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
      ),
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: AppStore.instance.wishlistIds,
        builder: (context, ids, _) {
          final items = ids.map((id) => AppStore.productMap[id]).whereType<Product>().toList();

          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your Wishlist is Empty',
              message: 'Save items that you like and want to buy later.',
              buttonText: 'Start Shopping',
              onAction: () => AppStore.instance.selectedTab.value = 0,
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final p = items[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(product: p),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.input),
                              child: Container(
                                width: 84,
                                height: 84,
                                color: AppColors.imageTile,
                                padding: const EdgeInsets.all(4),
                                child: ProductImage(imageUrl: p.thumbnail, fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.brand.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textSecondary,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  PriceText(price: p.price, mrp: p.mrp, discountPercent: p.discountPercent, fontSize: 15),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(130, 34),
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                    ),
                                    icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                                    label: const Text('Move to Cart'),
                                    onPressed: () {
                                      AppStore.instance.moveToCart(p);
                                      AppStore.showAppSnackBar(
                                        context,
                                        'Moved ${p.name} to cart',
                                        actionLabel: 'View Cart',
                                        onAction: () => AppStore.openCart(context),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
                              onPressed: () => AppStore.instance.toggleWishlist(p),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
