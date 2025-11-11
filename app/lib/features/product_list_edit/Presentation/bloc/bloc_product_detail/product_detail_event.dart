part of 'product_detail_bloc.dart';

sealed class ProductDetailEvent extends Equatable {
  final int ? id ;
  final ProductEntity ? product;
  final List<InventoryItemEntity> ? list_entry;
  final List<int>? deleted_entry; 
  final String? subject;

  const ProductDetailEvent({this.product, this.id, this.list_entry, this.subject, this.deleted_entry});

  @override
  List<Object?> get props => [product, id];
}


class GetProduct extends ProductDetailEvent {
  const GetProduct(String subject) : super(subject: subject); 
}

class UpdateProduct extends ProductDetailEvent {
  const UpdateProduct(ProductEntity product, List<InventoryItemEntity> entries, List<int> deleted_entry,) : super(product : product, list_entry : entries, deleted_entry:deleted_entry);
}



