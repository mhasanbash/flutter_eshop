import 'package:flutter/material.dart';


class MyNavigationDrawer extends StatelessWidget {
  const MyNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      
      backgroundColor: Colors.blue[100],
      child: ListView(
    // Important: Remove any padding from the ListView.
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/header.png"),
                fit: BoxFit.cover, // 👈 عکس رو کامل پخش می‌کنه
              ),
            ),
            child: null, // چون دیگه محتوای داخلی نمی‌خوای
          ),

          ListTile(
            leading: const Icon(Icons.point_of_sale),
            title: const Text('فروش (صندوق)'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('محصولات'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/product');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('گزارش پایان روز'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/dailyReport');
            },
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('کاربران'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/account');
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('گزارش فروش'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/report');
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('گزارش خرید'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/reportOfBuy');
            },
          ),
          ListTile(
            leading: const Icon(Icons.insights_outlined),
            title: const Text('نمودار فروش'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/sales');
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('گفت و گو'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/chats');
            },
          ),
        ],
      ),
    );
  }
}