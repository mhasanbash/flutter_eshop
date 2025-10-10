part of 'image_entity_product_bloc.dart';

sealed class ImageEntityEvent extends Equatable {
  final int ? id ;
  final ProductImageEntity ? image;

  const ImageEntityEvent({this.id, this.image,});

  @override
  List<Object?> get props => [id];
}

class GetImageProduct extends ImageEntityEvent {
  const GetImageProduct(int id) : super(id : id); 
}
class GetInventoryItemProduct extends ImageEntityEvent {
  const GetInventoryItemProduct(int id) : super(id : id); 
}

class SaveImageProducts extends ImageEntityEvent {
  const SaveImageProducts(ProductImageEntity image) : super(image : image); 
}

class DeleteImageProducts extends ImageEntityEvent {
  const DeleteImageProducts(ProductImageEntity image) : super(image : image);  
}




