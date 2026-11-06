import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../data/products.dart';
import '../widgets/product_card.dart';
import '../widgets/empty_state.dart';

enum ProductSort { relevance, priceLowHigh, priceHighLow, rating, discount }

/// Product listing screen supporting category browsing, search queries,
/// interactive sorting, and price/rating filtering via bottom sheet.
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

  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.banner)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('Sort By', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              _buildSortOption('Relevance', ProductSort.relevance),
              _buildSortOption('Price: Low to High', ProductSort.priceLowHigh),
              _buildSortOption('Price: High to Low', ProductSort.priceHighLow),
              _buildSortOption('Customer Rating', ProductSort.rating),
              _buildSortOption('Biggest Discount', ProductSort.discount),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String label, ProductSort sort) {
    // ignore: deprecated_member_use
    return RadioListTile<ProductSort>(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: sort,
      // ignore: deprecated_member_use
      groupValue: _currentSort,
      activeColor: AppColors.primary,
      // ignore: deprecated_member_use
      onChanged: (val) {
        if (val != null) {
          setState(() => _currentSort = val);
          Navigator.pop(context);
        }
      },
    );
  }

  void _openFilterSheet() {
    RangeValues tempRange = _priceRange;
    double tempRating = _minRating;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.banner)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Filter Products',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempRange = const RangeValues(0, 150000);
                              tempRating = 0.0;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Price Range: ₹${tempRange.start.round()} - ₹${tempRange.end.round()}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    RangeSlider(
                      values: tempRange,
                      min: 0,
                      max: 150000,
                      divisions: 30,
                      activeColor: AppColors.primary,
                      labels: RangeLabels(
                        '₹${tempRange.start.round()}',
                        '₹${tempRange.end.round()}',
                      ),
                      onChanged: (values) {
                        setSheetState(() => tempRange = values);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Minimum Rating',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [0.0, 3.0, 4.0].map((r) {
                        final label = r == 0.0 ? 'All' : '$r★ and above';
                        final isSelected = tempRating == r;
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.primary.withValues(alpha: 0.15),
                          onSelected: (selected) {
                            if (selected) {
                              setSheetState(() => tempRating = r);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _priceRange = tempRange;
                          _minRating = tempRating;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _getFilteredProducts();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_title, style: const TextStyle(fontSize: 16)),
            Text('${products.length} products', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Toolbar: Sort & Filter
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: _openSortSheet,
                    icon: const Icon(Icons.swap_vert, size: 18, color: AppColors.textPrimary),
                    label: const Text('Sort', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: (_minRating > 0 || _priceRange.start > 0 || _priceRange.end < 150000)
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: _openFilterSheet,
                    icon: Icon(
                      Icons.filter_list,
                      size: 18,
                      color: (_minRating > 0 || _priceRange.start > 0 || _priceRange.end < 150000)
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                    label: const Text('Filter', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Responsive Product Grid
          Expanded(
            child: products.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products match your filters',
                    message: 'Try resetting your price range or sorting criteria.',
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = 2;
                      if (constraints.maxWidth >= 900) {
                        crossAxisCount = 4;
                      } else if (constraints.maxWidth >= 600) {
                        crossAxisCount = 3;
                      }

                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: GridView.builder(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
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
