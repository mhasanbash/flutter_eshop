import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';

abstract class ProductRepository{
  // api servies
  Future<List<ProductEntity>> getProducts(List<String> params);

  /// Returns the created product so its variants can be attached.
  Future<ProductEntity?> addProduct(ProductEntity product);

  // Future<void> deleteProductDatabase(int id);

  Future<void> updateProduct(ProductEntity product); 

  Future<List<ProductCategoryEntity>> getCategories();

  Future<List<ProductImageEntity>> getProductImage(int productId);

  Future<void> addProductImage(ProductImageEntity image);
  
  Future<void> deleteProductImage(int id);

  Future<InventoryItemEntity?> addItemInventory(InventoryItemEntity item);

  Future<void> updateItemInventory(InventoryItemEntity item);

  Future<void> deleteInventoryItem(int id);

  Future<void> deleteProducts(List<int> id);

  Future<ProductEntity> getProduct(String id);

  Future<List<InventoryItemEntity>> getProductInventoryItem(int productId);
}