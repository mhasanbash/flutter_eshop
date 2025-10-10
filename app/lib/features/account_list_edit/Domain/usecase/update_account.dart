import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class UpdateAccountUseCase implements UseCase<void, AccountEntitiy> {

  final AccountRepository _accountRepository;

  UpdateAccountUseCase(this._accountRepository);

  @override
  Future<void> call({AccountEntitiy ? params}) async {
    print("usecase get account from repository... ");
    await _accountRepository.updateAccount(params!);
  }

}