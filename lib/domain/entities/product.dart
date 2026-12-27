import 'package:equatable/equatable.dart';

/// Товар магазина.
///
/// В списке API отдаёт только краткие данные, поэтому [description]
/// и [images] заполнены только на экране деталей.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.category,
    required this.rating,
    this.description = '',
    this.images = const [],
  });

  final int id;
  final String title;
  final double price;
  final String thumbnail;
  final String category;
  final double rating;
  final String description;
  final List<String> images;

  @override
  List<Object?> get props => [
    id,
    title,
    price,
    thumbnail,
    category,
    rating,
    description,
    images,
  ];
}
