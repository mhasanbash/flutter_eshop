import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_a_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_product.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetAProductUseCase _getAProductUseCase;
  final UpdateProductUseCase _updateProductUseCase;
  final DeleteInventoryItemUseCase _deleteInventoryItemUseCase;
  final UpdateInventoryItemUseCase _updateInventoryItemUseCase;
  final AddInventoryItemUseCase _addInventoryItemUseCase;
  ProductDetailBloc(
    this._getAProductUseCase,
    this._updateProductUseCase,
    this._deleteInventoryItemUseCase, 
    this._updateInventoryItemUseCase, 
    this._addInventoryItemUseCase,
    ) : super(const ProductDetailLoading()){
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
    
    // for (int id in updateproduct.deleted_entry ?? []) {
    //   await _deleteInventoryItemUseCase(params: id);
    // }

    // for(int i = 0; i < updateproduct.list_entry!.length; i++){
    //    if (updateproduct.list_entry![i].id == null) {
    //       // new item
    //       print(updateproduct.list_entry![i].product);
    //       updateproduct.list_entry![i].product = product.id;
    //       await _addInventoryItemUseCase(params: updateproduct.list_entry![i]);
    //     } else {
    //       // not new
    //       await _updateInventoryItemUseCase(params: updateproduct.list_entry![i]);
    //     }
        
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


