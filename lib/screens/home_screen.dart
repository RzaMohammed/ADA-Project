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
import '../widgets/pincode_dialog.dart';
import '../widgets/countdown_timer_widget.dart';
import '../widgets/promo_strip.dart';
import 'search_screen.dart';
import 'product_list_screen.dart';

/// Store-like engaging home storefront with pinned search, hero carousel,
/// live countdown, personalized recommendations, and top categories.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardHeight = 155.0 + (170.0 * textScale);

    final deals = List<Product>.from(sampleProducts)
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));

    final bestMobiles = sampleProducts
        .where((p) => p.category == 'smartphones')
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    final bestLaptops = sampleProducts
        .where((p) => p.category == 'laptops')
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: CustomScrollView(
              slivers: [
                // Top Header Row (Deliver to pincode, notifications, cart)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => PincodeDialog.show(context),
                            borderRadius: BorderRadius.circular(4),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 18, color: AppColors.accent),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: ValueListenableBuilder<String?>(
                                    valueListenable: AppStore.instance.savedPincode,
                                    builder: (context, pincode, _) {
                                      final label = pincode != null ? 'Deliver to $pincode' : 'Deliver to Add pincode';
                                      return Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.ink),
                                      );
                                    },
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.ink),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.ink),
                          onPressed: () => AppStore.showAppSnackBar(context, 'No new notifications'),
                        ),
                        ValueListenableBuilder<List<CartItem>>(
                          valueListenable: AppStore.instance.cart,
                          builder: (context, cart, _) {
                            final count = AppStore.instance.cartCount;
                            return IconButton(
                              icon: Badge(
                                isLabelVisible: count > 0,
                                label: Text('$count'),
                                backgroundColor: AppColors.badgeRed,
                                child: const Icon(Icons.shopping_cart_outlined, color: AppColors.ink),
                              ),
                              onPressed: () => AppStore.openCart(context),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Pinned Search Pill
                SliverAppBar(
                  pinned: true,
                  floating: false,
                  backgroundColor: AppColors.background,
                  surfaceTintColor: Colors.transparent,
                  toolbarHeight: 56,
                  titleSpacing: 0,
                  automaticallyImplyLeading: false,
                  title: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SearchScreen()),
                      );
                    },
                    child: Container(
                      height: 44,
                      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: AppShadows.soft,
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search_rounded, size: 20, color: AppColors.accent),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Search for products, brands and more...',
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

                // Main Storefront Body
                SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 12),

                    // 1. Hero banner carousel
                    const BannerCarousel(banners: sampleBanners),

                    const SizedBox(height: 16),

                    // 2. Top Categories
                    SectionHeader(
                      title: 'Top Categories',
                      onSeeAll: () => AppStore.instance.selectedTab.value = 1,
                    ),
                    SizedBox(
                      height: 102,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        itemCount: sampleCategories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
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

                    const SizedBox(height: 12),

                    // 3. Promo Strip
                    const PromoStrip(),

                    const SizedBox(height: 16),

                    // 4. Deals of the Day (Live countdown)
                    SectionHeader(
                      title: 'Deals of the Day',
                      trailing: const CountdownTimerWidget(),
                      onSeeAll: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductListScreen(
                              initialSort: ProductSort.discount,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildHorizontalList(deals.take(8).toList(), cardHeight),

                    const SizedBox(height: 16),

                    // 5. Just for You (Algorithmic Recommendations)
                    ValueListenableBuilder<Set<int>>(
                      valueListenable: AppStore.instance.wishlistIds,
                      builder: (context, wishlistIds, _) {
                        return ValueListenableBuilder<List<Product>>(
                          valueListenable: AppStore.instance.recentlyViewed,
                          builder: (context, recentlyViewed, _) {
                            final recs = AppStore.instance.getRecommendations();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SectionHeader(
                                  title: 'Just for You',
                                  subtitle: AppStore.instance.recommendationCaption,
                                  onSeeAll: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const ProductListScreen()),
                                    );
                                  },
                                ),
                                _buildHorizontalList(recs, cardHeight),
                              ],
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // 6. Best of Mobiles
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
                    _buildHorizontalList(bestMobiles, cardHeight),

                    const SizedBox(height: 16),

                    // 7. Best of Laptops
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
                    _buildHorizontalList(bestLaptops, cardHeight),

                    const SizedBox(height: 36),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalList(List<Product> products, double height) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          return ProductCard(
            width: 155,
            product: products[index],
          );
        },
      ),
    );
  }
}
