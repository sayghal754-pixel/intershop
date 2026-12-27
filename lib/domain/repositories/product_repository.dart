import '../entities/product.dart';

/// При ошибке методы выбрасывают `AppException`.
abstract interface class ProductRepository {
  Future<List<Product>> getProducts();

  Future<Product> getProduct(int id);
}
