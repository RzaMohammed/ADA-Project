import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Rating display with warm amber star and formatted review count (e.g. 4.7 (1.2K)).
class RatingChip extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double fontSize;

  const RatingChip({
    super.key,
    required this.rating,
    this.reviewCount,
    this.fontSize = 11.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.starAmber, size: 14),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            color: AppColors.ink,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 3),
          Text(
            '(${AppFormat.reviewCount(reviewCount!)})',
            style: TextStyle(
              fontSize: fontSize,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }
}
