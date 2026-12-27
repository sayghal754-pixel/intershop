import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../bloc/favorites_cubit.dart';
import '../theme.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.state.any((p) => p.id == product.id),
    );
    return IconButton(
      tooltip: isFavorite ? 'Убрать из избранного' : 'Добавить в избранное',
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      color: isFavorite ? AppColors.red : AppColors.muted,
      onPressed: () => context.read<FavoritesCubit>().toggle(product),
    );
  }
}
