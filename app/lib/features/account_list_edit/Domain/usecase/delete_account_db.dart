import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class DeleteLocalAccountUseCase implements UseCase<void, int> {

  final AccountRepository _accountRepository;

  DeleteLocalAccountUseCase(this._accountRepository);

  @override
  Future<void> call({int ? params}) async {
    print("usecase delete account from repository... ");
    await _accountRepository.deleteAccount(params!);
  }

}