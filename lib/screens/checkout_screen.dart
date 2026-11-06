import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../state/app_store.dart';
import '../utils/format.dart';
import 'order_success_screen.dart';

/// Comprehensive checkout form implementing strict BCA502 input validation rules,
/// payment method selection, and order finalization.
class CheckoutScreen extends StatefulWidget {
  final Product? singleProduct;

  const CheckoutScreen({
    super.key,
    this.singleProduct,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _addressController = TextEditingController();

  String _paymentMethod = 'Cash on Delivery';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _confirmOrder() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isSingleProduct = widget.singleProduct != null;
    final int itemCount;
    final int totalAmount;

    if (isSingleProduct) {
      itemCount = 1;
      final delivery = AppFormat.deliveryFee(widget.singleProduct!.price);
      totalAmount = widget.singleProduct!.price + delivery;
    } else {
      itemCount = AppStore.instance.cartCount;
      totalAmount = AppStore.instance.cartTotalAmount;
      // Clear cart on successful order
      AppStore.instance.clearCart();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(
          customerName: _nameController.text.trim(),
          itemCount: itemCount,
          totalAmount: totalAmount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSingle = widget.singleProduct != null;
    final int totalAmount;
    final int itemCount;

    if (isSingle) {
      final p = widget.singleProduct!;
      itemCount = 1;
      totalAmount = p.price + AppFormat.deliveryFee(p.price);
    } else {
      itemCount = AppStore.instance.cartCount;
      totalAmount = AppStore.instance.cartTotalAmount;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Delivery Address Header
                const Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),

                // 1. Full name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    hintText: 'e.g. John Doe',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter your full name';
                    if (trimmed.length < 3) return 'Name must be at least 3 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 2. Phone
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number *',
                    hintText: 'Enter 10-digit mobile number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter your phone number';
                    final digitsOnly = RegExp(r'^[0-9]+$');
                    if (trimmed.length != 10 || !digitsOnly.hasMatch(trimmed)) {
                      return 'Phone number must be 10 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 3. Pincode
                TextFormField(
                  controller: _pincodeController,
                  decoration: const InputDecoration(
                    labelText: 'Pincode *',
                    hintText: 'Enter 6-digit postal code',
                    prefixIcon: Icon(Icons.pin_drop_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter your pincode';
                    final digitsOnly = RegExp(r'^[0-9]+$');
                    if (trimmed.length != 6 || !digitsOnly.hasMatch(trimmed)) {
                      return 'Pincode must be 6 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 4. Address
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Complete Address *',
                    hintText: 'House/Flat No, Building, Street, Landmark',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter your address';
                    if (trimmed.length < 10) return 'Address must be at least 10 characters';
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Payment Method Selector
                const Text(
                  'PAYMENT METHOD',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      // ignore: deprecated_member_use
                      RadioListTile<String>(
                        title: const Text('Cash on Delivery (COD)'),
                        subtitle: const Text('Pay when package arrives at your door'),
                        value: 'Cash on Delivery',
                        // ignore: deprecated_member_use
                        groupValue: _paymentMethod,
                        activeColor: AppColors.primary,
                        // ignore: deprecated_member_use
                        onChanged: (val) => setState(() => _paymentMethod = val!),
                      ),
                      const Divider(height: 1),
                      // ignore: deprecated_member_use
                      RadioListTile<String>(
                        title: const Text('UPI (Google Pay, PhonePe, Paytm)'),
                        value: 'UPI',
                        // ignore: deprecated_member_use
                        groupValue: _paymentMethod,
                        activeColor: AppColors.primary,
                        // ignore: deprecated_member_use
                        onChanged: (val) => setState(() => _paymentMethod = val!),
                      ),
                      const Divider(height: 1),
                      // ignore: deprecated_member_use
                      RadioListTile<String>(
                        title: const Text('Credit / Debit Card'),
                        value: 'Card',
                        // ignore: deprecated_member_use
                        groupValue: _paymentMethod,
                        activeColor: AppColors.primary,
                        // ignore: deprecated_member_use
                        onChanged: (val) => setState(() => _paymentMethod = val!),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Order summary preview
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Payable ($itemCount item${itemCount > 1 ? 's' : ''})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          AppFormat.currency(totalAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                  onPressed: _confirmOrder,
                  child: const Text('Confirm Order'),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
