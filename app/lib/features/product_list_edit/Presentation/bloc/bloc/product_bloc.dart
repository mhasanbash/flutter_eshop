import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_a_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_categories.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_image_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_product.dart';
import 'package:app/injection_container.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductUseCase _getProductUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final AddProductUseCase _addProductUseCase;
  final GetProductImageUseCase _getProductImageUseCase;
  final AddProductImageUseCase _saveProductImageUseCase;
  final DeleteProductImageUseCase _deleteProductImageUseCase;
  final UpdateProductUseCase _updateProductUseCase;
  final AddInventoryItemUseCase _addInventoryItemUseCase;
  final GetAProductUseCase _getAProductUseCase;
  final GetProductItemInvetoryUseCase _getProductItemInvetoryUseCase;
  final UpdateInventoryItemUseCase _updateInventoryItemUseCase;
  final DeleteInventoryItemUseCase _deleteInventoryItemUseCase;
  final DeleteProductsUseCase _deleteProductsUseCase;
  ProductBloc(
    this._getProductUseCase,
    this._getCategoriesUseCase,
    this._addProductUseCase,
    this._getProductImageUseCase,
    this._saveProductImageUseCase,
    this._deleteProductImageUseCase,
    this._updateProductUseCase,
    this._addInventoryItemUseCase,
    this._getAProductUseCase,
    this._getProductItemInvetoryUseCase,
    this._updateInventoryItemUseCase,
    this._deleteInventoryItemUseCase,
    this._deleteProductsUseCase
    ) : super(const ProductsLoading()){
      on <GetProducts> (ongetProduct);
      on <SaveProducts> (onsaveProduct);
      // on <GetImageProduct> (ongetProductImage);
      // on <SaveImageProducts> (onsaveImage);
      // on <DeleteImageProducts> (ondeleteImage);
      on <UpdateProduts> (onupdateProduts);
      on <DeleteProducts> (ondeleteProduct);
      // on <GetInventoryItemProduct> (ongetProductInventoryItem);
      // on <LoadMoreProducts> (onLoadMoreProducts);
    }

  

  Future<void> ongetProduct(GetProducts event, Emitter<ProductState> emit) async {
    List<String> parameters = [event.subject!, event.page??""];

    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();

    late List<ProductEntity> dataState;
    dataState = await _getProductUseCase(params: parameters);

    print("dataState : $dataState");
    
    emit(
        const ProductsLoading()
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  Future<void> onsaveProduct(SaveProducts saveproduct, Emitter<ProductState> emit) async {
    await _addProductUseCase(params: saveproduct.product);

    ProductEntity product = await _getAProductUseCase(params: saveproduct.product!.name);
    
    for(int i = 0; i < saveproduct.list_entry!.length; i++){
      print(saveproduct.list_entry![i].product);
      saveproduct.list_entry![i].product = product.id;
      await _addInventoryItemUseCase(params: saveproduct.list_entry![i]);
    }
    
    emit(
      const ProductsLoading()
    );
    print("wait for 1 sec adding account ...");
    await Future<void>.delayed(const Duration(milliseconds: 500));

    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();

    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getProductUseCase(params: ["",""]);
    
    print("getting account done");
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  // get image and inventory item
  // Future<void> ongetProductImage(GetImageProduct event, Emitter<ProductState> emit) async {
  //   if (state is ProductsDone) {
  //     final currentState = state as ProductsDone;
  //     emit(const ImageProductsLoading());
  //     //emit inventory item ...
  //     final images = await _getProductImageUseCase(params: event.id);
  //     final list_items = await _getProductItemInvetoryUseCase(params: event.id);
      
  //     emit(currentState.copyWith(images: images, entries:list_items));
  //   }
  // }


  // Future<void> ongetProductInventoryItem(GetInventoryItemProduct event, Emitter<ProductState> emit) async {
  //   if (state is ProductsDone) {
  //     final currentState = state as ProductsDone;
  //     emit(const ImageProductsLoading());
  //     //emit inventory item ...]
  //     final list_items = await _getProductItemInvetoryUseCase(params: event.id);
      
  //     emit(currentState.copyWith(entries: list_items));
  //   }
  // }


  // Future<void> onsaveImage(SaveImageProducts saveimage, Emitter<ProductState> emit) async {
    
  //   final prevState = state;
    
  //   emit(const ImageProductsLoading());

  //   await _saveProductImageUseCase(params: saveimage.image);
    

  //   final updatedImages = await _getProductImageUseCase(params: saveimage.image!.productid);
  //   final list_items = await _getProductItemInvetoryUseCase(params: saveimage.image!.productid);

  //   if (prevState is ProductsDone) {
  //     emit(prevState.copyWith(images: updatedImages));
  //   } else {
  //     emit(ProductsDone([], [], updatedImages, list_items));
  //   }
  // }


  // Future<void> ondeleteImage(DeleteImageProducts deleteimage, Emitter<ProductState> emit) async {
    
  //   final prevState = state;
    
  //   emit(const ImageProductsLoading());

  //   await _deleteProductImageUseCase(params: deleteimage.image!.id);

  //   print(deleteimage.image!.productid);
  //   final updatedImages = await _getProductImageUseCase(params: deleteimage.image!.productid);
  //   final list_items = await _getProductItemInvetoryUseCase(params: deleteimage.image!.productid);


  //   if (prevState is ProductsDone) {
  //     emit(prevState.copyWith(images: updatedImages));
  //   } else {
  //     emit(ProductsDone([], [], updatedImages, list_items));
  //   }
  // }

  Future<void> onupdateProduts(UpdateProduts updateproduct, Emitter<ProductState> emit) async {
    await _updateProductUseCase(params: updateproduct.product);


    ProductEntity product = await _getAProductUseCase(params: updateproduct.product!.name);
    
    for (int id in updateproduct.deleted_entry ?? []) {
      await _deleteInventoryItemUseCase(params: id);
    }

    for(int i = 0; i < updateproduct.list_entry!.length; i++){
       if (updateproduct.list_entry![i].id == null) {
          // new item
          print(updateproduct.list_entry![i].product);
          updateproduct.list_entry![i].product = product.id;
          await _addInventoryItemUseCase(params: updateproduct.list_entry![i]);
        } else {
          // not new
          await _updateInventoryItemUseCase(params: updateproduct.list_entry![i]);
        }
        
    }

    
    emit(
        const ProductsLoading()
    );
    print("wait for 1 sec adding account ...");
    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();


    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getProductUseCase(params: ["",""]);
    
    print("getting account done");
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  Future<void> ondeleteProduct(DeleteProducts deleteproduct, Emitter<ProductState> emit) async {
    await _deleteProductsUseCase(params: deleteproduct.ids);

    
    emit(
        const ProductsLoading()
    );
    print("wait for 1 sec adding account ...");
    late List<ProductCategoryEntity> categories;
    categories = await _getCategoriesUseCase();


    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getProductUseCase(params: ["",""]);
    
    print("getting account done");
    emit(
        ProductsDone(dataState, categories, [], [])
    );
  }

  // Future<void> onLoadMoreProducts(LoadMoreProducts event, Emitter<ProductState> emit) async {
  //   List<String> parameters = [event.subject! , event.page!];

  //   if (state is ProductsDone) {
  //     final currentState = state as ProductsDone;

      
  //     final listProduct = await _getProductUseCase(params: parameters);
  //     emit(const ProductsLoading());
  //     await Future<void>.delayed(const Duration(milliseconds: 1000));
  //     //emit inventory item ...
  //     event.prevs!.addAll(listProduct);
  //     print("event.prevs : ${event.prevs}");
      
  //     emit(currentState.copyWith(products : event.prevs));
  //   }
    
  // }
}

