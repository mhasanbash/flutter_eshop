import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/add_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_a_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/update_account.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:app/features/product_list_edit/Presentation/pages/product_list.dart';
import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Data/models/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/add_order.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/add_order_item.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_orderid.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_orderdetail.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/update_item_inventory.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/update_order.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

part 'order_detail_event.dart';
part 'order_detail_state.dart';


class OrderDetailBloc extends Bloc<OrderDetailEvent, OrderDetailState> {
  final GetOrderDetailUseCase _getOrderDetailUseCase;
  final GetItemsByOrderIdUseCase _getItemsByOrderIdUseCase;
  final AddOrderUseCase _addOrderUseCase;
  final GetaAccountUseCase _gataAccountUseCase;
  final AddAccountUseCase _addAccountUseCase;
  final UpdateAccountUseCase _updateAccountUseCase;
  final AddOrderItemUseCase _addOrderItemUseCase;
  final UpdateOrderUseCase _updateOrderUseCase;
  final UpdateOrderItemInventoryCase _updateInventoryItemUseCase;
  final GetaAccountUseCase _getaAccountUseCase;
  OrderDetailBloc(
    this._getOrderDetailUseCase,
    this._getItemsByOrderIdUseCase,
    this._addOrderUseCase,
    this._gataAccountUseCase,
    this._addAccountUseCase,
    this._updateAccountUseCase,
    this._addOrderItemUseCase,
    this._updateOrderUseCase,
    this._updateInventoryItemUseCase,
    this._getaAccountUseCase,
    ) : super(OrderDetailInitial()){
      on <GetOrder> (onGetOrder);
      on <AddOrderDeatil> (onAddOrder);
      on <UpdateOrderDeatil> (onUpdateOrder);
    }

  
  Future<void> onGetOrder(GetOrder event, Emitter<OrderDetailState> emit) async {
    emit(
          const OrderDetailLoading()
    );
    try{

      final order = await _getOrderDetailUseCase(params: event.ordercode);
      // print("orders : $order");

      final acc = await _getaAccountUseCase(params: order.customer_phone);
      // print("acc : $acc");

      order.customer_name = acc!.name;

      final items = await _getItemsByOrderIdUseCase(params: order.id);
      // print("items : $items");
      
      await Future<void>.delayed(const Duration(microseconds: 1000));
      
      emit(
          OrderDetailDone(order, items)
      );
    }catch(e){
      // print("error while recive order");
      emit(ErrorDetailState('دریافت سفارش با خطا مواجه شد'));
    }
    
  }

  Future<void> onAddOrder(AddOrderDeatil event, Emitter<OrderDetailState> emit) async {

    emit(
        const OrderDetailLoading()
    );

    try{
      var acc = await _gataAccountUseCase(params: event.order!.customer_phone);
      // print(acc);

      if (acc == null){
        DateTime fullDateTime = DateTime.now();
        var dateJoined = DateFormat('yyyy-MM-dd HH:mm').format(fullDateTime);
      
        acc = AccountModel(name: 'بدون نام', date_joined:dateJoined, reference_code: "", phone_number: event.order!.customer_phone,score: 10 );
        await _addAccountUseCase(params: acc);
        acc = await _gataAccountUseCase(params: event.order!.customer_phone);
      }
      else{
        acc.score = (acc.score! + 10);
        await _updateAccountUseCase(params: acc);
      }
      //send Order
      event.order!.user = acc!.id;
      var order = await _addOrderUseCase(params: event.order);
      order = OrderModel.fromJson(order);
      // print("order : ${order} / order id : ${order} / ordercode : ${order}");
      

      
      for(int i=0 ; i< event.items!.length; i++){
        event.items![i].order = order.id;
        await _addOrderItemUseCase(params: event.items![i]);
        await _updateInventoryItemUseCase(params: [event.items![i].inventoryItem!, event.items![i].max_count! - event.items![i].count!]);
      }
      

      await Future<void>.delayed(const Duration(microseconds: 50));
      emit(
          OrderDetailDone(event.order!, event.items)
      );

    }catch(e){
      emit(ErrorDetailState('ثبت سفارش با خطا مواجه شد'));
    }
  }

  Future<void> onUpdateOrder(UpdateOrderDeatil event, Emitter<OrderDetailState> emit) async {

    
    // print("onUpdateOrder");
    final currentState = state as OrderDetailDone;

    emit(
        const OrderDetailLoading()
    );
    try{
      var order = await _updateOrderUseCase(params: event.order);
      // print("update is done in order detail done");
      order = OrderModel.fromJson(order);
      // print("order : ${order} / order id : ${order} / ordercode : ${order}");
      

      await Future<void>.delayed(const Duration(microseconds: 50));
      emit(currentState.copyWith(order : event.order));
      

    }catch(e){
      emit(const ErrorDetailState('ثبت سفارش با خطا مواجه شد'));
    }
  }


}