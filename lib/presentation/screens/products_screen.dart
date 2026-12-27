import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/products_bloc.dart';
import '../widgets/message_view.dart';
import '../widgets/product_grid.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    return Scaffold(
      appBar: AppBar(title: const Text('Интернет-магазин')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: SearchBar(
              hintText: 'Поиск по названию',
              leading: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.search),
              ),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (text) => bloc.add(ProductsSearchChanged(text)),
            ),
          ),
          Expanded(
            child: BlocConsumer<ProductsBloc, ProductsState>(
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
                final products = state.visibleProducts;
                if (products.isEmpty) {
                  return const MessageView(
                    icon: Icons.search_off,
                    text: 'Ничего не найдено',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () {
                    final finished = bloc.stream.firstWhere(
                      (s) => s.status != ProductsStatus.loading,
                    );
                    bloc.add(const ProductsRequested());
                    return finished;
                  },
                  child: ProductGrid(products),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
