import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class GetItemsByOrderIdUseCase implements UseCase<List<OrderItemEntity>, int> {

  final OrderRepository _orderRepository;

  GetItemsByOrderIdUseCase(this._orderRepository);

  @override
  Future<List<OrderItemEntity>> call({int ? params}) {
    print("usecase get item from repository... $params");
    
    return _orderRepository.getItemsbyorderid(params!);
  }
}