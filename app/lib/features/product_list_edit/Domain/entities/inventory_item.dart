import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';

class InventoryItemEntity {
  int ? id;
  int ? product;
  int ? shop_quantity;
  int ? eshop_quantity;
  String ? color;
  String ? size;
  String ? barcode;
  double ? raw_price;
  double ? price;
  double ? discount;

  InventoryItemEntity({
    this.id,
    this.product,
    this.size,
    this.shop_quantity,
    this.eshop_quantity,
    this.color,
    this.raw_price,
    this.price,
    this.discount,
    required this.barcode,
  });


  factory InventoryItemEntity.fromModel(InventoryItemModel model) {
    return InventoryItemEntity(
      id: model.id,
      barcode: model.barcode,
      color: model.color,
      product: model.product,
      size: model.size,
      eshop_quantity: model.eshop_quantity,
      shop_quantity: model.shop_quantity,
      raw_price: model.raw_price,
      price: model.price,
      discount: model.discount
    );
  }
}