import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../bloc/favorites_cubit.dart';
import '../widgets/message_view.dart';
import '../widgets/product_grid.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Избранное')),
    body: BlocBuilder<FavoritesCubit, List<Product>>(
      builder: (context, favorites) => favorites.isEmpty
          ? const MessageView(
              icon: Icons.favorite_border,
              text: 'В избранном пока пусто',
            )
          : ProductGrid(favorites),
    ),
  );
}
