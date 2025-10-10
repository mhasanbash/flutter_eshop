part of 'order_detail_bloc.dart';

sealed class OrderDetailState extends Equatable {
  final OrderEntity? order;
  final List<OrderItemEntity> ? item_list;
  const OrderDetailState({this.order, this.item_list});
  
  @override
  List<Object?> get props => [order, item_list];
}

class OrderDetailLoading extends OrderDetailState { 
  const OrderDetailLoading();
}

class OrderDetailDone extends OrderDetailState {
  const OrderDetailDone(OrderEntity order, List<OrderItemEntity> ? item_list) : super(order : order, item_list: item_list);
  
  OrderDetailDone copyWith({
    OrderEntity? order,
    List<OrderItemEntity> ? item_list
  }) {
    return OrderDetailDone(
      order ?? this.order!,
      item_list ?? this.item_list,
    );
  }
}

class OrderDetailInitial extends OrderDetailState {}

class ErrorDetailState extends OrderDetailState {
  final String message;

  const ErrorDetailState(this.message);
}


