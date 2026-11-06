import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/cart_item.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';

/// Root navigation shell with Material 3 NavigationBar and IndexedStack.
/// Handles Android back button navigation with PopScope.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Allows child widgets to programmatically navigate to specific tabs
  static void switchTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainShellState>();
    state?.selectTab(index);
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: const [
            HomeScreen(),
            CategoriesScreen(),
            WishlistScreen(),
            CartScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          elevation: 3,
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: AppColors.primary),
              label: 'Categories',
            ),
            const NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite, color: AppColors.primary),
              label: 'Wishlist',
            ),
            NavigationDestination(
              icon: ValueListenableBuilder<List<CartItem>>(
                valueListenable: AppStore.instance.cart,
                builder: (context, cart, _) {
                  final count = AppStore.instance.cartCount;
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    backgroundColor: AppColors.accent,
                    child: const Icon(Icons.shopping_cart_outlined),
                  );
                },
              ),
              selectedIcon: ValueListenableBuilder<List<CartItem>>(
                valueListenable: AppStore.instance.cart,
                builder: (context, cart, _) {
                  final count = AppStore.instance.cartCount;
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    backgroundColor: AppColors.accent,
                    child: const Icon(Icons.shopping_cart, color: AppColors.primary),
                  );
                },
              ),
              label: 'Cart',
            ),
          ],
        ),
      ),
    );
  }
}
