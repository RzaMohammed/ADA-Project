import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopeasy/main.dart';

/// Test HTTP overrides to prevent actual network calls during automated testing.
class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (cert, host, port) => true;
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  testWidgets('ShopEasy catalogue, details navigation, and order validation test',
      (WidgetTester tester) async {
    // 1. Pump ShopEasyApp; expect title "ShopEasy" and first product name
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump();

    expect(find.text('ShopEasy'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('8 products'), findsOneWidget);

    // 2. Tap the first product; expect details screen and "Buy Now" button
    await tester.tap(find.text('Wireless Headphones'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Buy Now'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('₹2,499'), findsWidgets);

    // 3. Open the order screen; tap "Confirm Order" with empty fields;
    // expect "Enter your full name", "Enter your phone number", and "Enter your address"
    await tester.ensureVisible(find.text('Buy Now'));
    await tester.tap(find.text('Buy Now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Place Order'), findsOneWidget);
    expect(find.text('Confirm Order'), findsOneWidget);

    // Tap Confirm Order without filling any fields
    await tester.ensureVisible(find.text('Confirm Order'));
    await tester.tap(find.text('Confirm Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify all 3 required validation error messages are displayed
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your phone number'), findsOneWidget);
    expect(find.text('Enter your address'), findsOneWidget);
  });

  testWidgets('Responsive smoke test: renders cleanly across phone and desktop viewports',
      (WidgetTester tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Phone viewport: 360 x 800
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ShopEasy'), findsOneWidget);
    expect(find.text('8 products'), findsOneWidget);

    // 2. Desktop / Web viewport: 1280 x 800
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpWidget(const ShopEasyApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ShopEasy'), findsOneWidget);
    expect(find.text('8 products'), findsOneWidget);
  });
}
