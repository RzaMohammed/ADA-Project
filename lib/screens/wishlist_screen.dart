import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/product.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/empty_state.dart';
import 'product_details_screen.dart';
import 'main_shell.dart';

/// Wishlist tab allowing users to review saved items, move them to cart, or remove.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
      ),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: AppStore.instance.wishlist,
        builder: (context, wishlist, _) {
          if (wishlist.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your Wishlist is Empty',
              message: 'Save items that you like and want to buy later.',
              buttonText: 'Start Shopping',
              onAction: () => MainShell.switchTab(context, 0),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: wishlist.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final p = wishlist[index];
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
                              child: SizedBox(
                                width: 80,
                                height: 80,
                                child: ProductImage(imageUrl: p.thumbnail),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormat.currency(p.price),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(120, 34),
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                    ),
                                    onPressed: () {
                                      AppStore.instance.moveToCart(p);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Moved ${p.name} to cart'),
                                          action: SnackBarAction(
                                            label: 'View Cart',
                                            onPressed: () => MainShell.switchTab(context, 3),
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text('Move to cart', style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
                              onPressed: () => AppStore.instance.removeFromWishlist(p.id),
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
