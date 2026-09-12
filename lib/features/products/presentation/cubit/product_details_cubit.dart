import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/usecases/get_product_details_usecase.dart';
import 'package:vyra/features/products/domain/usecases/recently_viewed_usecases.dart';
import 'package:vyra/features/products/presentation/cubit/product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({
    required GetProductDetailsUseCase getProductDetailsUseCase,
    required AddRecentlyViewedUseCase addRecentlyViewedUseCase,
  }) : _getProductDetailsUseCase = getProductDetailsUseCase,
       _addRecentlyViewedUseCase = addRecentlyViewedUseCase,
       super(const ProductDetailsInitial());

  final GetProductDetailsUseCase _getProductDetailsUseCase;
  final AddRecentlyViewedUseCase _addRecentlyViewedUseCase;

  Future<void> load(int productId, {Product? preview}) async {
    emit(ProductDetailsLoading(preview: preview));
    await _addRecentlyViewedUseCase(IdParams(productId));
    if (isClosed) return;
    final result = await _getProductDetailsUseCase(IdParams(productId));
    if (isClosed) return;
    result.fold(
      (failure) => emit(ProductDetailsFailure(failure, preview: preview)),
      (product) => emit(ProductDetailsLoaded(product)),
    );
  }

  Future<void> retry(int productId, {Product? preview}) {
    return load(productId, preview: preview);
  }
}
