import 'package:get_it/get_it.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/carts/data/datasources/cart_local_data_source.dart';
import 'package:vyra/features/carts/data/datasources/cart_remote_data_source.dart';
import 'package:vyra/features/carts/data/repositories/cart_repository_impl.dart';
import 'package:vyra/features/carts/domain/checkout/checkout_processor.dart';
import 'package:vyra/features/carts/domain/checkout/simulated_checkout_processor.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';
import 'package:vyra/features/carts/domain/usecases/add_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/delete_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_cart_details_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_carts_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_user_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_user_carts_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/place_simulated_order_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/resolve_cart_products_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/update_cart_usecase.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/checkout_cubit.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';
import 'package:vyra/features/users/domain/usecases/get_user_by_id_usecase.dart';

void registerCartsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<CartRemoteDataSource>(
      () => CartRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<CartLocalDataSource>(
      () => CartLocalDataSourceImpl(sl<LocalStorage>()),
    )
    ..registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(
        remoteDataSource: sl<CartRemoteDataSource>(),
        localDataSource: sl<CartLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton<CheckoutProcessor>(
      () => const SimulatedCheckoutProcessor(),
    )
    ..registerLazySingleton(() => GetCartsUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => GetCartDetailsUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => GetUserCartsUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => GetUserCartUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => AddCartUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => UpdateCartUseCase(sl<CartRepository>()))
    ..registerLazySingleton(() => DeleteCartUseCase(sl<CartRepository>()))
    ..registerLazySingleton(
      () => ResolveCartProductsUseCase(sl<GetProductsUseCase>()),
    )
    ..registerLazySingleton(
      () => PlaceSimulatedOrderUseCase(sl<CheckoutProcessor>()),
    )
    ..registerLazySingleton(
      () => CartCubit(
        cartRepository: sl<CartRepository>(),
        getCartsUseCase: sl<GetCartsUseCase>(),
        getUserCartUseCase: sl<GetUserCartUseCase>(),
        getCartDetailsUseCase: sl<GetCartDetailsUseCase>(),
        addCartUseCase: sl<AddCartUseCase>(),
        updateCartUseCase: sl<UpdateCartUseCase>(),
        deleteCartUseCase: sl<DeleteCartUseCase>(),
        resolveCartProductsUseCase: sl<ResolveCartProductsUseCase>(),
      ),
    )
    ..registerFactory(
      () => CheckoutCubit(
        placeSimulatedOrderUseCase: sl<PlaceSimulatedOrderUseCase>(),
        getUserByIdUseCase: sl<GetUserByIdUseCase>(),
      ),
    );
}
