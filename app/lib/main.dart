import 'package:app/features/account_list_edit/Presentation/bloc/chats/chat_bloc.dart';
import 'package:app/features/account_list_edit/Presentation/pages/account_list.dart';
import 'package:app/features/account_list_edit/Presentation/pages/chat_list.dart';
import 'package:app/features/product_list_edit/Presentation/pages/product_list.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_sales/sales_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/daily_report_page.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_buy_list.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_chart.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/sales_page.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:app/nav-drawer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/login/login.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/report_list.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return  MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalCupertinoLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale("fa", "IR")
          ,
        ],
        locale: const Locale("fa", "IR"),
        theme: ThemeData(
          fontFamily: 'Vazir',
          textTheme: const TextTheme(
            titleLarge: TextStyle(fontSize: 16),
            bodyLarge: TextStyle(fontSize: 14),
            bodyMedium: TextStyle(fontSize: 12),
          ),
        ),
        routes: {
          '/': (context) => LoginPage(),
          '/home': (context) => MainMenu(),
          '/product': (context) => ProductList(),
          '/account': (context) => AccountList(),
          '/report': (context) => ReportList(),
          '/reportOfBuy': (context) => ReportBuyList(),
          '/sales': (context) => SalesList(),
          '/dailyReport': (context) => Scaffold(
                backgroundColor: const Color.fromARGB(255, 216, 237, 255),
                appBar: AppBar(
                  title: const Text('فروشگاه خلیج فارس'),
                  backgroundColor: Colors.blue[300],
                  toolbarHeight: MediaQuery.of(context).size.height * 0.1,
                ),
                drawer: const MyNavigationDrawer(),
                body: const DailyReportPage(),
              ),
          '/chats': (context) => ChatPage(),
        },
      );
  }
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: const Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      
      body: const SalesPage(),
      
    );
  }
}

class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: const ProductListWidget(),
    );
  }
}

class AccountList extends StatefulWidget {
  const AccountList({super.key});

  @override
  State<AccountList> createState() => _AccountListState();
}

class _AccountListState extends State<AccountList> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: AccountListWidget(),
    );
  }
}

class ReportList extends StatefulWidget {
  const ReportList({super.key});

  @override
  State<ReportList> createState() => _ReportListState();
}

class _ReportListState extends State<ReportList> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: OrderListWidget(),
    );
  }
}


class ReportBuyList extends StatefulWidget {
  const ReportBuyList({super.key});

  @override
  State<ReportBuyList> createState() => _ReportBuyListState();
}

class _ReportBuyListState extends State<ReportBuyList> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: OrderBuyListWidget(),
    );
  }
}

class SalesList extends StatefulWidget {
  const SalesList({super.key});

  @override
  State<SalesList> createState() => _SalesListState();
}

class _SalesListState extends State<SalesList> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: BlocProvider<SaleBloc>.value(
      value: sl<SaleBloc>()..add(GetSaleReport('day')),
      child: ReportChart())
    );
  }
}



class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      
      backgroundColor: const Color.fromARGB(255, 216, 237, 255),
      appBar: AppBar(
        title: Text('فروشگاه خلیج فارس'),
        backgroundColor: Colors.blue[300],
        toolbarHeight: screenHeight * 0.1,
      ),
      drawer: MyNavigationDrawer(),
      body: BlocProvider.value(
      value: sl<ChatBloc>()..add(GetChats()),
      child:ChatList(),
      )
    );
  }
}