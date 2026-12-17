import 'package:flutter/material.dart';

class CategoryModel {
  const CategoryModel({
    required this.name,
    required this.subtitle,
    required this.iconKey,
    required this.colorValue,
  });

  final String name;
  final String subtitle;
  final String iconKey;
  final int colorValue;

  IconData get icon => switch (iconKey) {
        'shopping' => Icons.shopping_cart_outlined,
        'shoppingBag' => Icons.shopping_bag_outlined,
        'salary' => Icons.account_balance_wallet_outlined,
        'transport' => Icons.directions_bus_outlined,
        'bills' => Icons.receipt_long_outlined,
        'health' => Icons.health_and_safety_outlined,
        _ => Icons.category_outlined,
      };
  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'name': name,
        'subtitle': subtitle,
        'iconKey': iconKey,
        'colorValue': colorValue,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        name: json['name'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        iconKey: json['iconKey'] as String? ?? 'other',
        colorValue: json['colorValue'] as int,
      );

  static List<CategoryModel> defaults() => [
        const CategoryModel(name: 'Groceries', subtitle: 'Food, daily essentials', iconKey: 'shopping', colorValue: 0xFF23A566),
        const CategoryModel(name: 'Shopping', subtitle: 'Clothes, electronics, etc.', iconKey: 'shoppingBag', colorValue: 0xFFFF5C8D),
        const CategoryModel(name: 'Salary', subtitle: 'Monthly income', iconKey: 'salary', colorValue: 0xFF71A834),
        const CategoryModel(name: 'Transport', subtitle: 'Bus, fuel, ride, etc.', iconKey: 'transport', colorValue: 0xFF8A63D2),
        const CategoryModel(name: 'Bills', subtitle: 'Utilities, internet, mobile', iconKey: 'bills', colorValue: 0xFF268ED0),
        const CategoryModel(name: 'Health', subtitle: 'Medical and wellness', iconKey: 'health', colorValue: 0xFFE37884),
        const CategoryModel(name: 'Other', subtitle: 'Everything else', iconKey: 'other', colorValue: 0xFF778395),
      ];
}
