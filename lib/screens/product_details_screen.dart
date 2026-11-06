import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../data/products.dart';
import '../state/app_store.dart';
import '../utils/format.dart';
import '../widgets/product_gallery.dart';
import '../widgets/rating_chip.dart';
import '../widgets/price_text.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'checkout_screen.dart';

/// Detailed view for a single product with gallery, delivery info,
/// wishlist toggling, similar recommendations, and sticky action bar.
class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStore.instance.addRecentlyViewed(widget.product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final images = p.images.isNotEmpty ? p.images : [p.thumbnail];
    final similar = sampleProducts
        .where((item) => item.category == p.category && item.id != p.id)
        .toList();
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final similarHeight = 155.0 + (135.0 * textScale);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.brand, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          ValueListenableBuilder<Set<int>>(
            valueListenable: AppStore.instance.wishlistIds,
            builder: (context, ids, _) {
              final isFav = ids.contains(p.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.accent : AppColors.ink,
                ),
                onPressed: () => AppStore.instance.toggleWishlist(p),
              );
            },
          ),
          ValueListenableBuilder<List<CartItem>>(
            valueListenable: AppStore.instance.cart,
            builder: (context, cart, _) {
              final count = AppStore.instance.cartCount;
              return IconButton(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  backgroundColor: AppColors.accent,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                onPressed: () => AppStore.openCart(context),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              ProductGallery(images: images, productId: p.id),
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.brand.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RatingChip(rating: p.rating, reviewCount: p.reviewCount),
                    const SizedBox(height: 12),
                    PriceText(
                      price: p.price,
                      mrp: p.mrp,
                      discountPercent: p.discountPercent,
                      fontSize: 22,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.imageTile,
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined, size: 18, color: AppColors.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppFormat.deliveryEstimate(daysAhead: 3),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(
                      p.description,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    const Text('Product Highlights', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 8),
                    _buildRow('Category', p.category),
                    _buildRow('Brand', p.brand),
                    _buildRow('Customer Rating', '${p.rating} / 5.0'),
                  ],
                ),
              ),
              if (similar.isNotEmpty) ...[
                const SizedBox(height: 12),
                const SectionHeader(title: 'Similar Products'),
                SizedBox(
                  height: similarHeight,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: similar.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ProductCard(product: similar[index], width: 148, compact: true),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: ValueListenableBuilder<List<CartItem>>(
            valueListenable: AppStore.instance.cart,
            builder: (context, cart, _) {
              final inCart = AppStore.instance.isInCart(p.id);
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(inCart ? Icons.check_circle_outline : Icons.shopping_bag_outlined, size: 18),
                      label: Text(inCart ? 'Go to Cart' : 'Add to Cart'),
                      onPressed: () {
                        if (inCart) {
                          AppStore.openCart(context);
                        } else {
                          AppStore.instance.addToCart(p);
                          AppStore.showAppSnackBar(
                            context,
                            'Added ${p.name} to cart',
                            actionLabel: 'View Cart',
                            onAction: () => AppStore.openCart(context),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(singleProduct: p),
                          ),
                        );
                      },
                      child: const Text('Buy Now'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink))),
        ],
      ),
    );
  }
}
