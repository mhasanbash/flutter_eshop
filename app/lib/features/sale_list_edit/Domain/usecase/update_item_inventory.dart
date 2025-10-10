import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class UpdateOrderItemInventoryCase implements UseCase<void, List<int>> {

  final OrderRepository _orderRepository;

  UpdateOrderItemInventoryCase(this._orderRepository);

  @override
  Future<void> call({List<int>? params}) {
    print("usecase update order from repository... $params");
    
    return _orderRepository.updateItemInv(params!);
  }
}