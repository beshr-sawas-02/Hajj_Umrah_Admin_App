import 'package:get/get.dart';
import '../data/models/pagination_model.dart';
import '../data/models/passport_model.dart';
import '../data/repositories/passports_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class PassportsController extends PaginatedListController<PassportModel> {
  final PassportsRepository _repo = Get.find<PassportsRepository>();

  final stats = Rxn<PassportStats>();
  final showOnlyPending = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  @override
  Future<PaginatedResponse<PassportModel>> fetchPage(int page) {
    if (showOnlyPending.value) {
      return _repo.getPendingPassports(page: page, limit: 10);
    }
    return _repo.getPassports(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
      verified: null,
    );
  }

  Future<void> loadStats() async {
    try {
      stats.value = await _repo.getStats();
    } catch (_) {/* silent */}
  }

  void togglePendingOnly() {
    showOnlyPending.value = !showOnlyPending.value;
    loadFirst();
  }

  /// تحديث جواز معين في الـ list مباشرة (بدون API call)
  void updateItemInList(PassportModel updated) {
    final idx = items.indexWhere((p) => p.passportId == updated.passportId);
    if (idx != -1) {
      // إذا كنا في وضع "Pending فقط" والجواز صار verified → احذفه من القائمة
      if (showOnlyPending.value &&
          (updated.verifiedByAdmin || updated.rejectionReason != null)) {
        items.removeAt(idx);
      } else {
        items[idx] = updated;
      }
      loadStats();
    }
  }

  /// احذف من القائمة (عند الحاجة)
  void removeFromList(int passportId) {
    items.removeWhere((p) => p.passportId == passportId);
    loadStats();
  }
}

/// Controller for the side-by-side passport verify screen
class PassportVerifyController extends GetxController {
  final PassportsRepository _repo = Get.find<PassportsRepository>();

  final passport = Rxn<PassportModel>();
  final isLoading = false.obs;
  final isSaving = false.obs;
  final passportId = 0.obs;

  // Form fields (editable)
  final fullNameEn = ''.obs;
  final fullNameAr = ''.obs;
  final passportNumber = ''.obs;
  final nationality = ''.obs;
  final gender = Rxn<Gender>();
  final dateOfBirth = Rxn<DateTime>();
  final issueDate = Rxn<DateTime>();
  final expiryDate = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    final id = Get.arguments as int?;
    if (id != null) {
      passportId.value = id;
      loadPassport();
    }
  }

  Future<void> loadPassport() async {
    if (passportId.value == 0) return;
    try {
      isLoading.value = true;
      final p = await _repo.getPassportById(passportId.value);
      passport.value = p;
      _populateFields(p);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFields(PassportModel p) {
    fullNameEn.value = p.fullNameEn ?? '';
    fullNameAr.value = p.fullNameAr ?? '';
    passportNumber.value = p.passportNumber;
    nationality.value = p.nationality ?? '';
    gender.value = p.gender;
    dateOfBirth.value = p.dateOfBirth;
    issueDate.value = p.issueDate;
    expiryDate.value = p.expiryDate;
  }

  Future<void> approve() async {
    if (passportId.value == 0) return;
    try {
      isSaving.value = true;
      final updated = await _repo.verifyPassport(
        passportId: passportId.value,
        approved: true,
        fullNameEn: fullNameEn.value,
        fullNameAr: fullNameAr.value,
        passportNumber: passportNumber.value,
        nationality: nationality.value,
        gender: gender.value,
        dateOfBirth: dateOfBirth.value,
        issueDate: issueDate.value,
        expiryDate: expiryDate.value,
      );

      _updateInListController(updated);

      Helpers.showSuccess('تم قبول الجواز');
      Get.back(result: true);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> reject(String reason) async {
    if (passportId.value == 0 || reason.trim().isEmpty) return;
    try {
      isSaving.value = true;
      final updated = await _repo.verifyPassport(
        passportId: passportId.value,
        approved: false,
        rejectionReason: reason,
      );

      _updateInListController(updated);

      Helpers.showSuccess('تم رفض الجواز');
      Get.back(result: true);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isSaving.value = false;
    }
  }

  /// مزامنة مع الـ list controller الرئيسي (إذا موجود)
  void _updateInListController(PassportModel updated) {
    if (Get.isRegistered<PassportsController>()) {
      Get.find<PassportsController>().updateItemInList(updated);
    }
  }
}