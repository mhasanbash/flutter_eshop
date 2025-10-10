import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class DeleteProductsUseCase implements UseCase<void, List<int>> {

  final ProductRepository _productRepository;

  DeleteProductsUseCase(this._productRepository);

  @override
  Future<void> call({List<int> ? params}) async {
    print("usecase delete inventory item from repository... ");
    await _productRepository.deleteProducts(params!);
  }

}