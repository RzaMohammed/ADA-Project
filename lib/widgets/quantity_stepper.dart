import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Compact quantity stepper with bounds [1, 10].
/// Disables minus at 1 and plus at 10.
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final canDecrement = quantity > 1;
    final canIncrement = quantity < 10;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        color: AppColors.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 16),
            onPressed: canDecrement ? () => onChanged(quantity - 1) : null,
            splashRadius: 18,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: EdgeInsets.zero,
            color: AppColors.ink,
            disabledColor: AppColors.divider,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.ink,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 16),
            onPressed: canIncrement ? () => onChanged(quantity + 1) : null,
            splashRadius: 18,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: EdgeInsets.zero,
            color: AppColors.ink,
            disabledColor: AppColors.divider,
          ),
        ],
      ),
    );
  }
}
