import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class DeleteProductImageUseCase implements UseCase<void, int> {

  final ProductRepository _productRepository;

  DeleteProductImageUseCase(this._productRepository);

  @override
  Future<void> call({int ? params}) async {
    print("usecase delete account from repository... ");
    await _productRepository.deleteProductImage(params!);
  }

}