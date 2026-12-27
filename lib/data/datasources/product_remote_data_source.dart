import 'package:dio/dio.dart';

import '../models/product_model.dart';

/// Запросы к https://dummyjson.com.
class ProductRemoteDataSource {
  const ProductRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ProductModel>> getProducts() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: {
        'limit': 0, // 0 — вернуть все товары
        'select': 'title,price,thumbnail,category,rating',
      },
    );
    return (response.data!['products'] as List<dynamic>)
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');
    return ProductModel.fromJson(response.data!);
  }
}
