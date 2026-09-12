import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_rating.dart';

class ProductRatingModel {
  const ProductRatingModel({required this.rate, required this.count});

  final double rate;
  final int count;

  factory ProductRatingModel.fromJson(Map<String, dynamic> json) {
    return ProductRatingModel(
      rate: JsonParser.asDouble(json['rate']),
      count: JsonParser.asInt(json['count']),
    );
  }

  factory ProductRatingModel.fromEntity(ProductRating entity) {
    return ProductRatingModel(rate: entity.rate, count: entity.count);
  }

  Map<String, dynamic> toJson() => {'rate': rate, 'count': count};

  ProductRating toEntity() => ProductRating(rate: rate, count: count);
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final ProductRatingModel rating;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: JsonParser.asInt(json['id']),
      title: JsonParser.asString(json['title']),
      price: JsonParser.asDouble(json['price']),
      description: JsonParser.asString(json['description']),
      category: JsonParser.asString(json['category']),
      image: JsonParser.asString(json['image']),
      rating: ProductRatingModel.fromJson(JsonParser.asMap(json['rating'])),
    );
  }

  factory ProductModel.fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      title: entity.title,
      price: entity.price,
      description: entity.description,
      category: entity.category,
      image: entity.image,
      rating: ProductRatingModel.fromEntity(entity.rating),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'image': image,
    'rating': rating.toJson(),
  };

  Product toEntity() {
    return Product(
      id: id,
      title: title,
      price: price,
      description: description,
      category: category,
      image: image,
      rating: rating.toEntity(),
    );
  }
}
