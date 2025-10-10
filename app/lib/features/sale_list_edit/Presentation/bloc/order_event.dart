part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  final String ? barcode ;
  final OrderEntity ? order;
  final List<OrderItemEntity> ? item_list;
  final int ? index;
  final String ? message;
  final String ? date;
  final List<int>? ids;//for delete order
  final List<OrderEntity>? prevs;
  final String? phoneNumber;
  final String? status;
  final String? page;

  const OrderEvent({this.order, this.barcode, this.item_list, this.index, this.message, this.date, this.ids, this.page, this.prevs, this.phoneNumber, this.status});

  @override
  List<Object?> get props => [barcode ,order, item_list];
}


class GetOrders extends OrderEvent {
  const GetOrders(String date, String phoneNumber, String? status, String page) : super(date : date, phoneNumber:phoneNumber, status:status, page: page);
}

class AddOrder extends OrderEvent {
  const AddOrder(OrderEntity newOrder) : super(order : newOrder);
}

class GetItem extends OrderEvent {
  const GetItem(String barcode) : super(barcode : barcode);
}

class DeleteItem extends OrderEvent {
  const DeleteItem(int index) : super(index : index);
}

class ChangeItem extends OrderEvent {
  const ChangeItem(String msg) : super(message: msg);
}

class DeleteOrders extends OrderEvent {
  const DeleteOrders(List<int> ids, String date, String phoneNumber, String status) : super(ids : ids, date : date, phoneNumber: phoneNumber, status: status);  
}

// class LoadMoreOrders extends OrderEvent {
//   const LoadMoreOrders(List<OrderEntity> prevs ,String nextPageUrl) : super(prevs:prevs ,nextPageUrl : nextPageUrl);  
// }

