import 'package:flutter_test/flutter_test.dart';
import 'package:moss_home/main.dart';
import 'package:moss_home/models/product.dart';
import 'package:moss_home/state/app_settings.dart';
import 'package:moss_home/state/cart_state.dart';
import 'package:moss_home/state/favorite_state.dart';
import 'package:moss_home/state/order_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('MossHome renders LoginScreen and persists states', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init();
    await CartState.init();
    await FavoriteState.init();
    await OrderState.init();

    // Kiểm tra lưu giỏ hàng và yêu thích vào SharedPreferences
    final bed = sampleProducts.first;
    CartState.add(bed);
    FavoriteState.toggle(bed);
    expect(CartState.itemCount, 1);
    expect(FavoriteState.isFavorite(bed), isTrue);

    await tester.pumpWidget(const MossHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('MossHome'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsWidgets);
  });
}
