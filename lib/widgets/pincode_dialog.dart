import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';

/// Small dialog allowing users to enter a 6-digit delivery pincode.
class PincodeDialog extends StatefulWidget {
  const PincodeDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const PincodeDialog(),
    );
  }

  @override
  State<PincodeDialog> createState() => _PincodeDialogState();
}

class _PincodeDialogState extends State<PincodeDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: AppStore.instance.savedPincode.value ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    final digitsOnly = RegExp(r'^[0-9]+$');
    if (text.length != 6 || !digitsOnly.hasMatch(text)) {
      setState(() {
        _errorMessage = 'Pincode must be 6 digits';
      });
      return;
    }

    AppStore.instance.savedPincode.value = text;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      title: const Text(
        'Delivery Pincode',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.ink),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter your 6-digit postal code to check product availability & delivery times.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 6,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'e.g. 560001',
              prefixIcon: const Icon(Icons.pin_drop_outlined, color: AppColors.accent),
              errorText: _errorMessage,
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            minimumSize: const Size(90, 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
          onPressed: _submit,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

