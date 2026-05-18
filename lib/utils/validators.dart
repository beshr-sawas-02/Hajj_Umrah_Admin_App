class Validators {
  Validators._();

  /// التحقق من حقل مطلوب
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'هذا الحقل'} مطلوب';
    }
    return null;
  }

  /// التحقق من البريد الإلكتروني (مطلوب)
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'البريد الإلكتروني مطلوب';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return 'البريد الإلكتروني غير صحيح';
    return null;
  }

  /// ✨ التحقق من البريد الإلكتروني (اختياري — لا يرفض الفراغ)
  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'البريد الإلكتروني غير صحيح';
    return null;
  }

  /// التحقق من كلمة السر
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة السر مطلوبة';
    if (value.length < 6) return 'كلمة السر يجب أن تكون 6 أحرف على الأقل';
    return null;
  }

  /// ✨ التحقق من رقم الهاتف بصيغة دولية (مثلاً +963991234567)
  /// متطابق مع validation الباك (يبدأ بـ + متبوع بـ 8-15 رقم)
  static String? phone(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'رقم الهاتف مطلوب' : null;
    }
    final regex = RegExp(r'^\+\d{8,15}$');
    if (!regex.hasMatch(value.trim())) {
      return 'صيغة غير صحيحة. مثال: +963991234567';
    }
    return null;
  }

  /// التحقق من رقم هاتف بصيغة محلية (مرنة) — للحالات اللي ما تحتاج صيغة دولية
  static String? phoneLocal(String? value) {
    if (value == null || value.isEmpty) return null; // optional
    final regex = RegExp(r'^[0-9+\s-]{8,15}$');
    if (!regex.hasMatch(value)) return 'رقم الهاتف غير صحيح';
    return null;
  }

  /// التحقق من حد أدنى لطول النص
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'هذا الحقل'} مطلوب';
    }
    if (value.length < min) {
      return '${fieldName ?? 'هذا الحقل'} يجب أن يكون $min أحرف على الأقل';
    }
    return null;
  }

  /// التحقق من إدخال رقم
  static String? number(String? value) {
    if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
    if (double.tryParse(value) == null) return 'يجب إدخال رقم';
    return null;
  }

  /// التحقق من رقم موجب
  static String? positiveNumber(String? value) {
    final result = number(value);
    if (result != null) return result;
    final num = double.parse(value!);
    if (num <= 0) return 'يجب أن يكون رقم موجب';
    return null;
  }

  /// التحقق من تقييم بين 1 و 5
  static String? rating(String? value) {
    final result = number(value);
    if (result != null) return result;
    final num = int.parse(value!);
    if (num < 1 || num > 5) return 'يجب أن يكون بين 1 و 5';
    return null;
  }
}