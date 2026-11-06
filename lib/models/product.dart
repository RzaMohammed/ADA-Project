/// Product data model representing an item in the catalogue.
/// Uses immutable final fields and a const constructor for efficiency.
class Product {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.description,
  });
}

