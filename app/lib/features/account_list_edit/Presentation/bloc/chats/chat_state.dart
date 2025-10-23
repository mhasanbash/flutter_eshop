part of 'chat_bloc.dart';

sealed class ChatState extends Equatable {
  final List<ChatEntitiy>? chats;
  final List<MessageEntitiy>? msgs;

  const ChatState({this.chats, this.msgs});
  
  
  @override
  List<Object> get props => [];
}

class ChatsLoading extends ChatState { 
  const ChatsLoading();
}

class MessagesLoading extends ChatState { 
  const MessagesLoading();
}

class ChatsDone extends ChatState   {
  const ChatsDone(List<ChatEntitiy> chats) : super(chats : chats);

  ChatsDone copyWith({
    List<ChatEntitiy> ? chats,
  }) {
    return ChatsDone(
      chats ?? this.chats!,
    );
  }
}

class MessagesDone extends ChatState   {
  const MessagesDone(List<MessageEntitiy> msgs) : super(msgs : msgs);

  MessagesDone copyWith({
    List<MessageEntitiy> ? msgs,
  }) {
    return MessagesDone(
      msgs ?? this.msgs!,
    );
  }
}