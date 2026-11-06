import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../data/products.dart';
import '../data/categories.dart';
import '../data/banners.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_item.dart';
import '../widgets/section_header.dart';
import '../widgets/product_card.dart';
import 'search_screen.dart';
import 'product_list_screen.dart';
import 'main_shell.dart';

/// Main landing screen featuring Flipkart/Amazon-style modular storefront layout.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Deals of the Day: sorted by highest discount percentage
    final deals = List<Product>.from(sampleProducts)
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));

    // 2. Best of Mobiles & Best of Laptops
    final bestMobiles = sampleProducts
        .where((p) => p.category == 'smartphones')
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    final bestLaptops = sampleProducts
        .where((p) => p.category == 'laptops')
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('ShopEasy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search products...',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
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
                onPressed: () => MainShell.switchTab(context, 3),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              const SizedBox(height: 12),

              // 1. Horizontal Category Strip
              SizedBox(
                height: 94,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: sampleCategories.length,
                  itemBuilder: (context, index) {
                    final cat = sampleCategories[index];
                    return CategoryItem(
                      category: cat,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductListScreen(categorySlug: cat.slug),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // 2. Banner Carousel
              const BannerCarousel(banners: sampleBanners),

              const SizedBox(height: 12),

              // 3. Deals of the Day
              SectionHeader(
                title: 'Deals of the Day',
                onSeeAll: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProductListScreen(initialSort: ProductSort.discount),
                    ),
                  );
                },
              ),
              SizedBox(
                height: 235,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: deals.take(8).length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ProductCard(product: deals[index], width: 140, compact: true),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 4. Best of Mobiles
              SectionHeader(
                title: 'Best of Mobiles',
                onSeeAll: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProductListScreen(categorySlug: 'smartphones'),
                    ),
                  );
                },
              ),
              SizedBox(
                height: 235,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: bestMobiles.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ProductCard(product: bestMobiles[index], width: 140, compact: true),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 5. Best of Laptops
              SectionHeader(
                title: 'Best of Laptops',
                onSeeAll: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProductListScreen(categorySlug: 'laptops'),
                    ),
                  );
                },
              ),
              SizedBox(
                height: 235,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: bestLaptops.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ProductCard(product: bestLaptops[index], width: 140, compact: true),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 6. Recommended for you (2-column responsive grid)
              ValueListenableBuilder<List<Product>>(
                valueListenable: AppStore.instance.recentlyViewed,
                builder: (context, _, _) {
                  return ValueListenableBuilder<List<Product>>(
                    valueListenable: AppStore.instance.wishlist,
                    builder: (context, _, _) {
                      final recommendations = AppStore.instance.getRecommendations();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(
                            title: 'Recommended for you',
                            subtitle: AppStore.instance.recommendationCaption,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.68,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemCount: recommendations.length,
                              itemBuilder: (context, index) {
                                return ProductCard(product: recommendations[index]);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              // 7. Recently Viewed (shown only when non-empty)
              ValueListenableBuilder<List<Product>>(
                valueListenable: AppStore.instance.recentlyViewed,
                builder: (context, viewed, _) {
                  if (viewed.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const SectionHeader(title: 'Recently Viewed'),
                      SizedBox(
                        height: 235,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          itemCount: viewed.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: ProductCard(product: viewed[index], width: 140, compact: true),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
