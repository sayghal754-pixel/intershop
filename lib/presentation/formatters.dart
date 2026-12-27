String formatPrice(double price) => '\$${price.toStringAsFixed(2)}';

/// `mens-shirts` → `Mens shirts`
String formatCategory(String slug) => slug.isEmpty
    ? '—'
    : slug[0].toUpperCase() + slug.substring(1).replaceAll('-', ' ');
