import 'package:app/core/resources/data_statet.dart';
import 'package:app/features/account_list_edit/Data/data_sources/remote/account_api_service.dart';
import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Data/models/chat.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_reference.dart';
import 'package:app/injection_container.dart';
import 'package:dio/dio.dart';
import 'dart:io';

class AccountRepositoryImpl implements AccountRepository {

  final AccountApiService _accountApiService;
  AccountRepositoryImpl(this._accountApiService);

  @override
  Future<DataState<List<AccountModel>>> getAccount(List<String> params) async {
    final res = await _accountApiService.fetchAccounts(params);
    print(res);
    try{
      if (res.isNotEmpty) {
        print("repository get it data...");
        return DataSuccess(res);
      }
      else {
        final requestOptions = RequestOptions(
          path: '/your-api-endpoint',  
          method: 'GET',              
          headers: {},                 
        );
        return DataFailed(DioException(
          type: DioExceptionType.unknown,
          requestOptions: requestOptions)
          );
      }
    }
    on DioException catch(e) {
      return DataFailed(e);
    }
  }


  @override
  Future<List<AccountModel>> getAccountDatabase(List<String> params) async {



    final dataState = await getAccount(params);
    
    if (dataState is DataSuccess && dataState.data!.isNotEmpty){
      print("datastate is data success full");
      for (var acc in dataState.data!){
        
        acc.reference_name = await sl<GetReferencetUseCase>().call(params: acc.reference_code);
        print("account name : ${acc.name}");
        print('reference name of this account : ${acc.reference_name}');
      }
    }
    else if (dataState is DataFailed){
      print("error in fetching data");
    }
    
    return dataState.data!;
  }


  @override
  Future<void> addAccounts(AccountEntitiy acc) async {

    await _accountApiService.addAccountsRequest(AccountModel.fromEntity(acc));

  }


  @override
  Future<String?> getRefrenceName(String refCode) async {
    print('refcode is : $refCode');
    String? refName = await _accountApiService.getRefrenceNameRequest(refCode);
    print('refName is : $refName');
    return refName;
  }


  @override
  Future<void> updateAccount(AccountEntitiy acc) async {
    await _accountApiService.updateAccountsRequest(AccountModel.fromEntity(acc));
  }

  @override
  Future<void> deleteAccount(int id) async {
    await _accountApiService.deleteAccountsRequest(id);
  }

  @override
  Future<AccountEntitiy?> getaAccount(String phone_number) async {
    final acc =  await _accountApiService.getaAccountRequest(phone_number);

    return acc;
  }

  @override
  Future<List<ChatModel>?> getChats() async {
    final chats = await _accountApiService.getChatsRequest();
    return chats;
  }

  @override
  Future<List<MessageModel>?> getMessages(int user_id) async {
    final msgs = await _accountApiService.getMessagesRequest(user_id);
    return msgs;
  }

  
  
}