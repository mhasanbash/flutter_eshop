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
            title: const Text('فروش'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          ListTile(
            title: const Text('محصولات'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/product');
            },
          ),
          ListTile(
            title: const Text('کاربران'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/account');
            },
          ),
          ListTile(
            title: const Text('گزارش فروش'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/report');
            },
          ),
          ListTile(
            title: const Text('گزارش خرید'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/reportOfBuy');
            },
          ),
          ListTile(
            title: const Text('حسابداری'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/sales');
            },
          ),
          ListTile(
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