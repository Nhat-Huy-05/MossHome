import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../screens/login_screen.dart';
import '../theme/app_theme.dart';

/// Hồ sơ cá nhân lấy từ DummyJSON, hỗ trợ tải lại trực tiếp từ GET /auth/me
/// và tự xử lý khi phiên đăng nhập hết hạn (HTTP 401 Unauthorized).
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isRefreshing = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? Colors.red.shade700 : null,
          content: Text(message),
        ),
      );
  }

  Future<void> _taiLaiThongTinMe() async {
    setState(() => _isRefreshing = true);
    try {
      await ApiService.instance.layThongTinMe();
      if (!mounted) return;
      setState(() {});
      _showMessage('Đã đồng bộ hồ sơ mới nhất từ GET /auth/me');
    } on SessionExpiredException catch (e) {
      if (!mounted) return;
      _showMessage(e.message, isError: true);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final code = e.response?.statusCode;
      if (code == 401) {
        await ApiService.instance.logout();
        if (!mounted) return;
        _showMessage(
          'Phiên đăng nhập đã hết hạn (401). Vui lòng đăng nhập lại.',
          isError: true,
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      } else {
        _showMessage(
          'Không thể kết nối máy chủ để tải hồ sơ. Vui lòng kiểm tra mạng!',
          isError: true,
        );
      }
    } catch (e) {
      _showMessage('Có lỗi xảy ra: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  Future<void> _dangXuat() async {
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = ApiService.instance.currentUser;

    final avatarUrl = user?['image'] as String?;
    final fullName = (user != null)
        ? '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim()
        : 'Khách hàng MossHome';
    final email = user?['email'] as String? ?? 'Chưa có email';
    final username = user?['username'] as String? ?? 'guest';
    final phone = user?['phone'] as String? ?? '';
    final gender = user?['gender'] as String? ?? '';
    final token = ApiService.instance.accessToken;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 112,
                width: double.infinity,
                color: AppTheme.mossGreen,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(16),
                child: Icon(
                  Icons.home_outlined,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
              ),
              Positioned(
                bottom: -44,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: scheme.surface,
                  child: CircleAvatar(
                    radius: 43,
                    backgroundColor: scheme.primary.withValues(alpha: 0.12),
                    backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                        ? NetworkImage(avatarUrl)
                        : null,
                    child: (avatarUrl == null || avatarUrl.isEmpty)
                        ? Icon(Icons.person, size: 42, color: scheme.primary)
                        : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 54),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '@$username · $email',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: scheme.onSurfaceVariant),
          ),
          if (phone.isNotEmpty || gender.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (phone.isNotEmpty) phone,
                if (gender.isNotEmpty) gender,
              ].join(' · '),
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      token != null
                          ? 'Đã xác thực Bearer Token (lưu cục bộ)'
                          : 'Chưa có Bearer Token',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Nút gọi trực tiếp GET /auth/me để kiểm tra Bearer Token & cập nhật hồ sơ
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isRefreshing ? null : _taiLaiThongTinMe,
                icon: _isRefreshing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sync_rounded, size: 18),
                label: Text(
                  _isRefreshing
                      ? 'Đang tải từ GET /auth/me...'
                      : 'Tải lại hồ sơ từ GET /auth/me',
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final preview = token == null
                          ? 'Không có token'
                          : '${token.substring(0, token.length > 24 ? 24 : token.length)}...';
                      _showMessage('Bearer Token: $preview');
                    },
                    icon: const Icon(Icons.key_rounded, size: 16),
                    label: const Text('Xem Token'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _dangXuat,
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: const Text('Đăng xuất'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}
