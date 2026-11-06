import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../data/products.dart';
import '../state/app_store.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_chip.dart';
import '../widgets/price_text.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'checkout_screen.dart';
import 'main_shell.dart';

/// Detailed view for a single product featuring gallery, delivery info,
/// wishlist toggling, similar recommendations, and direct Buy Now checkout.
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
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    // Record view in recent history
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

    return Scaffold(
      appBar: AppBar(
        title: Text(p.brand, style: const TextStyle(fontSize: 16)),
        actions: [
          ValueListenableBuilder<List<Product>>(
            valueListenable: AppStore.instance.wishlist,
            builder: (context, wishlist, _) {
              final isFav = AppStore.instance.isInWishlist(p.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.accent : Colors.white,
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
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  MainShell.switchTab(context, 3);
                },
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
              // Gallery
              SizedBox(
                height: 320,
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: images.length,
                      onPageChanged: (i) => setState(() => _currentImageIndex = i),
                      itemBuilder: (context, index) {
                        final img = images[index];
                        return Container(
                          color: Colors.white,
                          child: index == 0
                              ? Hero(
                                  tag: 'product-hero-${p.id}',
                                  child: ProductImage(imageUrl: img, fit: BoxFit.contain),
                                )
                              : ProductImage(imageUrl: img, fit: BoxFit.contain),
                        );
                      },
                    ),
                    if (images.length > 1)
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            images.length,
                            (i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: _currentImageIndex == i ? 14 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _currentImageIndex == i ? AppColors.primary : Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.brand.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RatingChip(rating: p.rating, reviewCount: p.reviewCount),
                    const SizedBox(height: 12),
                    PriceText(
                      price: p.price,
                      mrp: p.mrp,
                      discountPercent: p.discountPercent,
                      fontSize: 20,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          p.price >= AppFormat.freeDeliveryThreshold
                              ? Icons.local_shipping_outlined
                              : Icons.info_outline,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppFormat.deliveryText(p.price),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Description and Highlights
              Container(
                color: Colors.white,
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
                    _buildHighlightRow('Category', p.category),
                    _buildHighlightRow('Brand', p.brand),
                    _buildHighlightRow('Customer Rating', '${p.rating} / 5.0'),
                  ],
                ),
              ),

              if (similar.isNotEmpty) ...[
                const SizedBox(height: 12),
                const SectionHeader(title: 'Similar Products'),
                SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: similar.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ProductCard(product: similar[index], width: 140, compact: true),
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
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: ValueListenableBuilder<List<CartItem>>(
            valueListenable: AppStore.instance.cart,
            builder: (context, cart, _) {
              final inCart = AppStore.instance.isInCart(p.id);

              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (inCart) {
                          Navigator.popUntil(context, (r) => r.isFirst);
                          MainShell.switchTab(context, 3);
                        } else {
                          AppStore.instance.addToCart(p);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              content: Text('Added ${p.name} to cart'),
                              action: SnackBarAction(
                                label: 'View Cart',
                                onPressed: () {
                                  Navigator.popUntil(context, (r) => r.isFirst);
                                  MainShell.switchTab(context, 3);
                                },
                              ),
                            ),
                          );
                        }
                      },
                      child: Text(inCart ? 'Go to Cart' : 'Add to Cart'),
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

  Widget _buildHighlightRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
