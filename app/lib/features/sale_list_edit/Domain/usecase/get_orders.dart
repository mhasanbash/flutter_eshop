import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class GetOrdersUseCase implements UseCase<List<OrderEntity>, List<String>> {

  final OrderRepository _orderRepository;

  GetOrdersUseCase(this._orderRepository);

  @override
  Future<List<OrderEntity>> call({List<String> ? params}) {
    print("usecase get item from repository... $params");
    
    return _orderRepository.getOrders(params!);
  }
}