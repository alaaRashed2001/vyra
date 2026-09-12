import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/extension/text_style_extension.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primaryColor
              : context.colors.cardColor,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: selected
                ? context.colors.primaryColor
                : context.colors.borderColor,
          ),
        ),
        child: Text(
          label,
          style: context.font14Bold?.copyWith(
            color: selected
                ? context.colors.onPrimaryColor
                : context.colors.textPrimaryColor,
          ),
        ),
      ),
    );
  }
}

class AppChipRow extends StatelessWidget {
  const AppChipRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.leadingLabel = 'All',
  });

  final List<String> labels;
  final String? selected;
  final ValueChanged<String?> onSelected;
  final String leadingLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.page,
        ),
        children: [
          AppFilterChip(
            label: leadingLabel,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: AppSpacing.xs),
          ...labels.map((label) {
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: AppFilterChip(
                label: label,
                selected: selected == label,
                onTap: () => onSelected(label),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class AppCategoryCard extends StatelessWidget {
  const AppCategoryCard({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.grid_view_outlined,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.cardColor,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.colors.surfaceMutedColor,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(icon, size: 18, color: context.colors.accentColor),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.font14Bold?.copyWith(
                color: context.colors.textPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppCategoryTile extends StatelessWidget {
  const AppCategoryTile({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.grid_view_outlined,
    this.subtitle,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: context.colors.cardColor,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.colors.surfaceMutedColor,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(icon, color: context.colors.accentColor),
            ),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.font16Bold?.copyWith(
                color: context.colors.textPrimaryColor,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.font14Regular,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceMutedColor,
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        label,
        style: context.overline?.copyWith(
          color: context.colors.textSecondaryColor,
        ),
      ),
    );
  }
}
