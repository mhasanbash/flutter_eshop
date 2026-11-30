import 'package:app/core/network/api_client.dart';
import 'package:app/features/account_list_edit/Data/data_sources/remote/account_api_service.dart';
import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Data/models/lastupdate.dart';
import 'package:app/features/account_list_edit/Data/repository/account_repo_impl.dart';
import 'package:app/features/account_list_edit/Domain/repository/account_repo.dart';
import 'package:app/features/account_list_edit/Domain/usecase/delete_account_db.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_a_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_account_db.dart';
import 'package:app/features/account_list_edit/Domain/usecase/add_account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_chats.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_meesages.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_reference.dart';
import 'package:app/features/account_list_edit/Domain/usecase/update_account.dart';
import 'package:app/features/account_list_edit/Presentation/bloc/account/local/bloc/account_bloc.dart';
import 'package:app/features/account_list_edit/Presentation/bloc/chats/chat_bloc.dart';
import 'package:app/features/product_list_edit/Data/models/product.dart';

import 'package:app/features/product_list_edit/Data/repository/product_repo_impl.dart';
import 'package:app/features/product_list_edit/Domain/repository/product_repo.dart';
import 'package:app/features/product_list_edit/Data/data_sources/remote/product_api_service.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_a_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_categories.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_image_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_product.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/bloc/product_bloc.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/bloc_product_detail/product_detail_bloc.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/image_entity_product_bloc/image_entity_product_bloc.dart';
import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Data/repository/order_repo_impl.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/add_order.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/add_order_item.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/delete_order.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_barcode.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_item_by_orderid.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_orderdetail.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_day_orders.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_orders.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/get_sales_data.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/update_item_inventory.dart';
import 'package:app/features/sale_list_edit/Domain/usecase/update_order.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_order_detail/order_detail_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_sales/sales_bloc.dart';
import 'package:app/login/login.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'package:app/features/sale_list_edit/Presentation/bloc/order_bloc.dart';
import 'package:app/features/sale_list_edit/Data/data_sources/remote/sale_api_service.dart';
import 'package:app/features/sale_list_edit/Domain/repository/order_repo.dart';

final sl = GetIt.instance;

const String ip = "https://api.pgmode.ir";
const String username = "09370239209";
const String password= "";


class ConfigService {
  String _baseUrl = ip;

  String get baseUrl => _baseUrl;

  /// Accepts a host or a full URL. An empty value keeps the current server
  /// instead of producing a broken "http://" base URL.
  void setBaseUrl(String value) {
    
    _baseUrl = value;
    //.replaceFirst(RegExp(r'/+$'), '');
  }
}


Future<void> initializeDependencies() async {
  final login_info = LoginDetail(username, password, ip);
  sl.registerSingleton<LoginDetail>(login_info);

  sl.registerSingleton<ConfigService>(ConfigService());
  
  //Dio: one shared client with one auth interceptor for the whole app.
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
  ));
  configureApiClient(dio, baseUrl: () => sl<ConfigService>().baseUrl);

  sl.registerSingleton<Dio>(dio);

  //Api Servies
  sl.registerSingleton<AccountApiService>(AccountApiService(sl()));

  sl.registerSingleton<ProductApiService>(ProductApiService(sl()));

  sl.registerSingleton<OrderApiService>(OrderApiService(sl()));

  // Account Repository
  sl.registerSingleton<AccountRepository>(AccountRepositoryImpl(sl()));
  // Product Repository
  sl.registerSingleton<ProductRepository>(ProductRepositoryImpl(sl()));
  // order Repository
  sl.registerSingleton<OrderRepository>(OrderRepositoryImpl(sl()));


  // Account Use Case
  sl.registerSingleton<GetAccountUseCase>(GetAccountUseCase(sl()));

  //sl.registerSingleton<GetLocalAccountUseCase>(GetLocalAccountUseCase(sl()));
  sl.registerSingleton<AddAccountUseCase>(AddAccountUseCase(sl()));
  sl.registerSingleton<DeleteLocalAccountUseCase>(DeleteLocalAccountUseCase(sl()));
  sl.registerSingleton<GetReferencetUseCase>(GetReferencetUseCase(sl()));
  sl.registerSingleton<UpdateAccountUseCase>(UpdateAccountUseCase(sl()));

  sl.registerSingleton<GetaAccountUseCase>(GetaAccountUseCase(sl()));

  sl.registerSingleton<GetChatUseCase>(GetChatUseCase(sl()));
  sl.registerSingleton<GetMessageUseCase>(GetMessageUseCase(sl()));

  // Product Use Case
  sl.registerSingleton<GetProductUseCase>(GetProductUseCase(sl()));
  
  sl.registerSingleton<GetCategoriesUseCase>(GetCategoriesUseCase(sl()));
  sl.registerSingleton<AddProductUseCase>(AddProductUseCase(sl()));

  sl.registerSingleton<GetProductImageUseCase>(GetProductImageUseCase(sl()));
  sl.registerSingleton<AddProductImageUseCase>(AddProductImageUseCase(sl()));
  sl.registerSingleton<DeleteProductImageUseCase>(DeleteProductImageUseCase(sl()));
  sl.registerSingleton<UpdateProductUseCase>(UpdateProductUseCase(sl()));

  sl.registerSingleton<AddInventoryItemUseCase>(AddInventoryItemUseCase(sl()));
  sl.registerSingleton<GetAProductUseCase>(GetAProductUseCase(sl()));
  sl.registerSingleton<GetProductItemInvetoryUseCase>(GetProductItemInvetoryUseCase(sl()));

  sl.registerSingleton<UpdateInventoryItemUseCase>(UpdateInventoryItemUseCase(sl()));
  sl.registerSingleton<DeleteInventoryItemUseCase>(DeleteInventoryItemUseCase(sl()));

  sl.registerSingleton<DeleteProductsUseCase>(DeleteProductsUseCase(sl()));

  sl.registerSingleton<ProductManager>(ProductManager());

  //order usecase
  sl.registerSingleton<GetItemUseCase>(GetItemUseCase(sl()));
  sl.registerSingleton<GetOrdersUseCase>(GetOrdersUseCase(sl()));
  sl.registerSingleton<GetDayOrdersUseCase>(GetDayOrdersUseCase(sl()));
  sl.registerSingleton<GetOrderDetailUseCase>(GetOrderDetailUseCase(sl()));
  sl.registerSingleton<GetItemsByOrderIdUseCase>(GetItemsByOrderIdUseCase(sl()));
  sl.registerSingleton<AddOrderUseCase>(AddOrderUseCase(sl()));
  sl.registerSingleton<AddOrderItemUseCase>(AddOrderItemUseCase(sl()));
  sl.registerSingleton<DeleteOrdersUseCase>(DeleteOrdersUseCase(sl()));

  sl.registerSingleton<UpdateOrderUseCase>(UpdateOrderUseCase(sl()));

  sl.registerSingleton<UpdateOrderItemInventoryCase>(UpdateOrderItemInventoryCase(sl()));

  sl.registerSingleton<GetSalesDataUseCase>(GetSalesDataUseCase(sl()));

  //bloc
  sl.registerSingleton<ProductBloc>(
    ProductBloc(sl(), sl(), sl(), sl()),
  );

  sl.registerSingleton<ProductDetailBloc>(ProductDetailBloc(sl(),sl(),sl(), sl(), sl()));

  sl.registerSingleton<ImageEntityProductBloc>(ImageEntityProductBloc(sl(),sl(),sl(),sl(), sl(), sl(), sl()));

  sl.registerSingleton<AccountBloc>(
    AccountBloc(sl(), sl(), sl(), sl())
  );
  sl.registerSingleton<AccountManager>(AccountManager());

  sl.registerSingleton<ChatBloc>(ChatBloc(sl(), sl()));

  //order list pagination
  sl.registerSingleton<OrderManager>(OrderManager());
  sl.registerSingleton<OrderBloc>(
    OrderBloc(sl(), sl(), sl())
  );

  // sl.registerSingleton<OrderDetailBloc>(
  //   OrderDetailBloc(sl(), sl(), sl(),sl(), sl(), sl(), sl())
  // );

  
  sl.registerFactory<OrderDetailBloc>(() => OrderDetailBloc(sl(), sl(), sl(),sl(), sl(), sl(), sl(), sl(), sl(), sl()));

  sl.registerSingleton<SaleBloc>(SaleBloc(sl()));

}