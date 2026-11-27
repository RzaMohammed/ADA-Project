import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import 'product_image.dart';
import 'rating_chip.dart';
import 'price_text.dart';
import '../screens/product_details_screen.dart';

/// Reusable e-commerce product card with beige 1:1 image tile,
/// animated heart, brand eyebrow, rating, and price hierarchy.
class ProductCard extends StatelessWidget {
  final Product product;
  final double? width;
  final String? heroTag;
  final bool compact;

  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.heroTag,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.divider, width: 1.0),
        ),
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
              // 1:1 Warm beige image container
              AspectRatio(
                aspectRatio: 1.0,
                child: Container(
                  color: AppColors.imageTile,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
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
                        top: 8,
                        right: 8,
                        child: ValueListenableBuilder<Set<int>>(
                          valueListenable: AppStore.instance.wishlistIds,
                          builder: (context, wishlistIds, _) {
                            final isFav = wishlistIds.contains(product.id);
                            return Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              elevation: 1,
                              shadowColor: Colors.black26,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  AppStore.instance.toggleWishlistById(product.id);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(6.0),
                                  child: AnimatedScale(
                                    scale: isFav ? 1.15 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutBack,
                                    child: Icon(
                                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                      color: isFav ? AppColors.badgeRed : AppColors.textSecondary,
                                      size: 18,
                                    ),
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
              ),

              // Product metadata block
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.brand.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    RatingChip(
                      rating: product.rating,
                      reviewCount: product.reviewCount,
                    ),
                    const SizedBox(height: 4),
                    PriceText(
                      price: product.price,
                      mrp: product.mrp,
                      discountPercent: product.discountPercent,
                      fontSize: 13.0,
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
