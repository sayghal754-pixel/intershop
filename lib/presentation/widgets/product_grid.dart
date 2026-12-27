import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../formatters.dart';
import '../screens/product_details_screen.dart';
import 'favorite_button.dart';
import 'product_image.dart';

/// Сетка карточек; число колонок зависит от ширины экрана.
class ProductGrid extends StatelessWidget {
  const ProductGrid(this.products, {super.key});

  final List<Product> products;

  @override
  Widget build(BuildContext context) => GridView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(12),
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      // Высота растёт вместе с системным размером шрифта.
      mainAxisExtent: 176 + MediaQuery.textScalerOf(context).scale(94),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemCount: products.length,
    itemBuilder: (context, index) =>
        _ProductCard(products[index], key: ValueKey(products[index].id)),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(product: product),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ProductImage(product.thumbnail),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: FavoriteButton(product),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPrice(product.price),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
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
