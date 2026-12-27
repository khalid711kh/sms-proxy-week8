# 📱 الظل . IT — نظام بوابة الرسائل القصيرة ونظام التفعيل (SMS Proxy & Licensing System)
> **تطبيق تكليف الأسبوع الثامن — مسار تطوير تطبيقات الهواتف الذكية بـ Flutter**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-RealtimeDB%20%26%20Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Android](https://img.shields.io/badge/Android-Foreground%20Service-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com)
[![Kotlin](https://img.shields.io/badge/Kotlin-Native%20SMS-7F52FF?style=for-the-badge&logo=kotlin&logoColor=white)](https://kotlinlang.org)

---

## 🌟 نظرة عامة على المشروع (Project Overview)

مشروع **الظل . IT — بوابة الرسائل (SMS Proxy)** هو نظام متكامل وموزع يتيح للأجهزة والعملاء إرسال رسائل SMS قصيرة عبر هاتف أندرويد حقيقي يعمل كـ **بوابة إرسال (SMS Gateway)**، مع التحكم الكامل والربط الآمن عبر **Firebase Realtime Database** ونظام تفعيل وتلخيص مرخص.

يتكون النظام من تطبيقين رئيسيين:
1. **تطبيق البوابة (`sms_proxy_app`)**: يتم تنصيبه على جهاز مزود بشريحة SIM ذات رصيد إرسال. يعمل كخادم خلفية (Foreground Service) لاستقبال طلبات الرسائل وإرسالها فوراً.
2. **تطبيق العميل (`sms-client`)**: يتم تنصيبه لدى العميل/المستخدم لربط حسابه ببوابة مفعّلة باستخدام رقم الهاتف وإرسال الرسائل ومتابعة حالتها لحظياً.

---

## 🏗️ البنية المعمارية للنظام (System Architecture)

```mermaid
graph TD
    A[تطبيق العميل sms-client] -->|1. بحث وربط برقم الهاتف| B[(Firebase Realtime Database)]
    A -->|2. إضافة رسالة بـ status: queued| B
    C[تطبيق البوابة sms_proxy_app] -->|3. الاستماع للرسائل queued| B
    C -->|4. تحديث الحالة إلى processing| B
    C -->|5. استدعاء Native MethodChannel| D[أندرويد Native SmsManager]
    D -->|6. إرسال الـ SMS عبر شبكة GSM| E[هاتف المستلم النهائي]
    C -->|7. تحديث الحالة إلى sent / failed| B
    A -->|8. متابعة الحالة لحظياً| B
```

---

## ✨ المميزات الرئيسية (Key Features)

- 🔒 **نظام تفعيل وترخيص آمن (Device Licensing)**: لا يمكن للبوابة إرسال أي رسالة إلا بعد طلب التفعيل عبر واتساب وموافقة المشرف (Admin).
- 🤫 **لوحة مشرف مخفية (Secret Admin Panel)**: تظهر للمشرف فقط بالنقر 5 مرات متتالية على عنوان التطبيق الرئيسي بعد التأكد من صلاحياته عبر Firebase.
- ⚡ **معالجة المعاملات الآمنة (Atomic Transactions)**: استخدام `runTransaction` في Firebase لمنع التكرار وضمان استلام رسالة واحدة فقط بواسطة بوابة واحدة.
- 🔄 **خدمة الاستمرار بالعمل في الخلفية (Foreground KeepAliveService)**: لضمان استمرار البوابة في استقبال وإرسال الرسائل حتى لو تم إغلاق الشاشة أو وضع التطبيق في الخلفية.
- 📊 **تتبع لحظي لحالة الرسالة**: إمكانية تتبع مسار الرسالة عبر الحالات المقترنة (`queued` ➔ `processing` ➔ `sent` / `failed`).

---

## 📁 هيكلية المشروع (Project Structure)

```text
sms-proxy-week8/
├── firebase/
│   ├── firebase_rtdb_rules.json   # قواعد أمان Firebase Realtime Database
│   └── firebase_rtdb_seed.json    # ملف تهيئة بيانات المشرفين الإبتدائية
├── sms_proxy_app/                  # تطبيق البوابة (Gateway App)
│   ├── android/                    # إعدادات Android و Native MethodChannel
│   │   └── app/src/main/kotlin/com/alzhil/sms_proxy_app/
│   │       └── MainActivity.kt    # كود Kotlin لإرسال الـ SMS و KeepAliveService
│   ├── lib/
│   │   ├── common.dart            # الوظائف والخدمات المشتركة ودوال Firebase
│   │   ├── firebase_options.dart  # إعدادات منصة Firebase
│   │   └── main.dart              # الواجهة الرئيسية للبوابة ولوحة التحكم
│   └── pubspec.yaml               # ملف الحزم والاعتماديات
├── sms-client/                     # تطبيق العميل (Client App)
│   ├── lib/
│   │   ├── common.dart            # المكونات المشتركة وتسجيل الدخول
│   │   ├── firebase_options.dart  # إعدادات منصة Firebase
│   │   └── main.dart              # واجهة الربط وإرسال الرسائل ومتابعتها
│   └── pubspec.yaml               # ملف الحزم والاعتماديات
└── README.md                       # التوثيق الرئيسي للمشروع
```

---

## 🔐 قواعد البيانات والأمان (Firebase Schema & Rules)

### قاعدة البيانات (JSON Schema)
```json
{
  "admins": {
    "ADMIN_UID": true
  },
  "devices": {
    "DEVICE_UID": {
      "approved": true,
      "phone": "967780649029"
    }
  },
  "device_requests": {
    "DEVICE_UID": {
      "phone": "967780649029",
      "createdAt": 1700000000000
    }
  },
  "phones": {
    "967780649029": "DEVICE_UID"
  },
  "queue": {
    "DEVICE_UID": {
      "MESSAGE_ID": {
        "from": "CLIENT_UID",
        "to": "967770000000",
        "body": "نص الرسالة",
        "status": "queued",
        "createdAt": 1700000000000
      }
    }
  }
}
```

---

## 🛠️ متطلبات التشغيل والتثبيت (Setup & Installation)

### 1) الأدوات المطلوبة
- Flutter SDK (أحدث إصدار)
- Android Studio مع إعدادات Android SDK (compileSdk 37)
- Node.js و Git
- Firebase CLI & FlutterFire CLI

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

### 2) إعداد Firebase (Console Setup)
1. قم بإنشاء مشروع جديد في [Firebase Console](https://console.firebase.google.com).
2. تفغيل **Authentication** ➔ تمكين **Email/Password**.
3. قم بإضافة حساب للمشرف (Admin) وانسخ الـ **User UID**.
4. إنشاء **Realtime Database** بوضع الحماية (Locked Mode).
5. استبدل `PUT_ADMIN_UID_HERE` بالـ UID الخاص بك في `firebase/firebase_rtdb_seed.json` ثم قم بعمل **Import JSON**.
6. في تبويب **Rules**: الصق محتوى `firebase/firebase_rtdb_rules.json` ثم اضغط **Publish**.

### 3) تشغيل التطبيقات (Running the Apps)

#### تطبيق البوابة (`sms_proxy_app`):
```bash
cd sms_proxy_app
flutter pub get
flutter run
```

#### تطبيق العميل (`sms-client`):
```bash
cd sms-client
flutter pub get
flutter run
```

---

## 🧪 دليل دورة الاختبار والتأكد (Testing Workflow)

1. **في هاتف البوابة (`sms_proxy_app`)**:
   - قم بإنشاء حساب جديد عبر البريد وكلمة المرور.
   - أدخل رقم الهاتف بالصيغة الدولية (مثل: `967780649029`).
   - اضغط على **"طلب التفعيل عبر واتساب"**، وسيتم تسجيل الطلب في Firebase.
2. **تفعيل البوابة من شاشة المشرف**:
   - قم بتسجيل الدخول بحساب المشرف (الذي وضعت الـ UID الخاص به في قواعد البيانات).
   - انقر على عنوان الشاشة الرئيسية **"الظل . IT - البوابة"** 5 مرات متتالية لفتح شاشة المشرف.
   - اضغط على زر **"موافقة"** بجانب طلب جهاز البوابة.
3. **تشغيل البوابة واستقبال الرسائل**:
   - اخرج وعد للدخول بحساب جهاز البوابة المفعّل.
   - يطلب التطبيق إذن إرسال الـ SMS (`SEND_SMS`) قم بالموافقة عليه.
   - اترك تطبيق البوابة مفتوحاً أو في الخلفية (حيث سيعمل الـ `KeepAliveService`).
4. **في تطبيق العميل (`sms-client`)**:
   - أنشئ حساباً جديداً للعميل.
   - أدخل رقم هاتف البوابة المفعّلة واضغط **"ربط"**.
   - بعد التوصيل بنجاح، أدخل رقم المستلم ونص الرسالة واضغط **"إرسال"**.
5. **متابعة النتيجة**:
   - لاحظ تغير حالة الرسالة تلقائياً: `queued` ➔ `processing` ➔ `sent`.

---

## 👨‍💻 المطور والتواصل (Author)

تم تطوير وتطبيق هذا المشروع بواسطة:  
**خالد (Khalid)**  
المستودع الرسمي على GitHub: [https://github.com/khalid711kh/sms-proxy-week8.git](https://github.com/khalid711kh/sms-proxy-week8.git)

---
*الظل . IT — جميع الحقوق محفوظة 2026*
