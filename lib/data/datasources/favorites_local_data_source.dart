import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

/// Хранит избранное в SharedPreferences: один товар — одна JSON-строка.
class FavoritesLocalDataSource {
  const FavoritesLocalDataSource(this._prefs);

  static const _key = 'favorites';

  final SharedPreferences _prefs;

  List<ProductModel> getFavorites() => (_prefs.getStringList(_key) ?? [])
      .map(
        (item) =>
            ProductModel.fromJson(jsonDecode(item) as Map<String, dynamic>),
      )
      .toList();

  Future<void> saveFavorites(List<ProductModel> products) =>
      _prefs.setStringList(
        _key,
        products.map((p) => jsonEncode(p.toJson())).toList(),
      );
}
