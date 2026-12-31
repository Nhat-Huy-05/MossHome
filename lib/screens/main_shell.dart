import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart_state.dart';
import '../state/favorite_state.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'favorite_screen.dart';
import 'product_list_screen.dart';

/// Khung điều hướng chính 4 tab của MossHome:
/// 1. Khám phá  2. Yêu thích  3. Giỏ hàng  4. Tài khoản
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = IndexedStack(
      index: _index,
      children: [
        ProductListScreen(onCartPressed: () => setState(() => _index = 2)),
        FavoriteScreen(onExplorePressed: () => setState(() => _index = 0)),
        CartScreen(onBackToHome: () => setState(() => _index = 0)),
        AccountScreen(onBackToHome: () => setState(() => _index = 0)),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: constraints.maxWidth >= 1200
                      ? null
                      : NavigationRailLabelType.none,
                  extended: constraints.maxWidth >= 1200,
                  minExtendedWidth: 220,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    child: Icon(
                      Icons.home_outlined,
                      size: 30,
                      color: scheme.primary,
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: Text('Khám phá'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Yêu thích'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.shopping_bag_outlined),
                      selectedIcon: Icon(Icons.shopping_bag),
                      label: Text('Giỏ hàng'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Tài khoản'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            ),
          );
        }

        return Scaffold(
          body: content,
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Khám phá',
                ),
                const NavigationDestination(
                  icon: _FavoriteBadgeIcon(selected: false),
                  selectedIcon: _FavoriteBadgeIcon(selected: true),
                  label: 'Yêu thích',
                ),
                const NavigationDestination(
                  icon: _CartBadgeIcon(selected: false),
                  selectedIcon: _CartBadgeIcon(selected: true),
                  label: 'Giỏ hàng',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Tài khoản',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FavoriteBadgeIcon extends StatelessWidget {
  const _FavoriteBadgeIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Product>>(
      valueListenable: FavoriteState.items,
      builder: (context, items, _) {
        return Badge(
          isLabelVisible: items.isNotEmpty,
          label: Text('${items.length}'),
          child: Icon(selected ? Icons.favorite : Icons.favorite_border),
        );
      },
    );
  }
}

class _CartBadgeIcon extends StatelessWidget {
  const _CartBadgeIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<Product, int>>(
      valueListenable: CartState.items,
      builder: (context, items, _) {
        final count = items.values.fold(0, (total, q) => total + q);
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Icon(
            selected ? Icons.shopping_bag : Icons.shopping_bag_outlined,
          ),
        );
      },
    );
  }
}
