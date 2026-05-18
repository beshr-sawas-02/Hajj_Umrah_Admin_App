import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/passports_controller.dart';
import '../../data/models/passport_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/state_widgets.dart';
import '../bookings/widgets/status_action_dialog.dart';
import 'widgets/image_zoom_view.dart';

class PassportVerifyView extends StatefulWidget {
  const PassportVerifyView({super.key});

  @override
  State<PassportVerifyView> createState() => _PassportVerifyViewState();
}

class _PassportVerifyViewState extends State<PassportVerifyView> {
  late final PassportVerifyController controller;
  late final TextEditingController _fullNameEnCtrl;
  late final TextEditingController _passportNumberCtrl;
  late final TextEditingController _nationalityCtrl;

  @override
  void initState() {
    super.initState();
    Get.put(PassportVerifyController());
    controller = Get.find<PassportVerifyController>();

    _fullNameEnCtrl = TextEditingController();
    _passportNumberCtrl = TextEditingController();
    _nationalityCtrl = TextEditingController();

    ever(controller.passport, (PassportModel? p) {
      if (p != null) {
        _fullNameEnCtrl.text = p.fullNameEn ?? '';
        _passportNumberCtrl.text = p.passportNumber;
        _nationalityCtrl.text = p.nationality ?? '';
      }
    });
  }

  @override
  void dispose() {
    _fullNameEnCtrl.dispose();
    _passportNumberCtrl.dispose();
    _nationalityCtrl.dispose();
    Get.delete<PassportVerifyController>();
    super.dispose();
  }

  void _commitFieldsToController() {
    controller.fullNameEn.value = _fullNameEnCtrl.text.trim();
    controller.fullNameAr.value = '';
    controller.passportNumber.value = _passportNumberCtrl.text.trim();
    controller.nationality.value = _nationalityCtrl.text.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الجواز'),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.passport.value == null) {
          return const LoadingState();
        }
        final passport = controller.passport.value;
        if (passport == null) {
          return const ErrorState(message: 'لم يتم العثور على الجواز');
        }
        return _buildContent(passport);
      }),
      bottomNavigationBar: Obx(() {
        if (controller.passport.value == null) return const SizedBox.shrink();
        return _buildActionsBar();
      }),
    );
  }

  Widget _buildContent(PassportModel passport) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          if (passport.isApproved)
            _buildStatusBanner(
              color: AppColors.success,
              icon: Icons.verified,
              title: 'الجواز موثّق',
              subtitle: 'تم قبول هذا الجواز سابقاً',
            ),
          if (passport.isRejected)
            _buildStatusBanner(
              color: AppColors.error,
              icon: Icons.cancel,
              title: 'الجواز مرفوض',
              subtitle: passport.rejectionReason ?? 'لا يوجد سبب محدد',
            ),
          if (passport.needsReview)
            _buildStatusBanner(
              color: AppColors.warning,
              icon: Icons.access_time,
              title: 'بانتظار المراجعة',
              subtitle: 'راجع البيانات وقم بقبولها أو رفضها',
            ),
          const SizedBox(height: 16),

          // Image preview
          _buildSection(
            title: 'صورة الجواز',
            icon: Icons.image_outlined,
            child: _buildImagePreview(passport),
          ),
          const SizedBox(height: 16),

          // Editable fields
          _buildSection(
            title: 'بيانات الجواز',
            icon: Icons.text_fields_rounded,
            child: _buildFields(passport),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatusBanner({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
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
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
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
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }

  Widget _buildImagePreview(PassportModel passport) {
    if (passport.images.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.image_not_supported_outlined,
                size: 48, color: AppColors.textTertiary),
            const SizedBox(height: 8),
            Text('لا توجد صور للجواز', style: AppTextStyles.bodySmall),
          ],
        ),
      );
    }

    return Column(
      children: passport.images.map((img) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      img.imageType.arabicName,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => Get.to(
                          () => ImageZoomView(imageUrl: img.imageUrl),
                    ),
                    icon: const Icon(Icons.zoom_in, size: 18),
                    label: const Text('تكبير'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: GestureDetector(
                  onTap: () => Get.to(
                        () => ImageZoomView(imageUrl: img.imageUrl),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: img.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => Container(
                      height: 200,
                      color: AppColors.background,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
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
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFields(PassportModel passport) {
    final readonly = !passport.needsReview;

    return Column(
      children: [
        _Field(
          label: 'الاسم بالإنجليزية',
          controller: _fullNameEnCtrl,
          icon: Icons.person_outline_rounded,
          hint: 'AHMAD MOHAMMAD',
          readonly: readonly,
          isLatin: true,
        ),
        const SizedBox(height: 12),
        _Field(
          label: 'رقم الجواز',
          controller: _passportNumberCtrl,
          icon: Icons.tag_rounded,
          hint: 'N1234567',
          readonly: readonly,
          isLatin: true,
        ),
        const SizedBox(height: 12),
        _Field(
          label: 'الجنسية',
          controller: _nationalityCtrl,
          icon: Icons.flag_outlined,
          hint: 'Syrian',
          readonly: readonly,
        ),
        const SizedBox(height: 12),
        _GenderSelector(controller: controller, readonly: readonly),
        const SizedBox(height: 12),
        _DateField(
          label: 'تاريخ الميلاد',
          icon: Icons.cake_outlined,
          value: () => controller.dateOfBirth.value,
          onChanged: (d) => controller.dateOfBirth.value = d,
          readonly: readonly,
        ),
        const SizedBox(height: 12),
        _DateField(
          label: 'تاريخ الإصدار',
          icon: Icons.event_outlined,
          value: () => controller.issueDate.value,
          onChanged: (d) => controller.issueDate.value = d,
          readonly: readonly,
        ),
        const SizedBox(height: 12),
        _DateField(
          label: 'تاريخ الانتهاء',
          icon: Icons.event_busy_outlined,
          value: () => controller.expiryDate.value,
          onChanged: (d) => controller.expiryDate.value = d,
          readonly: readonly,
        ),
      ],
    );
  }

  Widget _buildActionsBar() {
    final passport = controller.passport.value!;
    if (!passport.needsReview) {
      return Container(
        padding: const EdgeInsets.all(16),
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
          child: ElevatedButton.icon(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('رجوع'),
          ),
        ),
      );
    }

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
                  onPressed: controller.isSaving.value ? null : _handleReject,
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
                  onPressed: controller.isSaving.value ? null : _handleApprove,
                  icon: controller.isSaving.value
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.check_rounded, size: 20),
                  label: const Text('قبول وحفظ'),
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

  Future<void> _handleApprove() async {
    _commitFieldsToController();

    if (controller.passportNumber.value.isEmpty) {
      Helpers.showError('رقم الجواز مطلوب');
      return;
    }

    final confirmed = await Helpers.confirmDialog(
      title: 'قبول الجواز',
      message: 'هل أنت متأكد من قبول الجواز بالبيانات الحالية؟',
      confirmText: 'قبول',
    );
    if (!confirmed) return;

    await controller.approve();
  }

  Future<void> _handleReject() async {
    final reason = await Get.dialog<String>(
      const StatusActionDialog(
        title: 'رفض الجواز',
        message: 'يرجى كتابة سبب الرفض ليتم إرساله للمستخدم',
        confirmText: 'رفض',
        isDestructive: true,
        hint: 'مثال: الصورة غير واضحة، يرجى رفع صورة جديدة',
      ),
    );
    if (reason == null || reason.trim().isEmpty) return;

    await controller.reject(reason);
  }
}

// ─────────────────────────────────────────────────────
// Reusable field widget
// ─────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? hint;
  final bool readonly;
  final bool isLatin;

  const _Field({
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
    this.readonly = false,
    this.isLatin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: !readonly,
          textDirection: isLatin ? TextDirection.ltr : null,
          textAlign: isLatin ? TextAlign.left : TextAlign.start,
          style: isLatin
              ? AppTextStyles.bodyMedium.copyWith(fontFamily: 'monospace')
              : AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: readonly ? AppColors.background : AppColors.surface,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────
// Gender selector
// ─────────────────────────────────────────────────────
class _GenderSelector extends StatelessWidget {
  final PassportVerifyController controller;
  final bool readonly;

  const _GenderSelector({required this.controller, this.readonly = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الجنس', style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        Obx(
              () => Row(
            children: [
              Expanded(
                child: _GenderOption(
                  label: 'ذكر',
                  icon: Icons.male,
                  selected: controller.gender.value == Gender.MALE,
                  readonly: readonly,
                  onTap: () => controller.gender.value = Gender.MALE,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _GenderOption(
                  label: 'أنثى',
                  icon: Icons.female,
                  selected: controller.gender.value == Gender.FEMALE,
                  readonly: readonly,
                  onTap: () => controller.gender.value = Gender.FEMALE,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool readonly;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.readonly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary
          : readonly
          ? AppColors.background
          : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: readonly ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Date field with picker
// ─────────────────────────────────────────────────────
class _DateField extends StatelessWidget {
  final String label;
  final IconData icon;
  final DateTime? Function() value;
  final ValueChanged<DateTime?> onChanged;
  final bool readonly;

  const _DateField({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.readonly = false,
  });

  Future<void> _pickDate(BuildContext context) async {
    if (readonly) return;
    final initial = value() ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('ar', 'SY'),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        Material(
          color: readonly ? AppColors.background : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.textTertiary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final v = value();
                        return Text(
                          v == null ? 'اختر التاريخ' : Helpers.formatDate(v),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: v == null
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                          ),
                        );
                      },
                    ),
                  ),
                  if (!readonly)
                    const Icon(Icons.calendar_month,
                        size: 18, color: AppColors.textTertiary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}