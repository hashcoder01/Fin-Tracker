import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import 'categories_screen.dart';

class SettingsScreen extends GetView<FinanceController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Obx(() => ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                const Text('Settings', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
                  CircleAvatar(radius: 27, backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: .12), child: Text(_initials(controller.displayName.value), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(controller.displayName.value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 4), Text('Personal finance tracker', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10))])),
                  TextButton(onPressed: () => _editProfile(context), child: const Text('Edit')),
                ]))),
                const SizedBox(height: 18),
                _SettingsGroup(children: [
                  SwitchListTile.adaptive(contentPadding: const EdgeInsets.symmetric(horizontal: 14), secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark theme', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), value: controller.isDarkMode.value, onChanged: controller.toggleTheme),
                  const Divider(height: 1, indent: 54),
                  ListTile(leading: const Icon(Icons.payments_outlined), title: const Text('Currency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(controller.currency.value, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)), const Icon(Icons.chevron_right)]), onTap: () => _chooseCurrency(context)),
                  const Divider(height: 1, indent: 54),
                  ListTile(leading: const Icon(Icons.category_outlined), title: const Text('Categories', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), trailing: const Icon(Icons.chevron_right), onTap: () => Get.to(() => const CategoriesScreen())),
                ]),
                const SizedBox(height: 18),
                _SettingsGroup(children: [
                  ListTile(leading: const Icon(Icons.shield_outlined), title: const Text('Privacy & Security', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), trailing: const Icon(Icons.chevron_right), onTap: () => _showInfo('Privacy & Security', 'Your transactions are stored locally on this device in this starter app.')),
                  const Divider(height: 1, indent: 54),
                  ListTile(leading: const Icon(Icons.info_outline_rounded), title: const Text('About FinTrack', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), trailing: const Icon(Icons.chevron_right), onTap: () => _showInfo('About FinTrack', 'Track income and expenses, organize categories, and review your spending insights.')),
                ]),
                const SizedBox(height: 18),
                Center(child: Text('FinTrack · version 1.0.0', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10))),
              ],
            )),
      );

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part.isEmpty ? '' : part[0].toUpperCase()).join();
  }

  void _editProfile(BuildContext context) {
    final nameController = TextEditingController(text: controller.displayName.value);
    Get.dialog(AlertDialog(title: const Text('Edit profile'), content: TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Your name')), actions: [
      TextButton(onPressed: Get.back, child: const Text('Cancel')),
      FilledButton(onPressed: () { if (nameController.text.trim().isNotEmpty) controller.setDisplayName(nameController.text); Get.back(); }, child: const Text('Save')),
    ])).then((_) => nameController.dispose());
  }

  void _chooseCurrency(BuildContext context) {
    final options = ['PKR (Rs.)', 'USD ("")', 'EUR (€)', 'GBP (£)'];
    Get.bottomSheet(Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 38, height: 4, decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 14), const Text('Select currency', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...options.map((option) => RadioListTile<String>(value: option, groupValue: controller.currency.value, title: Text(option), onChanged: (value) { if (value != null) controller.setCurrency(value); Get.back(); })),
      ]),
    ));
  }

  void _showInfo(String title, String message) => Get.dialog(AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: Get.back, child: const Text('Close'))]));
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, child: Column(children: children));
}
