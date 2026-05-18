import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/packages_controller.dart';
import '../../data/models/hotel_model.dart';
import '../../data/models/package_model.dart';
import '../../data/repositories/hotels_repository.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';

class PackageFormView extends StatefulWidget {
  final PackageModel? package;
  const PackageFormView({super.key, this.package});

  @override
  State<PackageFormView> createState() => _PackageFormViewState();
}

class _PackageFormViewState extends State<PackageFormView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _maxParticipantsCtrl = TextEditingController();

  // ✨ بيانات المشرف
  final _supervisorNameCtrl = TextEditingController();
  final _supervisorPhoneCtrl = TextEditingController();
  final _supervisorEmailCtrl = TextEditingController();

  PackageType _type = PackageType.UMRAH;
  final Set<int> _selectedHotelIds = {};
  List<HotelModel> _hotels = [];
  bool _isSaving = false;
  bool _loadingHotels = true;

  bool get isEdit => widget.package != null;

  @override
  void initState() {
    super.initState();
    final p = widget.package;
    if (p != null) {
      _titleCtrl.text = p.packageTitle;
      _categoryCtrl.text = p.category;
      _descCtrl.text = p.description ?? '';
      _durationCtrl.text = '${p.durationDays}';
      _priceCtrl.text = '${p.pricePerPerson}';
      _maxParticipantsCtrl.text = '${p.maxParticipants}';
      _type = p.packageType;
      _selectedHotelIds.addAll(p.hotels.map((h) => h.hotelId));
      _supervisorNameCtrl.text = p.supervisorName ?? '';
      _supervisorPhoneCtrl.text = p.supervisorPhone ?? '';
      _supervisorEmailCtrl.text = p.supervisorEmail ?? '';
    }
    _loadHotels();
  }

  Future<void> _loadHotels() async {
    try {
      final repo = Get.find<HotelsRepository>();
      _hotels = await repo.getHotels();
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loadingHotels = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    _maxParticipantsCtrl.dispose();
    _supervisorNameCtrl.dispose();
    _supervisorPhoneCtrl.dispose();
    _supervisorEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedHotelIds.isEmpty) {
      Helpers.showError('اختر فندقاً واحداً على الأقل');
      return;
    }

    setState(() => _isSaving = true);
    final controller = Get.find<PackagesController>();

    final supervisorName = _supervisorNameCtrl.text.trim();
    final supervisorPhone = _supervisorPhoneCtrl.text.trim();
    final supervisorEmail = _supervisorEmailCtrl.text.trim();

    bool success;
    if (isEdit) {
      // بناء الـ data ديناميكياً للـ update
      final updateData = <String, dynamic>{
        'package_title': _titleCtrl.text.trim(),
        'category': _categoryCtrl.text.trim(),
        'duration_days': int.parse(_durationCtrl.text),
        'price_per_person': double.parse(_priceCtrl.text),
        'max_participants': int.parse(_maxParticipantsCtrl.text),
      };

      if (_descCtrl.text.trim().isNotEmpty) {
        updateData['description'] = _descCtrl.text.trim();
      } else {
        updateData['description'] = null;
      }

      // ✨ بيانات المشرف — نرسل null لمسح القيم
      updateData['supervisor_name'] =
      supervisorName.isEmpty ? null : supervisorName;
      updateData['supervisor_phone'] =
      supervisorPhone.isEmpty ? null : supervisorPhone;
      updateData['supervisor_email'] =
      supervisorEmail.isEmpty ? null : supervisorEmail;

      success = await controller.updatePackage(
        widget.package!.packageId,
        updateData,
      );
    } else {
      success = await controller.createPackage(
        packageTitle: _titleCtrl.text.trim(),
        packageType: _type,
        category: _categoryCtrl.text.trim(),
        description:
        _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        durationDays: int.parse(_durationCtrl.text),
        pricePerPerson: double.parse(_priceCtrl.text),
        maxParticipants: int.parse(_maxParticipantsCtrl.text),
        hotelIds: _selectedHotelIds.toList(),
        supervisorName: supervisorName.isEmpty ? null : supervisorName,
        supervisorPhone: supervisorPhone.isEmpty ? null : supervisorPhone,
        supervisorEmail: supervisorEmail.isEmpty ? null : supervisorEmail,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل الباقة' : 'باقة جديدة'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ────────── النوع ──────────
            _SectionLabel(text: 'نوع الباقة *'),
            Row(
              children: [
                Expanded(
                  child: _TypeOption(
                    label: 'حج',
                    icon: Icons.mosque_rounded,
                    selected: _type == PackageType.HAJJ,
                    color: AppColors.primary,
                    enabled: !isEdit,
                    onTap: () {
                      if (isEdit) return;
                      setState(() => _type = PackageType.HAJJ);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TypeOption(
                    label: 'عمرة',
                    icon: Icons.card_travel_rounded,
                    selected: _type == PackageType.UMRAH,
                    color: AppColors.secondary,
                    enabled: !isEdit,
                    onTap: () {
                      if (isEdit) return;
                      setState(() => _type = PackageType.UMRAH);
                    },
                  ),
                ),
              ],
            ),
            if (isEdit)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'لا يمكن تغيير نوع الباقة بعد إنشائها',
                  style: AppTextStyles.caption,
                ),
              ),
            const SizedBox(height: 20),

            // ────────── معلومات الباقة الأساسية ──────────
            _Card(
              title: 'معلومات الباقة',
              icon: Icons.info_outline_rounded,
              child: Column(
                children: [
                  _Label('عنوان الباقة *'),
                  TextFormField(
                    controller: _titleCtrl,
                    validator: (v) =>
                        Validators.required(v, fieldName: 'عنوان الباقة'),
                    decoration: const InputDecoration(
                      hintText: 'باقة الحج الذهبية 2026',
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Label('الفئة *'),
                  TextFormField(
                    controller: _categoryCtrl,
                    validator: (v) =>
                        Validators.required(v, fieldName: 'الفئة'),
                    decoration: const InputDecoration(
                      hintText: 'اقتصادية، VIP، عائلية...',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Label('الوصف'),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'وصف تفصيلي للباقة...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Label('المدة (يوم) *'),
                            TextFormField(
                              controller: _durationCtrl,
                              keyboardType: TextInputType.number,
                              validator: Validators.positiveNumber,
                              decoration: const InputDecoration(
                                hintText: '15',
                                prefixIcon: Icon(Icons.schedule),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Label('عدد المقاعد *'),
                            TextFormField(
                              controller: _maxParticipantsCtrl,
                              keyboardType: TextInputType.number,
                              validator: Validators.positiveNumber,
                              decoration: const InputDecoration(
                                hintText: '40',
                                prefixIcon: Icon(Icons.group),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Label('سعر الفرد (ل.س) *'),
                  TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    validator: Validators.positiveNumber,
                    decoration: const InputDecoration(
                      hintText: '15000000',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ────────── ✨ بيانات المشرف ──────────
            _Card(
              title: 'بيانات المشرف على الرحلة',
              icon: Icons.person_pin_rounded,
              subtitle:
              'معلومات الشخص المسؤول عن متابعة هذه الباقة (اختياري)',
              child: Column(
                children: [
                  _Label('اسم المشرف'),
                  TextFormField(
                    controller: _supervisorNameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'الشيخ أحمد محمد',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Label('رقم هاتف المشرف'),
                  TextFormField(
                    controller: _supervisorPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[+\d]')),
                    ],
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      return Validators.phone(v);
                    },
                    decoration: const InputDecoration(
                      hintText: '+963991234567',
                      prefixIcon: Icon(Icons.phone_outlined),
                      helperText: 'بصيغة دولية (مثال: +963991234567)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Label('بريد المشرف الإلكتروني'),
                  TextFormField(
                    controller: _supervisorEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    validator: Validators.optionalEmail,
                    decoration: const InputDecoration(
                      hintText: 'supervisor@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ────────── الفنادق ──────────
            _Card(
              title: 'الفنادق المرتبطة *',
              icon: Icons.hotel_outlined,
              child: _HotelsSelector(
                hotels: _hotels,
                selectedIds: _selectedHotelIds,
                loading: _loadingHotels,
                onToggle: (id) {
                  setState(() {
                    if (_selectedHotelIds.contains(id)) {
                      _selectedHotelIds.remove(id);
                    } else {
                      _selectedHotelIds.add(id);
                    }
                  });
                },
              ),
            ),
            const SizedBox(height: 24),

            // ────────── حفظ ──────────
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : Text(isEdit ? 'حفظ التغييرات' : 'إنشاء الباقة'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.labelLarge),
    );
  }
}

class _Label extends StatelessWidget {
  final String _text;
  const _Label(this._text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(_text, style: AppTextStyles.labelMedium),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget child;

  const _Card({
    required this.title,
    required this.icon,
    this.subtitle,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(title, style: AppTextStyles.h3),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 28),
                    child: Text(subtitle!, style: AppTextStyles.caption),
                  ),
                ],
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

// ─────────────────────────────────────────────────────
// ✨ Type option (HAJJ / UMRAH selector) — مع enabled flag
// ─────────────────────────────────────────────────────
class _TypeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  const _TypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Material(
        color: selected ? color : color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : color.withOpacity(0.3),
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: selected ? Colors.white : color,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: AppTextStyles.h3.copyWith(
                    color: selected ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Hotels selector
// ─────────────────────────────────────────────────────
class _HotelsSelector extends StatelessWidget {
  final List<HotelModel> hotels;
  final Set<int> selectedIds;
  final bool loading;
  final ValueChanged<int> onToggle;

  const _HotelsSelector({
    required this.hotels,
    required this.selectedIds,
    required this.loading,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (hotels.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'لا توجد فنادق متاحة. أضف فنادق أولاً.',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: hotels.map((h) {
        final selected = selectedIds.contains(h.hotelId);
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onToggle(h.hotelId),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.divider,
                    width: h == hotels.last ? 0 : 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: selected,
                    onChanged: (_) => onToggle(h.hotelId),
                    activeColor: AppColors.primary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.hotelName, style: AppTextStyles.labelLarge),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            ...List.generate(
                              h.stars,
                                  (_) => const Icon(Icons.star,
                                  size: 12, color: AppColors.secondary),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                h.location,
                                style: AppTextStyles.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}