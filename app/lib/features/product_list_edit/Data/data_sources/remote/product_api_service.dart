import 'dart:io';
import 'dart:math';
import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';
import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/product_list_edit/Data/models/product_category.dart';
import 'package:app/features/product_list_edit/Data/models/product_image.dart';
import 'package:app/injection_container.dart';
import 'package:dio/dio.dart'; 

String generateRandomNumberString(int length) {
  final random = Random();
  String result = '';
  for (int i = 0; i < length; i++) {
    result += random.nextInt(10).toString(); 
  }
  return result;
}


class ProductApiService {
  
  String? accessToken;
  final Dio api;

  // Authorization, base URL and token refresh are configured once for the
  // shared Dio instance in `initializeDependencies`.
  ProductApiService(this.api);
  // ProductApiService(this.api);

  // Future<void> addTokenToRequest() async {
  //   accessToken = await getAccessToken();

  //   api.interceptors.add(
  //     InterceptorsWrapper(
  //       onRequest: (options, handler) {
  //         // Add the access token to the request header
  //         if (!options.path.contains('http')) {
  //           options.path = '$baseURL${options.path}';
  //         }
  //         options.headers['Authorization'] = 'JWT $accessToken';
  //         return handler.next(options);
  //       },
  //       onError: (DioException e, handler) async {
  //         if (e.response?.statusCode == 401) {
  //           // If a 401 response is received, refresh the access token
            
  //           await refreshToken();
  //           accessToken = await getAccessToken();
  //           print('new access token : $accessToken');
  //           // Update the request header with the new access token
  //           e.requestOptions.headers['Authorization'] = 'JWT $accessToken';

  //           // Repeat the request with the updated header
  //           return handler.resolve(await api.fetch(e.requestOptions));
  //         }
  //         return handler.next(e);
  //       },
  //     ),
  //   );
  // }


  Future<List<ProductModel>> getProductsRequest(List<String> params) async {
    // await addTokenToRequest();
    try {
      final response;
      
      if(params[1] == ""){
        response = await api.get('/store/products/', queryParameters: {'search': params[0]});
      }
      else{
        //page=2
        String finalUrl = "/store/products/?page=${params[1]}";
        response = await api.get(finalUrl, queryParameters: {'search': params[0]});

      }
      

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data["results"];
        // print('data : $response.data');

        sl<ProductManager>().nextPageUrl = response.data["next"];
        sl<ProductManager>().count = response.data["count"];

        // print("data success fully get it from /store/products/");
        return (data.map((json) => ProductModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load product');
      }
    } catch (e) {
      // print('Error fetching product: $e');
      rethrow;
    }
  }

  Future<void> updateProductRequest(ProductModel product) async {
    try {
      final imagePath = product.image;
      final hasLocalImage = imagePath != null &&
          imagePath.isNotEmpty &&
          !imagePath.startsWith('http') &&
          File(imagePath).existsSync();

      FormData formData = FormData.fromMap({
        'subject': product.name,
        'description': product.description,
        'status': product.status,
        'category': product.category,
        if (hasLocalImage)
          'image': await MultipartFile.fromFile(imagePath),
      });

      final response = await api.patch(
        '/store/products/update/${product.slug}',
        data: formData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_serverMessage(response.data));
      }
    } on DioException catch (e) {
      throw Exception(_serverMessage(e.response?.data, fallback: 'به‌روزرسانی محصول ناموفق بود'));
    }
  }

  /// Creates a product and returns it (the server responds with the created
  /// object, which the editor needs in order to attach its variants).
  Future<ProductModel?> addProductRequest(ProductModel product) async {
    try {
      final imagePath = product.image;
      final hasLocalImage = imagePath != null &&
          imagePath.isNotEmpty &&
          !imagePath.startsWith('http') &&
          File(imagePath).existsSync();

      FormData formData = FormData.fromMap({
        'subject': product.name,
        'description': product.description,
        'status': product.status,
        'category': product.category,
        if (hasLocalImage)
          'image': await MultipartFile.fromFile(imagePath),
      });

      final response = await api.post(
        '/store/products/create',
        data: formData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_serverMessage(response.data));
      }

      final data = response.data;
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        if (map['id'] != null) return ProductModel.fromJson(map);
      }
      return null;
    } on DioException catch (e) {
      throw Exception(_serverMessage(e.response?.data, fallback: 'ثبت محصول ناموفق بود'));
    }
  }

  String _serverMessage(dynamic data, {String fallback = 'خطای سرور'}) {
    if (data is Map) {
      final detail = data['detail'] ?? data['subject'] ?? data['error'];
      if (detail != null) return detail.toString();
      final first = data.values.firstWhere(
        (value) => value != null,
        orElse: () => null,
      );
      if (first != null) return first.toString();
    } else if (data is String && data.isNotEmpty && data.length < 200) {
      return data;
    }
    return fallback;
  }


  Future<List<ProductImageModel>> getProductImagesRequest(int product_id) async {
    // await addTokenToRequest();
    try {
      final response = await api.get('/store/products/images/$product_id');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // print("data success fully get it from /store/products/images/");
        return (data.map((json) => ProductImageModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load product');
      }
    } catch (e) {
      print('Error fetching product: $e');
      rethrow;
    }
  }

  Future<void> addProductImageRequest(ProductImageModel img) async {
    // await addTokenToRequest();
    // print("img.imageurl : ${img.imageurl}");
    try {
      FormData formData = FormData.fromMap({
        'product': img.productid,

        if (img.imageurl != null)
          'image': await MultipartFile.fromFile(img.imageurl!),
      });

      final response = await api.post(
        '/store/products/images/upload',
        data: formData,
        
      );

      if (response.statusCode == 201) {
        // print(response.data.toString());
      } else {
        print("Failed to update server at /store/products/images/upload");
      }
    } catch (e) {
      print('Error updating product: $e');
    }
  }

  Future<void> deleteProductImageRequest(int id) async {
    // await addTokenToRequest();
    try {
      final response = await api.post('/store/products/images/delete', data: {'image_id': id});

      if (response.statusCode == 201) {
      // print(response.data.toString());
      } else {
        print("faild to update server in /store/products/images/delete");
      }
    } catch (e) {
      print('Error fetching accounts: $e');
    }
  }


  Future<List<ProductCategoryModel>> getCategoriesRequest() async {
    // await addTokenToRequest();
    try {
      final response = await api.get('/store/category/');


      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // print("data success fully get it from /store/category/");
        return (data.map((json) => ProductCategoryModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  /// Returns the created inventory item (including its server id) so a failed
  /// batch save can be retried without creating duplicate variants.
  Future<InventoryItemModel?> addInvetoryItemRequest(InventoryItemModel item) async{
    try {
      // print(item.barcode);
      FormData formData = FormData.fromMap({
        "product": item.product,
        "color": item.color,
        "size": item.size,
        // "eshop_quantity": item.eshop_quantity,
        "shop_quantity": item.shop_quantity,
        "barcode": item.barcode,
        "price" : item.price, 
        "raw_price" : item.raw_price,
        "discount":item.discount
      });

      final response = await api.post(
        '/store/inventoryitem/create',
        data: formData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_serverMessage(response.data));
      }

      final data = response.data;
      if (data is Map && data['id'] != null) {
        return InventoryItemModel.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } on DioException catch (e) {
      throw Exception(_serverMessage(
        e.response?.data,
        fallback: 'ثبت موجودی (${item.color ?? ''} / ${item.size ?? ''}) ناموفق بود',
      ));
    }
  }

  Future<void> updateInvetoryItemRequest(InventoryItemModel item) async{
    // await addTokenToRequest();

    try {
      // print(item.barcode);
      
      FormData formData = FormData.fromMap({
        "color": item.color,
        "size": item.size,
        // "eshop_quantity": item.eshop_quantity,
        "shop_quantity": item.shop_quantity,
        "price": item.price,
        "raw_price": item.raw_price,
        "discount": item.discount,
        // Existing items created without a barcode get one when the editor
        // prints labels; servers that don't accept it simply ignore it.
        if (item.barcode != null && item.barcode!.isNotEmpty)
          "barcode": item.barcode,
      });

      final response = await api.patch(
        '/store/inventoryitem/update/${item.id}',
        data: formData,
        
      );

      

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_serverMessage(response.data));
      }
    } on DioException catch (e) {
      throw Exception(_serverMessage(
        e.response?.data,
        fallback: 'به‌روزرسانی موجودی (${item.color ?? ''} / ${item.size ?? ''}) ناموفق بود',
      ));
    }
  }

  Future<void> deleteInventoryItemRequest(int id) async {
    // await addTokenToRequest();
    try {
      final response = await api.post('/store/inventoryitem/delete', data: {'entry_id': id});

      if (response.statusCode == 201) {
      // print(response.data.toString());
      } else {
        print("faild to update server in /store/inventoryitem/delete/${id}");
      }
    } catch (e) {
      print('Error deleting entry: $e');
    }
  }

  Future<ProductModel> getProductRequest(String name) async {
    // await addTokenToRequest();
    try {
      final response = await api.get('/store/products/detail/$name');

      if (response.statusCode == 200) {
        final data = response.data;
        // print("data success fully get it from /store/products/detail/$name");
        return (ProductModel.fromJson(data));
      } else {
        throw Exception('Failed to load product');
      }
    } catch (e) {
      print('Error fetching product: $e');
      rethrow;
    }
  }

  Future<List<InventoryItemModel>> getProductInventoryItemRequest(int productid) async {
    // await addTokenToRequest();
    try {
      final response = await api.get('/store/inventoryitem/$productid');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // print("data success fully get it from /store/inventoryitem/...");
        return (data.map((json) => InventoryItemModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load inventory product');
      }
    } catch (e) {
      print('Error fetching inventory product: $e');
      rethrow;
    }
  }

  Future<void> deleteProdcutRequest(List<int> ids) async {
    // await addTokenToRequest();
    try {
      final response = await api.post('/store/products/delete', data: {'ids': ids});

      if (response.statusCode == 201) {
      // print(response.data.toString());
      } else {
        print("faild to update server in /store/product/delete/");
      }
    } catch (e) {
      print('Error deleting product: $e');
    }
  }

  
}

