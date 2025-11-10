class OrderItemEntity {
  int ? id;
  int ? order;
  int ? inventoryItem;
  double ? selling_price;
  double ? raw_price;
  double ? discount;
  int ? count;
  int ? max_count;
  String ? name;
  int ? product;
  String? type;
  OrderItemEntity({
    this.id,
    this.order,
    this.inventoryItem,
    this.selling_price,
    this.raw_price,
    this.discount,
    this.count,
    this.max_count,
    this.name,
    this.product, 
    this.type
  });


}