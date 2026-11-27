import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../data/products.dart';
import '../state/app_store.dart';
import '../widgets/product_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/sort_filter_sheets.dart';

export '../widgets/sort_filter_sheets.dart' show ProductSort;

/// Product listing screen with dynamic mainAxisExtent grid sizing,
/// interactive sorting, price/rating filtering, and responsive column layouts.
class ProductListScreen extends StatefulWidget {
  final String? categorySlug;
  final String? searchQuery;
  final ProductSort initialSort;

  const ProductListScreen({
    super.key,
    this.categorySlug,
    this.searchQuery,
    this.initialSort = ProductSort.relevance,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late ProductSort _currentSort;
  RangeValues _priceRange = const RangeValues(0, 150000);
  double _minRating = 0.0;

  @override
  void initState() {
    super.initState();
    _currentSort = widget.initialSort;
  }

  String get _title {
    if (widget.searchQuery != null) return 'Results for "${widget.searchQuery}"';
    if (widget.categorySlug != null) {
      return widget.categorySlug!.replaceAll('-', ' ').toUpperCase();
    }
    return 'All Products';
  }

  List<Product> _getFilteredProducts() {
    return sampleProducts.where((p) {
      if (widget.categorySlug != null && p.category != widget.categorySlug) {
        return false;
      }
      if (widget.searchQuery != null) {
        final q = widget.searchQuery!.toLowerCase();
        final match = p.name.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (p.price < _priceRange.start || p.price > _priceRange.end) {
        return false;
      }
      if (p.rating < _minRating) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        switch (_currentSort) {
          case ProductSort.priceLowHigh:
            return a.price.compareTo(b.price);
          case ProductSort.priceHighLow:
            return b.price.compareTo(a.price);
          case ProductSort.rating:
            return b.rating.compareTo(a.rating);
          case ProductSort.discount:
            return b.discountPercent.compareTo(a.discountPercent);
          case ProductSort.relevance:
            return a.id.compareTo(b.id);
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    final products = _getFilteredProducts();
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('${products.length} products', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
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
                  backgroundColor: AppColors.badgeRed,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () => AppStore.openCart(context),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Toolbar: Sort & Filter
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.divider),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () {
                      SortFilterSheets.openSortSheet(
                        context: context,
                        currentSort: _currentSort,
                        onSortSelected: (val) => setState(() => _currentSort = val),
                      );
                    },
                    icon: const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.ink),
                    label: const Text('Sort', style: TextStyle(color: AppColors.ink, fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: (_minRating > 0 || _priceRange.start > 0 || _priceRange.end < 150000)
                            ? AppColors.accent
                            : AppColors.divider,
                      ),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () {
                      SortFilterSheets.openFilterSheet(
                        context: context,
                        initialRange: _priceRange,
                        initialMinRating: _minRating,
                        onApply: (range, rating) {
                          setState(() {
                            _priceRange = range;
                            _minRating = rating;
                          });
                        },
                      );
                    },
                    icon: Icon(
                      Icons.filter_list_rounded,
                      size: 18,
                      color: (_minRating > 0 || _priceRange.start > 0 || _priceRange.end < 150000)
                          ? AppColors.accent
                          : AppColors.ink,
                    ),
                    label: const Text('Filter', style: TextStyle(color: AppColors.ink, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),

          // Responsive Product Grid (Dynamic mainAxisExtent)
          Expanded(
            child: products.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    message: 'Try resetting your price range or search criteria.',
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final int crossAxisCount = constraints.maxWidth >= 900
                          ? 4
                          : (constraints.maxWidth >= 600 ? 3 : 2);
                      const double crossSpacing = 10.0;
                      final double totalPadding = AppSpacing.md * 2;
                      final double totalSpacing = crossSpacing * (crossAxisCount - 1);
                      final double itemWidth = (constraints.maxWidth - totalPadding - totalSpacing) / crossAxisCount;
                      const double textBlockHeight = 150.0;
                      final double mainAxisExtent = itemWidth + (textBlockHeight * textScale);

                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: GridView.builder(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisExtent: mainAxisExtent,
                              crossAxisSpacing: crossSpacing,
                              mainAxisSpacing: crossSpacing,
                            ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return ProductCard(
                                product: products[index],
                                heroTag: 'product-hero-${products[index].id}',
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
