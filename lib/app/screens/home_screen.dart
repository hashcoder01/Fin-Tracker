import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../controllers/navigation_controller.dart';
import '../models/category_model.dart';
import '../widgets/chart_widgets.dart';
import '../widgets/transaction_tile.dart';
import 'categories_screen.dart';

class HomeScreen extends GetView<FinanceController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx(() => ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hello ${controller.displayName.value.split(' ').first} ', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text("Here's your financial overview", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
                ])),
                IconButton(onPressed: () => Get.snackbar('Notifications', 'You are all caught up.'), icon: const Icon(Icons.notifications_none_rounded)),
              ]),
              const SizedBox(height: 16),
              _BalanceCard(controller: controller),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _MiniTotal(title: 'Income', amount: controller.totalIncome, color: const Color(0xFF238B52), icon: Icons.north_east_rounded)),
                const SizedBox(width: 10),
                Expanded(child: _MiniTotal(title: 'Expenses', amount: controller.totalExpenses, color: const Color(0xFFC83C42), icon: Icons.south_east_rounded)),
              ]),
              const SizedBox(height: 22),
              _SectionHeading(title: 'Weekly spending', action: controller.formatMoney(controller.weeklyExpenseBars.fold<double>(0, (a, b) => a + b))),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 9),
                  child: WeeklyBarChart(values: controller.weeklyExpenseBars, textColor: Theme.of(context).hintColor, gridColor: Theme.of(context).dividerColor.withValues(alpha: .45)),
                ),
              ),
              const SizedBox(height: 22),
              _SectionHeading(title: 'Categories', action: 'See all', onAction: () => Get.to(() => const CategoriesScreen())),
              const SizedBox(height: 10),
              SizedBox(
                height: 91,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    return _CategoryChip(category: category);
                  },
                ),
              ),
              const SizedBox(height: 21),
              _SectionHeading(title: 'Recent transactions', action: 'See all', onAction: () => Get.find<NavigationController>().select(1)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  child: controller.transactions.isEmpty
                      ? const _EmptyState(message: 'No transactions yet. Tap + to add one.')
                      : Column(children: controller.filteredTransactions.take(4).map((t) => TransactionTile(transaction: t)).toList()),
                ),
              ),
              const SizedBox(height: 15),
              Center(child: Text('FinTrack · simple money tracking', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10))),
            ],
          )),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.controller});
  final FinanceController controller;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFF1974F5), Color(0xFF0752D3)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: const Color(0xFF1264E8).withValues(alpha: .2), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 12))), Icon(Icons.visibility_outlined, color: Colors.white.withValues(alpha: .85), size: 19)]),
          const SizedBox(height: 7),
          Text(controller.formatMoney(controller.balance), style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: .2)),
          const SizedBox(height: 4),
          Text('Available balance', style: TextStyle(color: Colors.white.withValues(alpha: .76), fontSize: 10)),
        ]),
      );
}

class _MiniTotal extends StatelessWidget {
  const _MiniTotal({required this.title, required this.amount, required this.color, required this.icon});
  final String title;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(radius: 17, backgroundColor: color.withValues(alpha: .12), child: Icon(icon, color: color, size: 18)),
            const SizedBox(width: 9),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
              const SizedBox(height: 4),
              Text(Get.find<FinanceController>().formatMoney(amount), overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
            ])),
          ]),
        ),
      );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.action, this.onAction});
  final String title;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
        TextButton(onPressed: onAction, style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(10, 30)), child: Text(action, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
      ]);
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final CategoryModel category;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => Get.to(() => const CategoriesScreen()),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 82,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 17, backgroundColor: category.color.withValues(alpha: .13), child: Icon(category.icon, size: 18, color: category.color)),
            const Spacer(),
            Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(22), child: Center(child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))));
}
