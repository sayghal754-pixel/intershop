import '../entities/product.dart';

abstract interface class FavoritesRepository {
  List<Product> getFavorites();

  Future<void> saveFavorites(List<Product> products);
}
