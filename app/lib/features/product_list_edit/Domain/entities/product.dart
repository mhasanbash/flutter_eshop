class ProductEntity {
  int ? id;
  String ? name;
  String ? description;
  String ? image;
  String ? published;
  String ? status;
  String ? slug;
  int? category;
  List<dynamic>? all_parents;
  bool? is_available;
  double? price;

  ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.published,
    required this.status,
    required this.slug,
    required this.category,
    this.is_available,
    this.price,
    this.all_parents
  });
}