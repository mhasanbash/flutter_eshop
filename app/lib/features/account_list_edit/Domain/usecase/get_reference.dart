import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';

class GetReferencetUseCase implements UseCase<String, String> {

  final AccountRepository _accountRepository;

  GetReferencetUseCase(this._accountRepository);

  @override
  Future<String> call({String ? params}) async {
    print("usecase get account from repository... ");
    String name = (await _accountRepository.getRefrenceName(params!))!;
    print("name is ${name}");
    return name;
  }

}