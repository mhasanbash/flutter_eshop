import 'package:app/core/resources/data_statet.dart';
import 'package:app/features/account_list_edit/Data/models/chat.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';

abstract class AccountRepository{
  // api servies
  Future<DataState<List<AccountEntitiy>>> getAccount(List<String> params);

  Future<List<AccountEntitiy>> getAccountDatabase(List<String> params);

  Future<AccountEntitiy?> getaAccount(String phone_number);

  Future<void> addAccounts(AccountEntitiy acc);

  Future<void> updateAccount(AccountEntitiy acc); 

  Future<void> deleteAccount(int id);

  Future<String?> getRefrenceName(String ref_code);

  Future<List<ChatModel>?> getChats();

  Future<List<MessageModel>?> getMessages(int user_id);

}