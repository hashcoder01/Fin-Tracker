import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../screens/add_transaction_screen.dart';
import 'formatters.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.showMenu = true});

  final TransactionModel transaction;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final finance = Get.find<FinanceController>();
    CategoryModel? category;
    for (final item in finance.categories) {
      if (item.name == transaction.category) {
        category = item;
        break;
      }
    }
    final color = category?.color ?? const Color(0xFF1687D9);
    final icon = category?.icon ?? Icons.category_outlined;
    final amountColor = transaction.isIncome ? const Color(0xFF168C54) : const Color(0xFFC93737);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text('${transaction.category} · ${dateLabel(transaction.date, withTime: true)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text('${transaction.isIncome ? '+' : '−'}${finance.formatMoney(transaction.amount)}', style: TextStyle(color: amountColor, fontWeight: FontWeight.w800, fontSize: 11)),
          if (showMenu)
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 19,
              onSelected: (value) {
                if (value == 'edit') Get.to(() => AddTransactionScreen(transaction: transaction));
                if (value == 'delete') _confirmDelete(context, finance);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, FinanceController finance) {
    Get.dialog(AlertDialog(
      title: const Text('Delete transaction?'),
      content: const Text('This transaction will be removed from your tracker.'),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        FilledButton.tonal(
          onPressed: () {
            finance.deleteTransaction(transaction.id);
            Get.back();
            Get.snackbar('Deleted', 'Transaction removed.');
          },
          child: const Text('Delete'),
        ),
      ],
    ));
  }
}
