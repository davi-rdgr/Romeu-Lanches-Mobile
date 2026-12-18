import 'package:flutter/material.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/account/view/account_page.dart';
import 'package:romeu_lanches_mobile/features/catalog/view/catalog_page.dart';
import 'package:romeu_lanches_mobile/features/home/view/home_page.dart';
import 'package:romeu_lanches_mobile/features/orders/view/orders_page.dart';
import 'package:romeu_lanches_mobile/features/scaffold/view/app_bottom_nav.dart';
import 'package:signals_flutter/signals_flutter.dart';

class AppShell extends SignalWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffold = deps.scaffoldFullDependencies.scaffold;
    final pageIndex = scaffold.pageIndex.value;

    return Scaffold(
      body: IndexedStack(
        index: pageIndex,
        children: const [
          HomePage(),
          CatalogPage(),
          OrdersPage(),
          AccountPage(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: pageIndex,
        onSelected: scaffold.goTo,
        items: const [
          AppNavItem(Icons.home_outlined, Icons.home_rounded, 'Início'),
          AppNavItem(
            Icons.restaurant_menu_outlined,
            Icons.restaurant_menu_rounded,
            'Cardápio',
          ),
          AppNavItem(
            Icons.receipt_long_outlined,
            Icons.receipt_long_rounded,
            'Pedidos',
          ),
          AppNavItem(
            Icons.person_outline_rounded,
            Icons.person_rounded,
            'Conta',
          ),
        ],
      ),
    );
  }
}
