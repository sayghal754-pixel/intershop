import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Картинка из сети с индикатором загрузки и заглушкой при ошибке.
class ProductImage extends StatelessWidget {
  const ProductImage(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: BoxFit.contain,
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    errorBuilder: (context, error, stackTrace) => const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 32,
        color: AppColors.muted,
      ),
    ),
  );
}
