import 'package:get/get.dart';

import '../screens/main_shell.dart';
import '../screens/splash_screen.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.shell, page: () => const MainShell()),
  ];
}
