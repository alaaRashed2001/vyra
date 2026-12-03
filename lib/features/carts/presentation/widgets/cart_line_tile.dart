import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_formatters.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_quantity_stepper.dart';

class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('cart-${line.productId}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: context.colors.inputErrorBorderColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Material(
        color: context.colors.cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _LineImage(url: line.imageUrl),
              const SizedBox(width: 12),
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
                    const SizedBox(height: 4),
                    Text(
                      CartFormatters.money(line.unitPrice),
                      style: context.font14Regular?.copyWith(
                        color: context.colors.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CartQuantityStepper(
                          quantity: line.quantity,
                          onIncrement: onIncrement,
                          onDecrement: onDecrement,
                        ),
                        const Spacer(),
                        Text(
                          CartFormatters.money(line.lineTotal),
                          style: context.font16Bold?.copyWith(
                            color: context.colors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineImage extends StatelessWidget {
  const _LineImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.iconBackgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: url.isEmpty
            ? Icon(
                Icons.image_not_supported_outlined,
                color: context.colors.textSecondaryColor,
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.image_not_supported_outlined,
                    color: context.colors.textSecondaryColor,
                  ),
                ),
              ),
      ),
    );
  }
}
