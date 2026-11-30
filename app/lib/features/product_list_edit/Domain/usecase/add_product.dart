import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class AddProductUseCase implements UseCase<ProductEntity?, ProductEntity> {
  final ProductRepository _productRepository;

  AddProductUseCase(this._productRepository);

  @override
  Future<ProductEntity?> call({ProductEntity? params}) async {
    return _productRepository.addProduct(params!);
  }
}
