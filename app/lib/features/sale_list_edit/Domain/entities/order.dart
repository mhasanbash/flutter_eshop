class OrderEntity {
  int ? id;
  int ? user;
  String ? customer_phone;
  String ? customer_name;
  double ? amount;
  double ? amount_paid;
  double ? cost_raw;
  double ? amount_raw;
  String ? created_at;
  String ? modified_at;
  String ? description;
  String ? status;
  String ? online_status;
  String ? ordercode;
  bool? is_online;
  String ? address;
  OrderEntity({
     this.id,
     this.user,
     this.created_at,
     this.modified_at,
     this.description,
     this.status,
     this.online_status,
     this.ordercode,
     this.is_online,
     this.customer_phone,
     this.customer_name,
     this.amount,
     this.amount_paid,
     this.amount_raw,
     this.cost_raw,
     this.address,
  });
}