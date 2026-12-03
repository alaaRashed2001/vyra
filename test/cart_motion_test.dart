import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyra/core/design_system/widgets/app_double_tap_like.dart';
import 'package:vyra/core/design_system/widgets/app_fly_to_cart.dart';

void main() {
  testWidgets('double tap calls onLike and the heart animation settles', (
    tester,
  ) async {
    var likes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppDoubleTapLike(
          onLike: () => likes++,
          child: const SizedBox(width: 200, height: 200),
        ),
      ),
    );
    final center = tester.getCenter(find.byType(AppDoubleTapLike));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump();
    expect(likes, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('fly to cart completes and removes its overlay entry', (
    tester,
  ) async {
    final from = GlobalKey();
    final to = GlobalKey();
    var landed = false;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            ctx = context;
            return Column(
              children: [
                SizedBox(key: from, width: 50, height: 50),
                const SizedBox(height: 300),
                SizedBox(key: to, width: 24, height: 24),
              ],
            );
          },
        ),
      ),
    );
    AppFlyToCart.launch(
      ctx,
      from: from,
      to: to,
      child: const ColoredBox(color: Colors.red),
    ).then((_) => landed = true);
    await tester.pump();
    expect(find.byType(ColoredBox), findsWidgets);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(landed, isTrue);
  });
}
