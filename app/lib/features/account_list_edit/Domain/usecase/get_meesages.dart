import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/chat.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class GetMessageUseCase implements UseCase<List<MessageEntitiy>?, int> {

  final AccountRepository _accountRepository;

  GetMessageUseCase(this._accountRepository);

  @override
  Future<List<MessageEntitiy>?> call({int? params}) {
    print("usecase get account from repository... ");
    return _accountRepository.getMessages(params!);
  }

}