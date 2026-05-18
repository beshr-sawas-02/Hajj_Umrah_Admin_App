import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/bookings_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/embassy_controller.dart';
import '../controllers/family_proof_controller.dart';
import '../controllers/inbox_controller.dart';
import '../controllers/main_controller.dart';
import '../controllers/passports_controller.dart';
import '../middlewares/auth_middleware.dart';
import '../views/auth/login_view.dart';
import '../views/main/main_view.dart';
import '../views/splash/splash_view.dart';

import 'app_routes.dart';

abstract class AppPages {
  AppPages._();

  static final routes = [
    // Splash
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),

    // Login (no auth required)
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      middlewares: [GuestMiddleware()],
    ),

    // Main shell with bottom nav (auth required)
    GetPage(
      name: AppRoutes.main,
      page: () => const MainView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MainController());
        Get.lazyPut(() => DashboardController());
        Get.lazyPut(() => BookingsController());
        Get.lazyPut(() => PassportsController());
        Get.lazyPut(() => FamilyProofController());
        Get.lazyPut(() => EmbassyController());
        // ✨ InboxController مطلوب للـ MainView (badge counter)
        Get.lazyPut(() => InboxController());
      }),
    ),
  ];
}