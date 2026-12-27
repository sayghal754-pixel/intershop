import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

sealed class ProductsEvent {
  const ProductsEvent();
}

/// Загрузить (или обновить) список товаров.
class ProductsRequested extends ProductsEvent {
  const ProductsRequested();
}

/// Изменился текст в строке поиска.
class ProductsSearchChanged extends ProductsEvent {
  const ProductsSearchChanged(this.query);

  final String query;
}

/// Выбрана категория; пустая строка — все товары.
class ProductsCategorySelected extends ProductsEvent {
  const ProductsCategorySelected(this.category);

  final String category;
}

enum ProductsStatus { loading, success, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.loading,
    this.products = const [],
    this.query = '',
    this.category = '',
    this.error = '',
  });

  final ProductsStatus status;
  final List<Product> products;
  final String query;
  final String category;
  final String error;

  /// Все категории загруженных товаров по алфавиту.
  List<String> get categories =>
      products.map((p) => p.category).toSet().toList()..sort();

  /// Товары выбранной категории, в названии которых есть поисковый запрос.
  List<Product> get visibleProducts {
    final text = query.trim().toLowerCase();
    return products
        .where(
          (p) =>
              (category.isEmpty || p.category == category) &&
              p.title.toLowerCase().contains(text),
        )
        .toList();
  }

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    String? query,
    String? category,
    String? error,
  }) => ProductsState(
    status: status ?? this.status,
    products: products ?? this.products,
    query: query ?? this.query,
    category: category ?? this.category,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, products, query, category, error];
}

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<ProductsRequested>(_onRequested);
    on<ProductsSearchChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
    on<ProductsCategorySelected>(
      (event, emit) => emit(state.copyWith(category: event.category)),
    );
  }

  final ProductRepository _repository;

  Future<void> _onRequested(
    ProductsRequested event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(status: ProductsStatus.loading));
    try {
      final products = await _repository.getProducts();
      emit(state.copyWith(status: ProductsStatus.success, products: products));
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductsStatus.failure, error: e.message));
    }
  }
}
