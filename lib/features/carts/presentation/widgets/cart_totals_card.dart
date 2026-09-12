import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_formatters.dart';

class CartTotalsCard extends StatelessWidget {
  const CartTotalsCard({
    super.key,
    required this.totals,
    this.showEstimateNote = true,
  });

  final CartTotals totals;
  final bool showEstimateNote;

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
        children: [
          _Row(
            label: 'Items',
            value: CartFormatters.itemCount(totals.totalItems),
          ),
          const SizedBox(height: 8),
          _Row(label: 'Subtotal', value: CartFormatters.money(totals.subtotal)),
          const Divider(height: 24),
          _Row(
            label: 'Estimated total',
            value: CartFormatters.money(totals.estimatedTotal),
            emphasize: true,
          ),
          if (showEstimateNote) ...[
            const SizedBox(height: 8),
            Text(
              'Totals are calculated on device. Fake Store does not provide tax, shipping, or payment.',
              style: context.font14Regular?.copyWith(
                color: context.colors.textSecondaryColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize ? context.font16Bold : context.font16Regular;
    return Row(
      children: [
        Text(
          label,
          style: style?.copyWith(color: context.colors.textSecondaryColor),
        ),
        const Spacer(),
        Text(
          value,
          style: style?.copyWith(
            color: emphasize
                ? context.colors.primaryColor
                : context.colors.textPrimaryColor,
          ),
        ),
      ],
    );
  }
}
