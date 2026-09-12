import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/features/carts/data/datasources/cart_local_data_source.dart';
import 'package:vyra/features/carts/data/datasources/cart_remote_data_source.dart';
import 'package:vyra/features/carts/data/models/cart_model.dart';
import 'package:vyra/features/carts/domain/entities/active_cart_session.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl({
    required CartRemoteDataSource remoteDataSource,
    required CartLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo;

  final CartRemoteDataSource _remoteDataSource;
  final CartLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Cart>>> getCarts(CartQueryParams params) {
    return _guard(() async {
      final models = await _remoteDataSource.getCarts(params);
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, Cart>> getCartById(int id) {
    return _guard(() async {
      final model = await _remoteDataSource.getCartById(id);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<Cart>>> getUserCarts(int userId) {
    return _guard(() async {
      final models = await _remoteDataSource.getUserCarts(userId);
      await _localDataSource.cacheUserCarts(userId, models);
      return models.map((model) => model.toEntity()).toList();
    }, orElse: () => _cachedUserCarts(userId));
  }

  @override
  Future<Either<Failure, Cart>> addCart(CartWriteParams params) {
    return _guard(() async {
      final model = await _remoteDataSource.addCart(params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, Cart>> updateCart(CartWriteParams params) {
    if (params.id == null) {
      return Future.value(const Left(ValidationFailure('Cart id is required')));
    }
    return _guard(() async {
      final model = await _remoteDataSource.updateCart(params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, Cart>> deleteCart(int id) {
    return _guard(() async {
      final model = await _remoteDataSource.deleteCart(id);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, ActiveCartSession?>> getCachedActiveCart(
    int userId,
  ) async {
    try {
      final cached = await _localDataSource.getActiveCart(userId);
      if (cached == null) return const Right(null);
      return Right(
        ActiveCartSession(
          cart: cached.cart.toEntity(),
          locallyModified: cached.locallyModified,
        ),
      );
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveActiveCart({
    required Cart cart,
    required bool locallyModified,
  }) async {
    try {
      await _localDataSource.saveActiveCart(
        ActiveCartCache(
          cart: CartModel.fromEntity(cart),
          locallyModified: locallyModified,
        ),
      );
      return const Right(unit);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> clearCachedActiveCart(int userId) async {
    try {
      await _localDataSource.clearActiveCart(userId);
      return const Right(unit);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() action, {
    Future<Either<Failure, T>> Function()? orElse,
  }) async {
    if (!await _networkInfo.isConnected) {
      if (orElse != null) return orElse();
      return const Left(NetworkFailure());
    }

    try {
      return Right(await action());
    } on AppException catch (error) {
      if (orElse != null) {
        final fallback = await orElse();
        if (fallback.isRight()) return fallback;
      }
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Future<Either<Failure, List<Cart>>> _cachedUserCarts(int userId) async {
    try {
      final cached = await _localDataSource.getCachedUserCarts(userId);
      return Right(cached.map((model) => model.toEntity()).toList());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }
}
