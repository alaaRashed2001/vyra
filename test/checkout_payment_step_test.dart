import 'package:flutter/material.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vyra/core/design_system/theme_data/app_theme.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_payment_step.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('typing updates the card live and CVV focus flips it', (
    tester,
  ) async {
    PaymentInfo? latest;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CheckoutPaymentStep(
            payment: const PaymentInfo(),
            onChanged: (value) => latest = value,
          ),
        ),
      ),
    );

    CreditCardWidget card() =>
        tester.widget<CreditCardWidget>(find.byType(CreditCardWidget));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Card number'),
      '4242424242424242',
    );
    await tester.pump();
    expect(card().cardNumber, '4242 4242 4242 4242');
    expect(latest?.digits, '4242424242424242');
    expect(card().showBackView, isFalse);

    await tester.tap(find.widgetWithText(TextFormField, 'CVV'));
    await tester.pump();
    expect(card().showBackView, isTrue);

    await tester.enterText(find.widgetWithText(TextFormField, 'CVV'), '123');
    await tester.pump();
    expect(latest?.cvvCode, '123');
    await tester.pumpAndSettle();
  });
}
