import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/entities/chat.dart';
import 'package:floor/floor.dart';


class ChatModel extends ChatEntitiy {
  ChatModel({
  @PrimaryKey(autoGenerate: true)
  super.id,
  super.name,
  super.last_msg,
  super.user_id,
  super.is_read

  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json["id"] ?? 0,
      name: json['name'] ?? 'بدون نام', 
      last_msg: json['last_msg'] ?? '',
      user_id: json['user_id'] ?? '', 
      is_read: json["is_updated"] ?? false ,
    );
  }

  factory ChatModel.fromEntity(ChatEntitiy entity) {
    return ChatModel(
      id: entity.id,
      name: entity.name,
      last_msg: entity.last_msg,
      user_id: entity.user_id,
      is_read: entity.is_read,
    );
  }
}


class MessageModel extends MessageEntitiy {
  MessageModel({
  @PrimaryKey(autoGenerate: true)
  super.id,
  super.name,
  super.text,
  super.timestamp,
  super.is_read

  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json["id"] ?? 0,
      name: json['name'] ?? 'بدون نام', 
      text: json['text'] ?? '',
      timestamp: json['timestamp'] ?? '', 
      is_read: json["is_updated"] ?? false ,
    );
  }

  factory MessageModel.fromEntity(MessageEntitiy entity) {
    return MessageModel(
      id: entity.id,
      name: entity.name,
      text: entity.text,
      timestamp: entity.timestamp,
      is_read: entity.is_read,
    );
  }
}



class ChatManager {
  String? nextPageUrl;
  String? phoneNumber;
}