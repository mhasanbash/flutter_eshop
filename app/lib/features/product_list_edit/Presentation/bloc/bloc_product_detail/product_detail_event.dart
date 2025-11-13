part of 'product_detail_bloc.dart';

sealed class ProductDetailEvent extends Equatable {
  final int ? id ;
  final ProductEntity ? product;
  final String? subject;

  const ProductDetailEvent({this.product, this.id, this.subject});

  @override
  List<Object?> get props => [product, id];
}


class GetProduct extends ProductDetailEvent {
  const GetProduct(String subject) : super(subject: subject); 
}

class UpdateProduct extends ProductDetailEvent {
  const UpdateProduct(ProductEntity product) : super(product : product);
}



