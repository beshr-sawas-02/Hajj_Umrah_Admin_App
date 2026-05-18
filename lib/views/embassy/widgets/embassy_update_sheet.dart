import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/embassy_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';

class EmbassyUpdateSheet extends StatefulWidget {
  final EmbassyResultModel result;
  final Future<void> Function(
      EmbassyStatus status,
      String? notes,
      String? rejectionReason,
      ) onSave;

  const EmbassyUpdateSheet({
    super.key,
    required this.result,
    required this.onSave,
  });

  @override
  State<EmbassyUpdateSheet> createState() => _EmbassyUpdateSheetState();
}

class _EmbassyUpdateSheetState extends State<EmbassyUpdateSheet> {
  late EmbassyStatus _status;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _reasonCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.result.embassyStatus;
    _notesCtrl = TextEditingController(text: widget.result.notes ?? '');
    _reasonCtrl =
        TextEditingController(text: widget.result.rejectionReason ?? '');
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_status == EmbassyStatus.REJECTED &&
        _reasonCtrl.text.trim().isEmpty) {
      Helpers.showError('سبب الرفض مطلوب');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        _status,
        _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        _status == EmbassyStatus.REJECTED ? _reasonCtrl.text.trim() : null,
      );
      if (mounted) Get.back();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text('تحديث نتيجة السفارة', style: AppTextStyles.h2),
              const SizedBox(height: 8),

              // ✨ معلومات الحجز بدل بيانات الجواز
              if (widget.result.booking != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.confirmation_number_outlined,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'حجز #${widget.result.bookingId}',
                            style: AppTextStyles.labelMedium,
                          ),
                        ],
                      ),
                      if (widget.result.booking!.userFullName != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person_outline,
                                size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.result.booking!.userFullName!,
                                style: AppTextStyles.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (widget.result.booking!.packageTitle != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.card_travel_rounded,
                                size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.result.booking!.packageTitle!,
                                style: AppTextStyles.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              // Status options
              Text('الحالة', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              _StatusOption(
                status: EmbassyStatus.APPROVED,
                label: 'موافق عليها',
                icon: Icons.verified,
                color: AppColors.success,
                selected: _status == EmbassyStatus.APPROVED,
                onTap: () => setState(() => _status = EmbassyStatus.APPROVED),
              ),
              const SizedBox(height: 8),
              _StatusOption(
                status: EmbassyStatus.REJECTED,
                label: 'مرفوضة',
                icon: Icons.cancel,
                color: AppColors.error,
                selected: _status == EmbassyStatus.REJECTED,
                onTap: () => setState(() => _status = EmbassyStatus.REJECTED),
              ),
              const SizedBox(height: 8),
              _StatusOption(
                status: EmbassyStatus.PENDING,
                label: 'قيد المراجعة',
                icon: Icons.access_time,
                color: AppColors.warning,
                selected: _status == EmbassyStatus.PENDING,
                onTap: () => setState(() => _status = EmbassyStatus.PENDING),
              ),
              const SizedBox(height: 20),

              // Rejection reason (only if REJECTED)
              if (_status == EmbassyStatus.REJECTED) ...[
                Text(
                  'سبب الرفض *',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _reasonCtrl,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'مثال: نقص في المستندات الداعمة',
                    filled: true,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Notes (always)
              Text('ملاحظات (اختياري)', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'أي ملاحظات إضافية...',
                  filled: true,
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Get.back(),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text('حفظ التغييرات'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  final EmbassyStatus status;
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _StatusOption({
    required this.status,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withOpacity(0.1) : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.h3.copyWith(
                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: color, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}