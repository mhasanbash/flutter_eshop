import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class GetOrderDetailUseCase implements UseCase<OrderEntity, String> {

  final OrderRepository _orderRepository;

  GetOrderDetailUseCase(this._orderRepository);

  @override
  Future<OrderEntity> call({String ? params}) {
    print("usecase get item from repository... $params");
    
    return _orderRepository.getOrder(params!);
  }
}