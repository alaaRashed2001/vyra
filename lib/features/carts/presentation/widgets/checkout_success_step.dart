import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_formatters.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_chrome.dart';

class CheckoutSuccessStep extends StatelessWidget {
  const CheckoutSuccessStep({
    super.key,
    required this.order,
    required this.onDone,
  });

  final CheckoutOrder order;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        children: [
          const CheckoutStepHeader(
            stepIndex: 3,
            title: 'Order confirmed',
            subtitle: 'Demo only — nothing was charged.',
          ),
          const Spacer(),
          const CheckoutSuccessAnimation(),
          const SizedBox(height: AppSpacing.xl),
          Text(
            order.reference,
            style: context.font18Bold?.copyWith(
              color: context.colors.primaryColor,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Estimated total ${CartFormatters.money(order.totals.estimatedTotal)}',
            style: context.font16Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          const Spacer(),
          AppButton.primary(label: 'Done', onPressed: onDone),
        ],
      ),
    );
  }
}
