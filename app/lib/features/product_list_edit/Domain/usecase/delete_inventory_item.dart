import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class DeleteInventoryItemUseCase implements UseCase<void, int> {

  final ProductRepository _productRepository;

  DeleteInventoryItemUseCase(this._productRepository);

  @override
  Future<void> call({int ? params}) async {
    print("usecase delete inventory item from repository... ");
    await _productRepository.deleteInventoryItem(params!);
  }

}