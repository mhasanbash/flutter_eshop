import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class GetProductItemInvetoryUseCase implements UseCase<List<InventoryItemEntity>, int> {

  final ProductRepository _productRepository;

  GetProductItemInvetoryUseCase(this._productRepository);

  @override
  Future<List<InventoryItemEntity>> call({int ? params}) {
    print("usecase get product items from repository... ");
    
    return _productRepository.getProductInventoryItem(params!);
  }

}