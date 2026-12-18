# Cue — حجز تذاكر السينما

[![Flutter CI](https://github.com/kazem-mohamed/flutter/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/kazem-mohamed/flutter/actions/workflows/flutter-ci.yml)

تطبيق Flutter عربي لتصفح الأفلام وحجز تذاكر سينما تجريبية. بيانات الأفلام والصور تأتي من TMDB؛ الحسابات والمواعيد والحجوزات والإشعارات محلية على الجهاز. الدفع محاكاة ولا يُخصم أي مبلغ.

## مرجع التصميم

المرجع البصري الأساسي هو [`desgine/design-system.html`](desgine/design-system.html). ألوان Cue وخطوطها وأحجام الأزرار والحقول والبطاقات والتذاكر وخريطة الكراسي وسعر الحجز وكود الخصم مطبّقة منه. ملف [`desgine/DESIGN.md`](desgine/DESIGN.md) شرح مساعد له.

## التشغيل

1. ثبّت [Flutter SDK](https://docs.flutter.dev/install) وAndroid Studio أو Xcode حسب المنصة.
2. انسخ `.env.example` إلى `.env` وضع `TMDB_READ_TOKEN` (API Read Access Token من TMDB). الملف `.env` متجاهَل في Git.
3. نفّذ:

```sh
flutter pub get
flutter run
```

للتشغيل على منصة معينة استخدم `flutter run -d chrome` للويب أو `flutter run -d android` لأندرويد. ملف `.env` للاستخدام المحلي؛ بناء الويب يضم التوكن ضمن ملفات العميل، لذلك يلزم خادم وسيط قبل نشره للعامة.

## المكتبات

- `provider`: حالة التطبيق عبر `ChangeNotifier`.
- `dio`: طلبات TMDB مع Bearer token في `Authorization`.
- `shared_preferences`: حفظ الحسابات والتذاكر والمفضلة والإشعارات والثيم.
- `cached_network_image`: تحميل صور البوسترات وتخزينها مؤقتًا.
- `intl`: عرض التواريخ بالعربية.
- `flutter_dotenv`: قراءة توكن TMDB من `.env`.
- `flutter_svg`: لوجو Cue.
- `google_fonts`: خطوط IBM Plex Sans Arabic وAmiri.
- `qr_flutter`: كود QR للتذكرة الرقمية.

## طريقة العمل

`lib/models` يحتوي النماذج. `lib/services` لخدمة TMDB والتخزين. `lib/repositories` يفصل واجهة بيانات الحسابات والحجوزات والإشعارات عن تنفيذها المحلي. `lib/providers` يدير الحالة والعمليات، و`lib/screens` و`lib/widgets` يعرضانها. يمكن استبدال مستودعات المحاكاة بباك اند حقيقي دون تغيير الشاشات.

الحجز: اختر فيلمًا ثم يومًا وسينما وميعادًا، واختر من 1 إلى 6 كراسٍ، وأكمل الدفع التجريبي. سعر الكرسي العادي 80 ج.م وVIP في الصفين G وH بسعر 140 ج.م، مع رسوم حجز 10 ج.م. كود `CUE10` يخصم 10% من المجموع. تُراجع الكراسي قبل إنشاء التذكرة. يمكن إلغاء التذكرة قبل العرض بساعتين أو أكثر؛ عندها تصبح كراسيها متاحة مجددًا.

الحسابات والحجوزات والمفضلة والإشعارات تخص كل مستخدم على الجهاز. **كلمات المرور في مستودع المحاكاة محفوظة كنص غير مشفر** لتبسيط المشروع الأكاديمي؛ التطبيق غير مناسب لبيانات حقيقية. في أي باك اند فعلي يجب تخزين password hash على الخادم. بيانات البطاقة لا تُحفظ بعد الدفع التجريبي.

## التحقق

```sh
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```

يعمل فحص GitHub Actions على كل تحديث لفرع `main` وكل طلب دمج إليه، باستخدام `.env.example` بدل توكن حقيقي.

هذا المنتج يستخدم TMDB API لكنه غير معتمد أو موصى به من TMDB.
