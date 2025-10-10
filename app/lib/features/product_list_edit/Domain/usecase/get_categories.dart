import 'package:app/core/usecase/usecase.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';

class GetCategoriesUseCase implements UseCase<List<ProductCategoryEntity>, void> {

  final ProductRepository _productRepository;

  GetCategoriesUseCase(this._productRepository);

  @override
  Future<List<ProductCategoryEntity>> call({void params}) {
    print("usecase get product from repository... ");
    
    return _productRepository.getCategories();
  }

}