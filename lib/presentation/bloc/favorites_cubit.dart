import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/favorites_repository.dart';

/// Состояние — список избранных товаров.
class FavoritesCubit extends Cubit<List<Product>> {
  FavoritesCubit(this._repository) : super(_repository.getFavorites());

  final FavoritesRepository _repository;

  /// Добавляет товар в избранное или убирает его оттуда.
  Future<void> toggle(Product product) {
    final isFavorite = state.any((p) => p.id == product.id);
    emit(
      isFavorite
          ? state.where((p) => p.id != product.id).toList()
          : [...state, product],
    );
    return _repository.saveFavorites(state);
  }
}
