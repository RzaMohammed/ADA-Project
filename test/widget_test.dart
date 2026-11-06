import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopeasy/main.dart';
import 'package:shopeasy/data/products.dart';
import 'package:shopeasy/screens/checkout_screen.dart';
import 'package:shopeasy/screens/cart_screen.dart';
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
    AppStore.instance.wishlist.value = [];
    AppStore.instance.recentlyViewed.value = [];
    AppStore.instance.clearRecentSearches();
  });

  // Test 1: App starts, shows search bar and Deals of the Day header
  testWidgets('1. App starts, shows search bar and Deals of the Day header', (tester) async {
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();

    expect(find.textContaining('Search'), findsAtLeastNWidgets(1));
    expect(find.text('Deals of the Day'), findsOneWidget);
    expect(find.text('ShopEasy'), findsOneWidget);
  });

  // Test 2: Tapping a category opens Product List and shows result count
  testWidgets('2. Tapping a category opens Product List and shows result count', (tester) async {
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();

    final mobilesFinder = find.text('Mobiles');
    expect(mobilesFinder, findsOneWidget);
    await tester.tap(mobilesFinder);
    await tester.pumpAndSettle();

    expect(find.text('SMARTPHONES'), findsOneWidget);
    expect(find.textContaining('products'), findsOneWidget);
  });

  // Test 3: Searching phone shows results and zzzzz shows No results found
  testWidgets('3. Searching phone shows results and zzzzz shows No results found', (tester) async {
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();

    final searchPrompt = find.text('Search products...');
    await tester.tap(searchPrompt);
    await tester.pumpAndSettle();

    final searchInput = find.byType(TextField);
    expect(searchInput, findsOneWidget);
    await tester.enterText(searchInput, 'phone');
    await tester.pump();

    expect(find.textContaining('iPhone'), findsAtLeastNWidgets(1));

    await tester.enterText(searchInput, 'zzzzz');
    await tester.pump();

    expect(find.text('No results found'), findsOneWidget);
  });

  // Test 4: Add to Cart updates badge count and quantity stepper bounds [1, 10]
  testWidgets('4. Add to Cart updates badge count and quantity stepper bounds [1, 10]', (tester) async {
    final testProduct = sampleProducts.first;

    AppStore.instance.addToCart(testProduct, quantity: 1);
    expect(AppStore.instance.cartCount, equals(1));

    AppStore.instance.updateQuantity(testProduct.id, 0);
    expect(AppStore.instance.cart.value.first.quantity, equals(1));

    AppStore.instance.updateQuantity(testProduct.id, 15);
    expect(AppStore.instance.cart.value.first.quantity, equals(10));

    await tester.pumpWidget(
      const MaterialApp(home: CartScreen()),
    );
    await tester.pump();

    expect(find.text('10'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byIcon(Icons.remove), findsOneWidget);
  });

  // Test 5: Checkout form validation displays exact required error messages
  testWidgets('5. Checkout form validation displays exact required error messages', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: CheckoutScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Confirm Order
    final confirmBtn = find.text('Confirm Order');
    expect(confirmBtn, findsOneWidget);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    // Check all 4 exact required empty messages
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your phone number'), findsOneWidget);
    expect(find.text('Enter your pincode'), findsOneWidget);
    expect(find.text('Enter your address'), findsOneWidget);

    // Enter 9 digits phone number & 5 digits pincode
    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(1), '987654321'); // 9 digits
    await tester.enterText(textFields.at(2), '56000');     // 5 digits pincode
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(find.text('Phone number must be 10 digits'), findsOneWidget);
    expect(find.text('Pincode must be 6 digits'), findsOneWidget);
  });

  // Test 6: Responsive smoke test builds at 360x800 and 1280x800 without errors
  testWidgets('6. Responsive smoke test builds at 360x800 and 1280x800 without errors', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();
    expect(find.text('ShopEasy'), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();
    expect(find.text('ShopEasy'), findsOneWidget);
  });
}
