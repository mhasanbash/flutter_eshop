part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  final int ? id ;
  final ProductEntity ? product;
  final ProductImageEntity ? image;
  final List<InventoryItemEntity> ? list_entry;
  final List<int>? deleted_entry; 
  final List<int>? ids;
  final String? subject;
  final List<ProductEntity>? prevs;
  final String? page;

  const ProductEvent({this.product, this.id, this.image, this.list_entry, this.deleted_entry, this.ids, this.subject, this.prevs, this.page});

  @override
  List<Object?> get props => [product, id];
}


class GetProducts extends ProductEvent {
  const GetProducts(String subject, String page) : super(subject: subject, page: page); 
}

class SaveProducts extends ProductEvent {
  const SaveProducts(ProductEntity product, List<InventoryItemEntity> entries) : super(product : product, list_entry : entries); 
}

// class GetImageProduct extends ProductEvent {
//   const GetImageProduct(int id) : super(id : id); 
// }
// class GetInventoryItemProduct extends ProductEvent {
//   const GetInventoryItemProduct(int id) : super(id : id); 
// }

// class SaveImageProducts extends ProductEvent {
//   const SaveImageProducts(ProductImageEntity image) : super(image : image); 
// }

// class DeleteImageProducts extends ProductEvent {
//   const DeleteImageProducts(ProductImageEntity image) : super(image : image);  
// }

class UpdateProduts extends ProductEvent {
  const UpdateProduts(ProductEntity product, List<InventoryItemEntity> entries, List<int> deleted_entry) : super(product : product, list_entry : entries, deleted_entry:deleted_entry);
}

class DeleteProducts extends ProductEvent {
  const DeleteProducts(List<int> ids) : super(ids : ids);  
}

class LoadMoreProducts extends ProductEvent {
  const LoadMoreProducts(List<ProductEntity> prevs ,String subject, String page) : super(prevs:prevs ,subject : subject, page: page);  
}

