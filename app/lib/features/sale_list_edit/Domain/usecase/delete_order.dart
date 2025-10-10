import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class DeleteOrdersUseCase implements UseCase<void, List<int>> {

  final OrderRepository _orderRepository;

  DeleteOrdersUseCase(this._orderRepository);

  @override
  Future<void> call({List<int> ? params}) async {
    print("usecase delete order from repository... ");
    await _orderRepository.deleteOrders(params!);
  }

}