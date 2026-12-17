import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../widgets/chart_widgets.dart';

class AnalyticsScreen extends GetView<FinanceController> {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Obx(() {
          final totals = controller.expenseTotalsByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final total = controller.periodExpenses;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
            children: [
              Row(children: [const Expanded(child: Text('Analytics', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))), IconButton(onPressed: () => _choosePeriod(context), icon: const Icon(Icons.calendar_month_outlined))]),
              const SizedBox(height: 4),
              Wrap(spacing: 8, children: ['This Week', 'This Month', 'This Year'].map((period) => Padding(padding: const EdgeInsets.only(bottom: 4), child: ChoiceChip(label: Text(period), selected: controller.analyticsPeriod.value == period, onSelected: (_) => controller.analyticsPeriod.value = period))).toList()),
              const SizedBox(height: 12),
              Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Total expenses', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
                const SizedBox(height: 5),
                Text(controller.formatMoney(total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text('Income ${controller.formatMoney(controller.periodIncome)}  ·  Balance ${controller.formatMoney(controller.periodIncome - total)}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
              ]))),
              const SizedBox(height: 18),
              const Text('Spending by Category', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 9),
              Card(child: Padding(padding: const EdgeInsets.all(15), child: totals.isEmpty
                  ? const SizedBox(height: 160, child: Center(child: Text('No expenses for this period.')))
                  : Column(children: [
                      Row(children: [
                        DonutChart(values: totals.map((e) => e.value).toList(), centerLabel: 'Expenses', centerValue: controller.formatMoney(total, includeSymbol: false), size: 164),
                        const SizedBox(width: 12),
                        Expanded(child: Column(children: List.generate(totals.length, (index) {
                          final item = totals[index];
                          final percent = total == 0 ? 0 : (item.value / total * 100).round();
                          return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
                            Container(width: 8, height: 8, decoration: BoxDecoration(color: DonutChart.colors[index % DonutChart.colors.length], shape: BoxShape.circle)),
                            const SizedBox(width: 7),
                            Expanded(child: Text(item.key, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10))),
                            Text('$percent%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                          ]));
                        }))),
                      ]),
                      const Divider(height: 18),
                      ...totals.take(5).map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text(item.key, style: const TextStyle(fontSize: 11))), Text(controller.formatMoney(item.value), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))]))),
                    ]))),
              const SizedBox(height: 18),
              Row(children: [const Expanded(child: Text('Income vs Expense', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14))), Text('This week', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10))]),
              const SizedBox(height: 9),
              Card(child: Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 13), child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Legend(color: const Color(0xFF39B978), label: 'Income'), const SizedBox(width: 20), _Legend(color: const Color(0xFFE6505B), label: 'Expense'),
                ]),
                const SizedBox(height: 8),
                CompareBars(incomes: controller.weeklyIncomeBars, expenses: controller.weeklyExpenseBars),
              ]))),
            ],
          );
        }),
      );

  void _choosePeriod(BuildContext context) {
    Get.bottomSheet(Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Analytics period', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ...['This Week', 'This Month', 'This Year'].map((period) => ListTile(title: Text(period), trailing: controller.analyticsPeriod.value == period ? const Icon(Icons.check, color: Color(0xFF1264E8)) : null, onTap: () { controller.analyticsPeriod.value = period; Get.back(); })),
      ]),
    ));
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 5), Text(label, style: const TextStyle(fontSize: 9))]);
}
