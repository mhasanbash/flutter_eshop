import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores unsaved product-editor input so a crash, a low-memory kill, or an
/// accidental back press cannot destroy a long variant-entry session.
class ProductDraftStore {
  ProductDraftStore._();

  static const String _prefix = 'product_editor_draft_';

  static String _key(int? productId) => '$_prefix${productId ?? 'new'}';

  static Future<void> save(int? productId, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = Map<String, dynamic>.from(data)
      ..['saved_at'] = DateTime.now().toIso8601String();
    await prefs.setString(_key(productId), jsonEncode(payload));
  }

  static Future<Map<String, dynamic>?> load(int? productId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(productId));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      await clear(productId);
    }
    return null;
  }

  static Future<void> clear(int? productId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(productId));
  }
}
