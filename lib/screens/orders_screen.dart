import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../state/order_state.dart';
import '../theme/app_theme.dart';

/// Màn hình theo dõi Đơn hàng của tôi & Thống kê mua sắm.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.initialFilter});

  final OrderStatus? initialFilter;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng của tôi')),
      body: ValueListenableBuilder<List<Order>>(
        valueListenable: OrderState.orders,
        builder: (context, orders, _) {
          final totalRevenue = orders.fold<double>(
            0.0,
            (sum, o) => sum + o.total,
          );
          final totalItems = orders.fold<int>(
            0,
            (sum, o) => sum + o.totalQuantity,
          );
          final visibleOrders = _selectedStatus == null
              ? orders
              : orders.where((o) => o.status == _selectedStatus).toList();

          final stats = [
            _OrderStat(
              label: 'Tổng đơn hàng',
              value: '${orders.length}',
              icon: Icons.receipt_long_outlined,
              color: AppTheme.mossGreen,
            ),
            _OrderStat(
              label: 'Tổng chi tiêu',
              value: formatPrice(totalRevenue),
              icon: Icons.payments_outlined,
              color: const Color(0xFF3E7C59),
            ),
            _OrderStat(
              label: 'Sản phẩm đã đặt',
              value: '$totalItems',
              icon: Icons.shopping_bag_outlined,
              color: AppTheme.warmAccent,
            ),
            const _OrderStat(
              label: 'Nhà cửa & Đời sống',
              value: '40 SP',
              icon: Icons.home_outlined,
              color: Color(0xFF5D6B62),
            ),
          ];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverGrid(
                          delegate: SliverChildListDelegate(
                            stats.map((stat) => _StatCard(stat: stat)).toList(),
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 124,
                              ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        sliver: SliverToBoxAdapter(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _StatusFilterChip(
                                  label: 'Tất cả (${orders.length})',
                                  selected: _selectedStatus == null,
                                  onTap: () =>
                                      setState(() => _selectedStatus = null),
                                ),
                                for (final status in OrderStatus.values)
                                  _StatusFilterChip(
                                    label: status.label,
                                    selected: _selectedStatus == status,
                                    onTap: () => setState(
                                      () => _selectedStatus = status,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (visibleOrders.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                'Chưa có đơn hàng nào ở trạng thái này.',
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          sliver: SliverList.separated(
                            itemCount: visibleOrders.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) =>
                                _OrderCard(order: visibleOrders[index]),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        labelStyle: TextStyle(
          color: selected ? Colors.white : scheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _OrderStat {
  const _OrderStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _OrderStat stat;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: stat.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(stat.icon, size: 18, color: stat.color),
            ),
            const Spacer(),
            Text(
              stat.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = order.items
        .map((i) => '${i.title} x${i.quantity}')
        .join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  order.code,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 8),
                _StatusLabel(status: order.status),
                const Spacer(),
                Text(
                  _formatDate(order.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              '${order.customerName} · ${order.phone}\n'
              '${order.address} · ${order.paymentMethod}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const Divider(height: 20),
            Row(
              children: [
                Text(
                  formatPrice(order.total),
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                if (order.status != OrderStatus.completed)
                  TextButton(
                    onPressed: () => OrderState.advanceStatus(order.code),
                    child: Text(
                      order.status == OrderStatus.processing
                          ? 'Xác nhận giao'
                          : 'Đã nhận hàng',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
