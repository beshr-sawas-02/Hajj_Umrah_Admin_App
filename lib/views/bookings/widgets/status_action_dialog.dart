import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';

/// Dialog لطلب سبب من الأدمن (للرفض/الإلغاء)
class StatusActionDialog extends StatefulWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final bool isDestructive;
  final String? hint;

  const StatusActionDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'تأكيد',
    this.cancelText = 'إلغاء',
    this.isDestructive = false,
    this.hint,
  });

  @override
  State<StatusActionDialog> createState() => _StatusActionDialogState();
}

class _StatusActionDialogState extends State<StatusActionDialog> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _ctrl.text.trim();
    if (value.isEmpty) {
      setState(() => _error = 'هذا الحقل مطلوب');
      return;
    }
    if (value.length < 5) {
      setState(() => _error = 'السبب يجب أن يكون 5 أحرف على الأقل');
      return;
    }
    Get.back(result: value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, style: AppTextStyles.h2),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            maxLines: 3,
            maxLength: 300,
            autofocus: true,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: widget.hint ?? 'اكتب السبب هنا...',
              errorText: _error,
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text(widget.cancelText),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor:
            widget.isDestructive ? AppColors.error : AppColors.primary,
          ),
          child: Text(widget.confirmText),
        ),
      ],
    );
  }
}