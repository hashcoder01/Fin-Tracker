import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/formatters.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.transaction});
  final TransactionModel? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _finance = Get.find<FinanceController>();
  late TransactionType _type;
  late DateTime _date;
  String? _category;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? TransactionType.expense;
    _date = transaction?.date ?? DateTime.now();
    _category = transaction?.category;
    _titleController.text = transaction?.title ?? '';
    _amountController.text = transaction == null ? '' : transaction.amount.toStringAsFixed(0);
    _descriptionController.text = transaction?.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaction != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Expanded(child: _typeButton(TransactionType.income, 'Income', Icons.north_east_rounded, const Color(0xFF238B52))),
                  Expanded(child: _typeButton(TransactionType.expense, 'Expense', Icons.south_east_rounded, const Color(0xFFC83C42))),
                ]),
              ),
              const SizedBox(height: 21),
              Text('Amount', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                decoration: InputDecoration(prefixText: '${_finance.currencySymbol} ', hintText: '0.00'),
                validator: (value) {
                  final amount = double.tryParse((value ?? '').trim());
                  if (amount == null || amount <= 0) return 'Enter an amount greater than zero';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _label(context, 'Title'),
              const SizedBox(height: 7),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. Groceries'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              _label(context, 'Category'),
              const SizedBox(height: 7),
              Obx(() {
                final names = _finance.categories.map((c) => c.name).toList();
                final selected = names.contains(_category) ? _category : null;
                return DropdownButtonFormField<String>(
                  value: selected,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.category_outlined)),
                  hint: const Text('Choose category'),
                  items: _finance.categories.map((category) => DropdownMenuItem(value: category.name, child: Text(category.name))).toList(),
                  onChanged: (value) => setState(() => _category = value),
                  validator: (value) => value == null ? 'Choose a category' : null,
                );
              }),
              const SizedBox(height: 16),
              _label(context, 'Date'),
              const SizedBox(height: 7),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_month_outlined), suffixIcon: Icon(Icons.expand_more_rounded)),
                  child: Text(dateLabel(_date)),
                ),
              ),
              const SizedBox(height: 16),
              _label(context, 'Description (Optional)'),
              const SizedBox(height: 7),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Add a note about this transaction'),
              ),
              const SizedBox(height: 24),
              SizedBox(height: 51, child: FilledButton(onPressed: _save, child: Text(isEditing ? 'Save Changes' : 'Save Transaction', style: const TextStyle(fontWeight: FontWeight.w700)))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(TransactionType type, String label, IconData icon, Color color) {
    final selected = _type == type;
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () => setState(() => _type = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: selected ? color.withValues(alpha: .12) : Colors.transparent, borderRadius: BorderRadius.circular(11)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 17, color: selected ? color : Colors.grey), const SizedBox(width: 7), Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? color : Colors.grey, fontSize: 12))]),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(text, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11, fontWeight: FontWeight.w700));

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) setState(() => _date = DateTime(selected.year, selected.month, selected.day, _date.hour, _date.minute));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.transaction;
    final transaction = TransactionModel(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _category!,
      date: _date,
      type: _type,
      description: _descriptionController.text.trim(),
    );
    if (existing == null) {
      _finance.addTransaction(transaction);
    } else {
      _finance.updateTransaction(transaction);
    }
    Get.back();
    Get.snackbar(existing == null ? 'Saved' : 'Updated', existing == null ? 'Transaction added.' : 'Transaction updated.');
  }
}
