import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/formatters.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends GetView<FinanceController> {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Obx(() {
          final transactions = controller.filteredTransactions;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Expanded(child: Text('Transactions', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))), IconButton(onPressed: () => _showCategoryFilter(context), icon: const Icon(Icons.tune_rounded))]),
                TextField(
                  onChanged: (value) => controller.searchQuery.value = value,
                  decoration: const InputDecoration(hintText: 'Search transactions...', prefixIcon: Icon(Icons.search_rounded), isDense: true),
                ),
                const SizedBox(height: 10),
                Row(children: ['All', 'Income', 'Expense'].map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(label: Text(filter), selected: controller.selectedFilter.value == filter, onSelected: (_) => controller.selectedFilter.value = filter),
                )).toList()),
              ]),
            ),
            Expanded(
              child: transactions.isEmpty
                  ? Center(child: Text(controller.searchQuery.value.isEmpty ? 'No transactions yet.\nTap + to add one.' : 'No matching transactions.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                      itemCount: _groupedCount(transactions),
                      itemBuilder: (context, index) {
                        final row = _rowAt(transactions, index);
                        if (row.$1 != null) {
                          return Padding(padding: const EdgeInsets.fromLTRB(2, 12, 2, 4), child: Text(row.$1!, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10, fontWeight: FontWeight.w700)));
                        }
                        return Card(margin: const EdgeInsets.only(bottom: 2), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3), child: TransactionTile(transaction: row.$2!)));
                      },
                    ),
            ),
          ]);
        }),
      );

  int _groupedCount(List<TransactionModel> items) {
    var count = items.length;
    for (var i = 0; i < items.length; i++) {
      if (i == 0 || !_sameDate(items[i], items[i - 1])) count++;
    }
    return count;
  }

  (String?, TransactionModel?) _rowAt(List<TransactionModel> items, int row) {
    var cursor = 0;
    for (var i = 0; i < items.length; i++) {
      if (i == 0 || !_sameDate(items[i], items[i - 1])) {
        if (cursor == row) return (dateLabel(items[i].date), null);
        cursor++;
      }
      if (cursor == row) return (null, items[i]);
      cursor++;
    }
    return (null, null);
  }

  bool _sameDate(TransactionModel a, TransactionModel b) => a.date.year == b.date.year && a.date.month == b.date.month && a.date.day == b.date.day;

  void _showCategoryFilter(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 15), const Text('Filter by category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ListTile(title: const Text('All categories'), trailing: controller.selectedCategory.value == 'All categories' ? const Icon(Icons.check, color: Color(0xFF1264E8)) : null, onTap: () { controller.selectedCategory.value = 'All categories'; Get.back(); }),
          ...controller.categories.map((category) => ListTile(title: Text(category.name), trailing: controller.selectedCategory.value == category.name ? const Icon(Icons.check, color: Color(0xFF1264E8)) : null, onTap: () { controller.selectedCategory.value = category.name; Get.back(); })),
        ]),
      ),
      isScrollControlled: true,
    );
  }
}
