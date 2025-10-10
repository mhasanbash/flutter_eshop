part of 'image_entity_product_bloc.dart';

sealed class ImageProductsState extends Equatable {
  final List<ProductImageEntity> ? images;
  final List<InventoryItemEntity>? entries;

  const ImageProductsState({this.images, this.entries});
  
  
  @override
  List<Object> get props => [];
}


class ImageProductsDone extends ImageProductsState {
  final List<ProductImageEntity> images;
  final List<InventoryItemEntity> entries;

  const ImageProductsDone(this.images, this.entries);

  ImageProductsDone copyWith({
    List<ProductImageEntity>? images,
    List<InventoryItemEntity>? entries
  }) {
    return ImageProductsDone(
      images ?? this.images,
      entries ?? this.entries
    );
  }
}

class ImageProductsLoading extends ImageProductsState { 
  const ImageProductsLoading();
}

