part of 'sales_bloc.dart';

sealed class SaleEvent extends Equatable {
  final String? type;

  const SaleEvent({this.type});

  @override
  List<Object?> get props => [];
}

class GetSaleReport extends SaleEvent {
  const GetSaleReport(String type) : super(type : type);
}