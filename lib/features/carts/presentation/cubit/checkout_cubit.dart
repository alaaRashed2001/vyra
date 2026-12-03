import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';
import 'package:vyra/features/carts/domain/usecases/place_simulated_order_usecase.dart';
import 'package:vyra/features/carts/presentation/cubit/checkout_state.dart';
import 'package:vyra/features/users/domain/usecases/get_user_by_id_usecase.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({
    required PlaceSimulatedOrderUseCase placeSimulatedOrderUseCase,
    required GetUserByIdUseCase getUserByIdUseCase,
  }) : _placeSimulatedOrderUseCase = placeSimulatedOrderUseCase,
       _getUserByIdUseCase = getUserByIdUseCase,
       super(CheckoutState(snapshot: CartSnapshot.empty(userId: 0)));

  final PlaceSimulatedOrderUseCase _placeSimulatedOrderUseCase;
  final GetUserByIdUseCase _getUserByIdUseCase;

  Future<void> start({
    required CartSnapshot snapshot,
    required int userId,
  }) async {
    emit(CheckoutState(snapshot: snapshot, isPrefilling: userId > 0));
    if (userId <= 0) return;

    final result = await _getUserByIdUseCase(IdParams(userId));
    if (isClosed) return;
    result.fold((_) => emit(state.copyWith(isPrefilling: false)), (user) {
      emit(
        state.copyWith(
          isPrefilling: false,
          shipping: ShippingInfo(
            fullName: user.name.fullName,
            phone: user.phone,
            addressLine: '${user.address.number} ${user.address.street}',
            city: user.address.city,
            postalCode: user.address.zipcode,
            country: '',
          ),
        ),
      );
    });
  }

  void updateShipping(ShippingInfo shipping) {
    emit(state.copyWith(shipping: shipping, clearFieldError: true));
  }

  void updatePayment(PaymentInfo payment) {
    emit(state.copyWith(payment: payment, clearFieldError: true));
  }

  void next() {
    switch (state.step) {
      case CheckoutStep.review:
        if (!state.canContinueFromReview) return;
        emit(state.copyWith(step: CheckoutStep.shipping, clearFailure: true));
      case CheckoutStep.shipping:
        final error = state.shipping.validationMessage;
        if (error != null) {
          emit(state.copyWith(fieldError: error));
          return;
        }
        emit(
          state.copyWith(
            step: CheckoutStep.payment,
            clearFieldError: true,
            clearFailure: true,
          ),
        );
      case CheckoutStep.payment:
        final error = state.payment.validationMessage();
        if (error != null) {
          emit(state.copyWith(fieldError: error));
          return;
        }
        emit(
          state.copyWith(
            step: CheckoutStep.summary,
            clearFieldError: true,
            clearFailure: true,
          ),
        );
      case CheckoutStep.summary:
      case CheckoutStep.success:
        break;
    }
  }

  void back() {
    switch (state.step) {
      case CheckoutStep.shipping:
        emit(state.copyWith(step: CheckoutStep.review, clearFieldError: true));
      case CheckoutStep.payment:
        emit(
          state.copyWith(step: CheckoutStep.shipping, clearFieldError: true),
        );
      case CheckoutStep.summary:
        emit(state.copyWith(step: CheckoutStep.payment));
      case CheckoutStep.review:
      case CheckoutStep.success:
        break;
    }
  }

  Future<void> placeOrder() async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, clearFailure: true));

    final result = await _placeSimulatedOrderUseCase(
      CheckoutRequest(
        snapshot: state.snapshot,
        shipping: state.shipping,
        payment: state.payment,
      ),
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(isSubmitting: false, failure: failure)),
      (order) => emit(
        state.copyWith(
          isSubmitting: false,
          step: CheckoutStep.success,
          order: order,
          payment: const PaymentInfo(), // discard card details
        ),
      ),
    );
  }
}
