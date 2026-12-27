import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/product_details_cubit.dart';
import '../formatters.dart';
import '../widgets/favorite_button.dart';
import '../widgets/message_view.dart';
import '../widgets/product_image.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  /// Краткие данные из списка; полные загружаются по `product.id`.
  final Product product;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        ProductDetailsCubit(context.read<ProductRepository>())
          ..load(product.id),
    child: Scaffold(
      appBar: AppBar(
        title: Text(product.title),
        actions: [FavoriteButton(product)],
      ),
      body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) => switch (state) {
          ProductDetailsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          ProductDetailsError(:final message) => MessageView(
            icon: Icons.cloud_off,
            text: message,
            onRetry: () => context.read<ProductDetailsCubit>().load(product.id),
          ),
          ProductDetailsLoaded(:final product) => _DetailsBody(product),
        },
      ),
    ),
  );
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 300,
          child: PageView(
            children: [for (final url in images) ProductImage(url)],
          ),
        ),
        if (images.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Листайте, чтобы увидеть все фото (${images.length})',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 16),
        Text(product.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          formatPrice(product.price),
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: const Icon(Icons.star, color: Colors.amber),
              label: Text('Рейтинг: ${product.rating.toStringAsFixed(1)}'),
            ),
            Chip(
              avatar: const Icon(Icons.category_outlined),
              label: Text('Категория: ${formatCategory(product.category)}'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Описание', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(product.description, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
