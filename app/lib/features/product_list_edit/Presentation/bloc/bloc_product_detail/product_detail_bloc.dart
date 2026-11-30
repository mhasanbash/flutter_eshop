import 'package:app/features/product_list_edit/Domain/usecase/get_a_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_product.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetAProductUseCase _getAProductUseCase;
  final UpdateProductUseCase _updateProductUseCase;
  ProductDetailBloc(
    this._getAProductUseCase,
    this._updateProductUseCase,
  ) : super(const ProductDetailLoading()) {
      on <GetProduct> (ongetProduct);
      on <UpdateProduct> (onupdateProduct);
    }

  Future<void> ongetProduct(ProductDetailEvent event, Emitter<ProductDetailState> emit) async {
    String parameter = event.subject!;
    
    late ProductEntity dataState;

    emit(
        const ProductDetailLoading()
    );
    try{
      dataState = await _getAProductUseCase(params: parameter);
      await Future<void>.delayed(const Duration(seconds: 1));
      emit(
          ProductDetailDone(dataState)
      );
    }catch (e) {
      emit(const ErrorProuctDetailState('دریافت محصول با خطا مواجه شد'));
    }
  }

  Future<void> onupdateProduct(UpdateProduct updateproduct, Emitter<ProductDetailState> emit) async {
    
    emit(
        const ProductDetailLoading()
    );
    
    try{
    await _updateProductUseCase(params: updateproduct.product);
    ProductEntity product = await _getAProductUseCase(params: updateproduct.product!.name);
    

        
    // }

    emit(
        ProductDetailDone(product)
    );
    }
    catch (e) {
      emit(ErrorProuctDetailState('بروزرسانی محصول با خطا مواجه شد'));
    }
  }
}

