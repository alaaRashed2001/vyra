import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/tokens/app_breakpoints.dart';

class AppPageBody extends StatelessWidget {
  const AppPageBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppBreakpoints.contentMaxWidth(width),
            ),
            child: child,
          ),
        );
      },
    );
  }
}
