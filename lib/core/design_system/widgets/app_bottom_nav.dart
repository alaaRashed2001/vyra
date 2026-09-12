import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/tokens/app_shadows.dart';
import 'package:vyra/core/design_system/widgets/app_badge.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';
import 'package:vyra/core/routing/shell_tab.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selected,
    required this.cartCount,
    required this.onSelected,
  });

  final ShellTab selected;
  final int cartCount;
  final ValueChanged<ShellTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.cardColor,
        boxShadow: AppShadows.bar(context.colors),
      ),
      child: NavigationBar(
        selectedIndex: selected.index,
        animationDuration: AppAnimations.medium,
        onDestinationSelected: (index) {
          AppHaptics.selection();
          onSelected(ShellTab.values[index]);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Products',
          ),
          const NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: AppCountBadge(
              count: cartCount,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: AppCountBadge(
              count: cartCount,
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
