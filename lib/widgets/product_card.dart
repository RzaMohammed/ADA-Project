import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import 'product_image.dart';
import 'rating_chip.dart';
import 'price_text.dart';
import '../screens/product_details_screen.dart';

/// Standard e-commerce product card with 1:1 image area, wishlist toggle, and price hierarchy.
class ProductCard extends StatelessWidget {
  final Product product;
  final double? width;
  final bool compact;
  final String? heroTag;

  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.compact = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(product: product),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1:1 image area with heart icon
              AspectRatio(
                aspectRatio: compact ? 1.35 : 1.0,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        color: const Color(0xFFF9FAFB),
                        child: heroTag != null
                            ? Hero(
                                tag: heroTag!,
                                child: ProductImage(
                                  imageUrl: product.thumbnail,
                                  fit: BoxFit.contain,
                                ),
                              )
                            : ProductImage(
                                imageUrl: product.thumbnail,
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: ValueListenableBuilder<List<Product>>(
                        valueListenable: AppStore.instance.wishlist,
                        builder: (context, wishlist, _) {
                          final isFav = AppStore.instance.isInWishlist(product.id);
                          return Material(
                            color: Colors.white.withValues(alpha: 0.85),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => AppStore.instance.toggleWishlist(product),
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: isFav ? AppColors.error : AppColors.textSecondary,
                                  size: 18,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Product metadata
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    RatingChip(
                      rating: product.rating,
                      reviewCount: compact ? null : product.reviewCount,
                    ),
                    const SizedBox(height: 6),
                    PriceText(
                      price: product.price,
                      mrp: product.mrp,
                      discountPercent: product.discountPercent,
                      fontSize: compact ? 13.0 : 14.0,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
