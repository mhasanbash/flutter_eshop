
class Order{
  int id;
  int user_id;
  double amount;
  String status;
  String created_at;
  String modified_at;
  String address;
  String order_code;
  bool is_online;
  String customer;
  String phone_number;

  Order({
    required this.id,
    required this.user_id,
    required this.amount,
    required this.status,
    required this.created_at,
    required this.modified_at,
    this.address = "",
    required this.order_code,
    required this.is_online,
    this.customer = "",
    this.phone_number = "",

  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json["id"] ?? 0,
      user_id: json['user'] ?? 'بدون نام', 
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0, 
      status: json['status'] ?? '',
      created_at: json['created_at'] ?? '', 
      modified_at: json['modified_at'] ?? '',
      is_online: json["is_online"] ?? false ,
      order_code: json['ordercode'] ?? " ",
    );
  }

}