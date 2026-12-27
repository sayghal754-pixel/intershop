import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/products_bloc.dart';
import '../layout.dart';
import '../theme.dart';
import '../widgets/site_header.dart';
import 'favorites_screen.dart';
import 'products_screen.dart';

/// Каркас сайта: шапка и страницы «Каталог» и «Избранное».
///
/// На широком экране меню находится в шапке, на телефоне — внизу.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Хранит текст поиска, пока строка скрыта на странице избранного.
  final _searchController = TextEditingController();
  int _index = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= wideLayoutWidth;
    return Scaffold(
      appBar: SiteHeader(
        isWide: isWide,
        selectedIndex: _index,
        onSelected: _select,
        search: _index == 0
            ? SearchBar(
                controller: _searchController,
                hintText: 'Поиск по названию',
                leading: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.search, color: AppColors.muted),
                ),
                constraints: const BoxConstraints(minHeight: 44, maxHeight: 44),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                shape: const WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                ),
                elevation: const WidgetStatePropertyAll(0),
                onChanged: (text) => context.read<ProductsBloc>().add(
                  ProductsSearchChanged(text),
                ),
              )
            : null,
      ),
      // IndexedStack сохраняет прокрутку при смене страницы.
      body: IndexedStack(
        index: _index,
        children: const [ProductsScreen(), FavoritesScreen()],
      ),
      bottomNavigationBar: isWide
          ? null
          : BottomNavigationBar(
              currentIndex: _index,
              onTap: _select,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.storefront_outlined),
                  label: 'Каталог',
                ),
                BottomNavigationBarItem(
                  icon: FavoritesIcon(),
                  label: 'Избранное',
                ),
              ],
            ),
    );
  }
}
