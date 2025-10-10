import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class GetaAccountUseCase implements UseCase<AccountEntitiy?, String> {

  final AccountRepository _accountRepository;

  GetaAccountUseCase(this._accountRepository);

  @override
  Future<AccountEntitiy?> call({String? params}) {
    print("usecase get one account from repository...");
    return _accountRepository.getaAccount(params!);
  }

}