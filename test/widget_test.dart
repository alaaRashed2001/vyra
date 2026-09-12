import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyra/core/widgets/feature_placeholder_page.dart';

void main() {
  testWidgets('foundation placeholder renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FeaturePlaceholderPage(title: 'Vyra'),
      ),
    );

    expect(find.text('Vyra'), findsOneWidget);
    expect(find.text('Vyra foundation is ready'), findsOneWidget);
  });
}
