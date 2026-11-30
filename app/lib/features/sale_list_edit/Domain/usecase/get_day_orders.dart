import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

/// Loads every order of a Jalali date (all pages), used by the end-of-day
/// accounting report.
class GetDayOrdersUseCase implements UseCase<List<OrderEntity>, String> {
  final OrderRepository _orderRepository;

  GetDayOrdersUseCase(this._orderRepository);

  @override
  Future<List<OrderEntity>> call({String? params}) {
    return _orderRepository.getOrdersForDate(params!);
  }
}
