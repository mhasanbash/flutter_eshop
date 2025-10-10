import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';


class ProductCategoryModel extends ProductCategoryEntity {
  ProductCategoryModel(
  {
    int ? id,
    String ? name,
    String ? slug,
    int ? parentId,
    List<ProductCategoryModel>? children
  }) : super(id: id, name:name, slug:slug, parentId: parentId, children:children);
  
  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoryModel(
      id: json['id'] ?? 0,
      name:json["name"] ?? "",
      slug: json['slug'] ?? "",
      parentId: json['parent'],

      children: json['children'] != null
          ? List<ProductCategoryModel>.from(
              (json['children'] as List)
                  .map((child) => ProductCategoryModel.fromJson(child)))
          : [], 
    );
  }

  factory ProductCategoryModel.fromEntity(ProductCategoryEntity entity) {
    return ProductCategoryModel(
      id : entity.id,
      name: entity.name,
      slug: entity.slug,
      parentId: entity.parentId,
      children: []
    );
  }
}