import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/entities/chat.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class GetChatUseCase implements UseCase<List<ChatEntitiy>?, void> {

  final AccountRepository _accountRepository;

  GetChatUseCase(this._accountRepository);

  @override
  Future<List<ChatEntitiy>?> call({ void params }) {
    print("usecase get chats from repository... ");
    return _accountRepository.getChats();
  }

}