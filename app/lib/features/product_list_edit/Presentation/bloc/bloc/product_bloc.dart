import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_categories.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_product.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductUseCase _getProductUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final AddProductUseCase _addProductUseCase;
  final DeleteProductsUseCase _deleteProductsUseCase;
  ProductBloc(
    this._getProductUseCase,
    this._getCategoriesUseCase,
    this._addProductUseCase,
    this._deleteProductsUseCase
    ) : super(const ProductsLoading()){
      on <GetProducts> (ongetProduct);
      on <SaveProducts> (onsaveProduct);
      on <DeleteProducts> (ondeleteProduct);
    }

  

  Future<void> ongetProduct(GetProducts event, Emitter<ProductState> emit) async {
    emit(
        const ProductsLoading()
    );
    
    List<String> parameters = [event.subject!, event.page??""];

    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();

    late List<ProductEntity> dataState;
    dataState = await _getProductUseCase(params: parameters);
    
    
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  Future<void> onsaveProduct(SaveProducts saveproduct, Emitter<ProductState> emit) async {
    await _addProductUseCase(params: saveproduct.product);

    
    
    emit(
      const ProductsLoading()
    );

    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();

    final dataState = await _getProductUseCase(params: ["",""]);
    
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  Future<void> ondeleteProduct(DeleteProducts deleteproduct, Emitter<ProductState> emit) async {
    await _deleteProductsUseCase(params: deleteproduct.ids);

    
    emit(
        const ProductsLoading()
    );
    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();

    final dataState = await _getProductUseCase(params: ["",""]);
    
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

}

