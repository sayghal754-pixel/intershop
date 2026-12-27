import '../../domain/entities/product.dart';

/// Товар, который умеет превращаться в JSON и обратно.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.thumbnail,
    required super.category,
    required super.rating,
    super.description,
    super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as int,
    title: json['title'] as String,
    // API может вернуть и целое, и дробное число.
    price: (json['price'] as num).toDouble(),
    thumbnail: json['thumbnail'] as String? ?? '',
    category: json['category'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    description: json['description'] as String? ?? '',
    images: (json['images'] as List<dynamic>? ?? []).cast<String>(),
  );

  factory ProductModel.fromEntity(Product product) => ProductModel(
    id: product.id,
    title: product.title,
    price: product.price,
    thumbnail: product.thumbnail,
    category: product.category,
    rating: product.rating,
    description: product.description,
    images: product.images,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'thumbnail': thumbnail,
    'category': category,
    'rating': rating,
    'description': description,
    'images': images,
  };
}
