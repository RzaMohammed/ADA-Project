import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/cart_item.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';

/// Root navigation shell with Material 3 NavigationBar and IndexedStack.
/// Listens to AppStore.instance.selectedTab for cross-screen tab navigation.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  /// Allows any widget to programmatically switch tabs
  static void switchTab(BuildContext context, int index) {
    AppStore.instance.selectedTab.value = index;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppStore.instance.selectedTab,
      builder: (context, currentTab, _) {
        return PopScope(
          canPop: currentTab == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && currentTab != 0) {
              AppStore.instance.selectedTab.value = 0;
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: currentTab,
              children: const [
                HomeScreen(),
                CategoriesScreen(),
                WishlistScreen(),
                CartScreen(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: currentTab,
              onDestinationSelected: (index) {
                AppStore.instance.selectedTab.value = index;
              },
              backgroundColor: AppColors.surface,
              elevation: 0,
              indicatorColor: AppColors.accent.withValues(alpha: 0.15),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: AppColors.accent),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded, color: AppColors.accent),
                  label: 'Categories',
                ),
                NavigationDestination(
                  icon: ValueListenableBuilder<Set<int>>(
                    valueListenable: AppStore.instance.wishlistIds,
                    builder: (context, ids, _) {
                      return Badge(
                        isLabelVisible: ids.isNotEmpty,
                        label: Text('${ids.length}'),
                        backgroundColor: AppColors.badgeRed,
                        child: const Icon(Icons.favorite_border_rounded),
                      );
                    },
                  ),
                  selectedIcon: ValueListenableBuilder<Set<int>>(
                    valueListenable: AppStore.instance.wishlistIds,
                    builder: (context, ids, _) {
                      return Badge(
                        isLabelVisible: ids.isNotEmpty,
                        label: Text('${ids.length}'),
                        backgroundColor: AppColors.badgeRed,
                        child: const Icon(Icons.favorite_rounded, color: AppColors.accent),
                      );
                    },
                  ),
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
                        backgroundColor: AppColors.badgeRed,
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
                        backgroundColor: AppColors.badgeRed,
                        child: const Icon(Icons.shopping_cart_rounded, color: AppColors.accent),
                      );
                    },
                  ),
                  label: 'Cart',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
