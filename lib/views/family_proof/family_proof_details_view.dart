import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/family_proof_controller.dart';
import '../../data/models/family_proof_model.dart';
import '../../data/repositories/family_proof_repository.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/state_widgets.dart';
import '../bookings/widgets/status_action_dialog.dart';
import '../passports/widgets/image_zoom_view.dart';

class FamilyProofDetailsView extends StatefulWidget {
  const FamilyProofDetailsView({super.key});

  @override
  State<FamilyProofDetailsView> createState() => _FamilyProofDetailsViewState();
}

class _FamilyProofDetailsViewState extends State<FamilyProofDetailsView> {
  final _repo = Get.find<FamilyProofRepository>();
  final _document = Rxn<FamilyProofModel>();
  final _isLoading = false.obs;
  final _isSaving = false.obs;
  late final int _docId;

  @override
  void initState() {
    super.initState();
    _docId = Get.arguments as int;
    _load();
  }

  Future<void> _load() async {
    try {
      _isLoading.value = true;
      _document.value = await _repo.getById(_docId);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      _isLoading.value = false;
    }
  }

  /// ✨ مزامنة مع الـ list controller إذا موجود
  void _syncWithListController(FamilyProofModel updated) {
    if (Get.isRegistered<FamilyProofController>()) {
      Get.find<FamilyProofController>().updateItemInList(updated);
    }
  }

  Future<void> _approve() async {
    final confirmed = await Helpers.confirmDialog(
      title: 'قبول الوثيقة',
      message: 'هل أنت متأكد من قبول هذه الوثيقة؟',
      confirmText: 'قبول',
    );
    if (!confirmed) return;

    try {
      _isSaving.value = true;
      final updated = await _repo.verify(
        documentId: _docId,
        status: VerificationStatus.APPROVED,
      );
      _syncWithListController(updated); // ✨
      _document.value = updated; // تحديث الشاشة الحالية فوراً
      Helpers.showSuccess('تم قبول الوثيقة');
      Get.back(result: true);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      _isSaving.value = false;
    }
  }

  Future<void> _reject() async {
    final reason = await Get.dialog<String>(
      const StatusActionDialog(
        title: 'رفض الوثيقة',
        message: 'يرجى كتابة سبب الرفض ليتم إرساله للمستخدم',
        confirmText: 'رفض',
        isDestructive: true,
        hint: 'مثال: الوثيقة غير واضحة أو الأسماء لا تطابق المرافقين',
      ),
    );
    if (reason == null || reason.trim().isEmpty) return;

    try {
      _isSaving.value = true;
      final updated = await _repo.verify(
        documentId: _docId,
        status: VerificationStatus.REJECTED,
        rejectionReason: reason,
      );
      _syncWithListController(updated); // ✨
      _document.value = updated;
      Helpers.showSuccess('تم رفض الوثيقة');
      Get.back(result: true);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      _isSaving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الوثيقة'),
      ),
      body: Obx(() {
        if (_isLoading.value && _document.value == null) {
          return const LoadingState();
        }
        final doc = _document.value;
        if (doc == null) {
          return const ErrorState(message: 'لم يتم العثور على الوثيقة');
        }
        return _buildContent(doc);
      }),
      bottomNavigationBar: Obx(() {
        final doc = _document.value;
        if (doc == null) return const SizedBox.shrink();
        if (doc.verificationStatus != VerificationStatus.PENDING) {
          return const SizedBox.shrink();
        }
        return _buildActions();
      }),
    );
  }

  Widget _buildContent(FamilyProofModel doc) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusBanner(doc),
          const SizedBox(height: 16),
          _Section(
            title: 'الوثيقة',
            icon: Icons.description_outlined,
            child: _buildDocumentPreview(doc),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'البيانات المستخرجة',
            icon: Icons.text_fields_rounded,
            child: _buildInfoRows([
              ('نوع الوثيقة', doc.documentType),
              if (doc.fatherName != null) ('اسم الأب', doc.fatherName!),
              if (doc.motherName != null) ('اسم الأم', doc.motherName!),
              ('تاريخ الرفع', Helpers.formatDateTime(doc.createdAt)),
            ]),
          ),
          const SizedBox(height: 16),
          if (doc.uploader != null)
            _Section(
              title: 'مرفوعة بواسطة',
              icon: Icons.person_outline_rounded,
              child: _buildInfoRows([
                ('الاسم', doc.uploader!.fullName),
                ('البريد', doc.uploader!.email),
                if (doc.uploader!.phoneNumber != null)
                  ('الهاتف', doc.uploader!.phoneNumber!),
              ]),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(FamilyProofModel doc) {
    Color color;
    IconData icon;
    String title;
    String? subtitle;

    switch (doc.verificationStatus) {
      case VerificationStatus.APPROVED:
        color = AppColors.success;
        icon = Icons.verified;
        title = 'الوثيقة مقبولة';
        subtitle = 'تم قبول الوثيقة سابقاً';
        break;
      case VerificationStatus.REJECTED:
        color = AppColors.error;
        icon = Icons.cancel;
        title = 'الوثيقة مرفوضة';
        subtitle = doc.rejectionReason;
        break;
      case VerificationStatus.PENDING:
        color = AppColors.warning;
        icon = Icons.access_time;
        title = 'بانتظار المراجعة';
        subtitle = 'راجع الوثيقة وقم بقبولها أو رفضها';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3.copyWith(color: color)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentPreview(FamilyProofModel doc) {
    if (doc.isPdf) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 400,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SfPdfViewer.network(
                doc.documentUrl,
                canShowScrollHead: false,
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _openExternal(doc.documentUrl),
            icon: const Icon(Icons.open_in_new),
            label: const Text('فتح في المتصفح'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: GestureDetector(
            onTap: () => Get.to(
                  () => ImageZoomView(imageUrl: doc.documentUrl),
            ),
            child: CachedNetworkImage(
              imageUrl: doc.documentUrl,
              fit: BoxFit.contain,
              placeholder: (_, __) => Container(
                height: 200,
                color: AppColors.background,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => Container(
                height: 200,
                color: AppColors.background,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image,
                    size: 48, color: AppColors.textTertiary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Get.to(
                () => ImageZoomView(imageUrl: doc.documentUrl),
          ),
          icon: const Icon(Icons.zoom_in),
          label: const Text('تكبير الصورة'),
        ),
      ],
    );
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildInfoRows(List<(String, String)> rows) {
    return Column(
      children: rows
          .map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                r.$1,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Text(
                r.$2,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ))
          .toList(),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Obx(
              () => Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSaving.value ? null : _reject,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text('رفض'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _isSaving.value ? null : _approve,
                  icon: _isSaving.value
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.check_rounded, size: 20),
                  label: const Text('قبول'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title, style: AppTextStyles.h3),
              ],
            ),
          ),
          Divider(color: AppColors.divider, height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ],
      ),
    );
  }
}