# الظل . IT — بوابة الرسائل (واجب الأسبوع 8)

## 1) الأدوات
Flutter (أحدث إصدار)، Android Studio (محدّث)، Node.js، Git. ثم:

    npm install -g firebase-tools
    firebase login
    dart pub global activate flutterfire_cli

## 2) Firebase (console.firebase.google.com)
1. Create project.
2. Authentication > Sign-in method > Email/Password. ثم Users > Add user (المشرف) وانسخ User UID.
3. Realtime Database > Create > Locked mode.
4. ضع الـUID مكان PUT_ADMIN_UID_HERE في firebase/firebase_rtdb_seed.json ثم Import JSON.
5. تبويب Rules: الصق firebase_rtdb_rules.json ثم Publish.

## 3) تجهيز التطبيقين
داخل sms_proxy_app:

    flutter create --org com.alzhil --project-name sms_proxy_app --platforms android .
    flutter pub add firebase_core firebase_auth firebase_database url_launcher
    flutterfire configure

داخل sms-client:

    flutter create --org com.alzhil --project-name sms_client --platforms android .
    flutter pub add firebase_core firebase_auth firebase_database
    flutterfire configure

- احذف مجلد test في التطبيقين.
- في sms_proxy_app/android/app/build.gradle.kts اجعل: compileSdk = 37
- في sms-client تأكد من وجود صلاحية INTERNET في android/app/src/main/AndroidManifest.xml.
- ضع رقم واتساب المشرف في sms_proxy_app/lib/main.dart (adminWhatsApp).
- شغّل: flutter run

## 4) الاختبار
1. في هاتف البوابة: حساب جديد، أدخل رقمه بالصيغة الدولية (967...)، اطلب التفعيل، ثم اخرج.
2. ادخل بحساب المشرف، اضغط العنوان 5 مرات، ثم "موافقة". اخرج.
3. ادخل بحساب البوابة مجدداً واسمح بإذن SMS. اترك التطبيق مفتوحاً أو في الخلفية.
4. في العميل (هاتف أو محاكي آخر): حساب جديد، نفس رقم البوابة، ربط، إرسال.
5. راقب queued -> processing -> sent، وصوّرها للتقرير.

## 5) الرفع على GitHub
أنشئ في github.com مستودعاً جديداً Private بدون README، ثم من المجلد الرئيسي:

    git init
    git add .
    git commit -m "Week 8: SMS proxy and licensing system"
    git branch -M main
    git remote add origin https://github.com/USERNAME/REPO.git
    git push -u origin main

ثم Settings > Collaborators وأضف الدكتور.
