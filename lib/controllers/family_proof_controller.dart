import 'package:get/get.dart';
import '../data/models/family_proof_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/family_proof_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class FamilyProofController extends PaginatedListController<FamilyProofModel> {
  final FamilyProofRepository _repo = Get.find<FamilyProofRepository>();

  final stats = Rxn<FamilyProofStats>();
  final selectedStatus = Rxn<VerificationStatus>();

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  @override
  Future<PaginatedResponse<FamilyProofModel>> fetchPage(int page) {
    return _repo.getDocuments(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
      status: selectedStatus.value,
    );
  }

  Future<void> loadStats() async {
    try {
      stats.value = await _repo.getStats();
    } catch (_) {/* silent */}
  }

  void setStatus(VerificationStatus? s) {
    selectedStatus.value = s;
    loadFirst();
  }

  Future<void> approve(int documentId) async {
    try {
      final updated = await _repo.verify(
        documentId: documentId,
        status: VerificationStatus.APPROVED,
      );
      _updateInList(updated);
      Helpers.showSuccess('تم قبول الوثيقة');
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }

  Future<void> reject(int documentId, String reason) async {
    if (reason.trim().isEmpty) {
      Helpers.showError('سبب الرفض مطلوب');
      return;
    }
    try {
      final updated = await _repo.verify(
        documentId: documentId,
        status: VerificationStatus.REJECTED,
        rejectionReason: reason,
      );
      _updateInList(updated);
      Helpers.showSuccess('تم رفض الوثيقة');
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }

  /// ✨ تحديث وثيقة في الـ list مباشرة (يُستدعى من شاشة التفاصيل)
  void updateItemInList(FamilyProofModel updated) {
    _updateInList(updated);
  }

  void _updateInList(FamilyProofModel updated) {
    final idx = items.indexWhere((d) => d.documentId == updated.documentId);
    if (idx != -1) {
      // إذا الفلتر النشط لا يطابق الحالة الجديدة → احذفها من القائمة
      if (selectedStatus.value != null &&
          selectedStatus.value != updated.verificationStatus) {
        items.removeAt(idx);
      } else {
        items[idx] = updated;
      }
      loadStats();
    }
  }
}