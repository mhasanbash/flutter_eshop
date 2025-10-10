import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class GetProductImageUseCase implements UseCase<List<ProductImageEntity>, int> {

  final ProductRepository _productRepository;

  GetProductImageUseCase(this._productRepository);

  @override
  Future<List<ProductImageEntity>> call({int ? params}) {
    print("usecase get product from repository... ");
    
    return _productRepository.getProductImage(params!);
  }

}