import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class GetItemUseCase implements UseCase<OrderItemEntity, String> {

  final OrderRepository _orderRepository;

  GetItemUseCase(this._orderRepository);

  @override
  Future<OrderItemEntity> call({String ? params}) {
    print("usecase get item from repository... $params");
    
    return _orderRepository.getItem(params!);
  }
}