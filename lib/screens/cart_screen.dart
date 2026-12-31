import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../state/cart_state.dart';
import '../state/order_state.dart';
import 'orders_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onBackToHome});

  final VoidCallback? onBackToHome;
  static const double _freeShippingThreshold = 50.0;
  static const double _shippingFee = 5.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<Map<Product, int>>(
      valueListenable: CartState.items,
      builder: (context, items, _) {
        final subtotal = items.entries.fold<double>(
          0.0,
          (sum, entry) => sum + entry.key.price * entry.value,
        );
        final shippingFee = subtotal >= _freeShippingThreshold
            ? 0.0
            : _shippingFee;
        final remainingForFreeShip = (_freeShippingThreshold - subtotal).clamp(
          0.0,
          _freeShippingThreshold,
        );
        final total = subtotal + shippingFee;

        return Scaffold(
          appBar: AppBar(
            leading: onBackToHome == null
                ? null
                : IconButton(
                    tooltip: 'Về trang Khám phá',
                    onPressed: onBackToHome,
                    icon: const Icon(Icons.arrow_back),
                  ),
            title: Text(
              items.isEmpty ? 'Giỏ hàng' : 'Giỏ hàng (${CartState.itemCount})',
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: CartState.clear,
                  child: const Text('Xóa hết'),
                ),
            ],
          ),
          body: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 44,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Giỏ hàng đang trống',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Hãy chọn thêm sản phẩm Nội thất, Trang trí hoặc Gia dụng bếp bạn thích.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        if (onBackToHome != null) ...[
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: onBackToHome,
                            child: const Text('Tiếp tục mua sắm'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              remainingForFreeShip == 0
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.local_shipping_outlined,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                remainingForFreeShip == 0
                                    ? 'Đơn hàng của bạn được miễn phí vận chuyển!'
                                    : 'Mua thêm ${formatPrice(remainingForFreeShip)} để được miễn phí vận chuyển.',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final entry = items.entries.elementAt(index);
                          final product = entry.key;
                          final quantity = entry.value;
                          return Dismissible(
                            key: ObjectKey(product),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              decoration: BoxDecoration(
                                color: scheme.error,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: scheme.onError,
                              ),
                            ),
                            onDismissed: (_) => CartState.remove(product),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF232A26)
                                            : const Color(0xFFF2F0EA),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: product.thumbnail.isNotEmpty
                                          ? Image.network(
                                              product.thumbnail,
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, _, _) =>
                                                  _FallbackCategoryIcon(
                                                    category: product.category,
                                                  ),
                                            )
                                          : _FallbackCategoryIcon(
                                              category: product.category,
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            formatPrice(product.price),
                                            style: TextStyle(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _QtyButton(
                                          icon: Icons.remove,
                                          onTap: () => CartState.changeQuantity(
                                            product,
                                            quantity - 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          child: Text(
                                            '$quantity',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        _QtyButton(
                                          icon: Icons.add,
                                          onTap: () => CartState.add(product),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        border: Border(
                          top: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SummaryRow(
                                label: 'Tạm tính',
                                value: formatPrice(subtotal),
                              ),
                              const SizedBox(height: 6),
                              _SummaryRow(
                                label: 'Phí vận chuyển',
                                value: shippingFee == 0
                                    ? 'Miễn phí'
                                    : formatPrice(shippingFee),
                              ),
                              const Divider(height: 20),
                              _SummaryRow(
                                label: 'Tổng cộng',
                                value: formatPrice(total),
                                isTotal: true,
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () => _openCheckoutSheet(
                                    context,
                                    items: items,
                                    total: total,
                                  ),
                                  child: const Text(
                                    'Tiến hành đặt hàng',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 16),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = isTotal
        ? Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: isTotal ? style?.copyWith(color: scheme.primary) : style,
        ),
      ],
    );
  }
}

class _FallbackCategoryIcon extends StatelessWidget {
  const _FallbackCategoryIcon({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      'furniture' => Icons.chair_outlined,
      'home-decoration' => Icons.weekend_outlined,
      'kitchen-accessories' => Icons.kitchen_outlined,
      _ => Icons.home_outlined,
    };
    return Icon(icon, color: Theme.of(context).colorScheme.primary);
  }
}

Future<void> _openCheckoutSheet(
  BuildContext context, {
  required Map<Product, int> items,
  required double total,
}) async {
  final user = ApiService.instance.currentUser;
  final fullName = user == null
      ? ''
      : '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: fullName);
  final phoneController = TextEditingController(
    text: (user?['phone'] as String?) ?? '',
  );
  final addressController = TextEditingController();
  var paymentMethod = 'Thanh toán khi nhận hàng (COD)';

  final createdOrder = await showModalBottomSheet<Order>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      return StatefulBuilder(
        builder: (sheetContext, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin giao hàng',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Họ và tên người nhận',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Vui lòng nhập họ tên'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Số điện thoại',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Vui lòng nhập số điện thoại hợp lệ'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: addressController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Địa chỉ giao hàng',
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Vui lòng nhập địa chỉ giao hàng'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: paymentMethod,
                      decoration: InputDecoration(
                        labelText: 'Phương thức thanh toán',
                        prefixIcon: const Icon(Icons.payments_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Thanh toán khi nhận hàng (COD)',
                          child: Text('Thanh toán khi nhận hàng (COD)'),
                        ),
                        DropdownMenuItem(
                          value: 'Chuyển khoản ngân hàng',
                          child: Text('Chuyển khoản ngân hàng'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => paymentMethod = v);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Tổng thanh toán:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          formatPrice(total),
                          style: Theme.of(sheetContext).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          final summaryItems = items.entries
                              .map(
                                (e) => OrderItemSummary(
                                  title: e.key.title,
                                  quantity: e.value,
                                  price: e.key.price,
                                ),
                              )
                              .toList();
                          final order = OrderState.addOrder(
                            customerName: nameController.text.trim(),
                            phone: phoneController.text.trim(),
                            address: addressController.text.trim(),
                            paymentMethod: paymentMethod,
                            items: summaryItems,
                            total: total,
                          );
                          CartState.clear();
                          Navigator.of(sheetContext).pop(order);
                        },
                        child: const Text('Xác nhận đặt hàng'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  nameController.dispose();
  phoneController.dispose();
  addressController.dispose();

  if (createdOrder != null && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đặt đơn ${createdOrder.code} thành công!'),
          action: SnackBarAction(
            label: 'Xem đơn',
            textColor: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
          ),
        ),
      );
  }
}
