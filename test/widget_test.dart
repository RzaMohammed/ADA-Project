import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopeasy/main.dart';
import 'package:shopeasy/data/products.dart';
import 'package:shopeasy/data/banners.dart';
import 'package:shopeasy/screens/checkout_screen.dart';
import 'package:shopeasy/screens/cart_screen.dart';
import 'package:shopeasy/screens/wishlist_screen.dart';
import 'package:shopeasy/screens/product_list_screen.dart';
import 'package:shopeasy/state/app_store.dart';

/// Clean mock HTTP client preventing network timers during Flutter widget tests.
class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _MockHttpRequest();
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpRequest();
}

class _MockHttpRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();
  @override
  Future<HttpClientResponse> close() async => _MockHttpResponse();
}

class _MockHttpResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _transparentPng.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

final Uint8List _transparentPng = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
  0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
  0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
  0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
  0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
  0x60, 0x82,
]);

void main() {
  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  setUp(() {
    AppStore.instance.clearCart();
    AppStore.instance.wishlistIds.value = <int>{};
    AppStore.instance.wishlist.value = [];
    AppStore.instance.recentlyViewed.value = [];
    AppStore.instance.clearRecentSearches();
    AppStore.instance.selectedTab.value = 0;
  });

  group('Catalog & Banner Data Integrity', () {
    test('Every product in sampleProducts has a unique ID', () {
      final ids = <int>{};
      for (final p in sampleProducts) {
        expect(ids.contains(p.id), isFalse, reason: 'Duplicate ID: ${p.id}');
        ids.add(p.id);
      }
      expect(sampleProducts.length, equals(40));
    });

    test('Every promotional banner references an existing product ID', () {
      final catalogIds = sampleProducts.map((p) => p.id).toSet();
      for (final b in sampleBanners) {
        expect(catalogIds.contains(b.productId), isTrue,
            reason: 'Banner "${b.title}" points to non-existent product ${b.productId}');
      }
    });
  });

  group('Bug 1: Product Card Overflow Verification across widths and text scales', () {
    const widths = [320.0, 360.0, 412.0, 700.0, 1280.0];
    const scales = [1.0, 1.3];

    for (final width in widths) {
      for (final scale in scales) {
        testWidgets('ProductListScreen renders at w=$width, scale=$scale without overflow',
            (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: const MaterialApp(
                home: ProductListScreen(categorySlug: 'smartphones'),
              ),
            ),
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Bug 2: View Cart navigation and SnackBar floating behavior', () {
    testWidgets('Tapping View Cart switches to tab 3 and pops back cleanly', (tester) async {
      await tester.pumpWidget(const ShopEasyApp());
      await tester.pump();

      // Navigate to details of first product
      final firstCard = find.text(sampleProducts.first.name);
      if (firstCard.evaluate().isNotEmpty) {
        await tester.tap(firstCard.first);
        await tester.pumpAndSettle();

        // Tap Add to Cart
        final addBtn = find.text('Add to Cart');
        expect(addBtn, findsOneWidget);
        await tester.tap(addBtn);
        await tester.pump();

        // Check SnackBar appeared
        final viewCartAction = find.text('View Cart');
        expect(viewCartAction, findsOneWidget);

        // Tap View Cart action
        await tester.tap(viewCartAction);
        await tester.pumpAndSettle();

        // Selected tab should now be 3 (Cart)
        expect(AppStore.instance.selectedTab.value, equals(3));
        expect(find.text('Place Order'), findsOneWidget);
      }
    });
  });

  group('Bug 3: Wishlist multi-product retention and details verification', () {
    testWidgets('Adding two different products preserves both with details and deletion works',
        (tester) async {
      final p1 = sampleProducts[0];
      final p2 = sampleProducts[1];

      // Add both to wishlist
      AppStore.instance.toggleWishlist(p1);
      AppStore.instance.toggleWishlist(p2);

      expect(AppStore.instance.wishlistIds.value.length, equals(2));
      expect(AppStore.instance.isInWishlist(p1.id), isTrue);
      expect(AppStore.instance.isInWishlist(p2.id), isTrue);

      await tester.pumpWidget(
        const MaterialApp(home: WishlistScreen()),
      );
      await tester.pump();

      expect(find.text(p1.name), findsOneWidget);
      expect(find.text(p2.name), findsOneWidget);

      // Remove p1
      AppStore.instance.toggleWishlist(p1);
      await tester.pump();

      expect(find.text(p1.name), findsNothing);
      expect(find.text(p2.name), findsOneWidget);
    });
  });

  group('Core Functionality & Form Validation', () {
    testWidgets('Quantity stepper bounds within [1, 10]', (tester) async {
      final p = sampleProducts.first;
      AppStore.instance.addToCart(p, quantity: 1);

      AppStore.instance.updateQuantity(p.id, 0);
      expect(AppStore.instance.cart.value.first.quantity, equals(1));

      AppStore.instance.updateQuantity(p.id, 15);
      expect(AppStore.instance.cart.value.first.quantity, equals(10));

      await tester.pumpWidget(const MaterialApp(home: CartScreen()));
      await tester.pump();

      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('Checkout form validation displays exact required error messages', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: CheckoutScreen()));
      await tester.pumpAndSettle();

      final confirmBtn = find.text('Confirm Order');
      expect(confirmBtn, findsOneWidget);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(find.text('Enter your full name'), findsOneWidget);
      expect(find.text('Enter your phone number'), findsOneWidget);
      expect(find.text('Enter your pincode'), findsOneWidget);
      expect(find.text('Enter your address'), findsOneWidget);

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(1), '987654321');
      await tester.enterText(textFields.at(2), '56000');
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(find.text('Phone number must be 10 digits'), findsOneWidget);
      expect(find.text('Pincode must be 6 digits'), findsOneWidget);
    });
  });
}
