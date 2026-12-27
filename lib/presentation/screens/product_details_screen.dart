import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/favorites_cubit.dart';
import '../bloc/product_details_cubit.dart';
import '../formatters.dart';
import '../layout.dart';
import '../theme.dart';
import '../widgets/image_gallery.dart';
import '../widgets/message_view.dart';
import '../widgets/site_footer.dart';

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
      appBar: AppBar(title: Text(product.title)),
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
      bottomNavigationBar: _ActionBar(product),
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
    final gallery = ImageGallery(images);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text('Рейтинг: ${product.rating.toStringAsFixed(1)} из 5'),
        const SizedBox(height: 4),
        Text('Категория: ${formatCategory(product.category)}'),
        const Divider(height: 32, color: AppColors.line),
        Text(
          'Описание',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(product.description, style: theme.textTheme.bodyLarge),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: pagePadding(constraints.maxWidth),
              vertical: 16,
            ),
            sliver: SliverToBoxAdapter(
              // На широком экране фото и описание стоят рядом.
              child: constraints.maxWidth >= wideLayoutWidth
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: gallery),
                        const SizedBox(width: 24),
                        Expanded(child: info),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [gallery, const SizedBox(height: 16), info],
                    ),
            ),
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SiteFooter(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Закреплённая снизу панель: цена и кнопка избранного.
class _ActionBar extends StatelessWidget {
  const _ActionBar(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.state.any((p) => p.id == product.id),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.symmetric(
          horizontal: pagePadding(MediaQuery.sizeOf(context).width),
          vertical: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                formatPrice(product.price),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => context.read<FavoritesCubit>().toggle(product),
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              label: Text(isFavorite ? 'В избранном' : 'В избранное'),
            ),
          ],
        ),
      ),
    );
  }
}
