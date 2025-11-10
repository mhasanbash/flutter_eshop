import 'dart:convert';

import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Data/models/order_item.dart';
import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';
import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/functions/token_function.dart';
import 'package:app/injection_container.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

String baseURL = sl<ConfigService>().baseUrl;

class OrderApiService {
  
  String? accessToken;
  final Dio api;

  OrderApiService(this.api);

  Future<void> addTokenToRequest() async {
    accessToken = await getAccessToken();

    api.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add the access token to the request header
          if (!options.path.contains('http')) {
            options.path = '$baseURL${options.path}';
          }
          options.headers['Authorization'] = 'JWT $accessToken';
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // If a 401 response is received, refresh the access token
            
            await refreshToken();
            accessToken = await getAccessToken();
            print('new access token : $accessToken');
            // Update the request header with the new access token
            e.requestOptions.headers['Authorization'] = 'JWT $accessToken';

            // Repeat the request with the updated header
            return handler.resolve(await api.fetch(e.requestOptions));
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<bool> refreshToken() async {
    final refreshToken = await getRefreshToken();
    final response = await api
        .post('/auth/jwt/refresh/', data: {'refresh': refreshToken});

    if (response.statusCode == 200) {
      print('new access token ${response.data.toString()}');
      var data = jsonDecode(response.data);
      await saveAccessToken(data['access'].toString());
      return true;
    } else {
      // refresh token is wrong
      accessToken = null;
      //go to login
      return false;
    }
  }

  Future<dynamic> addOrderRequest(OrderModel newOrder) async {
    await addTokenToRequest();
    try {
      final response = await api.post('/store/orders/order_create/', 
      data: {'user': newOrder.user, 
      'cost_raw' : newOrder.cost_raw , 
      'amount_raw':newOrder.amount_raw , 
      'amount': newOrder.amount ,
      'amount_paid': newOrder.amount_paid, 
      'status':newOrder.status, 
      'created_at' : newOrder.created_at, 
      'modified_at' : newOrder.modified_at, 
      'description':newOrder.description, 
      'customer_phone':newOrder.customer_phone, 
      'is_online':newOrder.is_online});

      if (response.statusCode == 201) {
        return response.data;
      } else {
        print("faild to update server in /orders/order_create/");
        return response.data;
      }
    } catch (e) {
      print('Error while adding order: $e');
    }
  }

  Future<OrderItemModel> getItemRequest(String barcode) async {
    await addTokenToRequest();
    try {
      final response = await api.get('/store/inventoryitem/detail/${barcode}');

      if (response.statusCode == 200) {
        final data = response.data;
        print("data success fully get it from /store/inventoryitem/detail/${barcode}");

        final inv_item = InventoryItemModel.fromJson(data);
        print("id of inv item : ${inv_item.id}");
        

        final response2 = await api.get('/store/products/detailbyid/${inv_item.product}');

        if (response2.statusCode == 200) {
          final product = ProductModel.fromJson(response2.data);

          OrderItemModel newItem = OrderItemModel(
            max_count: inv_item.shop_quantity,
            discount: inv_item.discount,
            inventoryItem: inv_item.id,
            name: "${product.name}" ,
            type: "${inv_item.color} / ${inv_item.size}",
            raw_price: inv_item.raw_price,
            selling_price: inv_item.price,
            count: 1);


            return newItem;
        }
        else {
          throw Exception('Failed to load product');
        }
      } else {
        throw Exception('Failed to load inventory item');
      }
    } catch (e) {
      print('Error fetching product: $e');
      rethrow;
    }
  }

  Future<List<OrderModel>> getOrdersRequest(List<String> params) async {
    await addTokenToRequest();
    try {
      final response;
      if (params[3] == ""){
        response = await api.get('/store/orders/', queryParameters: {'date': params[0], 'phonNumber':params[1], 'status':params[2]});
      }
      else{
        String finalUrl = "/store/orders/?page=${params[3]}";
        response = await api.get(finalUrl, queryParameters: {'date': params[0], 'phonNumber':params[1], 'status':params[2]});
      }
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data["results"];

        sl<OrderManager>().nextPageUrl = response.data["next"];
        sl<OrderManager>().count = response.data["count"];

        print("data success fully get it from /store/inventoryitem/...");
        return (data.map((json) => OrderModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load order');
      }
    } catch (e) {
      print('Error fetching order: $e');
      rethrow;
    }
  }

  Future<OrderModel> getOrderRequest(String ordercode) async {
    await addTokenToRequest();
    try {
      final response = await api.get('/store/orders/order_detail/$ordercode/');

      if (response.statusCode == 200) {
        final data = response.data;
        print("data success fully get it from /store/orders/order_detail/$ordercode/");
        print(data);
        return OrderModel.fromJson(data);
      } else {
        throw Exception('Failed to load order');
      }
    } catch (e) {
      print('Error fetching order: $e');
      rethrow;
    }
  }

  Future<List<OrderItemModel>> getOrderItemListRequest(int id) async {
    await addTokenToRequest();
    try {
      final response = await api.get('/store/orders/order_item_list/$id/');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        print("data success fully get it from store/orders/order_item_list/$id/");
        return (data.map((json) => OrderItemModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load order items list');
      }
    } catch (e) {
      print('Error fetching order items list: $e');
      rethrow;
    }
  }

  Future<void> addOrderItemRequest(OrderItemModel orderItem) async {
    print("order : ${orderItem.order} , inventoryitem : ${orderItem.inventoryItem}");
    await addTokenToRequest();
    try {
      final response = await api.post('/store/orders/order_item_create/', 
      data: {'raw_price': orderItem.raw_price, 
      'discount' : orderItem.discount , 
      'order': orderItem.order, 
      'count': orderItem.count,
      'name': "${orderItem.name} / ${orderItem.type}", 
      'inventoryItem': orderItem.inventoryItem, 
      'selling_price' : orderItem.selling_price, 
      });

      if (response.statusCode == 201) {
      print(response.data.toString());
      } else {
        print("faild to update server in /orders/order_item_create/");
      }
    } catch (e) {
      print('Error while adding order item: $e');
    }
  }

  Future<void> deleteOrdersRequest(List<int> ids) async {
    await addTokenToRequest();
    try {
      final response = await api.post('/store/orders/delete/', data: {'ids': ids});

      if (response.statusCode == 201) {
      print(response.data.toString());
      } else {
        print("faild to update server in /store/orders/delete/");
      }
    } catch (e) {
      print('Error deleting order: $e');
    }
  }

  Future<dynamic> updateOrderRequest(OrderModel order) async {
      await addTokenToRequest();
      print("amount_paid: ${order.amount_paid}, status :${order.status}, modified_at : ${order.modified_at}, description: ${order.description}, is_online:${order.is_online}");
      try {
        final response = await api.put('/store/orders/order_update/${order.ordercode}/', 
        data: {
        'amount_paid': order.amount_paid, 
        'status':order.status, 
        'online_status':order.online_status,
        'modified_at' : order.modified_at, 
        'description':order.description, 
        'is_online':order.is_online});
        

        if (response.statusCode == 200) {
          return response.data;
        } else {
          print("faild to update server in /store/orders/order_update/${order.ordercode}/");
          return response.data;
        }
      } catch (e) {
        print('Error while updating order: $e');
      }
    }


  Future<void> updateInvetoryItemJustCountRequest(List<int> params) async{
    await addTokenToRequest();

    try {
      
      FormData formData = FormData.fromMap({
        "shop_quantity": params[1],
      });

      final response = await api.patch(
        '/store/inventoryitem/updateaftersell/${params[0]}',
        data: formData,
        
      );

      

      if (response.statusCode == 200) { 
        print(response.data.toString());
      } else {
        print("Failed to add inventory item to server at /store/inventoryitem/update");
      }
    } catch (e) {
      print('Error update inventory item: $e');
    }
  }

  Future<SalesReportModel> getSalesDataRequest(String type) async {
    await addTokenToRequest();
    try {
      final response = await api.get('/store/orders/salesmetrics/', queryParameters: {"type":type});
      
      if (response.statusCode == 200) {
        print("data is : ${response.data}");
        print("data success fully get it from /store/orders/salesmetrics/");
        final List<dynamic> entriesJson = type == "month" ? response.data['monthly_data'] ?? [] : response.data['daily_sales'] ?? [];
        //print(entriesJson);
        final reportList = entriesJson.map((json) => SalesEntryModel.fromJson(json, isMonthly: type == "month")).toList();
        return SalesReportModel(
          totalAmount: response.data['total_amount'], 
          totalAmountPaid: response.data['total_amount_paid'], 
          totalAmountRaw: response.data['total_amount_raw'], 
          sumPriceItems: response.data['sum_price_items'], 
          sumRawPriceItems: response.data['sum_raw_price_items'],
          reportList: reportList
          );
           
        //return json.decode(response.data);
      } else {
        throw Exception('Failed to load salesmetrics');
      }
    } catch (e) {
      print('Error fetching salesmetrics: $e');
      rethrow;
    }
  }
    
}