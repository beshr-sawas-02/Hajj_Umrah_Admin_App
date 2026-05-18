import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admins_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/validators.dart';

class AdminFormView extends StatefulWidget {
  const AdminFormView({super.key});

  @override
  State<AdminFormView> createState() => _AdminFormViewState();
}

class _AdminFormViewState extends State<AdminFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  AdminRole _role = AdminRole.ADMIN;
  bool _obscure = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final controller = Get.find<AdminsController>();
    final success = await controller.createAdmin(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      role: _role,
    );
    if (mounted) setState(() => _isSaving = false);
    if (success && mounted) Get.back(result: true);
  }

  String? _validateConfirm(String? v) {
    if (v == null || v.isEmpty) return 'تأكيد كلمة السر مطلوب';
    if (v != _passwordCtrl.text) return 'كلمتا السر غير متطابقتين';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة أدمن جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حساب أدمن جديد',
                          style: AppTextStyles.h3
                              .copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'سيتم منحه صلاحيات إدارة النظام',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _Label('الاسم الكامل *'),
            TextFormField(
              controller: _nameCtrl,
              validator: (v) =>
                  Validators.required(v, fieldName: 'الاسم الكامل'),
              decoration: const InputDecoration(
                hintText: 'أحمد محمد',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),

            _Label('البريد الإلكتروني *'),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              validator: Validators.email,
              decoration: const InputDecoration(
                hintText: 'admin@example.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),

            _Label('كلمة السر *'),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              validator: Validators.password,
              decoration: InputDecoration(
                hintText: '6 أحرف على الأقل',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 16),

            _Label('تأكيد كلمة السر *'),
            TextFormField(
              controller: _confirmPasswordCtrl,
              obscureText: _obscure,
              validator: _validateConfirm,
              decoration: const InputDecoration(
                hintText: 'أعد كتابة كلمة السر',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 20),

            _Label('الصلاحية *'),
            _RoleSelector(
              value: _role,
              onChanged: (r) => setState(() => _role = r),
            ),
            const SizedBox(height: 32),

            // Save button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : const Icon(Icons.person_add_alt_1),
                label: const Text('إنشاء الحساب'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String _text;
  const _Label(this._text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(_text, style: AppTextStyles.labelLarge),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  final AdminRole value;
  final ValueChanged<AdminRole> onChanged;

  const _RoleSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _RoleOption(
          role: AdminRole.ADMIN,
          icon: Icons.admin_panel_settings_rounded,
          color: AppColors.primary,
          title: 'مدير عادي',
          subtitle: 'صلاحيات إدارة كاملة عدا إدارة الأدمنز',
          selected: value == AdminRole.ADMIN,
          onTap: () => onChanged(AdminRole.ADMIN),
        ),
        const SizedBox(height: 8),
        _RoleOption(
          role: AdminRole.SUPER_ADMIN,
          icon: Icons.shield_rounded,
          color: AppColors.warning,
          title: 'مدير عام (Super Admin)',
          subtitle: 'صلاحيات كاملة بما فيها إدارة الأدمنز الآخرين',
          selected: value == AdminRole.SUPER_ADMIN,
          onTap: () => onChanged(AdminRole.SUPER_ADMIN),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  final AdminRole role;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.role,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withOpacity(0.08) : AppColors.surface,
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.h3.copyWith(
                        color: selected ? color : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}