import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/checkout_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/checkout_state.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_payment_step.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_review_step.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_shipping_step.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_success_step.dart';
import 'package:vyra/features/carts/presentation/widgets/checkout_summary_step.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (previous, current) {
        return previous.step != CheckoutStep.success &&
            current.step == CheckoutStep.success;
      },
      listener: (context, state) {
        context.read<CartCubit>().clear();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.colors.backgroundColor,
          appBar: AppBar(
            title: const Text('Checkout'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (state.step == CheckoutStep.review ||
                    state.step == CheckoutStep.success) {
                  context.pop();
                  return;
                }
                context.read<CheckoutCubit>().back();
              },
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final offset = Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: offset, child: child),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(state.step),
                    child: switch (state.step) {
                      CheckoutStep.review => CheckoutReviewStep(
                        snapshot: state.snapshot,
                      ),
                      CheckoutStep.shipping => CheckoutShippingStep(
                        shipping: state.shipping,
                        fieldError: state.fieldError,
                        isPrefilling: state.isPrefilling,
                        onChanged: context.read<CheckoutCubit>().updateShipping,
                      ),
                      CheckoutStep.payment => CheckoutPaymentStep(
                        payment: state.payment,
                        fieldError: state.fieldError,
                        onChanged: context.read<CheckoutCubit>().updatePayment,
                      ),
                      CheckoutStep.summary => CheckoutSummaryStep(
                        snapshot: state.snapshot,
                        shipping: state.shipping,
                        payment: state.payment,
                      ),
                      CheckoutStep.success => CheckoutSuccessStep(
                        order: state.order!,
                        onDone: () => context.pop(),
                      ),
                    },
                  ),
                ),
              ),
              if (state.step != CheckoutStep.success)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      children: [
                        if (state.failure != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              state.failure!.message,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        AppButton.primary(
                          label: state.isSubmitting
                              ? 'Placing order…'
                              : state.step == CheckoutStep.summary
                              ? 'Place demo order'
                              : 'Continue',
                          loading: state.isSubmitting,
                          onPressed:
                              state.isSubmitting ||
                                  (state.step == CheckoutStep.review &&
                                      !state.canContinueFromReview)
                              ? null
                              : () {
                                  final cubit = context.read<CheckoutCubit>();
                                  if (state.step == CheckoutStep.summary) {
                                    cubit.placeOrder();
                                    return;
                                  }
                                  cubit.next();
                                },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
