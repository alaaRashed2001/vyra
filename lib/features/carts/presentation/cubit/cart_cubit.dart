import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_calculator.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';
import 'package:vyra/features/carts/domain/usecases/add_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/delete_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_cart_details_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_carts_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/get_user_cart_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/resolve_cart_products_usecase.dart';
import 'package:vyra/features/carts/domain/usecases/update_cart_usecase.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_state.dart';
import 'package:vyra/features/products/domain/entities/product.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({
    required CartRepository cartRepository,
    required GetCartsUseCase getCartsUseCase,
    required GetUserCartUseCase getUserCartUseCase,
    required GetCartDetailsUseCase getCartDetailsUseCase,
    required AddCartUseCase addCartUseCase,
    required UpdateCartUseCase updateCartUseCase,
    required DeleteCartUseCase deleteCartUseCase,
    required ResolveCartProductsUseCase resolveCartProductsUseCase,
  }) : _cartRepository = cartRepository,
       _getCartsUseCase = getCartsUseCase,
       _getUserCartUseCase = getUserCartUseCase,
       _getCartDetailsUseCase = getCartDetailsUseCase,
       _addCartUseCase = addCartUseCase,
       _updateCartUseCase = updateCartUseCase,
       _deleteCartUseCase = deleteCartUseCase,
       _resolveCartProductsUseCase = resolveCartProductsUseCase,
       super(const CartInitial());

  final CartRepository _cartRepository;
  final GetCartsUseCase _getCartsUseCase;
  final GetUserCartUseCase _getUserCartUseCase;
  final GetCartDetailsUseCase _getCartDetailsUseCase;
  final AddCartUseCase _addCartUseCase;
  final UpdateCartUseCase _updateCartUseCase;
  final DeleteCartUseCase _deleteCartUseCase;
  final ResolveCartProductsUseCase _resolveCartProductsUseCase;

  int _userId = 0;
  Cart _cart = Cart.empty(userId: 0);
  Map<int, Product> _products = {};
  bool _locallyModified = false;
  Future<void> _queue = Future.value();

  CartSnapshot get snapshot =>
      CartCalculator.snapshot(cart: _cart, products: _products);

  Future<void> load({required int userId, bool forceRefresh = false}) async {
    _userId = userId;
    if (state is! CartLoaded) {
      emit(const CartLoading());
    } else {
      emit(
        (state as CartLoaded).copyWith(isRefreshing: true, clearNotice: true),
      );
    }

    await _resolveProducts();
    if (isClosed) return;

    final local = await _readLocalSession();
    final remoteResult = await _fetchRemoteCart(
      preferDetails: forceRefresh && _cart.isRemote,
    );
    if (isClosed) return;

    final remote = remoteResult.cart;
    final localModified = local?.locallyModified ?? false;

    if (forceRefresh && !localModified && remote != null) {
      _cart = remote;
      _locallyModified = false;
    } else if (local != null) {
      _cart = local.cart.copyWith(
        id: local.cart.id > 0 ? local.cart.id : remote?.id,
        userId: userId,
      );
      _locallyModified = local.locallyModified;
    } else if (remote != null) {
      _cart = remote;
      _locallyModified = false;
    } else {
      emit(CartFailure(remoteResult.failure ?? const UnexpectedFailure()));
      return;
    }

    await _persist();
    _emitLoaded();
  }

  Future<void> retry() => load(userId: _userId);

  Future<void> refresh() => load(userId: _userId, forceRefresh: true);

  Future<void> addProduct(Product product, {required int userId}) {
    _products[product.id] = product;
    return _mutate((cart) {
      final current = _quantityOf(cart, product.id);
      return CartCalculator.withQuantity(
        cart: cart,
        productId: product.id,
        quantity: current + 1,
      );
    }, userId: userId);
  }

  Future<void> setQuantity(int productId, int quantity) {
    return _mutate((cart) {
      return CartCalculator.withQuantity(
        cart: cart,
        productId: productId,
        quantity: quantity.clamp(0, 99),
      );
    }, userId: _userId);
  }

  Future<void> increment(int productId) {
    return setQuantity(productId, _quantityOf(_cart, productId) + 1);
  }

  Future<void> decrement(int productId) {
    return setQuantity(productId, _quantityOf(_cart, productId) - 1);
  }

  Future<void> removeItem(int productId) {
    return _mutate((cart) {
      return CartCalculator.withoutProduct(cart: cart, productId: productId);
    }, userId: _userId);
  }

  Future<void> restoreItem({required int productId, required int quantity}) {
    return _mutate((cart) {
      return CartCalculator.withQuantity(
        cart: cart,
        productId: productId,
        quantity: quantity,
      );
    }, userId: _userId);
  }

  Future<void> clear() {
    return _mutate(
      (cart) => Cart.empty(userId: cart.userId).copyWith(id: cart.id),
      userId: _userId,
      deleteIfEmpty: true,
      notice: 'Cart cleared',
    );
  }

  Future<void> _mutate(
    Cart Function(Cart cart) transform, {
    required int userId,
    bool deleteIfEmpty = false,
    String? notice,
  }) {
    if (state is CartLoaded && _userId == userId) {
      final previous = _cart;
      _cart = transform(_cart).copyWith(userId: userId);
      _locallyModified = true;
      _emitLoaded(notice: notice, isSyncing: true);
      _queue = _queue.catchError((_) {}).then((_) async {
        if (isClosed) return;
        await _persist();
        await _syncRemote(previous: previous, deleteIfEmpty: deleteIfEmpty);
      });
      return _queue;
    }

    _queue = _queue.catchError((_) {}).then((_) async {
      await load(userId: userId);
      if (isClosed) return;
      final previous = _cart;
      _userId = userId;
      _cart = transform(_cart).copyWith(userId: userId);
      _locallyModified = true;
      _emitLoaded(notice: notice, isSyncing: true);
      await _persist();
      await _syncRemote(previous: previous, deleteIfEmpty: deleteIfEmpty);
    });
    return _queue;
  }

  Future<void> _syncRemote({
    required Cart previous,
    bool deleteIfEmpty = false,
  }) async {
    final writeParams = CartWriteParams(
      id: _cart.id > 0 ? _cart.id : null,
      userId: _userId,
      date: _cart.date,
      products: _cart.products,
    );

    if (_cart.isEmpty && deleteIfEmpty && previous.isRemote) {
      final result = await _deleteCartUseCase(IdParams(previous.id));
      if (isClosed) return;
      result.fold(
        (failure) => _emitLoaded(notice: failure.message, isSyncing: false),
        (_) {
          _cart = Cart.empty(userId: _userId);
          _emitLoaded(isSyncing: false);
        },
      );
      await _persist();
      return;
    }

    if (_cart.isRemote) {
      final result = await _updateCartUseCase(writeParams);
      if (isClosed) return;
      result.fold(
        (failure) => _emitLoaded(notice: failure.message, isSyncing: false),
        (remote) {
          if (remote.id > 0) {
            _cart = _cart.copyWith(id: remote.id);
          }
          _emitLoaded(isSyncing: false);
        },
      );
    } else if (_cart.products.isNotEmpty) {
      final result = await _addCartUseCase(writeParams);
      if (isClosed) return;
      result.fold(
        (failure) => _emitLoaded(notice: failure.message, isSyncing: false),
        (remote) {
          if (remote.id > 0) {
            _cart = _cart.copyWith(id: remote.id);
          }
          _emitLoaded(isSyncing: false);
        },
      );
    } else {
      _emitLoaded(isSyncing: false);
    }
    await _persist();
  }

  Future<void> _resolveProducts() async {
    final result = await _resolveCartProductsUseCase(const NoParams());
    result.fold((_) {}, (products) => _products = products);
  }

  Future<({Cart cart, bool locallyModified})?> _readLocalSession() async {
    final result = await _cartRepository.getCachedActiveCart(_userId);
    return result.fold((_) => null, (session) {
      if (session == null) return null;
      return (cart: session.cart, locallyModified: session.locallyModified);
    });
  }

  Future<({Cart? cart, Failure? failure})> _fetchRemoteCart({
    required bool preferDetails,
  }) async {
    if (_userId <= 0) {
      return (cart: Cart.empty(userId: _userId), failure: null);
    }

    if (preferDetails && _cart.isRemote) {
      final details = await _getCartDetailsUseCase(IdParams(_cart.id));
      final detailed = details.fold<Cart?>((_) => null, (value) => value);
      if (detailed != null) {
        return (cart: detailed, failure: null);
      }
    }

    final userCart = await _getUserCartUseCase(IdParams(_userId));
    final fromUser = userCart.fold<Cart?>((_) => null, (value) => value);
    if (fromUser != null) {
      return (cart: fromUser, failure: null);
    }

    final allCarts = await _getCartsUseCase(const CartQueryParams());
    return allCarts.fold((failure) => (cart: null, failure: failure), (carts) {
      final owned = carts.where((cart) => cart.userId == _userId).toList();
      if (owned.isEmpty) {
        return (cart: Cart.empty(userId: _userId), failure: null);
      }
      owned.sort((left, right) => right.date.compareTo(left.date));
      return (cart: owned.first, failure: null);
    });
  }

  Future<void> _persist() {
    return _cartRepository.saveActiveCart(
      cart: _cart,
      locallyModified: _locallyModified,
    );
  }

  int _quantityOf(Cart cart, int productId) {
    return cart.products
        .where((item) => item.productId == productId)
        .fold<int>(0, (sum, item) => sum + item.quantity);
  }

  void _emitLoaded({String? notice, bool isSyncing = false}) {
    if (isClosed) return;
    emit(CartLoaded(snapshot: snapshot, isSyncing: isSyncing, notice: notice));
  }
}
