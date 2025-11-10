import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';


class OrderItemModel extends OrderItemEntity{
  OrderItemModel({
  int ? id,
  int ? order,
  int ? inventoryItem,
  double ? selling_price,
  double ? raw_price,
  double ? discount,
  int ? count,
  int ? max_count,
  String ? name,
  String ? type,
  }) : super(
        id: id, 
        order: order, 
        inventoryItem: inventoryItem, 
        selling_price: selling_price, 
        raw_price: raw_price, 
        discount: discount,
        count: count,
        max_count: max_count,
        name: name,
        type: type,
      );

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json["id"] ?? 0,
      order: json['order'] ?? 0,
      name: json['name'] ?? "----",
      inventoryItem: json['inventoryItem'] ?? 0,
      selling_price: double.tryParse(json['selling_price']?.toString() ?? '0.0'),
      raw_price: double.tryParse(json['raw_price']?.toString() ?? '0.0'),
      discount: double.tryParse(json['discount']?.toString() ?? '0.0'), 
      count: json['count'] ?? 0
    );
  }

  factory OrderItemModel.fromEntity(OrderItemEntity entity) {
    return OrderItemModel(
      id: entity.id, 
      order: entity.order, 
      inventoryItem: entity.inventoryItem, 
      selling_price: entity.selling_price, 
      raw_price: entity.raw_price, 
      discount: entity.discount,
      count: entity.count,
      max_count: entity.max_count,
      name: entity.name,
      type: entity.type
    );
  }
}