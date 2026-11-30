import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One line of the current sales invoice.
class CartLine {
  CartLine({
    required this.inventoryItem,
    required this.name,
    required this.type,
    required this.sellingPrice,
    required this.rawPrice,
    required this.discount,
    required this.quantity,
    required this.maxQuantity,
    this.barcode = '',
  });

  final int inventoryItem;
  final String name;
  final String type;
  final double sellingPrice;
  final double rawPrice;
  final double discount;
  int quantity;
  int maxQuantity;
  final String barcode;

  double get gross => sellingPrice * quantity;

  double get itemDiscount => gross * discount / 100;

  double get total => gross - itemDiscount;

  double get rawTotal => rawPrice * quantity;

  Map<String, dynamic> toJson() => {
        'inventory_item': inventoryItem,
        'name': name,
        'type': type,
        'selling_price': sellingPrice,
        'raw_price': rawPrice,
        'discount': discount,
        'quantity': quantity,
        'max_quantity': maxQuantity,
        'barcode': barcode,
      };

  static CartLine fromJson(Map<String, dynamic> json) {
    final maxQuantity = (json['max_quantity'] as num?)?.toInt() ?? 0;
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    return CartLine(
      inventoryItem: (json['inventory_item'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      sellingPrice: (json['selling_price'] as num?)?.toDouble() ?? 0,
      rawPrice: (json['raw_price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      quantity: quantity.clamp(1, maxQuantity > 0 ? maxQuantity : quantity),
      maxQuantity: maxQuantity,
      barcode: (json['barcode'] ?? '').toString(),
    );
  }
}

/// Cart and checkout metadata persistence.
///
/// The previous screen kept the invoice only in memory, so a rebuild/crash
/// wiped the sale. Every change is now written to shared preferences and
/// restored on the next launch.
class CartStore {
  CartStore._();

  static const String _cartKey = 'sales_cart_v2';
  static const String _metaKey = 'sales_cart_meta_v2';

  static Future<List<CartLine>> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cartKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((json) => CartLine.fromJson(Map<String, dynamic>.from(json)))
          .where((line) => line.inventoryItem != 0)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCart(List<CartLine> lines) async {
    final prefs = await SharedPreferences.getInstance();
    if (lines.isEmpty) {
      await prefs.remove(_cartKey);
      return;
    }
    await prefs.setString(
      _cartKey,
      jsonEncode(lines.map((line) => line.toJson()).toList()),
    );
  }

  static Future<Map<String, dynamic>> loadMeta() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_metaKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // Ignore a corrupt meta entry.
    }
    return {};
  }

  static Future<void> saveMeta({
    required String phone,
    required String status,
    required double extraDiscount,
    required double paid,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _metaKey,
      jsonEncode({
        'phone': phone,
        'status': status,
        'extra_discount': extraDiscount,
        'paid': paid,
      }),
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
    await prefs.remove(_metaKey);
  }
}
