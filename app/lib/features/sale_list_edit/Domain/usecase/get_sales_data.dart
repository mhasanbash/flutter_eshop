import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class GetSalesDataUseCase implements UseCase<SalesReportModel, String> {

  final OrderRepository _orderRepository;

  GetSalesDataUseCase(this._orderRepository);

  @override
  Future<SalesReportModel> call({String ? params}) {
    print("usecase get item from repository... $params");
    
    return _orderRepository.getSalesData(params!);
  }
}