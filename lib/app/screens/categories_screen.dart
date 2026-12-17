import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../models/category_model.dart';

class CategoriesScreen extends GetView<FinanceController> {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Categories')),
        body: Obx(() => ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              itemCount: controller.categories.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                if (index == controller.categories.length) {
                  return OutlinedButton.icon(onPressed: () => _addCategory(context), icon: const Icon(Icons.add), label: const Text('Add Category'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
                }
                final category = controller.categories[index];
                return Card(child: ListTile(
                  leading: CircleAvatar(backgroundColor: category.color.withValues(alpha: .13), child: Icon(category.icon, color: category.color)),
                  title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text(category.subtitle, style: const TextStyle(fontSize: 11)),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _confirmDelete(context, category)),
                ));
              },
            )),
      );

  void _addCategory(BuildContext context) {
    final nameController = TextEditingController();
    final subtitleController = TextEditingController();
    Get.dialog(AlertDialog(
      title: const Text('Add category'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Category name')),
        const SizedBox(height: 10),
        TextField(controller: subtitleController, decoration: const InputDecoration(labelText: 'Short description')),
      ]),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final name = nameController.text.trim();
          if (name.isEmpty) return;
          const palette = [0xFF238B52, 0xFFFF5C8D, 0xFF8A63D2, 0xFF268ED0, 0xFFE39A35];
          controller.addCategory(CategoryModel(name: name, subtitle: subtitleController.text.trim().isEmpty ? 'Custom category' : subtitleController.text.trim(), iconKey: 'other', colorValue: palette[controller.categories.length % palette.length]));
          Get.back();
        }, child: const Text('Add')),
      ],
    )).then((_) { nameController.dispose(); subtitleController.dispose(); });
  }

  void _confirmDelete(BuildContext context, CategoryModel category) {
    Get.dialog(AlertDialog(
      title: Text('Delete ${category.name}?'),
      content: const Text('Categories with existing transactions cannot be removed.'),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        FilledButton.tonal(onPressed: () { controller.deleteCategory(category); Get.back(); }, child: const Text('Delete')),
      ],
    ));
  }
}
