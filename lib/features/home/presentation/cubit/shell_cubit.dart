import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/routing/shell_tab.dart';

export 'package:vyra/core/routing/shell_tab.dart';

class ShellCubit extends Cubit<ShellTab> {
  ShellCubit([super.initial = ShellTab.home]);

  static const Set<ShellTab> protectedTabs = {ShellTab.cart, ShellTab.profile};

  void selectTab(ShellTab tab) {
    if (state == tab) return;
    emit(tab);
  }
}
