import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class AddInventoryItemUseCase
    implements UseCase<InventoryItemEntity?, InventoryItemEntity> {
  final ProductRepository _productRepository;

  AddInventoryItemUseCase(this._productRepository);

  @override
  Future<InventoryItemEntity?> call({InventoryItemEntity? params}) async {
    return _productRepository.addItemInventory(params!);
  }
}
