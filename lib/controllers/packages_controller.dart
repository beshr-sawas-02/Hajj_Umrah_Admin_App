import 'package:get/get.dart';

import '../data/models/package_model.dart';
import '../data/repositories/packages_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';

class PackagesController extends GetxController {
  final PackagesRepository _repo = Get.find<PackagesRepository>();

  final packages = <PackageModel>[].obs;
  final isLoading = false.obs;
  final selectedType = Rxn<PackageType>();

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  Future<void> refresh() async {
    try {
      isLoading.value = true;
      packages.value = await _repo.getPackages(
        type: selectedType.value?.name, // ✅ .name بدل .value
      );
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void setType(PackageType? type) {
    selectedType.value = type;
    refresh();
  }

  Future<bool> createPackage({
    required String packageTitle,
    required PackageType packageType,
    required String category,
    String? description,
    required int durationDays,
    required double pricePerPerson,
    required int maxParticipants,
    required List<int> hotelIds,
    String? supervisorName,
    String? supervisorPhone,
    String? supervisorEmail,
  }) async {
    try {
      isLoading.value = true;
      final pkg = await _repo.create(
        packageTitle: packageTitle,
        packageType: packageType,
        category: category,
        description: description,
        durationDays: durationDays,
        pricePerPerson: pricePerPerson,
        maxParticipants: maxParticipants,
        hotelIds: hotelIds,
        supervisorName: supervisorName,
        supervisorPhone: supervisorPhone,
        supervisorEmail: supervisorEmail,
      );
      packages.insert(0, pkg);
      Helpers.showSuccess('تم إنشاء الباقة');
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePackage(int id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final updated = await _repo.update(id, data);
      final idx = packages.indexWhere((p) => p.packageId == id);
      if (idx != -1) packages[idx] = updated;
      Helpers.showSuccess('تم تحديث الباقة');
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deletePackage(int id) async {
    final confirmed = await Helpers.confirmDialog(
      title: 'حذف الباقة',
      message: 'هل أنت متأكد من حذف هذه الباقة؟ لا يمكن التراجع.',
      confirmText: 'حذف',
      isDestructive: true,
    );
    if (!confirmed) return false;

    try {
      await _repo.delete(id);
      packages.removeWhere((p) => p.packageId == id);
      Helpers.showSuccess('تم الحذف');
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    }
  }
}