import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/bookings_controller.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/embassy_model.dart';
import '../../data/models/family_proof_model.dart';
import '../../data/models/package_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/common/status_chip.dart';
import '../family_proof/family_proof_details_view.dart';
import '../passports/passport_verify_view.dart';
import 'widgets/booking_workflow_card.dart';
import 'widgets/payment_status_card.dart';
import 'widgets/status_action_dialog.dart';

class BookingDetailsView extends StatelessWidget {
  const BookingDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(BookingDetailsController());
    final controller = Get.find<BookingDetailsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الحجز'),
        actions: [
          Obx(() {
            if (controller.isLoading.value) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: controller.loadBooking,
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.booking.value == null) {
          return const LoadingState();
        }
        final booking = controller.booking.value;
        if (booking == null) {
          return const ErrorState(message: 'لم يتم العثور على الحجز');
        }
        return _buildContent(context, booking, controller);
      }),
      bottomNavigationBar: Obx(() {
        final booking = controller.booking.value;
        if (booking == null) return const SizedBox.shrink();
        return _buildActionsBar(booking, controller);
      }),
    );
  }

  Widget _buildContent(
      BuildContext context,
      BookingModel booking,
      BookingDetailsController controller,
      ) {
    return RefreshIndicator(
      onRefresh: controller.loadBooking,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBanner(booking),

            // Rejection reason banner
            if (booking.bookingStatus == BookingStatus.REJECTED &&
                booking.rejectionReason != null) ...[
              const SizedBox(height: 12),
              _buildRejectionReasonBanner(booking.rejectionReason!),
            ],

            const SizedBox(height: 16),

            // Workflow card
            if (booking.workflow != null) ...[
              BookingWorkflowCard(workflow: booking.workflow!),
              const SizedBox(height: 16),
            ],

            // ✨ Payment Status Card
            if (booking.workflow?.payment != null) ...[
              PaymentStatusCard(
                summary: booking.workflow!.payment!,
                payments: booking.payments,
              ),
              const SizedBox(height: 16),
            ],

            // Suggestions banner
            if (booking.workflow?.suggestions.isNotEmpty == true) ...[
              _buildSuggestionsBanner(booking.workflow!.suggestions),
              const SizedBox(height: 16),
            ],

            // Booking info
            _buildSection(
              title: 'معلومات الحجز',
              icon: Icons.info_outline_rounded,
              child: _buildInfoRows([
                ('رقم الحجز', '#${booking.bookingId}'),
                ('تاريخ الحجز', Helpers.formatDateTime(booking.createdAt)),
                ('السعر الإجمالي', Helpers.formatPrice(booking.totalPrice)),
                if (booking.sentToEmbassyAt != null)
                  ('تاريخ الإرسال للسفارة',
                  Helpers.formatDateTime(booking.sentToEmbassyAt)),
                if (booking.depositDueDate != null)
                  ('استحقاق العربون',
                  Helpers.formatDate(booking.depositDueDate)),
                if (booking.finalPaymentDueDate != null)
                  ('استحقاق الدفعة النهائية',
                  Helpers.formatDate(booking.finalPaymentDueDate)),
                if (booking.tripEndDate != null)
                  ('انتهاء الرحلة', Helpers.formatDate(booking.tripEndDate)),
              ]),
            ),
            const SizedBox(height: 16),

            // User info
            if (booking.user != null) ...[
              _buildSection(
                title: 'معلومات المستخدم',
                icon: Icons.person_outline_rounded,
                child: _buildInfoRows([
                  ('الاسم', booking.user!.fullName),
                  ('البريد', booking.user!.email),
                  if (booking.user!.phoneNumber != null)
                    ('الهاتف', booking.user!.phoneNumber!),
                ]),
              ),
              const SizedBox(height: 16),
            ],

            // Package info
            if (booking.package != null) ...[
              _buildSection(
                title: 'معلومات الباقة',
                icon: Icons.card_travel_rounded,
                child: _buildInfoRows([
                  ('العنوان', booking.package!.packageTitle),
                  ('النوع', booking.package!.packageType.arabicName),
                  ('الفئة', booking.package!.category),
                  ('المدة', '${booking.package!.durationDays} يوم'),
                  ('سعر الفرد',
                  Helpers.formatPrice(booking.package!.pricePerPerson)),
                ]),
              ),
              const SizedBox(height: 16),

              if (booking.package!.hasSupervisor) ...[
                _buildSupervisorCard(booking.package!),
                const SizedBox(height: 16),
              ],
            ],

            // Participants
            _buildSection(
              title: 'المشاركون والجوازات (${booking.participants.length})',
              icon: Icons.group_rounded,
              child: Column(
                children: booking.participants
                    .map((p) => _buildParticipantTile(p, controller))
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Family proof documents
            if (booking.familyProofs.isNotEmpty) ...[
              _buildSection(
                title: 'الوثائق العائلية (${booking.familyProofs.length})',
                icon: Icons.description_rounded,
                child: Column(
                  children: booking.familyProofs
                      .map((d) => _buildDocumentTile(d, controller))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Embassy result
            if (booking.embassyResult != null) ...[
              _buildSection(
                title: 'نتيجة السفارة',
                icon: Icons.account_balance_rounded,
                child: _buildEmbassyTile(booking.embassyResult!),
              ),
              const SizedBox(height: 16),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectionReasonBanner(String reason) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سبب الرفض:',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(reason, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupervisorCard(PackageModel package) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.info.withOpacity(0.1),
            AppColors.info.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.info,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_pin_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المشرف على الرحلة',
                        style: AppTextStyles.bodySmall),
                    const SizedBox(height: 2),
                    Text(
                      package.supervisorName ?? '',
                      style:
                      AppTextStyles.h3.copyWith(color: AppColors.info),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (package.supervisorPhone != null ||
              package.supervisorEmail != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            if (package.supervisorPhone != null)
              _ContactRow(
                icon: Icons.phone_outlined,
                label: 'الهاتف',
                value: package.supervisorPhone!,
                onTap: () => _callPhone(package.supervisorPhone!),
              ),
            if (package.supervisorEmail != null) ...[
              if (package.supervisorPhone != null) const SizedBox(height: 8),
              _ContactRow(
                icon: Icons.email_outlined,
                label: 'البريد',
                value: package.supervisorEmail!,
                onTap: () => _sendEmail(package.supervisorEmail!),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Widget _buildStatusBanner(BookingModel booking) {
    final color = Helpers.getBookingStatusColor(booking.bookingStatus);
    final icon = Helpers.getBookingStatusIcon(booking.bookingStatus);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('حالة الحجز', style: AppTextStyles.bodySmall),
                const SizedBox(height: 2),
                Text(
                  booking.bookingStatus.arabicName,
                  style: AppTextStyles.h3.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsBanner(List<String> suggestions) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: AppColors.warning, size: 20),
              const SizedBox(width: 8),
              Text('اقتراحات للأدمن',
                  style:
                  AppTextStyles.h3.copyWith(color: AppColors.warning)),
            ],
          ),
          const SizedBox(height: 8),
          ...suggestions.map(
                (s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      )),
                  Expanded(child: Text(s, style: AppTextStyles.bodySmall)),
                ],
              ),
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

  Widget _buildInfoRows(List<(String, String)> rows) {
    return Column(
      children: rows
          .map(
            (row) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text(
                  row.$1,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  row.$2,
                  style: AppTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      )
          .toList(),
    );
  }

  Widget _buildParticipantTile(
      BookingParticipant p,
      BookingDetailsController controller,
      ) {
    final status = p.passportStatus;
    final (statusColor, statusIcon, statusLabel) =
    _getPassportStatusInfo(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: status == ParticipantPassportStatus.rejected
              ? AppColors.error.withOpacity(0.3)
              : Colors.transparent,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: p.isPrimary
                        ? AppColors.primary
                        : AppColors.textTertiary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    p.isPrimary ? Icons.star : Icons.person_outline,
                    color: p.isPrimary
                        ? Colors.white
                        : AppColors.textSecondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.fullName, style: AppTextStyles.labelLarge),
                      const SizedBox(height: 2),
                      Text(p.relationArabic, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, size: 16, color: statusColor),
                  const SizedBox(width: 6),
                  Text(
                    'الجواز: $statusLabel',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (p.passport != null)
                    TextButton.icon(
                      onPressed: () async {
                        final result = await Get.to<bool>(
                              () => const PassportVerifyView(),
                          arguments: p.passport!.passportId,
                        );
                        if (result == true) controller.loadBooking();
                      },
                      icon: Icon(
                        status == ParticipantPassportStatus.pending
                            ? Icons.rate_review
                            : Icons.visibility,
                        size: 16,
                      ),
                      label: Text(
                        status == ParticipantPassportStatus.pending
                            ? 'مراجعة'
                            : 'عرض',
                        style: AppTextStyles.labelMedium,
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                      ),
                    ),
                ],
              ),
            ),
            if (status == ParticipantPassportStatus.rejected &&
                p.passport?.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 14, color: AppColors.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        p.passport!.rejectionReason!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  (Color, IconData, String) _getPassportStatusInfo(
      ParticipantPassportStatus s) {
    switch (s) {
      case ParticipantPassportStatus.notUploaded:
        return (AppColors.textTertiary, Icons.cloud_off, 'لم يُرفع');
      case ParticipantPassportStatus.pending:
        return (AppColors.warning, Icons.access_time, 'بانتظار المراجعة');
      case ParticipantPassportStatus.approved:
        return (AppColors.success, Icons.verified, 'موثّق');
      case ParticipantPassportStatus.rejected:
        return (AppColors.error, Icons.cancel, 'مرفوض');
    }
  }

  Widget _buildDocumentTile(
      FamilyProofModel d,
      BookingDetailsController controller,
      ) {
    Color color;
    IconData icon;
    switch (d.verificationStatus) {
      case VerificationStatus.PENDING:
        color = AppColors.warning;
        icon = Icons.access_time;
        break;
      case VerificationStatus.APPROVED:
        color = AppColors.success;
        icon = Icons.verified;
        break;
      case VerificationStatus.REJECTED:
        color = AppColors.error;
        icon = Icons.cancel;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  d.isPdf ? Icons.picture_as_pdf : Icons.image_outlined,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.documentType, style: AppTextStyles.labelLarge),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(icon, size: 12, color: color),
                        const SizedBox(width: 4),
                        Text(
                          d.verificationStatus.arabicName,
                          style: AppTextStyles.caption.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final result = await Get.to<bool>(
                        () => const FamilyProofDetailsView(),
                    arguments: d.documentId,
                  );
                  if (result == true) controller.loadBooking();
                },
                icon: Icon(
                  d.verificationStatus == VerificationStatus.PENDING
                      ? Icons.rate_review
                      : Icons.visibility,
                  size: 16,
                ),
                label: Text(
                  d.verificationStatus == VerificationStatus.PENDING
                      ? 'مراجعة'
                      : 'عرض',
                  style: AppTextStyles.labelMedium,
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
              ),
            ],
          ),
          if (d.verificationStatus == VerificationStatus.REJECTED &&
              d.rejectionReason != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline,
                      size: 14, color: AppColors.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      d.rejectionReason!,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmbassyTile(EmbassyResultModel r) {
    Color color;
    IconData icon;
    switch (r.embassyStatus) {
      case EmbassyStatus.PENDING:
        color = AppColors.warning;
        icon = Icons.access_time;
        break;
      case EmbassyStatus.APPROVED:
        color = AppColors.success;
        icon = Icons.verified;
        break;
      case EmbassyStatus.REJECTED:
        color = AppColors.error;
        icon = Icons.cancel;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'حالة السفارة',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.embassyStatus.arabicName,
                      style: AppTextStyles.h3.copyWith(color: color),
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: r.embassyStatus.arabicName,
                color: color,
                small: true,
              ),
            ],
          ),
          if (r.matchedName != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.fact_check_outlined,
                    size: 14, color: AppColors.info),
                const SizedBox(width: 4),
                Text(
                  'مطابق مع: ${r.matchedName}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.info,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          if (r.uploadedAt != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.schedule,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  'تاريخ التحديث: ${Helpers.formatDateTime(r.updatedAt ?? r.uploadedAt)}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ],
          if (r.notes != null && r.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notes,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(r.notes!, style: AppTextStyles.bodySmall),
                  ),
                ],
              ),
            ),
          ],
          if (r.embassyStatus == EmbassyStatus.REJECTED &&
              r.rejectionReason != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline,
                      size: 14, color: AppColors.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سبب الرفض:',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          r.rejectionReason!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // Actions Bar
  // ─────────────────────────────────────────────────────
  Widget _buildActionsBar(
      BookingModel booking,
      BookingDetailsController controller,
      ) {
    final status = booking.bookingStatus;
    final wf = booking.workflow;

    if (status == BookingStatus.REJECTED ||
        status == BookingStatus.CANCELLED ||
        status == BookingStatus.COMPLETED) {
      return const SizedBox.shrink();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // PENDING: blockReasons (يشمل "العربون غير مدفوع")
            if (status == BookingStatus.PENDING &&
                wf != null &&
                !wf.canConfirmBooking &&
                wf.blockReasons.isNotEmpty) ...[
              _buildBlockReasonsBox(
                title: 'لا يمكن قبول الحجز:',
                reasons: wf.blockReasons,
              ),
              const SizedBox(height: 10),
            ],

            // CONFIRMED + الدفعة النهائية غير مدفوعة
            if (status == BookingStatus.CONFIRMED &&
                wf?.payment != null &&
                !wf!.payment!.finalPaid) ...[
              _buildBlockReasonsBox(
                title: 'بانتظار الدفعة النهائية',
                reasons: [
                  'المتبقي: ${Helpers.formatPrice(wf.payment!.remaining)}',
                  'المستخدم يحتاج دفع المبلغ المتبقي',
                ],
                color: AppColors.warning,
              ),
              const SizedBox(height: 10),
            ],

            // CONFIRMED + لم تصل نتيجة السفارة بعد
            if (status == BookingStatus.CONFIRMED &&
                wf != null &&
                wf.embassy == null) ...[
              _buildBlockReasonsBox(
                title: 'بانتظار رفع ملف السفارة',
                reasons: const [
                  'الأدمن يحتاج رفع ملف Excel من السفارة لتحديث النتائج',
                ],
                color: AppColors.info,
              ),
              const SizedBox(height: 10),
            ],

            // CONFIRMED + السفارة معلقة
            if (status == BookingStatus.CONFIRMED &&
                wf?.embassy?.isPending == true) ...[
              _buildBlockReasonsBox(
                title: 'بانتظار نتيجة السفارة',
                reasons: const [
                  'النتيجة في طور المعالجة',
                ],
                color: AppColors.warning,
              ),
              const SizedBox(height: 10),
            ],

            // CONFIRMED + السفارة وافقت + الدفعة النهائية مدفوعة
            if (status == BookingStatus.CONFIRMED &&
                wf?.embassy?.isApproved == true &&
                wf?.payment?.finalPaid == true) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border:
                  Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 16, color: AppColors.success),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'كل شي تمام • جاهز لإكمال الرحلة',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // الأزرار
            Obx(() {
              final processing = controller.isProcessing.value;

              if (status == BookingStatus.PENDING) {
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: processing
                            ? null
                            : () => _handleReject(controller),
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
                      child: ElevatedButton.icon(
                        onPressed: (wf?.canConfirmBooking == true &&
                            !processing)
                            ? () => _handleApprove(
                          controller,
                          BookingStatus.CONFIRMED,
                        )
                            : null,
                        icon: const Icon(Icons.check_rounded, size: 20),
                        label: const Text('قبول'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          disabledBackgroundColor:
                          AppColors.textTertiary.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ],
                );
              }

              if (status == BookingStatus.CONFIRMED) {
                final canComplete = wf?.canCompleteBooking == true;

                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: processing
                            ? null
                            : () => _handleApprove(
                          controller,
                          BookingStatus.CANCELLED,
                        ),
                        icon: const Icon(Icons.block, size: 20),
                        label: const Text('إلغاء'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (canComplete && !processing)
                            ? () => _handleApprove(
                          controller,
                          BookingStatus.COMPLETED,
                        )
                            : null,
                        icon: const Icon(Icons.task_alt_rounded, size: 20),
                        label: const Text('إكمال الرحلة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.statusCompleted,
                          disabledBackgroundColor:
                          AppColors.textTertiary.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockReasonsBox({
    required String title,
    required List<String> reasons,
    Color? color,
  }) {
    final c = color ?? AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: c),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: c,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                ...reasons.map(
                      (r) => Text('• $r', style: AppTextStyles.caption),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleApprove(
      BookingDetailsController controller,
      BookingStatus newStatus,
      ) async {
    final actionLabel = newStatus == BookingStatus.CONFIRMED
        ? 'قبول الحجز'
        : newStatus == BookingStatus.COMPLETED
        ? 'إكمال الرحلة'
        : 'إلغاء الحجز';

    final confirmed = await Helpers.confirmDialog(
      title: actionLabel,
      message: 'هل أنت متأكد من $actionLabel؟',
      confirmText: 'تأكيد',
      isDestructive: newStatus == BookingStatus.CANCELLED,
    );
    if (!confirmed) return;

    await controller.updateStatus(newStatus);
  }

  Future<void> _handleReject(BookingDetailsController controller) async {
    final reason = await Get.dialog<String>(
      const StatusActionDialog(
        title: 'رفض الحجز',
        message: 'يرجى كتابة سبب الرفض ليتم إرساله للمستخدم',
        confirmText: 'رفض',
        isDestructive: true,
      ),
    );
    if (reason == null || reason.trim().isEmpty) return;

    await controller.updateStatus(BookingStatus.REJECTED, reason: reason);
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.info),
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                child: Text(label, style: AppTextStyles.bodySmall),
              ),
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.info,
                  ),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.start,
                ),
              ),
              const Icon(
                Icons.open_in_new,
                size: 14,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}