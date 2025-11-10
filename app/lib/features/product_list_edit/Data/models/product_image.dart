import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';


class ProductImageModel extends ProductImageEntity {
  ProductImageModel({
    int ? id,
    String ? imageurl,
    int? productid,
  }) : super(id: id, imageurl: imageurl, productid: productid);
  

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: json['id'] ?? 0,
      imageurl: json["image"] ,
      productid: json["product"] 
    );
  }

  factory ProductImageModel.fromEntity(ProductImageEntity entity) {
    return ProductImageModel(
      id: entity.id, 
      imageurl: entity.imageurl,
      productid: entity.productid
    );
  }
}