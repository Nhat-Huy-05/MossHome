import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../models/order.dart';
import '../state/app_settings.dart';
import '../state/order_state.dart';
import '../widgets/profile_view.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

/// Màn hình Tài khoản & Cài đặt của MossHome.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.onBackToHome});

  final VoidCallback? onBackToHome;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Future<void> _dangXuat() async {
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openOrders([OrderStatus? initialFilter]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersScreen(initialFilter: initialFilter),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Hồ sơ cá nhân')),
          body: const SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: ProfileView(),
          ),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final currentSize = AppSettings.fontSize.value;
            return AlertDialog(
              title: const Text('Điều chỉnh cỡ chữ'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cỡ chữ hiện tại: ${currentSize.round()}',
                    style: TextStyle(fontSize: currentSize),
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: currentSize,
                    min: 12,
                    max: 22,
                    divisions: 10,
                    label: currentSize.round().toString(),
                    onChanged: (v) {
                      setDialogState(() {});
                      AppSettings.setFontSize(v);
                      setState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Xong'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentUser = ApiService.instance.currentUser;
    final avatarUrl = currentUser?['image'] as String?;
    final fullName = (currentUser != null)
        ? '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'
              .trim()
        : 'Khách hàng MossHome';
    final email = (currentUser?['email'] as String?) ?? 'Chưa có email';

    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // 1. Thẻ tài khoản đang đăng nhập
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _openProfile,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: scheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          backgroundImage:
                              (avatarUrl != null && avatarUrl.isNotEmpty)
                              ? NetworkImage(avatarUrl)
                              : null,
                          child: (avatarUrl == null || avatarUrl.isEmpty)
                              ? Icon(
                                  Icons.person,
                                  color: scheme.primary,
                                  size: 28,
                                )
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fullName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Đơn hàng của tôi (cập nhật trực tiếp theo OrderState)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Row(
                  children: [
                    Text(
                      'Đơn hàng của tôi',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _openOrders(),
                      child: const Text('Xem tất cả'),
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<List<Order>>(
                valueListenable: OrderState.orders,
                builder: (context, orders, _) {
                  final processingCount = orders
                      .where((o) => o.status == OrderStatus.processing)
                      .length;
                  final shippingCount = orders
                      .where((o) => o.status == OrderStatus.shipping)
                      .length;
                  final completedCount = orders
                      .where((o) => o.status == OrderStatus.completed)
                      .length;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: _OrderQuickAction(
                              icon: Icons.inventory_2_outlined,
                              label: 'Đang xử lý',
                              count: processingCount,
                              onTap: () => _openOrders(OrderStatus.processing),
                            ),
                          ),
                          Expanded(
                            child: _OrderQuickAction(
                              icon: Icons.local_shipping_outlined,
                              label: 'Đang giao',
                              count: shippingCount,
                              onTap: () => _openOrders(OrderStatus.shipping),
                            ),
                          ),
                          Expanded(
                            child: _OrderQuickAction(
                              icon: Icons.task_alt_rounded,
                              label: 'Hoàn thành',
                              count: completedCount,
                              onTap: () => _openOrders(OrderStatus.completed),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // 3. Tùy chỉnh hiển thị (lưu bền vững bằng SharedPreferences)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
                child: Text(
                  'Hiển thị & Ứng dụng',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ValueListenableBuilder<double>(
                      valueListenable: AppSettings.fontSize,
                      builder: (context, fontSize, _) => ListTile(
                        leading: _TileIcon(
                          icon: Icons.format_size_rounded,
                          color: scheme.primary,
                        ),
                        title: const Text(
                          'Cỡ chữ',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Kích thước hiện tại: ${fontSize.round()}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _showFontSizeDialog,
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: scheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: AppSettings.darkMode,
                      builder: (context, dark, _) => SwitchListTile(
                        secondary: _TileIcon(
                          icon: Icons.dark_mode_outlined,
                          color: scheme.primary,
                        ),
                        title: const Text(
                          'Chế độ tối',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Giao diện dịu mắt vào ban đêm'),
                        value: dark,
                        onChanged: (v) => AppSettings.setDarkMode(v),
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: scheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                    ListTile(
                      leading: _TileIcon(
                        icon: Icons.verified_user_outlined,
                        color: scheme.primary,
                      ),
                      title: const Text(
                        'Hồ sơ & GET /auth/me',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Đồng bộ hồ sơ và kiểm tra Bearer Token',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _openProfile,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 4. Đăng xuất
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _dangXuat,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade300),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text(
                    'Đăng xuất',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderQuickAction extends StatelessWidget {
  const _OrderQuickAction({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              backgroundColor: scheme.primary,
              child: Icon(icon, size: 26, color: scheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  const _TileIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
