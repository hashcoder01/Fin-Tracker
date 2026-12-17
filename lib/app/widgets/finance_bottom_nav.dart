import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../screens/add_transaction_screen.dart';

class FinanceBottomNav extends StatelessWidget {
  const FinanceBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final active = Theme.of(context).colorScheme.primary;
    return SafeArea(
      top: false,
      child: Container(
        height: 68,
        decoration: BoxDecoration(color: Theme.of(context).cardColor, border: Border(top: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: .4)))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(nav, 0, Icons.home_outlined, 'Home', active),
            _item(nav, 1, Icons.receipt_long_outlined, 'Transactions', active),
            SizedBox(
              width: 56,
              child: Center(
                child: FloatingActionButton.small(
                  heroTag: 'add-transaction-fab',
                  elevation: 0,
                  backgroundColor: active,
                  foregroundColor: Colors.white,
                  onPressed: () => Get.to(() => const AddTransactionScreen()),
                  child: const Icon(Icons.add_rounded, size: 25),
                ),
              ),
            ),
            _item(nav, 2, Icons.bar_chart_rounded, 'Analytics', active),
            _item(nav, 3, Icons.settings_outlined, 'Settings', active),
          ],
        ),
      ),
    );
  }

  Widget _item(NavigationController nav, int index, IconData icon, String label, Color active) {
    return Obx(() {
      final selected = nav.selectedIndex.value == index;
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => nav.select(index),
        child: SizedBox(
          width: 63,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: selected ? active : const Color(0xFF8B95A5)),
            const SizedBox(height: 3),
            Text(label, maxLines: 1, style: TextStyle(fontSize: 9, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? active : const Color(0xFF8B95A5))),
          ]),
        ),
      );
    });
  }
}
