import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_badge.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';

enum AppButtonVariant { primary, secondary, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.expand = true,
    this.loading = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
  }) : variant = AppButtonVariant.ghost;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    void handlePress() {
      AppHaptics.light();
      onPressed?.call();
    }

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? context.colors.onPrimaryColor
                  : context.colors.primaryColor,
            ),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(label),
        ],
      ],
    );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        expand ? const Size(double.infinity, 54) : const Size(0, 44),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: expand ? AppSpacing.lg : AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
    );

    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: enabled ? handlePress : null,
        style: style,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: enabled ? handlePress : null,
        style: style,
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: enabled ? handlePress : null,
        style: style,
        child: child,
      ),
    };

    if (expand) return button;
    return Align(alignment: AlignmentDirectional.centerStart, child: button);
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    Widget button = Material(
      color: context.colors.cardColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed == null
            ? null
            : () {
                AppHaptics.selection();
                onPressed?.call();
              },
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: context.colors.textPrimaryColor),
        ),
      ),
    );
    button = AppCountBadge(count: badgeCount, child: button);
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class AppAddToCartButton extends StatefulWidget {
  const AppAddToCartButton({
    super.key,
    required this.onPressed,
    this.label = 'Add to cart',
  });

  final Future<void> Function() onPressed;
  final String label;

  @override
  State<AppAddToCartButton> createState() => _AppAddToCartButtonState();
}

class _AppAddToCartButtonState extends State<AppAddToCartButton> {
  var _busy = false;
  var _added = false;

  Future<void> _handle() async {
    if (_busy) return;
    setState(() => _busy = true);
    await widget.onPressed();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _added = true;
    });
    await Future<void>.delayed(AppAnimations.reveal);
    if (mounted) setState(() => _added = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppAnimations.medium,
      child: AppButton.primary(
        key: ValueKey(_added),
        label: _added ? 'Added' : widget.label,
        icon: _added ? Icons.check_rounded : Icons.shopping_bag_outlined,
        loading: _busy,
        onPressed: _busy ? null : _handle,
      ),
    );
  }
}
