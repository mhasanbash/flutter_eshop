import 'dart:math';

import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_image_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'image_entity_product_event.dart';
part 'image_entity_product_state.dart';

class ImageEntityProductBloc extends Bloc<ImageEntityEvent, ImageProductsState> {
  final GetProductImageUseCase _getProductImageUseCase;
  final AddProductImageUseCase _saveProductImageUseCase;
  final DeleteProductImageUseCase _deleteProductImageUseCase;
  final GetProductItemInvetoryUseCase _getProductItemInvetoryUseCase;
  final UpdateInventoryItemUseCase _updateInventoryItemUseCase;
  final AddInventoryItemUseCase _addInventoryItemUseCase;
  final DeleteInventoryItemUseCase _deleteInventoryItemUseCase;
  ImageEntityProductBloc(
    this._getProductImageUseCase,
    this._saveProductImageUseCase,
    this._deleteProductImageUseCase,
    this._getProductItemInvetoryUseCase,
    this._updateInventoryItemUseCase,
    this._addInventoryItemUseCase, 
    this._deleteInventoryItemUseCase, 
    ) : super(const ImageProductsLoading()){
      on <GetImageProduct> (ongetProductImage);
      on <SaveImageProducts> (onsaveImage);
      on <DeleteImageProducts> (ondeleteImage);
      on <GetInventoryItemProduct> (ongetProductInventoryItem);
      on <UpdateInventoryItemProducts> (onupdateInventoryItem);
    }

  

  // get image and inventory item
  Future<void> ongetProductImage(GetImageProduct event, Emitter<ImageProductsState> emit) async {
    print("in out of if get image prodcut");
    final prevState = state;

    
    print("in get image prodcut");
    
    emit(const ImageProductsLoading());
    //emit inventory item ...
    final images = await _getProductImageUseCase(params: event.id);
    final list_items = await _getProductItemInvetoryUseCase(params: event.id);

    print(" get image prodcut done");

      
    
    if (prevState is ImageProductsDone) {
      emit(prevState.copyWith(images: images, entries:list_items));
    } else {
      emit(ImageProductsDone(images, list_items));
    }
    
  }


  Future<void> ongetProductInventoryItem(GetInventoryItemProduct event, Emitter<ImageProductsState> emit) async {
    if (state is ImageProductsDone) {
      final currentState = state as ImageProductsDone;
      emit(const ImageProductsLoading());
      //emit inventory item ...]
      final list_items = await _getProductItemInvetoryUseCase(params: event.id);
      
      emit(currentState.copyWith(entries: list_items));
    }
  }


  Future<void> onsaveImage(SaveImageProducts saveimage, Emitter<ImageProductsState> emit) async {
    
    final prevState = state;
    
    emit(const ImageProductsLoading());

    await _saveProductImageUseCase(params: saveimage.image);
    

    final updatedImages = await _getProductImageUseCase(params: saveimage.image!.productid);
    final list_items = await _getProductItemInvetoryUseCase(params: saveimage.image!.productid);

    if (prevState is ImageProductsDone) {
      emit(prevState.copyWith(images: updatedImages));
    } else {
      emit(ImageProductsDone(updatedImages, list_items));
    }
  }


  Future<void> onupdateInventoryItem(UpdateInventoryItemProducts event, Emitter<ImageProductsState> emit) async {
    
    final prevState = state as ImageProductsDone;
    
    emit(const ImageProductsLoading());

    for (int id in event.deleted_entry ?? []) {
      await _deleteInventoryItemUseCase(params: id);
    }

    for (int i =0; i< event.new_items!.length; i++){

      final itmIndex = event.old_items!.indexWhere(
        (old) => old.id == event.new_items![i].id,
      );
      print("itemindex : ${itmIndex}");
      print("event.new_items.id : ${event.new_items!}");
      print("event.old_items.id : ${event.old_items!}");
      
      if (itmIndex == -1) {
        event.new_items![i].product = event.id;
        print("packet : ${event.new_items![i].color} - ${event.new_items![i].size} - ${event.new_items![i].shop_quantity}- ${event.new_items![i].product}");
        await _addInventoryItemUseCase(params: event.new_items![i]);
      }
      else{
        print("packet : ${event.new_items![i].color} - ${event.new_items![i].size} - ${event.new_items![i].shop_quantity}- ${event.new_items![i].product}");
        await _updateInventoryItemUseCase(params: event.new_items![i]);
      }
      
    }
    
    final list_items = await _getProductItemInvetoryUseCase(params: event.id);

    emit(prevState.copyWith(entries: list_items));
  }


  Future<void> ondeleteImage(DeleteImageProducts deleteimage, Emitter<ImageProductsState> emit) async {
    
    final prevState = state;
    
    emit(const ImageProductsLoading());

    await _deleteProductImageUseCase(params: deleteimage.image!.id);

    print(deleteimage.image!.productid);
    final updatedImages = await _getProductImageUseCase(params: deleteimage.image!.productid);
    final list_items = await _getProductItemInvetoryUseCase(params: deleteimage.image!.productid);


    if (prevState is ImageProductsDone) {
      emit(prevState.copyWith(images: updatedImages));
    } else {
      emit(ImageProductsDone(updatedImages, list_items));
    }
  }

}

