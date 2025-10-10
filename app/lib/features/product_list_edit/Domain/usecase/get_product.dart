import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class GetProductUseCase implements UseCase<List<ProductEntity>, List<String>> {

  final ProductRepository _productRepository;

  GetProductUseCase(this._productRepository);

  @override
  Future<List<ProductEntity>> call({List<String>? params}) {
    print("usecase get product from repository... ");
    return _productRepository.getProducts(params!);
  }

}