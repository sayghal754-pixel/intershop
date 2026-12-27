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

enum ProductsStatus { loading, success, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.loading,
    this.products = const [],
    this.query = '',
    this.error = '',
  });

  final ProductsStatus status;
  final List<Product> products;
  final String query;
  final String error;

  /// Товары, в названии которых есть поисковый запрос.
  List<Product> get visibleProducts {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return products;
    return products.where((p) => p.title.toLowerCase().contains(text)).toList();
  }

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    String? query,
    String? error,
  }) => ProductsState(
    status: status ?? this.status,
    products: products ?? this.products,
    query: query ?? this.query,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, products, query, error];
}

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<ProductsRequested>(_onRequested);
    on<ProductsSearchChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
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
