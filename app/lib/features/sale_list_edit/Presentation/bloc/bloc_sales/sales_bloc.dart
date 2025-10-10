import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_sales_data.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'sales_event.dart';
part 'sales_state.dart';


class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final GetSalesDataUseCase _getSalesDataUseCase;

  SaleBloc(
    this._getSalesDataUseCase
    ) : super(const SaleLoading()){
      on <GetSaleReport> (onGetSaleReport);
    }



  Future<void> onGetSaleReport(GetSaleReport event, Emitter<SaleState> emit) async {
     emit(
         const SaleLoading()
     );
     try {
       final report = await _getSalesDataUseCase(params: event.type!);

       await Future<void>.delayed(const Duration(microseconds: 500));

       print(report);

       emit(SaleDone(report));
     } catch (e) {
       emit(const ErrorState('دریافت گزارش با خطا مواجه شد'));
     }
  }
}