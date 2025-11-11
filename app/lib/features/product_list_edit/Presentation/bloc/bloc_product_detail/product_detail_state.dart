part of 'product_detail_bloc.dart';

sealed class ProductDetailState extends Equatable {
  final ProductEntity ? product;
  final String ? message;
  const ProductDetailState({this.product, this.message});
  
  
  @override
  List<Object> get props => [];
}

class ProductDetailLoading extends ProductDetailState { 
  const ProductDetailLoading();
}

class ProductDetailDone extends ProductDetailState {
  final ProductEntity product;

  const ProductDetailDone(this.product);

  ProductDetailDone copyWith({
    ProductEntity? product,
  }) {
    return ProductDetailDone(
      product ?? this.product,
    );
  }
}

class ErrorProuctDetailState extends ProductDetailState {
  final String message;

  const ErrorProuctDetailState(this.message);
}