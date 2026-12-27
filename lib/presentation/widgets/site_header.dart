import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../bloc/favorites_cubit.dart';
import '../layout.dart';
import '../theme.dart';

/// Шапка сайта: логотип, поиск и (на широком экране) меню.
class SiteHeader extends StatelessWidget implements PreferredSizeWidget {
  const SiteHeader({
    super.key,
    required this.isWide,
    required this.selectedIndex,
    required this.onSelected,
    this.search,
  });

  final bool isWide;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Строка поиска; `null`, если на странице её нет.
  final Widget? search;

  bool get _searchBelow => !isWide && search != null;

  @override
  Size get preferredSize =>
      Size.fromHeight((isWide ? 72 : kToolbarHeight) + (_searchBelow ? 60 : 0));

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: isWide ? 72 : kToolbarHeight,
    centerTitle: false,
    titleSpacing: pagePadding(MediaQuery.sizeOf(context).width),
    title: Row(
      children: [
        ConstrainedBox(
          // Не даёт длинному логотипу вытеснить поиск и меню.
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * (isWide ? 0.3 : 0.75),
          ),
          child: const Text(
            'Интернет-магазин',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        if (isWide) ...[
          const SizedBox(width: 24),
          Expanded(child: search ?? const SizedBox()),
          const SizedBox(width: 16),
          _NavLink(
            label: 'Каталог',
            icon: const Icon(Icons.storefront_outlined),
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          const SizedBox(width: 4),
          _NavLink(
            label: 'Избранное',
            icon: const FavoritesIcon(),
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
        ],
      ],
    ),
    bottom: _searchBelow
        ? PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: search,
            ),
          )
        : null,
  );
}

/// Пункт меню в шапке; выбранный подчёркнут.
class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      iconColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    ),
    onPressed: onTap,
    icon: icon,
    label: Text(
      label,
      style: TextStyle(
        decoration: selected ? TextDecoration.underline : null,
        decorationColor: Colors.white,
      ),
    ),
  );
}

/// Сердечко со счётчиком избранных товаров.
class FavoritesIcon extends StatelessWidget {
  const FavoritesIcon({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FavoritesCubit, List<Product>>(
        builder: (context, favorites) => Badge.count(
          count: favorites.length,
          isLabelVisible: favorites.isNotEmpty,
          backgroundColor: AppColors.red,
          textColor: Colors.white,
          offset: const Offset(8, -8),
          child: const Icon(Icons.favorite_border),
        ),
      );
}
