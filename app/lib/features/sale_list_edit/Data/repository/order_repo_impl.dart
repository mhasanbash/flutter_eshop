import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Data/models/order_item.dart';
import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';
import 'package:app/features/sale_list_edit/Data/data_sources/remote/sale_api_service.dart';


class OrderRepositoryImpl implements OrderRepository {

  final OrderApiService _orderApiService;

  OrderRepositoryImpl(this._orderApiService);

  @override
  Future<dynamic> addOrder(OrderEntity neword) async {
    return _orderApiService.addOrderRequest(OrderModel.fromEntity(neword));
  }

  @override
  Future<OrderItemEntity> getItem(String barcode) async {
    return _orderApiService.getItemRequest(barcode);
  }

  @override
  Future<List<OrderEntity>> getOrders(List<String> params) async {
    return _orderApiService.getOrdersRequest(params);
  }

  @override
  Future<List<OrderEntity>> getOrdersForDate(String date) async {
    return _orderApiService.getOrdersForDateRequest(date);
  }

  @override
  Future<OrderEntity> getOrder(String ordercode) async {
    return _orderApiService.getOrderRequest(ordercode);
  }

  @override
  Future<List<OrderItemEntity>> getItemsbyorderid(int id) async{
    return _orderApiService.getOrderItemListRequest(id);
  }

  @override
  Future<void> addItems(OrderItemEntity item) async {
    return _orderApiService.addOrderItemRequest(OrderItemModel.fromEntity(item));
  }

  @override
  Future<void> deleteOrders(List<int> ids) async {
    await _orderApiService.deleteOrdersRequest(ids);
  }

  @override
  Future<dynamic> updateOrder(OrderEntity ord) async {
    return _orderApiService.updateOrderRequest(OrderModel.fromEntity(ord));
  }

  @override
  Future<void> updateItemInv(List<int> params) async {
    return _orderApiService.updateInvetoryItemJustCountRequest(params);
  }

  @override
  Future<SalesReportModel> getSalesData(String type) async{
    return _orderApiService.getSalesDataRequest(type);
  }

}