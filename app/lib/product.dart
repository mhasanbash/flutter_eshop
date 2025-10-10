class ProductRow {
  int product_id;
  int id;
  String name;
  double price;
  double takhfif;
  int count;
  String description;
  String image;
  String published;
  String status;
  String slug;
  List<dynamic> category;

  ProductRow({
    this.product_id = 0,
    this.id = 0,
    this.name = " ",
    this.price = 0.0,
    this.takhfif = 0.0,
    this.count = 0,
    this.description = " ",
    this.image = " ",
    this.published = " ",
    this.status = " ",
    this.slug = " ",
    required this.category
  });

  factory ProductRow.fromJson(Map<String, dynamic> json) {
    return ProductRow(
      id: json["id"] ?? 0,
      name: json['subject'] ?? 'بدون نام', 
      description: json['description'] ?? '',
      image: json['image'] ?? '', 
      published: json['published'] ?? '',
      status: json['status'] ?? '', 
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0, 
      takhfif: double.tryParse(json['discount']?.toString() ?? '0.0') ?? 0.0,
      slug: json['slug'] ?? '',
      category: json['category'] ?? [],
      count: int.parse(json['count']?.toString() ?? '0'),
      product_id: int.parse(json['product']?.toString() ?? '0')
    );
  }
}


class ProductImage {
  String imageurl;
  int id;

  ProductImage({
    this.id = 0,
    this.imageurl = " "
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] ?? 0,
      imageurl: "http://127.0.0.1:8000"+json["image"] ,
    );
  }
}

class ProductCategory {
  final int id;
  final String name;
  final String? slug;
  final int? parentId;

  ProductCategory({required this.id, required this.name, this.slug, this.parentId});


  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id'] ?? 0,
      name:json["name"] ?? "",
      slug: json['slug'] ?? "",
      parentId: json['parent'] 
    );
  }
}