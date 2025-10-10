import 'package:app/core/resources/data_statet.dart';
import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/delete_account_db.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_reference.dart';
import 'package:app/features/account_list_edit/Domain/usecase/add_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/update_account.dart';
import 'package:app/injection_container.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'account_event.dart';
part 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final GetAccountUseCase _getAccountUseCase;
  final AddAccountUseCase _saveAccountUseCase;
  final DeleteLocalAccountUseCase _deleteAccountUseCase;
  final UpdateAccountUseCase _updateAccountUseCase;

  AccountBloc(
    this._getAccountUseCase, 
    this._saveAccountUseCase, 
    this._deleteAccountUseCase,
    this._updateAccountUseCase
    ) : super(const AccountsLoading()){
      on <GetAccounts> (ongetAccount);
      on <SaveAccounts> (onsaveAccount);
      on <DeleteAccounts> (ondeleteAccount);
      on <UpdateAccounts> (onUpdateaccount);
      on <LoadMoreAccounts> (onLoadMoreAccounts);
    }


  Future<void> ongetAccount(GetAccounts event, Emitter<AccountState> emit) async {
    
    
    late List<AccountEntitiy> dataState; 
    dataState = await _getAccountUseCase(params: [event.phoneNumber!, ""]);

    emit(
        const AccountsLoading()
    );
    await Future<void>.delayed(const Duration(seconds: 2));
    emit(
        AccountsDone(dataState)
    );
  }

  Future<void> onsaveAccount(SaveAccounts saveAccount, Emitter<AccountState> emit) async {
    await _saveAccountUseCase(params: saveAccount.acc);
    emit(
        const AccountsLoading()
    );
    print("wait for 1 sec adding account ...");
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getAccountUseCase(params: ["", ""]);
    print("getting account done");
    emit(
        AccountsDone(dataState)
    );
  }

  Future<void> onUpdateaccount(UpdateAccounts saveAccount, Emitter<AccountState> emit) async {
    await _updateAccountUseCase(params: saveAccount.acc);
    emit(
        const AccountsLoading()
    );
    print("wait for 1 sec adding account ...");
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getAccountUseCase(params: ["", ""]);
    print("getting account done");
    emit(
        AccountsDone(dataState)
    );
  }

  Future<void> ondeleteAccount(DeleteAccounts deleteAccount, Emitter<AccountState> emit) async {
    print("deleting account");
    await _deleteAccountUseCase(params: deleteAccount.id);
    
    emit(
        const AccountsLoading()
    );
    print("wait for 1 sec deleting account ...");
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final dataState = await _getAccountUseCase(params: ["", ""]);
    print("getting account done");
    emit(
        AccountsDone(dataState)
    );
  }

  Future<void> onLoadMoreAccounts(LoadMoreAccounts event, Emitter<AccountState> emit) async {
    List<String> parameters = [event.phoneNumber! , sl<AccountManager>().nextPageUrl!];

    if (state is AccountsDone) {
      final currentState = state as AccountsDone;

      final list_order = await _getAccountUseCase(params: parameters);
      emit(const AccountsLoading());
      //emit inventory item ...
      event.prevs!.addAll(list_order);
      print("event.prevs : ${event.prevs}");
      
      emit(currentState.copyWith(accounts : event.prevs));
    }
    
  }
}
