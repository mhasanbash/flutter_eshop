import 'package:flutter/material.dart';

/// User-facing copy shared across screens.
///
/// Keeping the strings in one place avoids spelling drift between the drawer,
/// the app bar and printed reports.
class AppStrings {
  AppStrings._();

  static const String appTitle = 'فروشگاه خلیج فارس';

  static const String navSales = 'فروش (صندوق)';
  static const String navProducts = 'محصولات';
  static const String navDailyReport = 'گزارش پایان روز';
  static const String navAccounts = 'کاربران';
  static const String navSalesReport = 'گزارش فروش';
  static const String navPurchaseReport = 'گزارش خرید';
  static const String navSalesChart = 'نمودار فروش';
  static const String navChats = 'گفت و گو';

  static const String loginTitle = 'ورود';
  static const String loginPhoneHint = 'شماره تلفن';
  static const String loginPasswordHint = 'رمز عبور';
  static const String loginErrorTitle = 'خطا در ورود';
  static const String loginDismiss = 'باشه';
  static const String loginDetailsLabel = 'جزئیات:';
}

/// Visual tokens used by the app chrome.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFD8EDFF);
  static const Color appBar = Color(0xFF64B5F6);
  static const Color drawerBackground = Color(0xFFBBDEFB);

  static const Color loginBackground = Color(0xFFE3F2FD);
  static const Color primary = Color(0xFF0288D1);
  static const Color accent = Color(0xFF29B6F6);
  static const Color danger = Color(0xFFC62828);
}

/// Layout constraints shared by every screen.
class AppDimens {
  AppDimens._();

  /// The app bar takes this fraction of the screen height.
  static const double appBarHeightFactor = 0.1;

  static const double cardRadius = 16;
  static const double cardBlur = 10;
}

/// Navigation route names, declared once so a typo cannot break navigation.
class AppRoutes {
  AppRoutes._();

  static const String login = '/';
  static const String home = '/home';
  static const String products = '/product';
  static const String accounts = '/account';
  static const String salesReport = '/report';
  static const String purchaseReport = '/reportOfBuy';
  static const String salesChart = '/sales';
  static const String dailyReport = '/dailyReport';
  static const String chats = '/chats';
}
