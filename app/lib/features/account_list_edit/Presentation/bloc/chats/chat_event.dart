part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  final int ? user_id;

  const ChatEvent({this.user_id});

  @override
  List<Object?> get props => [user_id];
}

class GetChats extends ChatEvent {
  const GetChats() : super(); 
}

class GetMessages extends ChatEvent {
  const GetMessages(int user_id) : super(user_id : user_id); 
}