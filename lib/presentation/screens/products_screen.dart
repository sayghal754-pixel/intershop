import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/products_bloc.dart';
import '../widgets/category_bar.dart';
import '../widgets/hero_banner.dart';
import '../widgets/message_view.dart';
import '../widgets/product_grid.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    return BlocConsumer<ProductsBloc, ProductsState>(
      // Не удалось обновить уже загруженный список.
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == ProductsStatus.failure &&
          current.products.isNotEmpty,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error))),
      builder: (context, state) {
        if (state.products.isEmpty) {
          return switch (state.status) {
            ProductsStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            ProductsStatus.failure => MessageView(
              icon: Icons.cloud_off,
              text: state.error,
              onRetry: () => bloc.add(const ProductsRequested()),
            ),
            ProductsStatus.success => const MessageView(
              icon: Icons.inventory_2_outlined,
              text: 'Товаров пока нет',
            ),
          };
        }
        final isSearching = state.query.trim().isNotEmpty;
        return RefreshIndicator(
          onRefresh: () {
            final finished = bloc.stream.firstWhere(
              (s) => s.status != ProductsStatus.loading,
            );
            bloc.add(const ProductsRequested());
            return finished;
          },
          child: ProductGrid(
            state.visibleProducts,
            title: isSearching ? 'Результаты поиска' : 'Каталог товаров',
            header: [
              if (!isSearching) const HeroBanner(),
              CategoryBar(
                categories: state.categories,
                selected: state.category,
                onSelected: (category) =>
                    bloc.add(ProductsCategorySelected(category)),
              ),
            ],
          ),
        );
      },
    );
  }
}
