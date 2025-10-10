import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class AddProductUseCase implements UseCase<void, ProductEntity> {
 
  final ProductRepository _productRepository;

  AddProductUseCase(this._productRepository);

  @override
  Future<void> call({ProductEntity ? params}) async {
    print("usecase add prdocut to repository... ");
    await _productRepository.addProduct(params!);
  }

}