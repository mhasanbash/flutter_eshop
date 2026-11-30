import 'dart:convert';

import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Data/models/order_item.dart';
import 'package:app/features/product_list_edit/Data/models/inventory_item.dart';
import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/sale_list_edit/Data/models/sale_metric.dart';
import 'package:app/functions/token_function.dart';
import 'package:app/injection_container.dart';
import 'package:dio/dio.dart';

class OrderApiService {
  String? accessToken;
  final Dio api;

  // The authentication interceptor is configured once for the shared Dio
  // instance (see core/network/api_client.dart).
  OrderApiService(this.api);

  Future<bool> refreshToken() async {
    final refresh = await getRefreshToken();
    final response = await api
        .post('/auth/jwt/refresh/', data: {'refresh': refresh});

    if (response.statusCode == 200) {
      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      await saveAccessToken(data['access'].toString());
      return true;
    }
    accessToken = null;
    return false;
  }

  String _message(dynamic data, String fallback) {
    if (data is Map) {
      final detail = data['detail'] ?? data['error'];
      if (detail != null) return detail.toString();
    }
    return fallback;
  }

  Future<dynamic> addOrderRequest(OrderModel newOrder) async {
    try {
      final response = await api.post(
        '/store/orders/order_create/',
        data: {
          'user': newOrder.user,
          'cost_raw': newOrder.cost_raw,
          'amount_raw': newOrder.amount_raw,
          'amount': newOrder.amount,
          'amount_paid': newOrder.amount_paid,
          'status': newOrder.status,
          'created_at': newOrder.created_at,
          'modified_at': newOrder.modified_at,
          'description': newOrder.description,
          'customer_phone': newOrder.customer_phone,
          'is_online': newOrder.is_online,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      throw Exception(_message(response.data, 'ثبت سفارش ناموفق بود'));
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'ثبت سفارش ناموفق بود. اتصال به سرور را بررسی کنید.'),
      );
    }
  }

  Future<OrderItemModel> getItemRequest(String barcode) async {
    try {
      final response =
          await api.get('/store/inventoryitem/detail/${barcode.trim()}');

      if (response.statusCode != 200) {
        throw Exception('کالایی با این بارکد پیدا نشد');
      }

      final invItem = InventoryItemModel.fromJson(response.data);
      final response2 =
          await api.get('/store/products/detailbyid/${invItem.product}');

      if (response2.statusCode != 200) {
        throw Exception('اطلاعات محصول این کالا دریافت نشد');
      }

      final product = ProductModel.fromJson(response2.data);

      return OrderItemModel(
        max_count: invItem.shop_quantity,
        discount: invItem.discount,
        inventoryItem: invItem.id,
        name: product.name,
        type: '${invItem.color ?? ''} / ${invItem.size ?? ''}',
        raw_price: invItem.raw_price,
        selling_price: invItem.price,
        count: 1,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('کالایی با بارکد «$barcode» پیدا نشد');
      }
      throw Exception('دریافت کالا ناموفق بود. اتصال به سرور را بررسی کنید.');
    }
  }

  Future<List<OrderModel>> getOrdersRequest(List<String> params) async {
    try {
      final Response response;
      if (params[3] == "") {
        response = await api.get('/store/orders/', queryParameters: {
          'date': params[0],
          'phonNumber': params[1],
          'status': params[2],
        });
      } else {
        response = await api.get('/store/orders/?page=${params[3]}',
            queryParameters: {
              'date': params[0],
              'phonNumber': params[1],
              'status': params[2],
            });
      }

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data["results"];
        sl<OrderManager>().nextPageUrl = response.data["next"];
        sl<OrderManager>().count = response.data["count"];
        return data.map((json) => OrderModel.fromJson(json)).toList();
      }
      throw Exception('Failed to load order');
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'دریافت سفارش‌ها ناموفق بود'),
      );
    }
  }

  /// Loads every order of a day, following pagination. Used by the
  /// end-of-day accounting report so no order is missed.
  Future<List<OrderModel>> getOrdersForDateRequest(String date) async {
    final orders = <OrderModel>[];
    try {
      Response response = await api.get('/store/orders/', queryParameters: {
        'date': date,
        'phonNumber': '',
        'status': '',
      });

      var guard = 0;
      while (true) {
        if (response.statusCode != 200) {
          throw Exception('دریافت سفارش‌های روز ناموفق بود');
        }
        final data = response.data;
        final results = (data is Map ? data['results'] : data) as List?;
        if (results == null) break;
        orders.addAll(results.map((json) => OrderModel.fromJson(json)));

        final next = data is Map ? data['next'] : null;
        guard++;
        if (next == null || next.toString().isEmpty || guard > 100) break;
        response = await api.get(next.toString());
      }
      return orders;
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'دریافت سفارش‌های روز ناموفق بود'),
      );
    }
  }

  Future<OrderModel> getOrderRequest(String ordercode) async {
    try {
      final response =
          await api.get('/store/orders/order_detail/$ordercode/');
      if (response.statusCode == 200) {
        return OrderModel.fromJson(response.data);
      }
      throw Exception('Failed to load order');
    } on DioException catch (e) {
      throw Exception(_message(e.response?.data, 'دریافت سفارش ناموفق بود'));
    }
  }

  Future<List<OrderItemModel>> getOrderItemListRequest(int id) async {
    try {
      final response =
          await api.get('/store/orders/order_item_list/$id/');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => OrderItemModel.fromJson(json)).toList();
      }
      throw Exception('Failed to load order items list');
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'دریافت اقلام سفارش ناموفق بود'),
      );
    }
  }

  Future<void> addOrderItemRequest(OrderItemModel orderItem) async {
    try {
      final response = await api.post(
        '/store/orders/order_item_create/',
        data: {
          'raw_price': orderItem.raw_price,
          'discount': orderItem.discount,
          'order': orderItem.order,
          'count': orderItem.count,
          'name': "${orderItem.name} / ${orderItem.type}",
          'inventoryItem': orderItem.inventoryItem,
          'selling_price': orderItem.selling_price,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_message(response.data, 'ثبت قلم سفارش ناموفق بود'));
      }
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'ثبت قلم سفارش ناموفق بود'),
      );
    }
  }

  Future<void> deleteOrdersRequest(List<int> ids) async {
    try {
      final response =
          await api.post('/store/orders/delete/', data: {'ids': ids});
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_message(response.data, 'حذف سفارش ناموفق بود'));
      }
    } on DioException catch (e) {
      throw Exception(_message(e.response?.data, 'حذف سفارش ناموفق بود'));
    }
  }

  Future<dynamic> updateOrderRequest(OrderModel order) async {
    try {
      final response = await api.put(
        '/store/orders/order_update/${order.ordercode}/',
        data: {
          'amount_paid': order.amount_paid,
          'status': order.status,
          'online_status': order.online_status,
          'modified_at': order.modified_at,
          'description': order.description,
          'is_online': order.is_online,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      throw Exception(_message(response.data, 'به‌روزرسانی سفارش ناموفق بود'));
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'به‌روزرسانی سفارش ناموفق بود'),
      );
    }
  }

  Future<void> updateInvetoryItemJustCountRequest(List<int> params) async {
    try {
      FormData formData = FormData.fromMap({
        "shop_quantity": params[1],
      });

      final response = await api.patch(
        '/store/inventoryitem/updateaftersell/${params[0]}',
        data: formData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(_message(response.data, 'کاهش موجودی ناموفق بود'));
      }
    } on DioException catch (e) {
      throw Exception(_message(e.response?.data, 'کاهش موجودی ناموفق بود'));
    }
  }

  Future<SalesReportModel> getSalesDataRequest(String type) async {
    try {
      final response = await api
          .get('/store/orders/salesmetrics/', queryParameters: {"type": type});

      if (response.statusCode == 200) {
        final List<dynamic> entriesJson = type == "month"
            ? response.data['monthly_data'] ?? []
            : response.data['daily_sales'] ?? [];
        final reportList = entriesJson
            .map((json) =>
                SalesEntryModel.fromJson(json, isMonthly: type == "month"))
            .toList();
        return SalesReportModel(
          totalAmount: response.data['total_amount'],
          totalAmountPaid: response.data['total_amount_paid'],
          totalAmountRaw: response.data['total_amount_raw'],
          sumPriceItems: response.data['sum_price_items'],
          sumRawPriceItems: response.data['sum_raw_price_items'],
          reportList: reportList,
        );
      }
      throw Exception('Failed to load salesmetrics');
    } on DioException catch (e) {
      throw Exception(
        _message(e.response?.data, 'دریافت گزارش فروش ناموفق بود'),
      );
    }
  }
}
