import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../utils/format.dart';

/// Celebratory order confirmation screen displaying receipt metadata
/// and one-tap return to the home storefront.
class OrderSuccessScreen extends StatelessWidget {
  final String customerName;
  final int itemCount;
  final int totalAmount;

  const OrderSuccessScreen({
    super.key,
    required this.customerName,
    required this.itemCount,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final orderId = 'SE${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 54),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Order Placed',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Order ID: #$orderId',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'Thank you, $customerName! Your order of $itemCount item(s) (Total: ${AppFormat.currency(totalAmount)}) has been placed.',
                        style: const TextStyle(fontSize: 15, height: 1.4, color: AppColors.ink),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: 220,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                        AppStore.instance.selectedTab.value = 0;
                      },
                      child: const Text('Continue Shopping'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
