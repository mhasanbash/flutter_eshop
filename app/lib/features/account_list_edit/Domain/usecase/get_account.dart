import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class GetAccountUseCase implements UseCase<List<AccountEntitiy>, List<String>> {

  final AccountRepository _accountRepository;

  GetAccountUseCase(this._accountRepository);

  @override
  Future<List<AccountEntitiy>> call({List<String>? params}) {
    print("usecase get account from repository... ");
    return _accountRepository.getAccountDatabase(params!);
  }

}