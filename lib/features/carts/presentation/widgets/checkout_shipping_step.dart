import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_chrome.dart';

class CheckoutShippingStep extends StatelessWidget {
  const CheckoutShippingStep({
    super.key,
    required this.shipping,
    required this.onChanged,
    this.fieldError,
    this.isPrefilling = false,
  });

  final ShippingInfo shipping;
  final ValueChanged<ShippingInfo> onChanged;
  final String? fieldError;
  final bool isPrefilling;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const CheckoutStepHeader(
          stepIndex: 1,
          title: 'Shipping information',
          subtitle: 'Where should this simulated order be delivered?',
        ),
        const SizedBox(height: 20),
        if (isPrefilling)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: LinearProgressIndicator(),
          ),
        _Field(
          label: 'Full name',
          value: shipping.fullName,
          onChanged: (value) => onChanged(shipping.copyWith(fullName: value)),
        ),
        _Field(
          label: 'Phone',
          value: shipping.phone,
          keyboardType: TextInputType.phone,
          onChanged: (value) => onChanged(shipping.copyWith(phone: value)),
        ),
        _Field(
          label: 'Address',
          value: shipping.addressLine,
          onChanged: (value) =>
              onChanged(shipping.copyWith(addressLine: value)),
        ),
        _Field(
          label: 'City',
          value: shipping.city,
          onChanged: (value) => onChanged(shipping.copyWith(city: value)),
        ),
        _Field(
          label: 'Postal code',
          value: shipping.postalCode,
          onChanged: (value) => onChanged(shipping.copyWith(postalCode: value)),
        ),
        _Field(
          label: 'Country',
          value: shipping.country,
          onChanged: (value) => onChanged(shipping.copyWith(country: value)),
        ),
        if (fieldError != null) ...[
          const SizedBox(height: 8),
          Text(
            fieldError!,
            style: context.font14Regular?.copyWith(
              color: context.colors.inputErrorBorderColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.value,
    required this.onChanged,
    this.keyboardType,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _Field oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _controller,
        keyboardType: widget.keyboardType,
        onChanged: widget.onChanged,
        decoration: InputDecoration(labelText: widget.label),
      ),
    );
  }
}
