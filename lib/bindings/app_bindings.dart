import 'package:get/get.dart';
import '../controllers/inbox_controller.dart';
import '../data/providers/api_provider.dart';
import '../data/repositories/admins_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/bookings_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/embassy_repository.dart';
import '../data/repositories/family_proof_repository.dart';
import '../data/repositories/hotels_repository.dart';
import '../data/repositories/packages_repository.dart';
import '../data/repositories/passports_repository.dart';
import '../data/repositories/payments_repository.dart'; // ✨ جديد
import '../data/repositories/users_repository.dart';
import '../controllers/auth_controller.dart';

/// Initial bindings — runs once when app starts
class InitialBindings extends Bindings {
  @override
  void dependencies() {
    // API provider (singleton)
    Get.put<ApiProvider>(ApiProvider(), permanent: true);

    // Repositories (lazy — created when first needed)
    Get.lazyPut<AuthRepository>(() => AuthRepository(), fenix: true);
    Get.lazyPut<DashboardRepository>(() => DashboardRepository(), fenix: true);
    Get.lazyPut<BookingsRepository>(() => BookingsRepository(), fenix: true);
    Get.lazyPut<PassportsRepository>(() => PassportsRepository(), fenix: true);
    Get.lazyPut<FamilyProofRepository>(() => FamilyProofRepository(), fenix: true);
    Get.lazyPut<EmbassyRepository>(() => EmbassyRepository(), fenix: true);
    Get.lazyPut<PaymentsRepository>(() => PaymentsRepository(), fenix: true); // ✨ جديد
    Get.lazyPut<UsersRepository>(() => UsersRepository(), fenix: true);
    Get.lazyPut<AdminsRepository>(() => AdminsRepository(), fenix: true);
    Get.lazyPut<HotelsRepository>(() => HotelsRepository(), fenix: true);
    Get.lazyPut<PackagesRepository>(() => PackagesRepository(), fenix: true);
    Get.lazyPut<InboxController>(() => InboxController(), fenix: true);

    // Auth controller (permanent — needed everywhere)
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}