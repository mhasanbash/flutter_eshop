import 'package:app/features/product_list_edit/Domain/entities/product.dart';


class ProductModel extends ProductEntity{
  ProductModel({
  int ? id,
  String ? name,
  String ? description,
  String ? image,
  String ? published,
  String ? status,
  String ? slug,
  int? category,
  bool? is_available,
  double? price,
  List<dynamic>? all_parents
  }) : super(
        id: id, 
        name: name, 
        description: description, 
        image: image, 
        published: published, 
        status: status, 
        slug: slug, 
        category: category,
        all_parents: all_parents,
        price: price,
        is_available: is_available
      );

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["id"] ?? 0,
      name: json['subject'] ?? 'بدون نام', 
      description: json['description'] ?? '',
      image: json['image'] ?? '', 
      published: json['published'] ?? '',
      status: json['status'] ?? '', 
      slug: json['slug'] ?? '',
      category: json['category'],
      is_available: json['is_available'] ?? false,
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      all_parents: json['all_parents'] ?? [],
    );
  }

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id, 
      name: entity.name, 
      description: entity.description, 
      image: entity.image, 
      published: entity.published, 
      status: entity.status, 
      slug: entity.slug, 
      category: entity.category,
      is_available: entity.is_available,
      price: entity.price
    );
  }
}

class ProductManager {
  String? nextPageUrl;
  String? subject;
  int? count;
}

