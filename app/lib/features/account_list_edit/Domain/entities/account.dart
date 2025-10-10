class AccountEntitiy {
  int? id;
  String? name;
  String? date_joined;
  String? phone_number;
  double? score;
  String? discount_code;
  String? reference_code;
  String? reference_name;
  bool? is_deleted;
  bool? is_updated;
  
  AccountEntitiy({
    this.id,
    this.name,
    this.date_joined,
    this.phone_number,
    this.score,
    this.discount_code,
    this.reference_code,
    this.reference_name,
    this.is_deleted,
    this.is_updated
  });

}