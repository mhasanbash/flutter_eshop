import 'package:app/features/product_list_edit/Data/data_sources/remote/product_api_service.dart';
import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';
import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/product_list_edit/Data/models/product_image.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class ProductRepositoryImpl implements ProductRepository {

  final ProductApiService _productApiService;

  ProductRepositoryImpl(this._productApiService);

  @override
  Future<List<ProductModel>> getProducts(List<String> params) async {
    return _productApiService.getProductsRequest(params);
  }

  @override
  Future<ProductModel> getProduct(String id) async {
    return _productApiService.getProductRequest(id);
  }

  @override
  Future<void> updateProduct(ProductEntity product) async {
    await _productApiService.updateProductRequest(ProductModel.fromEntity(product));
  }

  @override
  Future<List<ProductImageEntity>> getProductImage(int productId) async {
    return _productApiService.getProductImagesRequest(productId);
  }

  @override
  Future<void> addProductImage(ProductImageEntity image) async {
    await _productApiService.addProductImageRequest(ProductImageModel.fromEntity(image));
  }

  @override
  Future<void> deleteProductImage(int id) async {
    await _productApiService.deleteProductImageRequest(id);
  }

  @override
  Future<List<ProductCategoryEntity>> getCategories() async {
    return _productApiService.getCategoriesRequest();
  }


  @override
  Future<ProductEntity?> addProduct(ProductEntity product) async {
    return _productApiService.addProductRequest(
      ProductModel.fromEntity(product),
    );
  }

  @override
  Future<InventoryItemEntity?> addItemInventory(InventoryItemEntity item) async {
    final created = await _productApiService
        .addInvetoryItemRequest(InventoryItemModel.fromEntity(item));
    return created == null ? null : InventoryItemEntity.fromModel(created);
  }

  Future<void> updateItemInventory(InventoryItemEntity item) async {
    await _productApiService.updateInvetoryItemRequest(InventoryItemModel.fromEntity(item));
  }

  @override
  Future<List<InventoryItemEntity>> getProductInventoryItem(int productId) async {
    var data = await _productApiService.getProductInventoryItemRequest(productId);

    List<InventoryItemEntity> items = data
        .map((model) => InventoryItemEntity.fromModel(model))
        .toList();

    return items; 
  }

  @override
  Future<void> deleteInventoryItem(int id) async {
    await _productApiService.deleteInventoryItemRequest(id);
  }


  @override
  Future<void> deleteProducts(List<int> ids) async {
    await _productApiService.deleteProdcutRequest(ids);
  }
}