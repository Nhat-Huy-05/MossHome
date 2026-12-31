import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../models/product.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/profile_view.dart';
import 'product_detail_screen.dart';

enum _ProductSort {
  featured('Mặc định'),
  priceAsc('Giá: Thấp → Cao'),
  priceDesc('Giá: Cao → Thấp'),
  ratingDesc('Đánh giá cao nhất');

  const _ProductSort(this.label);
  final String label;
}

/// Màn hình Khám phá của MossHome (Chủ đề: Nhà cửa & Đời sống).
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.onCartPressed});

  final VoidCallback? onCartPressed;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Tất cả';
  _ProductSort _sort = _ProductSort.featured;

  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _taiDanhSachSanPham();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _taiDanhSachSanPham({String? query}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await ApiService.instance.layDanhSachSanPham(
        limit: 30,
        query: query,
        category: _selectedCategory == 'Tất cả' ? null : _selectedCategory,
      );
      setState(() {
        _products = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải danh sách sản phẩm: $e';
        _products = sampleProducts;
        _isLoading = false;
      });
    }
  }

  List<Product> get _sortedProducts {
    final list = List<Product>.of(_products);
    switch (_sort) {
      case _ProductSort.featured:
        break;
      case _ProductSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _ProductSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _ProductSort.ratingDesc:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  IconData _categoryIcon(String slug) {
    return switch (slug) {
      'furniture' => Icons.chair_outlined,
      'home-decoration' => Icons.weekend_outlined,
      'kitchen-accessories' => Icons.kitchen_outlined,
      _ => Icons.apps_rounded,
    };
  }

  void _moManHinhProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Hồ sơ cá nhân')),
          body: const SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: ProfileView(),
          ),
        ),
      ),
    );
  }

  void _themVaoGio(Product product) {
    CartState.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã thêm "${product.title}" vào giỏ hàng'),
          action: widget.onCartPressed == null
              ? null
              : SnackBarAction(
                  label: 'Xem giỏ',
                  textColor: Colors.white,
                  onPressed: widget.onCartPressed!,
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentUser = ApiService.instance.currentUser;
    final firstName = (currentUser?['firstName'] as String?) ?? 'bạn';
    final avatarUrl = currentUser?['image'] as String?;

    final visibleProducts = _sortedProducts;
    final showFeaturedBanner =
        !_isLoading &&
        _selectedCategory == 'Tất cả' &&
        _searchController.text.trim().isEmpty &&
        visibleProducts.isNotEmpty;
    final featuredProduct = showFeaturedBanner ? visibleProducts.first : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: RefreshIndicator(
              onRefresh: () =>
                  _taiDanhSachSanPham(query: _searchController.text),
              child: CustomScrollView(
                slivers: [
                  // 1. Header chào hỏi + nhận diện Nhà cửa & Đời sống
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Xin chào, $firstName · Nhà cửa & Đời sống',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'MossHome',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: _moManHinhProfile,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.primary.withValues(alpha: 0.4),
                                  width: 1.5,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: scheme.primaryContainer,
                                backgroundImage:
                                    (avatarUrl != null && avatarUrl.isNotEmpty)
                                    ? NetworkImage(avatarUrl)
                                    : null,
                                child: (avatarUrl == null || avatarUrl.isEmpty)
                                    ? Icon(
                                        Icons.person,
                                        color: scheme.primary,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Thanh tìm kiếm + nút Sắp xếp
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              onSubmitted: (v) => _taiDanhSachSanPham(query: v),
                              decoration: InputDecoration(
                                hintText: 'Tìm nội thất, trang trí, đồ bếp...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                filled: true,
                                fillColor: scheme.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: scheme.outlineVariant.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: scheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                                suffixIcon: _searchController.text.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                          _taiDanhSachSanPham();
                                        },
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          PopupMenuButton<_ProductSort>(
                            tooltip: 'Sắp xếp sản phẩm',
                            initialValue: _sort,
                            onSelected: (value) =>
                                setState(() => _sort = value),
                            itemBuilder: (context) => [
                              for (final option in _ProductSort.values)
                                PopupMenuItem(
                                  value: option,
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(option.label)),
                                      if (_sort == option)
                                        Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: scheme.primary,
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                            child: Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: _sort == _ProductSort.featured
                                    ? scheme.surface
                                    : scheme.primary,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _sort == _ProductSort.featured
                                      ? scheme.outlineVariant.withValues(
                                          alpha: 0.6,
                                        )
                                      : scheme.primary,
                                ),
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                color: _sort == _ProductSort.featured
                                    ? scheme.onSurface
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 3. Banner nổi bật Nhà cửa & Đời sống
                  if (featuredProduct != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      sliver: SliverToBoxAdapter(
                        child: _FeaturedProductBanner(
                          product: featuredProduct,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                product: featuredProduct,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 4. Hàng danh mục có icon
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final slug = categories[index];
                          final selected = _selectedCategory == slug;
                          return ChoiceChip(
                            avatar: Icon(
                              _categoryIcon(slug),
                              size: 16,
                              color: selected
                                  ? Colors.white
                                  : scheme.onSurfaceVariant,
                            ),
                            label: Text(categoryLabel(slug)),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: scheme.primary,
                            backgroundColor: scheme.surface,
                            side: BorderSide(
                              color: selected
                                  ? scheme.primary
                                  : scheme.outlineVariant.withValues(
                                      alpha: 0.6,
                                    ),
                            ),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : scheme.onSurface,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCategory = slug);
                              _taiDanhSachSanPham(
                                query: _searchController.text,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // 5. Tóm tắt số lượng sản phẩm
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Text(
                            _isLoading
                                ? 'Đang tải sản phẩm...'
                                : '${visibleProducts.length} sản phẩm · ${categoryLabel(_selectedCategory)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          if (_sort != _ProductSort.featured)
                            Text(
                              _sort.label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // 6. Loading / Error / Product Grid
                  if (_isLoading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_errorMessage != null && visibleProducts.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 48,
                                color: scheme.error,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: scheme.error),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () => _taiDanhSachSanPham(
                                  query: _searchController.text,
                                ),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (visibleProducts.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text('Không tìm thấy sản phẩm phù hợp.'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      sliver: SliverLayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.crossAxisExtent;
                          final columns = width >= 1100
                              ? 5
                              : width >= 800
                              ? 4
                              : width >= 520
                              ? 3
                              : 2;
                          return SliverGrid(
                            delegate: SliverChildBuilderDelegate((context, i) {
                              final sp = visibleProducts[i];
                              return ProductCard(
                                product: sp,
                                onBuy: () => _themVaoGio(sp),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailScreen(product: sp),
                                  ),
                                ),
                              );
                            }, childCount: visibleProducts.length),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.70,
                                ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedProductBanner extends StatelessWidget {
  const _FeaturedProductBanner({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.mossGreen,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'NHÀ CỬA & ĐỜI SỐNG · NỔI BẬT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatPrice(product.price)} · ★ ${product.rating.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Khám phá ngay',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 104,
                height: 104,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.network(
                  product.thumbnail,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.home_outlined,
                    size: 40,
                    color: AppTheme.mossGreen,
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
