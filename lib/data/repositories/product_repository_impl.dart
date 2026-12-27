import 'package:dio/dio.dart';

import '../../domain/entities/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<Product>> getProducts() => _guard(_remote.getProducts);

  @override
  Future<Product> getProduct(int id) => _guard(() => _remote.getProduct(id));

  /// Превращает технические ошибки в понятные пользователю.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw AppException(switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => 'Сервер слишком долго не отвечает',
        DioExceptionType.connectionError => 'Нет подключения к интернету',
        DioExceptionType.badResponse when e.response?.statusCode == 404 =>
          'Товар не найден',
        DioExceptionType.badResponse =>
          'Ошибка сервера (${e.response?.statusCode})',
        _ => 'Не удалось загрузить данные',
      });
    } catch (_) {
      throw const AppException('Сервер вернул некорректные данные');
    }
  }
}
