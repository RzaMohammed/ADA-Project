// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../state/app_store.dart';
import '../utils/format.dart';
import 'order_success_screen.dart';

/// Comprehensive checkout form implementing BCA502 input validation rules,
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
  void initState() {
    super.initState();
    final saved = AppStore.instance.savedPincode.value;
    if (saved != null && saved.isNotEmpty) {
      _pincodeController.text = saved;
    }
  }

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

    final isSingle = widget.singleProduct != null;
    final int itemCount;
    final int totalAmount;

    if (isSingle) {
      itemCount = 1;
      final delivery = AppFormat.deliveryFee(widget.singleProduct!.price);
      totalAmount = widget.singleProduct!.price + delivery;
    } else {
      itemCount = AppStore.instance.cartCount;
      totalAmount = AppStore.instance.cartTotalAmount;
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
    final int totalAmount = isSingle
        ? widget.singleProduct!.price + AppFormat.deliveryFee(widget.singleProduct!.price)
        : AppStore.instance.cartTotalAmount;
    final int itemCount = isSingle ? 1 : AppStore.instance.cartCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. John Doe', prefixIcon: Icon(Icons.person_outline)),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Enter your full name';
                    if (t.length < 3) return 'Name must be at least 3 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number *', hintText: 'Enter 10-digit mobile number', prefixIcon: Icon(Icons.phone_outlined)),
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Enter your phone number';
                    if (t.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(t)) return 'Phone number must be 10 digits';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pincodeController,
                  decoration: const InputDecoration(labelText: 'Pincode *', hintText: 'Enter 6-digit postal code', prefixIcon: Icon(Icons.pin_drop_outlined)),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Enter your pincode';
                    if (t.length != 6 || !RegExp(r'^[0-9]+$').hasMatch(t)) return 'Pincode must be 6 digits';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Complete Address *', hintText: 'House/Flat No, Building, Street, Landmark', prefixIcon: Icon(Icons.home_outlined)),
                  maxLines: 3,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Enter your address';
                    if (t.length < 10) return 'Address must be at least 10 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'PAYMENT METHOD',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _paymentOption('Cash on Delivery', 'Pay when your order arrives', Icons.money_rounded),
                      const Divider(height: 1),
                      _paymentOption('UPI / Google Pay / PhonePe', 'Instant and secure payment', Icons.account_balance_wallet_outlined),
                      const Divider(height: 1),
                      _paymentOption('Credit / Debit Card', 'Visa, MasterCard, RuPay', Icons.credit_card_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Order Total ($itemCount item${itemCount > 1 ? 's' : ''})',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(AppFormat.currency(totalAmount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                    onPressed: _confirmOrder,
                    child: const Text('Confirm Order', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentOption(String title, String subtitle, IconData icon) {
    return RadioListTile<String>(
      value: title,
      groupValue: _paymentMethod,
      activeColor: AppColors.accent,
      secondary: Icon(icon, color: _paymentMethod == title ? AppColors.accent : AppColors.textSecondary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      onChanged: (val) => setState(() => _paymentMethod = val!),
    );
  }
}
