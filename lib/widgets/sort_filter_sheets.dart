// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ProductSort { relevance, priceLowHigh, priceHighLow, rating, discount }

/// Bottom sheet dialogs for sorting and filtering product listings.
class SortFilterSheets {
  static void openSortSheet({
    required BuildContext context,
    required ProductSort currentSort,
    required ValueChanged<ProductSort> onSortSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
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
                child: Text('Sort By', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.ink)),
              ),
              _buildOption(context, 'Relevance', ProductSort.relevance, currentSort, onSortSelected),
              _buildOption(context, 'Price: Low to High', ProductSort.priceLowHigh, currentSort, onSortSelected),
              _buildOption(context, 'Price: High to Low', ProductSort.priceHighLow, currentSort, onSortSelected),
              _buildOption(context, 'Customer Rating', ProductSort.rating, currentSort, onSortSelected),
              _buildOption(context, 'Highest Discount', ProductSort.discount, currentSort, onSortSelected),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildOption(
    BuildContext context,
    String title,
    ProductSort sort,
    ProductSort current,
    ValueChanged<ProductSort> onSelected,
  ) {
    return RadioListTile<ProductSort>(
      title: Text(title, style: const TextStyle(fontSize: 14, color: AppColors.ink)),
      value: sort,
      groupValue: current,
      activeColor: AppColors.accent,
      onChanged: (val) {
        if (val != null) {
          onSelected(val);
          Navigator.pop(context);
        }
      },
    );
  }

  static void openFilterSheet({
    required BuildContext context,
    required RangeValues initialRange,
    required double initialMinRating,
    required void Function(RangeValues range, double minRating) onApply,
  }) {
    RangeValues tempRange = initialRange;
    double tempRating = initialMinRating;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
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
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink)),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempRange = const RangeValues(0, 150000);
                              tempRating = 0.0;
                            });
                          },
                          child: const Text('Reset', style: TextStyle(color: AppColors.accent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Price Range: ₹${tempRange.start.round()} - ₹${tempRange.end.round()}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.ink),
                    ),
                    RangeSlider(
                      values: tempRange,
                      min: 0,
                      max: 150000,
                      divisions: 30,
                      activeColor: AppColors.accent,
                      inactiveColor: AppColors.divider,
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
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.ink)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [0.0, 3.0, 4.0].map((r) {
                        final label = r == 0.0 ? 'All' : '$r★ and above';
                        final isSelected = tempRating == r;
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.accent.withValues(alpha: 0.15),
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
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      onPressed: () {
                        onApply(tempRange, tempRating);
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
}

