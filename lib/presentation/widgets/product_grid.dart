import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../formatters.dart';
import '../layout.dart';
import '../screens/product_details_screen.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'message_view.dart';
import 'product_image.dart';
import 'site_footer.dart';

/// Страница с карточками товаров: шапка, заголовок, товары и подвал.
///
/// На телефоне карточки идут в один столбец, на широком экране — в несколько.
class ProductGrid extends StatelessWidget {
  const ProductGrid(
    this.products, {
    super.key,
    required this.title,
    this.header = const [],
  });

  final List<Product> products;
  final String title;

  /// Виджеты над заголовком, например баннер и категории.
  final List<Widget> header;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = pagePadding(constraints.maxWidth);
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 16, side, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  ...header,
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          if (products.isEmpty)
            const SliverToBoxAdapter(
              child: MessageView(
                icon: Icons.search_off,
                text: 'Ничего не найдено',
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 0, side, 24),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 460,
                  // Высота растёт вместе с системным размером шрифта.
                  mainAxisExtent:
                      36 + MediaQuery.textScalerOf(context).scale(104),
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 0,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) => _ProductCard(
                  products[index],
                  key: ValueKey(products[index].id),
                ),
              ),
            ),
          // Прижимает подвал к низу экрана, даже если товаров мало.
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SiteFooter(),
            ),
          ),
        ],
      );
    },
  );
}

/// Строка товара: слева фото, справа данные, снизу тонкая линия.
class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 112,
              color: AppColors.photo,
              padding: const EdgeInsets.all(6),
              child: ProductImage(product.thumbnail),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(height: 1.25),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Рейтинг ${product.rating.toStringAsFixed(1)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatPrice(product.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FavoriteButton(product),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
