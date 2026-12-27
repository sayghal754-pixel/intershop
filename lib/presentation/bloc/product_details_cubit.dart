import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

sealed class ProductDetailsState extends Equatable {
  const ProductDetailsState();

  @override
  List<Object?> get props => [];
}

class ProductDetailsLoading extends ProductDetailsState {
  const ProductDetailsLoading();
}

class ProductDetailsLoaded extends ProductDetailsState {
  const ProductDetailsLoaded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

class ProductDetailsError extends ProductDetailsState {
  const ProductDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._repository) : super(const ProductDetailsLoading());

  final ProductRepository _repository;

  Future<void> load(int id) async {
    emit(const ProductDetailsLoading());
    ProductDetailsState result;
    try {
      result = ProductDetailsLoaded(await _repository.getProduct(id));
    } on AppException catch (e) {
      result = ProductDetailsError(e.message);
    }
    // Пользователь мог закрыть экран, пока шёл запрос.
    if (!isClosed) emit(result);
  }
}
