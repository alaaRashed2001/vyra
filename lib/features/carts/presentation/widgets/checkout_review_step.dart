import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_formatters.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_totals_card.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_chrome.dart';

class CheckoutReviewStep extends StatelessWidget {
  const CheckoutReviewStep({super.key, required this.snapshot});

  final CartSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const CheckoutStepHeader(
          stepIndex: 0,
          title: 'Review order',
          subtitle: 'Confirm the items in your cart before continuing.',
        ),
        const SizedBox(height: 20),
        ...snapshot.lines.map((line) => _ReviewLine(line: line)),
        const SizedBox(height: 12),
        CartTotalsCard(totals: snapshot.totals),
      ],
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.font16Bold?.copyWith(
                    color: context.colors.textPrimaryColor,
                  ),
                ),
                Text(
                  'Qty ${line.quantity}',
                  style: context.font14Regular?.copyWith(
                    color: context.colors.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            CartFormatters.money(line.lineTotal),
            style: context.font16Bold?.copyWith(
              color: context.colors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
