import 'package:flutter/material.dart';

enum OrderStatus {
  processing('processing', 'Đang xử lý', Color(0xFFE69524)),
  shipping('shipping', 'Đang giao', Color(0xFF2878D0)),
  completed('completed', 'Hoàn thành', Color(0xFF2D5A43));

  const OrderStatus(this.key, this.label, this.color);

  final String key;
  final String label;
  final Color color;

  static OrderStatus fromKey(String? key) {
    return OrderStatus.values.firstWhere(
      (s) => s.key == key,
      orElse: () => OrderStatus.processing,
    );
  }
}

class OrderItemSummary {
  const OrderItemSummary({
    required this.title,
    required this.quantity,
    required this.price,
  });

  final String title;
  final int quantity;
  final double price;

  factory OrderItemSummary.fromJson(Map<String, dynamic> json) {
    return OrderItemSummary(
      title: json['title'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'quantity': quantity,
    'price': price,
  };
}

class Order {
  const Order({
    required this.code,
    required this.createdAt,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.items,
    required this.total,
    required this.status,
  });

  final String code;
  final DateTime createdAt;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final List<OrderItemSummary> items;
  final double total;
  final OrderStatus status;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({OrderStatus? status}) {
    return Order(
      code: code,
      createdAt: createdAt,
      customerName: customerName,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      items: items,
      total: total,
      status: status ?? this.status,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return Order(
      code: json['code'] as String? ?? '#DH0000',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      customerName: json['customerName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? '',
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(OrderItemSummary.fromJson)
                .toList()
          : const [],
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.fromKey(json['status'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'createdAt': createdAt.toIso8601String(),
    'customerName': customerName,
    'phone': phone,
    'address': address,
    'paymentMethod': paymentMethod,
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
    'status': status.key,
  };
}
