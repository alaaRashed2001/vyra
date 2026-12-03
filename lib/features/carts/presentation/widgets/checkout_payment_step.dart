import 'package:flutter/material.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_chrome.dart';

class CheckoutPaymentStep extends StatefulWidget {
  const CheckoutPaymentStep({
    super.key,
    required this.payment,
    required this.onChanged,
    this.fieldError,
  });

  final PaymentInfo payment;
  final ValueChanged<PaymentInfo> onChanged;
  final String? fieldError;

  @override
  State<CheckoutPaymentStep> createState() => _CheckoutPaymentStepState();
}

class _CheckoutPaymentStepState extends State<CheckoutPaymentStep> {
  final _formKey = GlobalKey<FormState>();

  // Live values drive the card face; the cubit holds the same data for the
  // Continue button's validation and survives going back a step.
  late PaymentInfo _payment = widget.payment;
  var _showBack = false;

  void _onModelChange(CreditCardModel model) {
    final next = PaymentInfo(
      cardNumber: model.cardNumber,
      expiryDate: model.expiryDate,
      cardHolderName: model.cardHolderName,
      cvvCode: model.cvvCode,
    );
    // Flip to the back while the CVV field has focus.
    setState(() {
      _payment = next;
      _showBack = model.isCvvFocused;
    });
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyle = (context.font16Bold ?? const TextStyle()).copyWith(
      color: colors.onPrimaryColor,
      fontFamily: 'monospace',
      letterSpacing: 1.5,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const CheckoutStepHeader(
          stepIndex: 2,
          title: 'Payment',
          subtitle: 'Demo only: card details stay on this device.',
        ),
        const SizedBox(height: 20),
        CreditCardWidget(
          cardNumber: _payment.cardNumber,
          expiryDate: _payment.expiryDate,
          cardHolderName: _payment.cardHolderName,
          cvvCode: _payment.cvvCode,
          showBackView: _showBack,
          isHolderNameVisible: true,
          obscureCardNumber: false,
          obscureCardCvv: true,
          cardBgColor: colors.primaryColor,
          textStyle: textStyle,
          labelCardHolder: 'CARDHOLDER',
          isSwipeGestureEnabled: false,
          onCreditCardWidgetChange: (_) {},
        ),
        CreditCardForm(
          formKey: _formKey,
          cardNumber: _payment.cardNumber,
          expiryDate: _payment.expiryDate,
          cardHolderName: _payment.cardHolderName,
          cvvCode: _payment.cvvCode,
          onCreditCardModelChange: _onModelChange,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          isCardHolderNameUpperCase: true,
          inputConfiguration: const InputConfiguration(
            cardNumberDecoration: InputDecoration(
              labelText: 'Card number',
              hintText: 'XXXX XXXX XXXX XXXX',
            ),
            expiryDateDecoration: InputDecoration(
              labelText: 'Expiry date',
              hintText: 'MM/YY',
            ),
            cvvCodeDecoration: InputDecoration(
              labelText: 'CVV',
              hintText: 'XXX',
            ),
            cardHolderDecoration: InputDecoration(labelText: 'Cardholder name'),
          ),
          obscureCvv: true,
          cardNumberValidator: (value) =>
              PaymentInfo(cardNumber: value ?? '').isCardNumberValid
              ? null
              : 'Enter a valid card number',
          expiryDateValidator: (value) =>
              PaymentInfo(expiryDate: value ?? '').isExpiryValid()
              ? null
              : 'Enter a valid expiry date (MM/YY)',
          cvvValidator: (value) =>
              _payment.copyWith(cvvCode: value ?? '').isCvvValid
              ? null
              : 'Enter a valid security code',
        ),
        if (widget.fieldError != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.fieldError!,
            style: context.font14Regular?.copyWith(
              color: colors.inputErrorBorderColor,
            ),
          ),
        ],
      ],
    );
  }
}
