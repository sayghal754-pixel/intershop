import 'package:flutter_test/flutter_test.dart';
import 'package:internet_shop/data/datasources/favorites_local_data_source.dart';
import 'package:internet_shop/data/repositories/favorites_repository_impl.dart';
import 'package:internet_shop/domain/entities/app_exception.dart';
import 'package:internet_shop/domain/entities/product.dart';
import 'package:internet_shop/domain/repositories/product_repository.dart';
import 'package:internet_shop/main.dart';
import 'package:internet_shop/presentation/formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product _product(int id, String title, String category) => Product(
  id: id,
  title: title,
  price: 9.5,
  thumbnail: '',
  category: category,
  rating: 4.25,
  description: 'Описание $title',
);

class _FakeProducts implements ProductRepository {
  bool fail = false;
  final items = [
    _product(1, 'Phone', 'mens-shirts'),
    _product(2, 'Lamp', 'home-decoration'),
  ];

  @override
  Future<List<Product>> getProducts() async =>
      fail ? throw const AppException('Нет сети') : items;

  @override
  Future<Product> getProduct(int id) async => fail
      ? throw const AppException('Нет сети')
      : items.firstWhere((p) => p.id == id);
}

void main() {
  late _FakeProducts products;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    products = _FakeProducts();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      ShopApp(
        key: UniqueKey(), // новый ключ = «перезапуск» приложения
        productRepository: products,
        favoritesRepository: FavoritesRepositoryImpl(
          FavoritesLocalDataSource(prefs),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('склоняет дни', () {
    expect([1, 4, 5, 11, 21, 112].map(formatDays), [
      '1 день',
      '4 дня',
      '5 дней',
      '11 дней',
      '21 день',
      '112 дней',
    ]);
  });

  testWidgets('показывает список и ищет по названию', (tester) async {
    await start(tester);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text(r'$9.50'), findsNWidgets(2));

    await tester.enterText(find.byType(SearchBar), 'LAM');
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsNothing);
    expect(find.text('Lamp'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Ничего не найдено'), findsOneWidget);
  });

  testWidgets('фильтрует по категории и сбрасывает фильтр', (tester) async {
    await start(tester);
    await tester.tap(find.text('Декор для дома'));
    await tester.pumpAndSettle();
    expect(find.text('Lamp'), findsOneWidget);
    expect(find.text('Phone'), findsNothing);

    await tester.tap(find.text('Все товары'));
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
  });

  testWidgets('на узком экране открывает детали и добавляет в избранное', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await start(tester);
    await tester.tap(find.text('Phone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('В избранное'));
    await tester.pumpAndSettle();
    expect(find.text('В избранном'), findsOneWidget);
    expect(prefs.getStringList('favorites'), hasLength(1));
  });

  testWidgets('показывает ошибку и загружает после повтора', (tester) async {
    products.fail = true;
    await start(tester);
    expect(find.text('Нет сети'), findsOneWidget);

    products.fail = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
  });

  testWidgets('открывает детали товара', (tester) async {
    await start(tester);
    await tester.tap(find.text('Phone'));
    await tester.pumpAndSettle();
    expect(find.text('Категория: Мужские рубашки'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Описание Phone'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Описание Phone'), findsOneWidget);
  });

  testWidgets('избранное сохраняется после перезапуска и удаляется', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip('Добавить в избранное').first);
    await tester.pumpAndSettle();

    await start(tester);
    await tester.tap(find.text('Избранное').last);
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Lamp'), findsNothing);

    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(find.text('В избранном пока пусто'), findsOneWidget);
    expect(prefs.getStringList('favorites'), isEmpty);
  });
}
