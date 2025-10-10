import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:floor/floor.dart';



@Entity(tableName: 'account', primaryKeys: ['id'])
class AccountModel extends AccountEntitiy {
  AccountModel({
  @PrimaryKey(autoGenerate: true)
  int? id,
  String? name,
  String? date_joined,
  String? phone_number,
  double? score,
  String? discount_code,
  String? reference_code,
  String? reference_name,
  bool? is_deleted,
  bool? is_updated
  }) : super(
          id: id,
          name: name,
          date_joined: date_joined,
          phone_number: phone_number,
          score: score,
          discount_code: discount_code,
          reference_code: reference_code,
          reference_name: reference_name,
          is_deleted: is_deleted,
          is_updated: is_updated
        );

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json["id"] ?? 0,
      name: json['name'] ?? 'بدون نام', 
      date_joined: json['date_joined'] ?? '',
      phone_number: json['phone_number'] ?? '', 
      score:double.tryParse(json['score']?.toString() ?? '0.0') ?? 0.0, 
      discount_code: json['discount_code'] ?? '', 
      reference_code: json['reference_code'] ?? '',
      is_deleted: json["is_deleted"] ?? false ,
      is_updated: json["is_updated"] ?? false ,
    );
  }

  factory AccountModel.fromEntity(AccountEntitiy entity) {
    return AccountModel(
      id: entity.id,
      name: entity.name,
      date_joined: entity.date_joined,
      phone_number: entity.phone_number,
      score: entity.score,
      discount_code: entity.discount_code,
      reference_code: entity.reference_code,
      reference_name: entity.reference_name
    );
  }
}

class AccountManager {
  String? nextPageUrl;
  String? phoneNumber;
}