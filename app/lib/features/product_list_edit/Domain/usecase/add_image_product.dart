import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class AddProductImageUseCase implements UseCase<void, ProductImageEntity> {

  final ProductRepository _productRepository;

  AddProductImageUseCase(this._productRepository);

  @override
  Future<void> call({ProductImageEntity ? params}) async {
    print("usecase add prdocut image to repository... ");
    await _productRepository.addProductImage(params!);
  }

}