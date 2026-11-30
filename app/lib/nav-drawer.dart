import 'package:app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// Side menu shared by every page.
class MyNavigationDrawer extends StatelessWidget {
  const MyNavigationDrawer({super.key});

  static const List<_DrawerItem> _items = <_DrawerItem>[
    _DrawerItem(
      icon: Icons.point_of_sale,
      label: AppStrings.navSales,
      route: AppRoutes.home,
    ),
    _DrawerItem(
      icon: Icons.inventory_2_outlined,
      label: AppStrings.navProducts,
      route: AppRoutes.products,
    ),
    _DrawerItem(
      icon: Icons.account_balance_wallet_outlined,
      label: AppStrings.navDailyReport,
      route: AppRoutes.dailyReport,
    ),
    _DrawerItem(
      icon: Icons.people_outline,
      label: AppStrings.navAccounts,
      route: AppRoutes.accounts,
    ),
    _DrawerItem(
      icon: Icons.receipt_long_outlined,
      label: AppStrings.navSalesReport,
      route: AppRoutes.salesReport,
    ),
    _DrawerItem(
      icon: Icons.shopping_bag_outlined,
      label: AppStrings.navPurchaseReport,
      route: AppRoutes.purchaseReport,
    ),
    _DrawerItem(
      icon: Icons.insights_outlined,
      label: AppStrings.navSalesChart,
      route: AppRoutes.salesChart,
    ),
    _DrawerItem(
      icon: Icons.chat_bubble_outline,
      label: AppStrings.navChats,
      route: AppRoutes.chats,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.drawerBackground,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/header.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: null,
          ),
          for (final _DrawerItem item in _items)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () => Navigator.pushReplacementNamed(context, item.route),
            ),
        ],
      ),
    );
  }
}

class _DrawerItem {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;
}
