import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class UpdateInventoryItemUseCase implements UseCase<void, InventoryItemEntity> {
 
  final ProductRepository _productRepository;

  UpdateInventoryItemUseCase(this._productRepository);

  @override
  Future<void> call({InventoryItemEntity ? params}) async {
    print("usecase update Inventory Item to repository... ");
    await _productRepository.updateItemInventory(params!);
  }

}