part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  final List<ProductEntity> ? products;
  final List<ProductCategoryEntity> ? categories; 
  final List<ProductImageEntity> ? images;

  const ProductState({this.products, this.categories, this.images});
  
  
  @override
  List<Object> get props => [];
}

class ProductsLoading extends ProductState { 
  const ProductsLoading();
}

class ProductsDone extends ProductState {
  final List<ProductEntity> products;
  final List<ProductCategoryEntity> categories;
  final List<ProductImageEntity> images;
  final List<InventoryItemEntity> entries;

  const ProductsDone(this.products, this.categories, this.images, this.entries);

  ProductsDone copyWith({
    List<ProductEntity>? products,
    List<ProductCategoryEntity>? categories,
    List<ProductImageEntity>? images,
    List<InventoryItemEntity>? entries
  }) {
    return ProductsDone(
      products ?? this.products,
      categories ?? this.categories,
      images ?? this.images,
      entries ?? this.entries
    );
  }
}

// class ImageProductsLoading extends ProductState { 
//   const ImageProductsLoading();
// }

