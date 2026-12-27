import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/favorites_local_data_source.dart';
import 'data/datasources/product_remote_data_source.dart';
import 'data/repositories/favorites_repository_impl.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/favorites_repository.dart';
import 'domain/repositories/product_repository.dart';
import 'presentation/bloc/favorites_cubit.dart';
import 'presentation/bloc/products_bloc.dart';
import 'presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  runApp(
    ShopApp(
      productRepository: ProductRepositoryImpl(ProductRemoteDataSource(dio)),
      favoritesRepository: FavoritesRepositoryImpl(
        FavoritesLocalDataSource(prefs),
      ),
    ),
  );
}

class ShopApp extends StatelessWidget {
  const ShopApp({
    super.key,
    required this.productRepository,
    required this.favoritesRepository,
  });

  final ProductRepository productRepository;
  final FavoritesRepository favoritesRepository;

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
    value: productRepository,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ProductsBloc(productRepository)..add(const ProductsRequested()),
        ),
        BlocProvider(create: (_) => FavoritesCubit(favoritesRepository)),
      ],
      child: MaterialApp(
        title: 'Интернет-магазин',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        // Позволяет листать мышью в браузере, а не только пальцем.
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        home: const HomeScreen(),
      ),
    ),
  );
}
