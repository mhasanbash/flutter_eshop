import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class UpdateOrderUseCase implements UseCase<dynamic, OrderEntity> {

  final OrderRepository _orderRepository;

  UpdateOrderUseCase(this._orderRepository);

  @override
  Future<dynamic> call({OrderEntity ? params}) {
    print("usecase update order from repository... $params");
    
    return _orderRepository.updateOrder(params!);
  }
}