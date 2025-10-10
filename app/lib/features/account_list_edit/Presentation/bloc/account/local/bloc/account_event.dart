part of 'account_bloc.dart';

sealed class AccountEvent extends Equatable {
  final int ? id ;
  final AccountEntitiy ? acc;
  final List<AccountEntitiy> ? prevs;
  final String ? nextPageUrl;
  final String ? phoneNumber;

  const AccountEvent({this.acc, this.id, this.prevs, this.nextPageUrl, this.phoneNumber});

  @override
  List<Object?> get props => [acc, id];
}


class GetAccounts extends AccountEvent {
  const GetAccounts(String phoneNumber) : super(phoneNumber: phoneNumber); 
}

class SaveAccounts extends AccountEvent {
  const SaveAccounts(AccountEntitiy acc) : super(acc : acc); 
}

class UpdateAccounts extends AccountEvent {
  const UpdateAccounts(AccountEntitiy acc) : super(acc : acc); 
}

class DeleteAccounts extends AccountEvent {
  const DeleteAccounts(int id) : super(id : id);  
}

class LoadMoreAccounts extends AccountEvent {
  const LoadMoreAccounts(List<AccountEntitiy> prevs ,String nextPageUrl,String phoneNumber) : super(prevs:prevs ,nextPageUrl : nextPageUrl, phoneNumber:phoneNumber);  
}


