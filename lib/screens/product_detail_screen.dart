import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart_state.dart';
import '../state/favorite_state.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';

/// Màn hình Chi tiết sản phẩm hiển thị đầy đủ dữ liệu thật từ DummyJSON:
/// - Ảnh slide, danh mục, thương hiệu, giá, % giảm giá
/// - Tồn kho (stock), vận chuyển (shippingInformation), bảo hành (warrantyInformation)
/// - Mô tả chi tiết & Đánh giá từ khách hàng (reviews)
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _page = 0;
  bool _expanded = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatReviewDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    return '$day/$month/${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final product = widget.product;
    final images = product.images.isNotEmpty
        ? product.images
        : (product.thumbnail.isNotEmpty ? [product.thumbnail] : <String>[]);
    final imageCount = images.isEmpty ? 1 : images.length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 330,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: scheme.surface.withValues(alpha: 0.9),
                child: IconButton(
                  tooltip: 'Quay lại',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ValueListenableBuilder<List<Product>>(
                  valueListenable: FavoriteState.items,
                  builder: (context, _, _) {
                    final liked = FavoriteState.isFavorite(product);
                    return CircleAvatar(
                      backgroundColor: scheme.surface.withValues(alpha: 0.9),
                      child: IconButton(
                        tooltip: liked ? 'Bỏ yêu thích' : 'Yêu thích',
                        onPressed: () {
                          FavoriteState.toggle(product);
                          _showMessage(
                            liked
                                ? 'Đã bỏ khỏi Yêu thích'
                                : 'Đã lưu vào Yêu thích',
                          );
                        },
                        icon: Icon(
                          liked ? Icons.favorite : Icons.favorite_border,
                          color: liked ? Colors.red.shade600 : scheme.onSurface,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  images.isNotEmpty
                      ? PageView.builder(
                          controller: _pageController,
                          itemCount: imageCount,
                          onPageChanged: (page) => setState(() => _page = page),
                          itemBuilder: (context, index) => Container(
                            color: isDark
                                ? const Color(0xFF1F2622)
                                : const Color(0xFFF0EEE7),
                            padding: const EdgeInsets.all(24),
                            child: Image.network(
                              images[index],
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              },
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(Icons.home_outlined, size: 64),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: scheme.primaryContainer,
                          child: Center(
                            child: Icon(
                              Icons.home_outlined,
                              size: 64,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                  if (imageCount > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(imageCount, (index) {
                          final isCurrentPage = index == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isCurrentPage ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isCurrentPage
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Nhãn danh mục, thương hiệu & sao đánh giá
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        categoryLabel(product.category),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    if (product.brand.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.brand,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (product.rating > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppTheme.warmAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${product.rating.toStringAsFixed(1)} (${product.reviews.length})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      formatPrice(product.price),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (product.discountPercentage > 0) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.warmAccent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '-${product.discountPercentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: AppTheme.warmAccent,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 20),

                // Thông tin Tồn kho, Bảo hành, Vận chuyển từ DummyJSON
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _DetailInfoRow(
                          icon: Icons.inventory_2_outlined,
                          label: 'Tồn kho',
                          value: product.stock > 0
                              ? 'Còn ${product.stock} sản phẩm${product.availabilityStatus.isNotEmpty ? ' (${product.availabilityStatus})' : ''}'
                              : 'Hết hàng',
                        ),
                        if (product.shippingInformation.isNotEmpty) ...[
                          const Divider(height: 18),
                          _DetailInfoRow(
                            icon: Icons.local_shipping_outlined,
                            label: 'Vận chuyển',
                            value: product.shippingInformation,
                          ),
                        ],
                        if (product.warrantyInformation.isNotEmpty) ...[
                          const Divider(height: 18),
                          _DetailInfoRow(
                            icon: Icons.verified_outlined,
                            label: 'Bảo hành',
                            value: product.warrantyInformation,
                          ),
                        ],
                        if (product.returnPolicy.isNotEmpty) ...[
                          const Divider(height: 18),
                          _DetailInfoRow(
                            icon: Icons.assignment_return_outlined,
                            label: 'Đổi trả',
                            value: product.returnPolicy,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  'Mô tả sản phẩm',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  maxLines: _expanded ? null : 4,
                  overflow: _expanded ? null : TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
                  ),
                ),

                // Đánh giá từ khách hàng (reviews từ DummyJSON)
                if (product.reviews.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Đánh giá khách hàng (${product.reviews.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final review in product.reviews)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundColor: scheme.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Text(
                                      review.reviewerName.isNotEmpty
                                          ? review.reviewerName[0].toUpperCase()
                                          : 'K',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          review.reviewerName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        if (review.date.isNotEmpty)
                                          Text(
                                            _formatReviewDate(review.date),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(
                                      5,
                                      (i) => Icon(
                                        i < review.rating
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 15,
                                        color: AppTheme.warmAccent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (review.comment.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  review.comment,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  CartState.add(product);
                  _showMessage('Đã thêm "${product.title}" vào giỏ hàng');
                },
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: const Text('Thêm giỏ'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  CartState.add(product);
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
                },
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text('Mua ngay'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: scheme.primary),
        const SizedBox(width: 10),
        SizedBox(
          width: 86,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
