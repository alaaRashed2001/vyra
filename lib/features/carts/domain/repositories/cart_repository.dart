import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/carts/domain/entities/active_cart_session.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';

abstract class CartRepository {
  Future<Either<Failure, List<Cart>>> getCarts(CartQueryParams params);

  Future<Either<Failure, Cart>> getCartById(int id);

  Future<Either<Failure, List<Cart>>> getUserCarts(int userId);

  Future<Either<Failure, Cart>> addCart(CartWriteParams params);

  Future<Either<Failure, Cart>> updateCart(CartWriteParams params);

  Future<Either<Failure, Cart>> deleteCart(int id);

  Future<Either<Failure, ActiveCartSession?>> getCachedActiveCart(int userId);

  Future<Either<Failure, Unit>> saveActiveCart({
    required Cart cart,
    required bool locallyModified,
  });

  Future<Either<Failure, Unit>> clearCachedActiveCart(int userId);
}
