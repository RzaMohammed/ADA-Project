import 'package:flutter/material.dart';

/// Represents a product category item in the catalogue navigation.
class ProductCategory {
  final String slug;
  final String name;
  final IconData icon;
  final Color color;

  const ProductCategory({
    required this.slug,
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// 8 curated shopping categories mapped directly to DummyJSON items
const List<ProductCategory> sampleCategories = [
  ProductCategory(
    slug: 'smartphones',
    name: 'Mobiles',
    icon: Icons.phone_android_rounded,
    color: Color(0xFF2563EB),
  ),
  ProductCategory(
    slug: 'laptops',
    name: 'Laptops',
    icon: Icons.laptop_mac_rounded,
    color: Color(0xFF0D9488),
  ),
  ProductCategory(
    slug: 'mens-shirts',
    name: 'Shirts',
    icon: Icons.checkroom_rounded,
    color: Color(0xFF7C3AED),
  ),
  ProductCategory(
    slug: 'mens-shoes',
    name: 'Shoes',
    icon: Icons.roller_skating_rounded,
    color: Color(0xFFEA580C),
  ),
  ProductCategory(
    slug: 'mens-watches',
    name: 'Watches',
    icon: Icons.watch_rounded,
    color: Color(0xFF4F46E5),
  ),
  ProductCategory(
    slug: 'sunglasses',
    name: 'Eyewear',
    icon: Icons.visibility_rounded,
    color: Color(0xFFD97706),
  ),
  ProductCategory(
    slug: 'furniture',
    name: 'Furniture',
    icon: Icons.chair_rounded,
    color: Color(0xFF059669),
  ),
  ProductCategory(
    slug: 'groceries',
    name: 'Groceries',
    icon: Icons.local_grocery_store_rounded,
    color: Color(0xFFE11D48),
  ),
];

