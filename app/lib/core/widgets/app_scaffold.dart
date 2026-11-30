import 'package:app/core/constants/app_constants.dart';
import 'package:app/nav-drawer.dart';
import 'package:flutter/material.dart';

/// The common page frame: app bar, navigation drawer and background.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.resizeToAvoidBottomInset,
  });

  final Widget body;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        toolbarHeight: screenHeight * AppDimens.appBarHeightFactor,
      ),
      drawer: const MyNavigationDrawer(),
      body: body,
    );
  }
}
