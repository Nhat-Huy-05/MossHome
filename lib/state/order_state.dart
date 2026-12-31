import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';

/// Quản lý danh sách Đơn hàng kèm lưu bền vững bằng SharedPreferences.
class OrderState {
  static const _keyOrders = 'moss_orders';

  static final List<Order> _seedOrders = [
    Order(
      code: '#MH1002',
      createdAt: DateTime(2026, 12, 22, 14, 30),
      customerName: 'Emily Johnson',
      phone: '0901234567',
      address: '123 Nguyễn Văn Cừ, Q.5, TP.HCM',
      paymentMethod: 'Thanh toán khi nhận hàng (COD)',
      items: const [
        OrderItemSummary(
          title: 'Annibale Colombo Bed',
          quantity: 1,
          price: 1899.99,
        ),
      ],
      total: 1899.99,
      status: OrderStatus.shipping,
    ),
    Order(
      code: '#MH1001',
      createdAt: DateTime(2026, 12, 20, 9, 15),
      customerName: 'Emily Johnson',
      phone: '0901234567',
      address: '123 Nguyễn Văn Cừ, Q.5, TP.HCM',
      paymentMethod: 'Chuyển khoản ngân hàng',
      items: const [
        OrderItemSummary(
          title: 'Decoration Swing',
          quantity: 1,
          price: 59.99,
        ),
        OrderItemSummary(
          title: 'Bamboo Spatula',
          quantity: 2,
          price: 7.99,
        ),
      ],
      total: 75.97,
      status: OrderStatus.completed,
    ),
  ];

  static final ValueNotifier<List<Order>> orders = ValueNotifier<List<Order>>(
    List<Order>.of(_seedOrders),
  );

  static int _nextNumber = 1003;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyOrders);
    if (raw == null || raw.isEmpty) {
      orders.value = List<Order>.of(_seedOrders);
      _syncNextNumber();
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        orders.value = decoded
            .whereType<Map<String, dynamic>>()
            .map(Order.fromJson)
            .toList();
        _syncNextNumber();
      }
    } catch (_) {
      orders.value = List<Order>.of(_seedOrders);
      _syncNextNumber();
    }
  }

  static void _syncNextNumber() {
    var maxNum = 1002;
    for (final order in orders.value) {
      final digits = order.code.replaceAll(RegExp(r'[^0-9]'), '');
      final parsed = int.tryParse(digits);
      if (parsed != null && parsed > maxNum) {
        maxNum = parsed;
      }
    }
    _nextNumber = maxNum + 1;
  }

  static Order addOrder({
    required String customerName,
    required String phone,
    required String address,
    required String paymentMethod,
    required List<OrderItemSummary> items,
    required double total,
  }) {
    final order = Order(
      code: '#MH${_nextNumber++}',
      createdAt: DateTime.now(),
      customerName: customerName,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      items: items,
      total: total,
      status: OrderStatus.processing,
    );
    orders.value = [order, ...orders.value];
    _save();
    return order;
  }

  static void advanceStatus(String code) {
    orders.value = orders.value.map((o) {
      if (o.code != code) return o;
      final next = switch (o.status) {
        OrderStatus.processing => OrderStatus.shipping,
        OrderStatus.shipping => OrderStatus.completed,
        OrderStatus.completed => OrderStatus.completed,
      };
      return o.copyWith(status: next);
    }).toList();
    _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(orders.value.map((o) => o.toJson()).toList());
    await prefs.setString(_keyOrders, encoded);
  }

  OrderState._();
}
