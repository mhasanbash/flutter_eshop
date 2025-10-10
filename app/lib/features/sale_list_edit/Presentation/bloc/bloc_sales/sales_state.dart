part of 'sales_bloc.dart';

sealed class SaleState extends Equatable {
  final SalesReportModel? report;
  final String? message;
  const SaleState({this.report, this.message});
  
  @override
  List<Object> get props => [];
}

class SaleLoading extends SaleState { 
  const SaleLoading();
}

class SaleDone extends SaleState {
  const SaleDone(SalesReportModel ? report) : super(report : report);
}


class ErrorState extends SaleState {
  final String message;

  const ErrorState(this.message);
}