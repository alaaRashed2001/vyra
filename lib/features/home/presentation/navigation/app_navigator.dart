import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/home/presentation/cubit/shell_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';

class AppNavigator {
  AppNavigator._();

  static void openTab(BuildContext context, ShellTab tab, {String? category}) {
    AppHaptics.selection();
    final products = _maybeRead<ProductsCubit>(context);
    if (category != null) {
      products?.selectCategory(category);
    }
    final shell = _maybeRead<ShellCubit>(context);
    if (shell != null) {
      shell.selectTab(category == null ? tab : ShellTab.products);
      return;
    }
    context.pushNamed(
      category == null ? Routes.shellPath(tab) : Routes.categoryPath(category),
    );
  }

  static T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } catch (_) {
      return null;
    }
  }
}
