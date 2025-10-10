import 'package:app/features/sale_list_edit/Domain/entities/order.dart';


class OrderModel extends OrderEntity{
  OrderModel({
  int ? id,
  int ? user,
  String ? customer_phone,
  double ? amount,
  double ? amount_paid,
  double ? cost_raw,
  double ? amount_raw,
  String ? created_at,
  String ? modified_at,
  String ? description,
  String ? status,
  String ? ordercode,
  String ? customer_name,
  bool? is_online
  }) : super(
        id: id, 
        user: user, 
        customer_phone: customer_phone,
        amount: amount, 
        amount_paid: amount_paid, 
        cost_raw: cost_raw,
        amount_raw: amount_raw,
        created_at: created_at, 
        modified_at: modified_at, 
        description: description, 
        status: status, 
        ordercode: ordercode, 
        is_online: is_online,
        customer_name: customer_name
        
      );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json["id"] ?? 0,
      user: json['user'] ?? 0, 
      created_at: json['created_at'] ?? '',
      modified_at: json['modified_at'] ?? '', 
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
      amount_paid: double.tryParse(json['amount_paid']?.toString() ?? '0.0') ?? 0.0,
      cost_raw: double.tryParse(json['cost_raw']?.toString() ?? '0.0') ?? 0.0,
      amount_raw: double.tryParse(json['amount_raw']?.toString() ?? '0.0') ?? 0.0,
      description: json['description'] ?? '',
      status: json['status'],
      is_online: json['is_online'],
      ordercode: json['ordercode'],
      customer_phone: json['customer_phone'] 
    );
  }

  factory OrderModel.fromEntity(OrderEntity entity) {
    return OrderModel(
      id: entity.id, 
      user: entity.user, 
      created_at: entity.created_at, 
      modified_at: entity.modified_at, 
      amount: entity.amount, 
      amount_paid: entity.amount_paid, 
      cost_raw: entity.cost_raw,
      amount_raw: entity.amount_raw,
      description: entity.description, 
      status: entity.status, 
      is_online: entity.is_online, 
      ordercode: entity.ordercode,
      customer_phone: entity.customer_phone, 
    );
  }
}

class OrderManager {
  String? nextPageUrl;
  int? count;
}