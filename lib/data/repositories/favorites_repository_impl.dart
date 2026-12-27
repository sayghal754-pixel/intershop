import '../../domain/entities/product.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_data_source.dart';
import '../models/product_model.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._local);

  final FavoritesLocalDataSource _local;

  @override
  List<Product> getFavorites() => _local.getFavorites();

  @override
  Future<void> saveFavorites(List<Product> products) =>
      _local.saveFavorites(products.map(ProductModel.fromEntity).toList());
}
