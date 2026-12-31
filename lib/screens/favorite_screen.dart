import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart_state.dart';
import '../state/favorite_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

/// Màn hình danh sách sản phẩm Yêu thích (lưu bền vững bằng SharedPreferences).
class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key, this.onExplorePressed});

  final VoidCallback? onExplorePressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ValueListenableBuilder<List<Product>>(
      valueListenable: FavoriteState.items,
      builder: (context, items, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              items.isEmpty ? 'Yêu thích' : 'Yêu thích (${items.length})',
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: FavoriteState.clear,
                  child: const Text('Xóa tất cả'),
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
                            Icons.favorite_border_rounded,
                            size: 44,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có sản phẩm yêu thích',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Bấm biểu tượng trái tim trên sản phẩm Nhà cửa & Đời sống bạn thích để lưu lại xem sau.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        if (onExplorePressed != null) ...[
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: onExplorePressed,
                            child: const Text('Khám phá ngay'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1100
                            ? 5
                            : constraints.maxWidth >= 800
                            ? 4
                            : constraints.maxWidth >= 520
                            ? 3
                            : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.70,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final product = items[index];
                            return ProductCard(
                              product: product,
                              onBuy: () {
                                CartState.add(product);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Đã thêm "${product.title}" vào giỏ hàng',
                                      ),
                                    ),
                                  );
                              },
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }
}
