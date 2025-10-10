import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

class AddOrderItemUseCase implements UseCase<void ,OrderItemEntity> {

  final OrderRepository _orderRepository;

  AddOrderItemUseCase(this._orderRepository);

  @override
  Future<void> call({OrderItemEntity ? params}) {
    print("usecase add item to repository... $params");
    
    return _orderRepository.addItems(params!);
  }
}