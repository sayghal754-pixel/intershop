import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'product_image.dart';

/// Большое фото товара и миниатюры; фото можно листать или выбирать.
class ImageGallery extends StatefulWidget {
  const ImageGallery(this.images, {super.key});

  final List<String> images;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ColoredBox(
        color: AppColors.photo,
        child: SizedBox(
          height: 320,
          child: PageView(
            controller: _controller,
            onPageChanged: (index) => setState(() => _index = index),
            children: [
              for (final url in widget.images)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ProductImage(url),
                ),
            ],
          ),
        ),
      ),
      if (widget.images.length > 1) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, url) in widget.images.indexed)
              _Thumbnail(
                url: url,
                label: 'Фото ${index + 1}',
                selected: index == _index,
                onTap: () => _controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                ),
              ),
          ],
        ),
      ],
    ],
  );
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.url,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Material(
      color: AppColors.photo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(
          color: selected ? AppColors.green : AppColors.line,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 60,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: ProductImage(url),
          ),
        ),
      ),
    ),
  );
}
