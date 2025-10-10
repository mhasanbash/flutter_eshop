import 'package:app/features/sale_list_edit/Domain/usecase/delete_order.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_orders.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_barcode.dart';

part 'order_event.dart';
part 'order_state.dart';


class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetItemUseCase _getItemUseCase;
  final GetOrdersUseCase _getOrdersUsecase;
  final DeleteOrdersUseCase _deleteOrdersUseCase;

  OrderBloc(
    this._getItemUseCase, 
    this._getOrdersUsecase,
    this._deleteOrdersUseCase
    ) : super(const OrdersLoading()){
      on <AddOrder> (onAddOrder);
      on <GetItem> (onGetItem);
      on <GetOrders> (onGetOrders);
      on <DeleteItem> (onDeleteItem);
      on <ChangeItem> (onChangeCount);
      on <DeleteOrders> (ondeleteOrders);
    }

  
  Future<void> onGetOrders(GetOrders event, Emitter<OrderState> emit) async {
    List<String> parameters = [event.date??"", event.phoneNumber??"", event.status??"", event.page??""];
    emit(
        const OrdersLoading()
    );
    try {
      final list_order = await _getOrdersUsecase(params: parameters);
      await Future<void>.delayed(const Duration(microseconds: 50));
      emit(
          OrdersDone(list_order)
      );
    } catch (e) {
      emit(ErrorState('دریافت محصول با خطا مواجه شد'));
    }
    
  }

  Future<void> onAddOrder(AddOrder event, Emitter<OrderState> emit) async {
    emit(
        const OrdersLoading()
    );
    await Future<void>.delayed(const Duration(microseconds: 50));
    // emit(
    //     OrdersDone()
    // );
    
  }

  Future<void> onChangeCount(ChangeItem event, Emitter<OrderState> emit) async {

    if (state is ItemDone) {
      final currentState = state as ItemDone;
      emit(const ItemLoading());
      //emit inventory item ...
      
      emit(currentState.copyWith(message : event.message));
    }
    
  }


  Future<void> onGetItem(GetItem event, Emitter<OrderState> emit) async {
    emit(
        const ItemLoading()
    );
    try {
      final item = await _getItemUseCase(params: event.barcode);
      await Future<void>.delayed(const Duration(microseconds: 500));
      print(item);

      if (item.max_count == 0){
        emit(const ErrorState('مجصول موجود نمیباشد!'));
      }
      else{
        emit(ItemDone(item, null, ""));
      }
      
    } catch (e) {
      emit(const ErrorState('دریافت محصول با خطا مواجه شد'));
    }
    
  }

  Future<void> onDeleteItem(DeleteItem event, Emitter<OrderState> emit) async {
    emit(
        const ItemLoading()
    );
    await Future<void>.delayed(const Duration(microseconds: 50));
    emit(
        ItemDone(null, event.index,"")
    );
  }

  Future<void> ondeleteOrders(DeleteOrders deleteOrder, Emitter<OrderState> emit) async {
    List<String> parameters = [deleteOrder.date??"", deleteOrder.phoneNumber??"", deleteOrder.status??"", ""];

    await _deleteOrdersUseCase(params: deleteOrder.ids);

    
    emit(
        const OrdersLoading()
    );

    final list_order = await _getOrdersUsecase(params: parameters);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    emit(
        OrdersDone(list_order)
    );
  }
}

