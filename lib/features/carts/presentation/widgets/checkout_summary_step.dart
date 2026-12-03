import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_totals_card.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_chrome.dart';

class CheckoutSummaryStep extends StatelessWidget {
  const CheckoutSummaryStep({
    super.key,
    required this.snapshot,
    required this.shipping,
    required this.payment,
  });

  final CartSnapshot snapshot;
  final ShippingInfo shipping;
  final PaymentInfo payment;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const CheckoutStepHeader(
          stepIndex: 3,
          title: 'Order summary',
          subtitle: 'This is a simulated checkout. Your card is never charged.',
        ),
        const SizedBox(height: 20),
        _Card(
          title: 'Ship to',
          child: Text(
            [
              shipping.fullName,
              shipping.phone,
              shipping.addressLine,
              '${shipping.city} ${shipping.postalCode}',
              shipping.country,
            ].join('\n'),
            style: context.font16Regular?.copyWith(
              color: context.colors.textPrimaryColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 12),
        _Card(
          title: 'Pay with',
          child: Text(
            '${payment.maskedLabel}\n${payment.cardHolderName}',
            style: context.font16Regular?.copyWith(
              color: context.colors.textPrimaryColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        CartTotalsCard(totals: snapshot.totals),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.iconBackgroundColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'Placing this order only creates a local demo confirmation and clears your cart and discards your card details. Fake Store has no checkout or payment API.',
            style: context.font14Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.font16Bold?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
