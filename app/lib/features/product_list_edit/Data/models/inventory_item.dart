import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';

class InventoryItemModel extends InventoryItemEntity{
  InventoryItemModel({
    int ? id,
    int ? product,
    int ? shop_quantity,
    String ? color,
    String ? size,
    String ? barcode,
    double ? raw_price,
    double ? price,
    double ? discount,
  }) : super(
        id: id,
        barcode: barcode,
        color: color,
        product: product,
        size: size,
        shop_quantity: shop_quantity,
        raw_price : raw_price,
        price: price,
        discount: discount
    );
  

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: json["id"] ?? 0,
      product: json['product_id'] ?? 0, 
      color: json['color'] ?? '',
      size: json['size'] ?? '', 
      barcode: json['barcode'] ?? '',
      shop_quantity: json['shop_quantity'] ??0,
      raw_price: double.tryParse(json['raw_price']?.toString() ?? '') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      discount: double.tryParse(json['discount']?.toString() ?? '') ?? 0,
    );
  }

  factory InventoryItemModel.fromEntity(InventoryItemEntity entity) {
    return InventoryItemModel(
      id: entity.id,
      barcode: entity.barcode,
      color: entity.color,
      product: entity.product,
      size: entity.size,
      shop_quantity: entity.shop_quantity,
      raw_price: entity.raw_price,
      price: entity.price,
      discount: entity.discount,
    );
  }


}
