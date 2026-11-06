import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Standard price presentation showing current price, struck-through MRP, and % off badge.
class PriceText extends StatelessWidget {
  final int price;
  final int mrp;
  final int discountPercent;
  final double fontSize;

  const PriceText({
    super.key,
    required this.price,
    required this.mrp,
    required this.discountPercent,
    this.fontSize = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          AppFormat.currency(price),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        if (mrp > price) ...[
          Text(
            AppFormat.currency(mrp),
            style: TextStyle(
              fontSize: fontSize * 0.85,
              color: AppColors.textSecondary,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Text(
            '$discountPercent% off',
            style: TextStyle(
              fontSize: fontSize * 0.85,
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
        ],
      ],
    );
  }
}

