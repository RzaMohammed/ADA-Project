import 'package:flutter/material.dart';

/// Data model for promotional hero carousel slides.
/// Backed by real catalogue products from data/products.dart.
class PromoBanner {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String categorySlug;
  final int productId;
  final List<Color> gradientColors;
  final bool isDark;

  const PromoBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.categorySlug,
    required this.productId,
    required this.gradientColors,
    this.isDark = true,
  });
}

/// 4 curated hero banners linked to verified catalogue product IDs
const List<PromoBanner> sampleBanners = [
  PromoBanner(
    eyebrow: 'NEW SEASON',
    title: 'Style Made for You',
    subtitle: 'Premium cotton shirts & casuals',
    categorySlug: 'mens-shirts',
    productId: 83,
    gradientColors: [Color(0xFF1B1B1B), Color(0xFF3A2E25)],
    isDark: true,
  ),
  PromoBanner(
    eyebrow: 'FLAGSHIP TECH',
    title: 'Pro Power in Hand',
    subtitle: 'Next-gen display & performance',
    categorySlug: 'smartphones',
    productId: 123,
    gradientColors: [Color(0xFF2C241E), Color(0xFF4A382A)],
    isDark: true,
  ),
  PromoBanner(
    eyebrow: 'CREATIVE SUITE',
    title: 'Precision Built Laptops',
    subtitle: 'High performance for creators',
    categorySlug: 'laptops',
    productId: 78,
    gradientColors: [Color(0xFFD9C7B0), Color(0xFFEFE3D3)],
    isDark: false,
  ),
  PromoBanner(
    eyebrow: 'MODERN LIVING',
    title: 'Crafted for Comfort',
    subtitle: 'Italian solid wood designs',
    categorySlug: 'furniture',
    productId: 11,
    gradientColors: [Color(0xFF33261F), Color(0xFF6E4E3A)],
    isDark: true,
  ),
];
