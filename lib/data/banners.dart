import 'package:flutter/material.dart';

/// Data model for promotional banners rendered in the home carousel.
/// Uses native gradients and typography with no external image dependencies.
class PromoBanner {
  final String title;
  final String subtitle;
  final String offerTag;
  final List<Color> gradientColors;

  const PromoBanner({
    required this.title,
    required this.subtitle,
    required this.offerTag,
    required this.gradientColors,
  });
}

/// Curated promo banners for the ShopEasy home carousel
const List<PromoBanner> sampleBanners = [
  PromoBanner(
    title: 'Super Saver Electronics',
    subtitle: 'Top Laptops & Smart Devices',
    offerTag: 'Up to 40% off',
    gradientColors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
  ),
  PromoBanner(
    title: 'Festival Fashion Sale',
    subtitle: 'Shirts, Shoes & Eyewear',
    offerTag: 'Min 50% off',
    gradientColors: [Color(0xFF831843), Color(0xFFEC4899)],
  ),
  PromoBanner(
    title: 'Home Makeover Days',
    subtitle: 'Premium Furniture & Decor',
    offerTag: 'Up to 35% off',
    gradientColors: [Color(0xFF064E3B), Color(0xFF10B981)],
  ),
  PromoBanner(
    title: 'Daily Essentials & Groceries',
    subtitle: 'Fast Delivery to Your Doorstep',
    offerTag: 'Special Deals from ₹99',
    gradientColors: [Color(0xFF7C2D12), Color(0xFFF97316)],
  ),
];

