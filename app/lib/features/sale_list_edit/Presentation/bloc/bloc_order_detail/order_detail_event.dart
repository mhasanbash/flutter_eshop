part of 'order_detail_bloc.dart';

sealed class OrderDetailEvent extends Equatable {
  final OrderEntity ? order;
  final String ? ordercode;
  final List<OrderItemEntity>? items;

  const OrderDetailEvent({this.ordercode, this.order, this.items});

  @override
  List<Object?> get props => [ordercode];
}


class GetOrder extends OrderDetailEvent {
  const GetOrder(String ordercode) : super(ordercode : ordercode);
}

class AddOrderDeatil extends OrderDetailEvent {
  const AddOrderDeatil(OrderEntity order, List<OrderItemEntity> items) : super(order : order, items: items);
}

class UpdateOrderDeatil extends OrderDetailEvent {
  const UpdateOrderDeatil(OrderEntity order,) : super(order : order);
}


