import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class GetAProductUseCase implements UseCase<ProductEntity, String> {

  final ProductRepository _productRepository;

  GetAProductUseCase(this._productRepository);

  @override
  Future<ProductEntity> call({String ? params}) {
    print("usecase get product from repository... ");
    return _productRepository.getProduct(params!);
  }

}