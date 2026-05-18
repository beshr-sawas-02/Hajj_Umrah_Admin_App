# 🕋 Hajj & Umrah Admin App

تطبيق Flutter لإدارة الحج والعمرة (Admin Dashboard).

## 📋 المتطلبات

- Flutter SDK >= 3.10.0
- Dart >= 3.0.0
- باك (NestJS) شغال على `http://localhost:3000`

## 🚀 طريقة التشغيل

### 1. ثبّت الـ dependencies
```bash
flutter pub get
```

### 2. أضف الخطوط
حمّل خط Cairo من Google Fonts وضعه في:
- `assets/fonts/Cairo-Regular.ttf`
- `assets/fonts/Cairo-Medium.ttf`
- `assets/fonts/Cairo-SemiBold.ttf`
- `assets/fonts/Cairo-Bold.ttf`

> رابط: https://fonts.google.com/specimen/Cairo

### 3. عدّل عنوان الـ API

في الملف `lib/utils/constants.dart`، عدّل:
```dart
class ApiConstants {
  // للـ Android Emulator استخدم 10.0.2.2 بدل localhost
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  // للجهاز الحقيقي استخدم IP الكمبيوتر:
  // static const String baseUrl = 'http://192.168.1.100:3000/api';
}
```

### 4. شغّل التطبيق
```bash
flutter run
```

## 🏗️ الهيكلية

```
lib/
├── main.dart                       # نقطة الدخول
├── bindings/                       # GetX bindings
├── controllers/                    # GetX controllers
├── data/
│   ├── models/                     # Data models
│   ├── providers/                  # API provider (Dio)
│   └── repositories/               # Data repositories
├── middlewares/                    # Route guards (auth)
├── routes/                         # App routes & pages
├── utils/                          # Constants, theme, helpers
├── views/                          # UI screens
└── widgets/                        # Reusable widgets
```

## 🔐 الدخول الأول

استخدم بيانات الـ Super Admin اللي عندك في DB:
- Email: `super@hajj.com`
- Password: (الكلمة عندك)

## 📱 الميزات

- ✅ Dashboard مع KPI cards و charts (polling كل 30 ثانية)
- ✅ إدارة الحجوزات
- ✅ مراجعة الجوازات (side-by-side مع AI confidence)
- ✅ مراجعة الوثائق العائلية
- ✅ نتائج السفارة
- ✅ إدارة الباقات والفنادق + خريطة (flutter_map)
- ✅ إدارة المستخدمين والأدمنز
- ✅ RTL عربي + Light theme

## 🛠️ Stack

- **State Management:** GetX
- **HTTP Client:** Dio
- **Storage:** GetStorage
- **Charts:** fl_chart
- **Maps:** flutter_map (OpenStreetMap)
- **Fonts:** Cairo