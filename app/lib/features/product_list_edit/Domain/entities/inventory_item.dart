import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';
import 'package:flutter/material.dart';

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
  TextEditingController? countControllers;
  TextEditingController? priceControllersBySize;
  TextEditingController? rawPriceControllersBySize;
  TextEditingController? discountControllersBySize;
  TextEditingController? sizeControllersBySize;
  TextEditingController? colorControllersBySize;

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
    this.colorControllersBySize,
    this.countControllers,
    this.discountControllersBySize,
    this.priceControllersBySize,
    this.rawPriceControllersBySize,
    this.sizeControllersBySize,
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
      discount: model.discount,
      countControllers: TextEditingController(text: model.shop_quantity?.toString() ?? ""),
      priceControllersBySize: TextEditingController(text: model.price?.toString() ?? ""),
      rawPriceControllersBySize: TextEditingController(text: model.raw_price?.toString() ?? ""),
      discountControllersBySize: TextEditingController(text: model.discount?.toString() ?? ""),
      sizeControllersBySize: TextEditingController(text: model.size ?? ""),
      colorControllersBySize: TextEditingController(text: model.color ?? ""),
    );
  }
}