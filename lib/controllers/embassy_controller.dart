import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import '../data/models/embassy_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/embassy_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class EmbassyController extends PaginatedListController<EmbassyResultModel> {
  final EmbassyRepository _repo = Get.find<EmbassyRepository>();

  final stats = Rxn<EmbassyStats>();
  final selectedStatus = Rxn<EmbassyStatus>();

  // ✨ Upload
  final isUploading = false.obs;
  final lastUploadReport = Rxn<UploadReportModel>();

  @override
  void onInit() {
    super.onInit();
    loadStats();
    startPolling();
  }

  @override
  Future<PaginatedResponse<EmbassyResultModel>> fetchPage(int page) {
    return _repo.getResults(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
      status: selectedStatus.value,
    );
  }

  @override
  void onSilentRefreshComplete() {
    loadStats();
  }

  Future<void> loadStats() async {
    try {
      stats.value = await _repo.getStats();
    } catch (_) {/* silent */}
  }

  void setStatus(EmbassyStatus? s) {
    selectedStatus.value = s;
    loadFirst();
  }

  Future<void> updateResult(
      int resultId,
      EmbassyStatus status, {
        String? notes,
        String? rejectionReason,
      }) async {
    try {
      final updated = await _repo.updateResult(
        resultId: resultId,
        status: status,
        notes: notes,
        rejectionReason: rejectionReason,
      );
      _updateInList(updated);
      Helpers.showSuccess('تم تحديث النتيجة');
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }

  void _updateInList(EmbassyResultModel updated) {
    final idx = items.indexWhere((r) => r.resultId == updated.resultId);
    if (idx != -1) {
      if (selectedStatus.value != null &&
          selectedStatus.value != updated.embassyStatus) {
        items.removeAt(idx);
      } else {
        items[idx] = updated;
      }
      loadStats();
    }
  }

  // ─────────────────────────────────────────────────────
  // ✨ جديد: رفع ملف Excel
  // ─────────────────────────────────────────────────────

  /// يفتح file picker ويرجع File أو null
  Future<File?> pickExcelFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );
      if (result == null || result.files.isEmpty) return null;
      final path = result.files.single.path;
      if (path == null) return null;
      return File(path);
    } catch (e) {
      Helpers.showError('فشل في اختيار الملف: $e');
      return null;
    }
  }

  /// يرفع الملف ويرجع التقرير
  Future<UploadReportModel?> uploadExcelFile(File file) async {
    try {
      isUploading.value = true;
      final report = await _repo.uploadExcel(file);
      lastUploadReport.value = report;

      // أعد تحميل القائمة والإحصائيات
      await loadFirst();
      await loadStats();

      return report;
    } catch (e) {
      Helpers.showError(e.toString());
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  void clearUploadReport() {
    lastUploadReport.value = null;
  }
}