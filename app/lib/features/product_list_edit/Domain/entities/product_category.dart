import 'package:app/features/product_list_edit/Data/models/product_category.dart';

class ProductCategoryEntity {
  final int ? id;
  final String ? name;
  final String ? slug;
  final int ? parentId;
  final List<ProductCategoryModel>? children;
  ProductCategoryEntity(
    {
      required this.id, 
      required this.name, 
      required this.slug, 
      required this.parentId, 
      required this.children
    }
  );
}