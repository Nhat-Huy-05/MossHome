import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Quản lý Giỏ hàng kèm lưu bền vững xuống bộ nhớ máy bằng SharedPreferences.
class CartState {
  static const _keyCart = 'moss_cart_items';

  static final ValueNotifier<Map<Product, int>> items =
      ValueNotifier<Map<Product, int>>({});

  static int get itemCount =>
      items.value.values.fold(0, (total, quantity) => total + quantity);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCart);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final restored = <Product, int>{};
        for (final entry in decoded) {
          if (entry is Map<String, dynamic> &&
              entry['product'] is Map<String, dynamic>) {
            final product = Product.fromJson(
              entry['product'] as Map<String, dynamic>,
            );
            final qty = (entry['quantity'] as num?)?.toInt() ?? 1;
            if (qty > 0) {
              restored[product] = qty;
            }
          }
        }
        items.value = restored;
      }
    } catch (_) {
      items.value = {};
    }
  }

  static void add(Product product) {
    final updated = Map<Product, int>.of(items.value);
    updated.update(product, (quantity) => quantity + 1, ifAbsent: () => 1);
    items.value = updated;
    _save();
  }

  static void remove(Product product) {
    final updated = Map<Product, int>.of(items.value)..remove(product);
    items.value = updated;
    _save();
  }

  static void changeQuantity(Product product, int quantity) {
    final updated = Map<Product, int>.of(items.value);
    if (quantity <= 0) {
      updated.remove(product);
    } else {
      updated[product] = quantity;
    }
    items.value = updated;
    _save();
  }

  static void clear() {
    items.value = {};
    _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = items.value.entries
        .map((e) => {'product': e.key.toJson(), 'quantity': e.value})
        .toList();
    await prefs.setString(_keyCart, jsonEncode(payload));
  }

  CartState._();
}
