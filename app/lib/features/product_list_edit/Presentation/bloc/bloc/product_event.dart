part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  final int ? id ;
  final ProductEntity ? product;
  final ProductImageEntity ? image;
  final List<int>? ids;
  final String? subject;
  final List<ProductEntity>? prevs;
  final String? page;

  const ProductEvent({this.product, this.id, this.image, this.ids, this.subject, this.prevs, this.page});

  @override
  List<Object?> get props => [product, id];
}

class GetProducts extends ProductEvent {
  const GetProducts(String subject, String page) : super(subject: subject, page: page); 
}

class SaveProducts extends ProductEvent {
  const SaveProducts(ProductEntity product) : super(product : product); 
}

class DeleteProducts extends ProductEvent {
  const DeleteProducts(List<int> ids) : super(ids : ids);  
}

