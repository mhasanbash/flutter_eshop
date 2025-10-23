class ChatEntitiy {
  int? id;
  String? name;
  String? last_msg;
  String? user_id;
  bool? is_read;
  
  ChatEntitiy({
    this.id,
    this.name,
    this.last_msg,
    this.user_id,
    this.is_read
  });

}

class MessageEntitiy {
  int? id;
  String? name;
  String? text;
  String? timestamp;
  bool? is_read;
  
  MessageEntitiy({
    this.id,
    this.name,
    this.text,
    this.timestamp,
    this.is_read
  });

}