import '../models/product.dart';

/// Formats a monetary price in Indian Rupees (₹) with thousands separators.
/// Avoids external packages to keep the project lightweight and simple.
String formatPrice(double price) {
  final isWhole = price == price.roundToDouble();
  final intPart = price.toInt();
  final str = intPart.toString();

  final buffer = StringBuffer();
  final len = str.length;
  for (int i = 0; i < len; i++) {
    if (i > 0 && (len - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
  }

  if (isWhole) {
    return '₹$buffer';
  } else {
    final dec = ((price - intPart) * 100).round().toString().padLeft(2, '0');
    return '₹$buffer.$dec';
  }
}

/// Hard-coded catalogue containing 8 realistic products for demonstration.
/// Image URLs use distinct seeds to prevent duplicate image caching.
final List<Product> products = [
  const Product(
    id: 1,
    name: 'Wireless Headphones',
    price: 2499,
    imageUrl: 'https://picsum.photos/seed/shopeasy1/600/600',
    description:
        'High-fidelity wireless headphones with active noise cancellation and 30-hour battery life. Designed with soft memory-foam ear cushions for all-day listening comfort. Includes quick charging via USB Type-C.',
  ),
  const Product(
    id: 2,
    name: 'Smart Watch',
    price: 3999,
    imageUrl: 'https://picsum.photos/seed/shopeasy2/600/600',
    description:
        'Sleek modern smartwatch featuring a 1.4-inch AMOLED display and 24/7 heart rate monitoring. Tracks over 50 sports modes and delivers phone notifications seamlessly to your wrist. Water-resistant up to 50 metres.',
  ),
  const Product(
    id: 3,
    name: 'Travel Backpack',
    price: 1499,
    imageUrl: 'https://picsum.photos/seed/shopeasy3/600/600',
    description:
        'Durable 30L weather-resistant backpack featuring a dedicated padded laptop compartment. Ergonomic shoulder straps provide balanced weight distribution during long commutes. Ideal for college students and weekend getaways.',
  ),
  const Product(
    id: 4,
    name: 'Running Shoes',
    price: 2999,
    imageUrl: 'https://picsum.photos/seed/shopeasy4/600/600',
    description:
        'Breathable mesh athletic shoes engineered with high-rebound cushioning for impact reduction. Lightweight non-slip rubber outsole ensures reliable grip across roads and tracks. Great for workouts and everyday walking.',
  ),
  const Product(
    id: 5,
    name: 'Steel Water Bottle',
    price: 499,
    imageUrl: 'https://picsum.photos/seed/shopeasy5/600/600',
    description:
        'Double-walled vacuum insulated stainless steel flask keeping drinks cold for 24 hours or hot for 12 hours. BPA-free leak-proof lid with an easy-carry handle. Eco-friendly solution for daily hydration.',
  ),
  const Product(
    id: 6,
    name: 'Polarized Sunglasses',
    price: 899,
    imageUrl: 'https://picsum.photos/seed/shopeasy6/600/600',
    description:
        'Classic lightweight sunglasses offering 100% UV400 protection against harmful rays. Polarized lenses eliminate glare from roads and reflective surfaces. Features reinforced metal hinges for durability.',
  ),
  const Product(
    id: 7,
    name: 'LED Desk Lamp',
    price: 1199,
    imageUrl: 'https://picsum.photos/seed/shopeasy7/600/600',
    description:
        'Energy-efficient desk lamp with 5 brightness levels and 3 color temperature modes. Flexible gooseneck allows precise light direction without harsh flicker or glare. Includes a touch-sensitive control panel.',
  ),
  const Product(
    id: 8,
    name: 'Mechanical Keyboard',
    price: 4499,
    imageUrl: 'https://picsum.photos/seed/shopeasy8/600/600',
    description:
        'Compact tenkeyless mechanical keyboard featuring tactile brown switches and RGB backlighting. Double-shot PBT keycaps resist wear and shine over extended coding sessions. Detachable braided Type-C cable.',
  ),
];

