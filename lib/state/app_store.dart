import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../data/products.dart';
import '../utils/format.dart';

/// Centralized in-memory app store for ShopEasy.
/// Manages reactive state via built-in ValueNotifier without third-party packages.
class AppStore {
  static final AppStore instance = AppStore._internal();
  AppStore._internal();

  /// Fast O(1) product lookup map resolving product metadata by ID
  static final Map<int, Product> productMap = {
    for (final p in sampleProducts) p.id: p,
  };

  /// Active bottom navigation tab index (0: Home, 1: Categories, 2: Wishlist, 3: Cart)
  final ValueNotifier<int> selectedTab = ValueNotifier<int>(0);

  /// Saved delivery pincode entered from header dialog
  final ValueNotifier<String?> savedPincode = ValueNotifier<String?>(null);

  /// Reactive cart items list
  final ValueNotifier<List<CartItem>> cart = ValueNotifier<List<CartItem>>([]);

  /// Reactive unique product IDs saved to wishlist
  final ValueNotifier<Set<int>> wishlistIds = ValueNotifier<Set<int>>({});

  /// Reactive wishlist product objects (kept in sync for UI builders)
  final ValueNotifier<List<Product>> wishlist = ValueNotifier<List<Product>>([]);

  /// Reactive recently viewed products (max 10, most recent first)
  final ValueNotifier<List<Product>> recentlyViewed = ValueNotifier<List<Product>>([]);

  /// Reactive recent search queries (max 5)
  final ValueNotifier<List<String>> recentSearches = ValueNotifier<List<String>>([]);

  // ==================== CART OPERATIONS ====================

  int get cartCount => cart.value.fold(0, (sum, item) => sum + item.quantity);

  bool isInCart(int productId) {
    return cart.value.any((item) => item.product.id == productId);
  }

  void addToCart(Product product, {int quantity = 1}) {
    final current = List<CartItem>.from(cart.value);
    final index = current.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final newQty = (current[index].quantity + quantity).clamp(1, 10);
      current[index] = CartItem(product: product, quantity: newQty);
    } else {
      current.add(CartItem(product: product, quantity: quantity.clamp(1, 10)));
    }
    cart.value = current;
  }

  void updateQuantity(int productId, int quantity) {
    final clamped = quantity.clamp(1, 10);
    final current = List<CartItem>.from(cart.value);
    final index = current.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      current[index] = CartItem(product: current[index].product, quantity: clamped);
      cart.value = current;
    }
  }

  void removeFromCart(int productId) {
    cart.value = cart.value.where((item) => item.product.id != productId).toList();
  }

  void clearCart() {
    cart.value = [];
  }

  int get cartSubtotal => cart.value.fold(0, (sum, item) => sum + item.subtotal);
  int get cartTotalMrp => cart.value.fold(0, (sum, item) => sum + item.totalMrp);
  int get cartDiscount => cartTotalMrp - cartSubtotal;
  int get cartDeliveryFee => AppFormat.deliveryFee(cartSubtotal);
  int get cartTotalAmount => cartSubtotal + cartDeliveryFee;

  // ==================== WISHLIST OPERATIONS ====================

  bool isInWishlist(int productId) {
    return wishlistIds.value.contains(productId);
  }

  void toggleWishlist(Product product) {
    toggleWishlistById(product.id);
  }

  void toggleWishlistById(int productId) {
    final next = Set<int>.from(wishlistIds.value);
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    wishlistIds.value = next;
    _syncWishlistList();
  }

  void removeFromWishlist(int productId) {
    final next = Set<int>.from(wishlistIds.value)..remove(productId);
    wishlistIds.value = next;
    _syncWishlistList();
  }

  void moveToCart(Product product) {
    removeFromWishlist(product.id);
    addToCart(product);
  }

  void _syncWishlistList() {
    // Preserve insertion order through IDs
    final list = wishlistIds.value
        .map((id) => productMap[id])
        .whereType<Product>()
        .toList();
    wishlist.value = list;
  }

  // ==================== RECENTLY VIEWED ====================

  void addRecentlyViewed(Product product) {
    final current = List<Product>.from(recentlyViewed.value);
    current.removeWhere((p) => p.id == product.id);
    current.insert(0, product);
    if (current.length > 10) {
      current.removeLast();
    }
    recentlyViewed.value = current;
  }

  // ==================== RECENT SEARCHES ====================

  void addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final current = List<String>.from(recentSearches.value);
    current.removeWhere((s) => s.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);
    if (current.length > 5) {
      current.removeLast();
    }
    recentSearches.value = current;
  }

  void clearRecentSearches() {
    recentSearches.value = [];
  }

  // ==================== RECOMMENDATIONS ENGINE ====================

  List<Product> getRecommendations() {
    final cartIds = cart.value.map((item) => item.product.id).toSet();
    final historyCategories = <String>{};
    for (final p in recentlyViewed.value) {
      historyCategories.add(p.category);
    }
    for (final p in wishlist.value) {
      historyCategories.add(p.category);
    }

    if (historyCategories.isNotEmpty) {
      final matching = sampleProducts.where((p) {
        return historyCategories.contains(p.category) && !cartIds.contains(p.id);
      }).toList();

      if (matching.isNotEmpty) {
        matching.sort((a, b) => b.rating.compareTo(a.rating));
        return matching.take(6).toList();
      }
    }

    final fallback = sampleProducts.where((p) => !cartIds.contains(p.id)).toList();
    fallback.sort((a, b) => b.rating.compareTo(a.rating));
    return fallback.take(6).toList();
  }

  bool get hasRecommendationHistory =>
      recentlyViewed.value.isNotEmpty || wishlistIds.value.isNotEmpty;

  String get recommendationCaption {
    if (recentlyViewed.value.isNotEmpty) {
      return 'Because you viewed ${recentlyViewed.value.first.name}';
    }
    if (wishlistIds.value.isNotEmpty) {
      return 'Because of items in your wishlist';
    }
    return 'Popular items across the store';
  }

  // ==================== UNIVERSAL NAVIGATION & SNACKBARS ====================

  /// Reliable single-tap navigation to Cart tab from any route
  static void openCart(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).popUntil((r) => r.isFirst);
    instance.selectedTab.value = 3;
  }

  /// Floating SnackBar with bottom margin to prevent covering bottom bars
  static void showAppSnackBar(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.only(bottom: 90, left: 16, right: 16),
        content: Text(message),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }
}
