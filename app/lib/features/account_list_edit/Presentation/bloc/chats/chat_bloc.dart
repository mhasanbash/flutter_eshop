import 'package:app/features/account_list_edit/Domain/entities/chat.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_meesages.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_chats.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatUseCase _getChatUseCase;
  final GetMessageUseCase _getMessageUseCase;

  ChatBloc(
    this._getChatUseCase,
    this._getMessageUseCase,

    ) : super(const ChatsLoading()){
      on <GetChats> (ongetChats);
      on <GetMessages> (ongetMessages);
    }

    Future<void> ongetChats(GetChats event, Emitter<ChatState> emit) async {
      late List<ChatEntitiy>? dataState; 
      dataState = await _getChatUseCase();

      emit(
          const ChatsLoading()
      );
      await Future<void>.delayed(const Duration(seconds: 2));
      emit(
          ChatsDone(dataState!)
      );
    }

    Future<void> ongetMessages(GetMessages event, Emitter<ChatState> emit) async {
      late List<MessageEntitiy>? dataState; 
      dataState = await _getMessageUseCase(params: event.user_id);

      emit(
          const MessagesLoading()
      );
      await Future<void>.delayed(const Duration(seconds: 2));
      emit(
          MessagesDone(dataState!)
      );
    }
}