import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product.dart';
import '../bloc/favorites_cubit.dart';
import 'favorites_screen.dart';
import 'products_screen.dart';

/// Нижняя навигация: «Каталог» и «Избранное».
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    // IndexedStack сохраняет прокрутку и поиск при смене вкладки.
    body: IndexedStack(
      index: _index,
      children: const [ProductsScreen(), FavoritesScreen()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Каталог',
        ),
        NavigationDestination(
          icon: BlocBuilder<FavoritesCubit, List<Product>>(
            builder: (context, favorites) => Badge.count(
              count: favorites.length,
              isLabelVisible: favorites.isNotEmpty,
              child: const Icon(Icons.favorite_border),
            ),
          ),
          label: 'Избранное',
        ),
      ],
    ),
  );
}
