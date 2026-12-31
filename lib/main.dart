import 'package:flutter/material.dart';

import 'api/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'state/app_settings.dart';
import 'state/cart_state.dart';
import 'state/favorite_state.dart';
import 'state/order_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khôi phục toàn bộ dữ liệu cục bộ từ SharedPreferences trước khi hiển thị UI
  await Future.wait([
    AppSettings.init(),
    ApiService.instance.init(),
    CartState.init(),
    FavoriteState.init(),
    OrderState.init(),
  ]);

  runApp(const MossHomeApp());
}

class MossHomeApp extends StatelessWidget {
  const MossHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSettings.darkMode,
      builder: (context, dark, _) => ValueListenableBuilder<double>(
        valueListenable: AppSettings.fontSize,
        builder: (context, size, _) => MaterialApp(
          title: 'MossHome · Nhà cửa & Đời sống',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(size / 16),
            ),
            child: child!,
          ),
          // Nếu đã có Bearer Token lưu trong máy -> vào thẳng MainShell
          home: ApiService.instance.isLoggedIn
              ? const MainShell()
              : const LoginScreen(),
        ),
      ),
    );
  }
}
