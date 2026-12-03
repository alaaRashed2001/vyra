import 'package:equatable/equatable.dart';

/// Card details typed during checkout. Held in memory only: never persisted,
/// never sent anywhere, and discarded once the order is placed.
class PaymentInfo extends Equatable {
  const PaymentInfo({
    this.cardNumber = '',
    this.expiryDate = '',
    this.cardHolderName = '',
    this.cvvCode = '',
  });

  final String cardNumber;

  /// `MM/YY`
  final String expiryDate;
  final String cardHolderName;
  final String cvvCode;

  String get digits => cardNumber.replaceAll(RegExp(r'\D'), '');

  bool get _isAmex => digits.startsWith('34') || digits.startsWith('37');

  /// Safe-to-display description, e.g. `Card •••• 4242`.
  String get maskedLabel {
    final d = digits;
    return d.length < 4 ? 'Card' : 'Card •••• ${d.substring(d.length - 4)}';
  }

  bool get isCardNumberValid => _passesLuhn(digits);

  bool isExpiryValid({DateTime? now}) =>
      _isFutureExpiry(expiryDate, now ?? DateTime.now());

  bool get isCvvValid => cvvCode.length == (_isAmex ? 4 : 3);

  String? validationMessage({DateTime? now}) {
    if (cardHolderName.trim().isEmpty) return 'Cardholder name is required';
    if (!isCardNumberValid) return 'Enter a valid card number';
    if (!isExpiryValid(now: now)) return 'Enter a valid expiry date (MM/YY)';
    if (!isCvvValid) return 'Enter a valid security code';
    return null;
  }

  PaymentInfo copyWith({
    String? cardNumber,
    String? expiryDate,
    String? cardHolderName,
    String? cvvCode,
  }) {
    return PaymentInfo(
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      cvvCode: cvvCode ?? this.cvvCode,
    );
  }

  static bool _passesLuhn(String d) {
    if (d.length < 12 || d.length > 19) return false;
    var sum = 0;
    for (var i = 0; i < d.length; i++) {
      var n = int.parse(d[d.length - 1 - i]);
      if (i.isOdd) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
    }
    return sum % 10 == 0;
  }

  static bool _isFutureExpiry(String value, DateTime now) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value);
    if (match == null) return false;
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return false;
    // Valid through the last day of the expiry month.
    return DateTime(year, month + 1).isAfter(now);
  }

  @override
  List<Object?> get props => [cardNumber, expiryDate, cardHolderName, cvvCode];
}
