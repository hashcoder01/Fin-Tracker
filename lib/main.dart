import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/app.dart';
import 'app/controllers/finance_controller.dart';
import 'app/controllers/navigation_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(FinanceController(), permanent: true);
  Get.put(NavigationController(), permanent: true);
  runApp(const FinanceApp());
}
