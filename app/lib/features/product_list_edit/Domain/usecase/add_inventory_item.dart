import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class AddInventoryItemUseCase implements UseCase<void, InventoryItemEntity> {
 
  final ProductRepository _productRepository;

  AddInventoryItemUseCase(this._productRepository);

  @override
  Future<void> call({InventoryItemEntity ? params}) async {
    print("usecase add Inventory Item to repository... ");
    await _productRepository.addItemInventory(params!);
  }

}