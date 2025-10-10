part of 'order_bloc.dart';

sealed class OrderState extends Equatable {
  final int ? id ;
  final List<OrderEntity> ? orders;
  final OrderItemEntity ? item;
  final int ? index;
  final String ? message;
  const OrderState({this.id, this.orders, this.item, this.index, this.message});
  
  @override
  List<Object> get props => [];
}

class OrdersLoading extends OrderState { 
  const OrdersLoading();
}

class ItemLoading extends OrderState { 
  const ItemLoading();
}

class OrdersDone extends OrderState {
  const OrdersDone(List<OrderEntity> ? orders) : super(orders : orders);
  OrdersDone copyWith({
    List<OrderEntity> ? orders,
  }) {
    return OrdersDone(
      orders ?? this.orders,
    );
  }
}

class ItemDone extends OrderState {
  final OrderItemEntity ? item;
  final int ? index;
  final String ? message;

  const ItemDone(this.item, this.index, this.message);

  ItemDone copyWith({
    OrderItemEntity? item,
    int ? index,
    String ? message
  }) {
    return ItemDone(
      item ?? this.item,
      index ?? this.index,
      message ?? this.message
    );
  }
}

class ErrorState extends OrderState {
  final String message;

  const ErrorState(this.message);
}




