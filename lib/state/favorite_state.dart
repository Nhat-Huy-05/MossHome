import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Quản lý danh sách Yêu thích (Wishlist) kèm lưu bền vững bằng SharedPreferences.
class FavoriteState {
  static const _keyFavorites = 'moss_favorites';

  static final ValueNotifier<List<Product>> items =
      ValueNotifier<List<Product>>([]);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFavorites);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        items.value = decoded
            .whereType<Map<String, dynamic>>()
            .map(Product.fromJson)
            .toList();
      }
    } catch (_) {
      items.value = [];
    }
  }

  static bool isFavorite(Product product) {
    return items.value.any((p) => p.id == product.id);
  }

  static void toggle(Product product) {
    final current = List<Product>.of(items.value);
    final index = current.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      current.removeAt(index);
    } else {
      current.insert(0, product);
    }
    items.value = current;
    _save();
  }

  static void clear() {
    items.value = [];
    _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.value.map((p) => p.toJson()).toList());
    await prefs.setString(_keyFavorites, encoded);
  }

  FavoriteState._();
}
