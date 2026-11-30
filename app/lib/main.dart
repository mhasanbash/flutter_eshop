import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_scaffold.dart';
import 'package:app/features/account_list_edit/Presentation/pages/account_list.dart';
import 'package:app/features/account_list_edit/Presentation/pages/chat_list.dart';
import 'package:app/features/product_list_edit/Presentation/pages/product_list.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/daily_report_page.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_buy_list.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_chart.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_list.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/sales_page.dart';
import 'package:app/injection_container.dart';
import 'package:app/login/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await initializeDependencies();
  runApp(const ShopManagementApp());
}

/// Application shell: theme, locale and the route table.
class ShopManagementApp extends StatelessWidget {
  const ShopManagementApp({super.key});

  static final Map<String, WidgetBuilder> _routes = <String, WidgetBuilder>{
    AppRoutes.login: (_) => const LoginPage(),
    AppRoutes.home: (_) => const AppScaffold(body: SalesPage()),
    AppRoutes.products: (_) => const AppScaffold(
      body: ProductListWidget(),
      resizeToAvoidBottomInset: false,
    ),
    AppRoutes.accounts: (_) => AppScaffold(body: AccountListWidget()),
    AppRoutes.salesReport: (_) => AppScaffold(body: OrderListWidget()),
    AppRoutes.purchaseReport: (_) => AppScaffold(body: OrderBuyListWidget()),
    AppRoutes.salesChart: (_) => const AppScaffold(body: SalesChartPage()),
    AppRoutes.dailyReport: (_) => const AppScaffold(body: DailyReportPage()),
    AppRoutes.chats: (_) => const AppScaffold(body: ChatPage()),
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: const [
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('fa', 'IR')],
      locale: const Locale('fa', 'IR'),
      routes: _routes,
    );
  }
}
