import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/response_parser.dart';
import 'package:vyra/features/products/data/models/product_model.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts(ProductQueryParams params);

  Future<ProductModel> getProductById(int id);

  Future<List<String>> getCategories();

  Future<List<ProductModel>> getProductsByCategory(String category);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ProductModel>> getProducts(ProductQueryParams params) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.products,
      queryParameters: {
        if (params.limit != null) 'limit': params.limit,
        if (params.sort != null) 'sort': params.sort,
      },
    );
    return _mapProducts(response.data);
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.product(id));
    return ProductModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<List<String>> getCategories() async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.productCategories,
    );
    return ResponseParser.stringList(response.data);
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.productsByCategory(category),
    );
    return _mapProducts(response.data);
  }

  List<ProductModel> _mapProducts(dynamic data) {
    return ResponseParser.objectList(data).map(ProductModel.fromJson).toList();
  }
}
