import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'enums.dart';

class Helpers {
  Helpers._();

  // ─────────────────────────────────────────────────────
  // Date formatting
  // ─────────────────────────────────────────────────────

  static String formatDate(DateTime? date, {String pattern = 'yyyy/MM/dd'}) {
    if (date == null) return '-';
    return DateFormat(pattern).format(date);
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('yyyy/MM/dd - hh:mm a', 'ar').format(date);
  }

  static String formatRelativeTime(DateTime? date) {
    if (date == null) return '-';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 365) return 'منذ ${(diff.inDays / 365).floor()} سنة';
    if (diff.inDays > 30) return 'منذ ${(diff.inDays / 30).floor()} شهر';
    if (diff.inDays > 0) return 'منذ ${diff.inDays} يوم';
    if (diff.inHours > 0) return 'منذ ${diff.inHours} ساعة';
    if (diff.inMinutes > 0) return 'منذ ${diff.inMinutes} دقيقة';
    return 'الآن';
  }

  static DateTime? parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────
  // Numbers formatting
  // ─────────────────────────────────────────────────────

  static String formatNumber(num? number) {
    if (number == null) return '0';
    return NumberFormat('#,###').format(number);
  }

  static String formatPrice(num? price) {
    if (price == null) return '0 ل.س';
    return '${NumberFormat('#,###').format(price)} ل.س';
  }

  static String formatPercent(num? percent) {
    if (percent == null) return '0%';
    final sign = percent > 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(1)}%';
  }

  // ─────────────────────────────────────────────────────
  // BigInt parsing (backend returns BigInt as string)
  // ─────────────────────────────────────────────────────

  static int parseId(dynamic id) {
    if (id == null) return 0;
    if (id is int) return id;
    if (id is String) return int.tryParse(id) ?? 0;
    return 0;
  }

  // ─────────────────────────────────────────────────────
  // Status colors & icons
  // ─────────────────────────────────────────────────────

  static Color getBookingStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.PENDING:
        return AppColors.statusPending;
      case BookingStatus.CONFIRMED:
        return AppColors.statusConfirmed;
      case BookingStatus.REJECTED:
        return AppColors.statusRejected;
      case BookingStatus.CANCELLED:
        return AppColors.statusCancelled;
      case BookingStatus.COMPLETED:
        return AppColors.statusCompleted;
    }
  }

  static IconData getBookingStatusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.PENDING:
        return Icons.access_time_rounded;
      case BookingStatus.CONFIRMED:
        return Icons.check_circle_rounded;
      case BookingStatus.REJECTED:
        return Icons.cancel_rounded;
      case BookingStatus.CANCELLED:
        return Icons.block_rounded;
      case BookingStatus.COMPLETED:
        return Icons.task_alt_rounded;
    }
  }

  static Color getConfidenceColor(double? confidence) {
    if (confidence == null) return AppColors.confidenceLow;
    if (confidence < 0.6) return AppColors.confidenceLow;
    if (confidence < 0.8) return AppColors.confidenceMedium;
    return AppColors.confidenceHigh;
  }

  static String getConfidenceLabel(double? confidence) {
    if (confidence == null) return 'منخفضة';
    if (confidence < 0.6) return 'منخفضة';
    if (confidence < 0.8) return 'متوسطة';
    return 'عالية';
  }

  // ─────────────────────────────────────────────────────
  // Snackbars
  // ─────────────────────────────────────────────────────

  static void showSuccess(String message, {String title = 'تم بنجاح'}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  static void showError(String message, {String title = 'خطأ'}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      duration: const Duration(seconds: 4),
    );
  }

  static void showWarning(String message, {String title = 'تنبيه'}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.warning,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  static void showInfo(String message, {String title = 'معلومة'}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.info,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.info_outline, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  // ─────────────────────────────────────────────────────
  // Confirm dialog
  // ─────────────────────────────────────────────────────

  static Future<bool> confirmDialog({
    required String title,
    required String message,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    bool isDestructive = false,
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title, style: AppTextStyles.h2),
        content: Text(message, style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
              isDestructive ? AppColors.error : AppColors.primary,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}