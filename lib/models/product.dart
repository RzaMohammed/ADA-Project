/// Product data model representing items in the ShopEasy catalog.
/// Implements full null safety with immutable fields.
class Product {
  final int id;
  final String name;
  final String brand;
  final String category;
  final int price;
  final int mrp;
  final int discountPercent;
  final double rating;
  final int reviewCount;
  final String description;
  final List<String> images;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.mrp,
    required this.discountPercent,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.images,
  });

  /// Primary image used for cards, thumbnails, and hero transitions
  String get thumbnail => images.isNotEmpty ? images.first : '';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
