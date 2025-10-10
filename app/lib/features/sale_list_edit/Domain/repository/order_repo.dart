import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';

abstract class OrderRepository{
  // api servies
  Future<dynamic> addOrder(OrderEntity neword);

  Future<dynamic> updateOrder(OrderEntity ord);

  Future<OrderItemEntity> getItem(String barcode);

  Future<List<OrderEntity>> getOrders(List<String> params);

  Future<OrderEntity> getOrder(String ordercode);

  Future<List<OrderItemEntity>> getItemsbyorderid(int id);

  Future<void> addItems(OrderItemEntity items);

  Future<void> deleteOrders(List<int> ids);

  Future<void> updateItemInv(List<int> params);

  Future<SalesReportModel> getSalesData(String type);
}