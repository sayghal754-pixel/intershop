String formatPrice(double price) => '\$${price.toStringAsFixed(2)}';

const _categories = {
  'beauty': 'Косметика',
  'fragrances': 'Парфюмерия',
  'furniture': 'Мебель',
  'groceries': 'Продукты',
  'home-decoration': 'Декор для дома',
  'kitchen-accessories': 'Для кухни',
  'laptops': 'Ноутбуки',
  'mens-shirts': 'Мужские рубашки',
  'mens-shoes': 'Мужская обувь',
  'mens-watches': 'Мужские часы',
  'mobile-accessories': 'Аксессуары для телефонов',
  'motorcycle': 'Мотоциклы',
  'skin-care': 'Уход за кожей',
  'smartphones': 'Смартфоны',
  'sports-accessories': 'Спорттовары',
  'sunglasses': 'Солнцезащитные очки',
  'tablets': 'Планшеты',
  'tops': 'Топы',
  'vehicle': 'Автомобили',
  'womens-bags': 'Женские сумки',
  'womens-dresses': 'Платья',
  'womens-jewellery': 'Украшения',
  'womens-shoes': 'Женская обувь',
  'womens-watches': 'Женские часы',
};

/// Русское название категории; незнакомая показывается как в API.
String formatCategory(String slug) =>
    _categories[slug] ?? (slug.isEmpty ? '—' : slug.replaceAll('-', ' '));

/// `1 день`, `4 дня`, `11 дней`
String formatDays(int count) {
  final lastTwo = count % 100;
  final word = switch (count % 10) {
    _ when lastTwo >= 11 && lastTwo <= 14 => 'дней',
    1 => 'день',
    2 || 3 || 4 => 'дня',
    _ => 'дней',
  };
  return '$count $word';
}
