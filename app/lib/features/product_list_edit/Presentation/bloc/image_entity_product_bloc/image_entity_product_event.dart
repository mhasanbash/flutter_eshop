part of 'image_entity_product_bloc.dart';

sealed class ImageEntityEvent extends Equatable {
  final int ? id ;
  final ProductImageEntity ? image;
  final List<InventoryItemEntity> ? new_items;
  final List<InventoryItemEntity> ? old_items;
  final List<int>? deleted_entry; 
  const ImageEntityEvent({this.id, this.image, this.new_items, this.old_items, this.deleted_entry});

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

class UpdateInventoryItemProducts extends ImageEntityEvent {
  const UpdateInventoryItemProducts(List<InventoryItemEntity> new_items ,List<InventoryItemEntity> old_items, int prodcut_id, List<int> deleted_entry) : super(new_items : new_items, old_items: old_items, id: prodcut_id, deleted_entry: deleted_entry); 
}

class DeleteImageProducts extends ImageEntityEvent {
  const DeleteImageProducts(ProductImageEntity image) : super(image : image);  
}




