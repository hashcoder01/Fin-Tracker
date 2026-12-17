import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../widgets/finance_bottom_nav.dart';
import 'analytics_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class MainShell extends GetView<NavigationController> {
  const MainShell({super.key});

  static const _screens = [HomeScreen(), TransactionsScreen(), AnalyticsScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Obx(() => IndexedStack(index: controller.selectedIndex.value, children: _screens)),
        bottomNavigationBar: const FinanceBottomNav(),
      );
}
