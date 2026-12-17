import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';

class FinanceController extends GetxController {
  final GetStorage _box = GetStorage();
  final transactions = <TransactionModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final selectedFilter = 'All'.obs;
  final selectedCategory = 'All categories'.obs;
  final searchQuery = ''.obs;
  final analyticsPeriod = 'This Week'.obs;
  final isDarkMode = false.obs;
  final currency = 'PKR (Rs.)'.obs;
  final displayName = 'Hassan'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  void _loadData() {
    final savedTransactions = _box.read('transactions') as List<dynamic>?;
    if (savedTransactions == null) {
      transactions.assignAll(_sampleTransactions());
      _saveTransactions();
    } else {
      transactions.assignAll(savedTransactions.map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    final savedCategories = _box.read('categories') as List<dynamic>?;
    if (savedCategories == null) {
      categories.assignAll(CategoryModel.defaults());
      _saveCategories();
    } else {
      categories.assignAll(savedCategories.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    isDarkMode.value = (_box.read('darkMode') as bool?) ?? false;
    currency.value = (_box.read('currency') as String?) ?? 'PKR (Rs.)';
    displayName.value = (_box.read('displayName') as String?) ?? 'Manzoor Ahmed';
  }

  List<TransactionModel> _sampleTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(id: 'demo-1', title: 'Groceries', amount: 4500, category: 'Groceries', date: now, type: TransactionType.expense, description: 'Weekly groceries'),
      TransactionModel(id: 'demo-2', title: 'Transport', amount: 600, category: 'Transport', date: now.subtract(const Duration(hours: 2)), type: TransactionType.expense),
      TransactionModel(id: 'demo-3', title: 'Salary', amount: 85000, category: 'Salary', date: now.subtract(const Duration(days: 1)), type: TransactionType.income, description: 'Monthly salary'),
      TransactionModel(id: 'demo-4', title: 'Shopping', amount: 7200, category: 'Shopping', date: now.subtract(const Duration(days: 1, hours: 4)), type: TransactionType.expense),
      TransactionModel(id: 'demo-5', title: 'Bills', amount: 6800, category: 'Bills', date: now.subtract(const Duration(days: 2)), type: TransactionType.expense),
    ];
  }

  double get totalIncome => transactions.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);
  double get totalExpenses => transactions.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);
  double get balance => totalIncome - totalExpenses;

  String get currencySymbol {
    final match = RegExp(r'\((.*?)\)').firstMatch(currency.value);
    return match?.group(1) ?? 'Rs.';
  }

  String formatMoney(num amount, {bool includeSymbol = true}) {
    final negative = amount < 0;
    final value = amount.abs().round().toString();
    final grouped = value.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '${negative ? '−' : ''}${includeSymbol ? '$currencySymbol ' : ''}$grouped';
  }

  List<TransactionModel> get filteredTransactions {
    final query = searchQuery.value.trim().toLowerCase();
    final results = transactions.where((t) {
      final matchesFilter = selectedFilter.value == 'All' ||
          (selectedFilter.value == 'Income' && t.isIncome) ||
          (selectedFilter.value == 'Expense' && !t.isIncome);
      final matchesCategory = selectedCategory.value == 'All categories' || t.category == selectedCategory.value;
      final matchesSearch = query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.category.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query);
      return matchesFilter && matchesCategory && matchesSearch;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return results;
  }

  List<TransactionModel> get periodTransactions {
    final now = DateTime.now();
    late DateTime start;
    switch (analyticsPeriod.value) {
      case 'This Month':
        start = DateTime(now.year, now.month);
        break;
      case 'This Year':
        start = DateTime(now.year);
        break;
      default:
        final today = DateTime(now.year, now.month, now.day);
        start = today.subtract(Duration(days: today.weekday - 1));
        break;
    }
    return transactions.where((t) => !t.date.isBefore(start) && !t.date.isAfter(now)).toList();
  }

  Map<String, double> get expenseTotalsByCategory {
    final totals = <String, double>{};
    for (final transaction in periodTransactions.where((t) => !t.isIncome)) {
      totals.update(transaction.category, (value) => value + transaction.amount, ifAbsent: () => transaction.amount);
    }
    return totals;
  }

  double get periodIncome => periodTransactions.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);
  double get periodExpenses => periodTransactions.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);

  List<double> get weeklyExpenseBars {
    return _weeklyBars(TransactionType.expense);
  }

  List<double> get weeklyIncomeBars {
    return _weeklyBars(TransactionType.income);
  }

  List<double> _weeklyBars(TransactionType type) {
    final today = DateTime.now();
    final monday = DateTime(today.year, today.month, today.day).subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (index) {
      final day = monday.add(Duration(days: index));
      return transactions.where((t) => t.type == type && _sameDay(t.date, day)).fold<double>(0, (sum, t) => sum + t.amount);
    });
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void addTransaction(TransactionModel transaction) {
    transactions.add(transaction);
    _saveTransactions();
  }

  void updateTransaction(TransactionModel transaction) {
    final index = transactions.indexWhere((t) => t.id == transaction.id);
    if (index >= 0) {
      transactions[index] = transaction;
      _saveTransactions();
    }
  }

  void deleteTransaction(String id) {
    transactions.removeWhere((t) => t.id == id);
    _saveTransactions();
  }

  void _saveTransactions() => _box.write('transactions', transactions.map((t) => t.toJson()).toList());

  void addCategory(CategoryModel category) {
    if (categories.any((c) => c.name.toLowerCase() == category.name.toLowerCase())) {
      Get.snackbar('Already exists', 'A category with that name already exists.');
      return;
    }
    categories.add(category);
    _saveCategories();
  }

  void deleteCategory(CategoryModel category) {
    final isUsed = transactions.any((t) => t.category == category.name);
    if (isUsed) {
      Get.snackbar('Category is in use', 'Reassign its transactions before deleting it.');
      return;
    }
    categories.removeWhere((c) => c.name == category.name);
    _saveCategories();
  }

  void _saveCategories() => _box.write('categories', categories.map((c) => c.toJson()).toList());

  void toggleTheme(bool value) {
    isDarkMode.value = value;
    _box.write('darkMode', value);
  }

  void setCurrency(String value) {
    currency.value = value;
    _box.write('currency', value);
  }

  void setDisplayName(String value) {
    displayName.value = value.trim();
    _box.write('displayName', displayName.value);
  }
}
