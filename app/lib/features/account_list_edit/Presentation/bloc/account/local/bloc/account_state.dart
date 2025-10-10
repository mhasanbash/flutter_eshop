part of 'account_bloc.dart';

sealed class AccountState extends Equatable {
  final List<AccountEntitiy> ? accounts;

  const AccountState({this.accounts});
  
  
  @override
  List<Object> get props => [];
}

class AccountsLoading extends AccountState { 
  const AccountsLoading();
}

class AccountsDone extends AccountState   {
  const AccountsDone(List<AccountEntitiy> account) : super(accounts : account);

  AccountsDone copyWith({
    List<AccountEntitiy> ? accounts,
  }) {
    return AccountsDone(
      accounts ?? this.accounts!,
    );
  }
}

