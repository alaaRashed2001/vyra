import 'package:flutter_test/flutter_test.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';

void main() {
  final now = DateTime(2026, 12, 3);
  const valid = PaymentInfo(
    cardNumber: '4242 4242 4242 4242',
    expiryDate: '12/26',
    cardHolderName: 'ALAA',
    cvvCode: '123',
  );

  test('valid card passes and is masked', () {
    expect(valid.validationMessage(now: now), isNull);
    expect(valid.maskedLabel, 'Card •••• 4242');
  });

  test('rejects bad Luhn, expired, and wrong CVV length', () {
    expect(
      valid.copyWith(cardNumber: '4242 4242 4242 4241').validationMessage(),
      'Enter a valid card number',
    );
    expect(
      valid.copyWith(expiryDate: '11/26').validationMessage(now: now),
      'Enter a valid expiry date (MM/YY)',
    );
    expect(
      valid.copyWith(cvvCode: '12').validationMessage(now: now),
      'Enter a valid security code',
    );
  });

  test('amex needs a 4-digit CVV', () {
    const amex = PaymentInfo(
      cardNumber: '3782 822463 10005',
      expiryDate: '12/30',
      cardHolderName: 'A',
      cvvCode: '1234',
    );
    expect(amex.validationMessage(now: now), isNull);
    expect(amex.copyWith(cvvCode: '123').isCvvValid, isFalse);
  });
}
