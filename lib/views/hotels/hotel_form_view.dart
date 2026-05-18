import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controllers/hotels_controller.dart';
import '../../data/models/hotel_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';
import 'widgets/location_picker_view.dart';

class HotelFormView extends StatefulWidget {
  final HotelModel? hotel;
  const HotelFormView({super.key, this.hotel});

  @override
  State<HotelFormView> createState() => _HotelFormViewState();
}

class _HotelFormViewState extends State<HotelFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _roomTypesCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  int _stars = 4;
  double? _latitude;
  double? _longitude;
  bool _isSaving = false;

  final HotelsController _controller = Get.find<HotelsController>();

  bool get isEdit => widget.hotel != null;
  int? get hotelId => widget.hotel?.hotelId;

  @override
  void initState() {
    super.initState();
    final h = widget.hotel;
    if (h != null) {
      _nameCtrl.text = h.hotelName;
      _locationCtrl.text = h.location;
      _roomTypesCtrl.text = h.roomTypes ?? '';
      _descriptionCtrl.text = h.description ?? '';
      _stars = h.stars;
      _latitude = h.latitude;
      _longitude = h.longitude;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _roomTypesCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    bool success;
    if (isEdit) {
      success = await _controller.updateHotel(widget.hotel!.hotelId, {
        'hotel_name': _nameCtrl.text.trim(),
        'stars': _stars,
        'location': _locationCtrl.text.trim(),
        if (_roomTypesCtrl.text.trim().isNotEmpty)
          'room_types': _roomTypesCtrl.text.trim(),
        if (_descriptionCtrl.text.trim().isNotEmpty)
          'description': _descriptionCtrl.text.trim(),
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
      });
    } else {
      success = await _controller.createHotel(
        hotelName: _nameCtrl.text.trim(),
        stars: _stars,
        location: _locationCtrl.text.trim(),
        roomTypes: _roomTypesCtrl.text.trim().isEmpty
            ? null
            : _roomTypesCtrl.text.trim(),
        description: _descriptionCtrl.text.trim().isEmpty
            ? null
            : _descriptionCtrl.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _pickLocation() async {
    final result = await Get.to<Map<String, double>>(
          () => LocationPickerView(
        initialLat: _latitude,
        initialLng: _longitude,
      ),
    );
    if (result != null) {
      setState(() {
        _latitude = result['lat'];
        _longitude = result['lng'];
      });
    }
  }

  Future<void> _uploadImage() async {
    if (!isEdit) {
      Helpers.showWarning('احفظ الفندق أولاً ثم أضف الصور');
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    await _controller.uploadImage(widget.hotel!.hotelId, picked.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل الفندق' : 'فندق جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Label(text: 'اسم الفندق *'),
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => Validators.required(v, fieldName: 'اسم الفندق'),
              decoration: const InputDecoration(
                hintText: 'مثال: فندق هيلتون مكة',
                prefixIcon: Icon(Icons.hotel_outlined),
              ),
            ),
            const SizedBox(height: 16),

            _Label(text: 'التصنيف'),
            _StarsSelector(
              value: _stars,
              onChanged: (v) => setState(() => _stars = v),
            ),
            const SizedBox(height: 16),

            _Label(text: 'الموقع *'),
            TextFormField(
              controller: _locationCtrl,
              validator: (v) => Validators.required(v, fieldName: 'الموقع'),
              decoration: const InputDecoration(
                hintText: 'مكة المكرمة',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),

            _MapPickerButton(
              latitude: _latitude,
              longitude: _longitude,
              onTap: _pickLocation,
              onClear: () => setState(() {
                _latitude = null;
                _longitude = null;
              }),
            ),
            const SizedBox(height: 16),

            _Label(text: 'أنواع الغرف'),
            TextFormField(
              controller: _roomTypesCtrl,
              decoration: const InputDecoration(
                hintText: 'مفردة، مزدوجة، عائلية...',
                prefixIcon: Icon(Icons.king_bed_outlined),
              ),
            ),
            const SizedBox(height: 16),

            _Label(text: 'الوصف'),
            TextFormField(
              controller: _descriptionCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'وصف تفصيلي للفندق...',
              ),
            ),
            const SizedBox(height: 24),

            // Images section (edit mode only) - reactive
            if (isEdit) ...[
              _Label(text: 'الصور'),
              _ImagesSection(
                hotelId: hotelId!,
                onAddImage: _uploadImage,
              ),
              const SizedBox(height: 24),
            ],

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
                    : Text(isEdit ? 'حفظ التغييرات' : 'إضافة الفندق'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ───
class _Label extends StatelessWidget {
  final String text;
  const _Label({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.labelLarge),
    );
  }
}

class _StarsSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _StarsSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(5, (i) {
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i + 1),
              behavior: HitTestBehavior.opaque,
              child: Icon(
                Icons.star_rounded,
                size: 32,
                color: i < value ? AppColors.secondary : AppColors.divider,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MapPickerButton extends StatelessWidget {
  final double? latitude;
  final double? longitude;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _MapPickerButton({
    required this.latitude,
    required this.longitude,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasLocation = latitude != null && longitude != null;
    return Material(
      color: hasLocation
          ? AppColors.success.withOpacity(0.08)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasLocation
                  ? AppColors.success.withOpacity(0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasLocation ? Icons.check_circle : Icons.map_outlined,
                color: hasLocation ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasLocation
                          ? 'الموقع محدد على الخريطة'
                          : 'تحديد الموقع على الخريطة',
                      style: AppTextStyles.labelLarge,
                    ),
                    if (hasLocation) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ],
                ),
              ),
              if (hasLocation)
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.textTertiary,
                  padding: EdgeInsets.zero,
                  constraints:
                  const BoxConstraints(minWidth: 32, minHeight: 32),
                )
              else
                const Icon(Icons.chevron_left, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagesSection extends StatelessWidget {
  final int hotelId;
  final VoidCallback onAddImage;

  const _ImagesSection({
    required this.hotelId,
    required this.onAddImage,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HotelsController>();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // هاد الجزء reactive - بيراقب الـ hotels list من الـ controller
          Obx(() {
            final hotel = controller.getHotelById(hotelId);
            final images = hotel?.images ?? [];

            if (images.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'لا توجد صور بعد',
                  style: AppTextStyles.bodySmall,
                ),
              );
            }

            return SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final img = images[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      img.imageUrl,
                      width: 100,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 100,
                        height: 90,
                        color: AppColors.background,
                        child: const Icon(
                          Icons.broken_image,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onAddImage,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('إضافة صورة'),
          ),
        ],
      ),
    );
  }
}