import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class AddOrderUseCase implements UseCase<dynamic, OrderEntity> {

  final OrderRepository _orderRepository;

  AddOrderUseCase(this._orderRepository);

  @override
  Future<dynamic> call({OrderEntity ? params}) {
    print("usecase aad order from repository... $params");
    
    return _orderRepository.addOrder(params!);
  }
}