[English](README.md) | العربية

# Clean Life — منصة المروجين الميدانيين

> **منصة متكاملة لإدارة المروجين الميدانيين تعمل بدون إنترنت أولاً (Offline-First)، وتضم تطبيق أندرويد بـ Flutter (`app/`)، ولوحة تحكم إدارية بـ React/Vite (`admin/`)، وقاعدة بيانات مؤمّنة على Supabase (`supabase/`).**  
> **تطوير: اسكندر العبرات | Developed by Eskander AlObrat**

[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Web%20Admin%20%7C%20Supabase-blue.svg)](#)
[![Mobile](https://img.shields.io/badge/Flutter-3.35%2B%20%7C%20Dart%203.9%2B-02569B.svg)](#)
[![Admin](https://img.shields.io/badge/React%2019-Vite%206%20%7C%20Tailwind-61DAFB.svg)](#)
[![Version](https://img.shields.io/badge/Version-1.0.0-purple.svg)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red.svg)](./LICENSE)

---

## 📥 تحميل أحدث الإصدارات

يتم بناء التطبيق ولوحة الإدارة واختبارهما تلقائياً عبر **GitHub Actions** ونشرهما في صفحة **Releases** عند رفع أي إصدار (Tag مثل `v1.0.0`):

| الحزمة | رابط التحميل المباشر |
|---|---|
| **تطبيق المروج (Android APK)** | [![تحميل لأندرويد](https://img.shields.io/badge/Download-Android%20(.apk)-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases/latest/download/clean-life-promoter-android.apk) |
| **لوحة الإدارة (ملفات ويب ثابتة)** | [![تحميل لوحة الإدارة](https://img.shields.io/badge/Download-Admin%20Portal%20(.zip)-0078D6?style=for-the-badge&logo=react)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases/latest/download/clean-life-admin-dist.zip) |
| **جميع الإصدارات** | [عرض كافة الإصدارات (Releases)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases) |

---

## 🔒 تنبيه حقوق الملكية الفكرية

**جميع الحقوق محفوظة © 2026 اسكندر العبرات.**  
تم نشر هذا المستودع بشكل عام **لغرض العرض المهني وإثبات الخبرة البرمجية (Portfolio Showcase) فقط**.  
لا يُعد هذا المشروع مفتوح المصدر؛ **يُمنع منعاً باتاً** نسخ الكود أو تعديله أو إعادة توزيعه أو استخدامه تجارياً أو شخصياً أو نسبته لغير صاحبه دون إذن خطي مسبق. راجع ملف [`LICENSE`](./LICENSE).

---

## 🧩 مكوّنات المنصة

| المكوّن | المسار | الوصف |
|---|---|---|
| تطبيق المروج (Android) | `app/` | Flutter، يعمل بدون إنترنت (`drift` + `outbox` + `flutter_riverpod`)، كل الكتابات تمر عبر `sync_push` |
| لوحة الإدارة | `admin/` | Vite + React 19 + Tailwind CSS، دخول للموظفين فقط وصلاحيات حسب الدور |
| قاعدة البيانات | `supabase/FULL_DATABASE_SETUP.sql` | المخطط الكامل + RLS + RPC + المشغّلات + الرواتب + المهام المجدولة |
| إدارة الحسابات | `supabase/functions/admin-users` | Edge Function لإنشاء الحسابات وتعيين كلمات المرور (مفتاح `service_role` يبقى على الخادم فقط) |
| اختبارات SQL | `supabase/tests/test_setup.py` | اختبارات تكامل على Postgres مضمّن للتحقق من الترحيل وRLS والرواتب والقواعد |

---

## خطوات التشغيل (بالترتيب)

### 1) قاعدة البيانات
1. افتح Supabase ← SQL Editor، وشغّل الملف `supabase/FULL_DATABASE_SETUP.sql` كاملاً.
   الملف آمن للتشغيل أكثر من مرة، ويحوّل بيانات النسخة الأولى (`v1`) تلقائياً.
2. (اختياري) فعّل الإضافة `pg_cron` من Database ← Extensions ثم أعد تشغيل الملف، لتفعيل إغلاق الحضور المنسي وتذكير تقارير المبيعات.

### 2) أول مدير
1. Authentication ← Users ← **Add user**: أدخل البريد وكلمة المرور، وفعّل **Auto Confirm User**.
2. شغّل في SQL Editor (بعد استبدال البريد):
   ```sql
   insert into profiles (full_name, role, email, auth_user_id)
   select 'مدير النظام', 'admin', u.email, u.id from auth.users u
   where u.email = 'admin@example.com'
   on conflict (auth_user_id) do nothing;
   ```

### 3) دالة إدارة الحسابات
```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy admin-users
```

### 4) لوحة الإدارة
أنشئ `admin/.env` انطلاقاً من `admin/.env.example` وأضف `VITE_SUPABASE_URL` و`VITE_SUPABASE_ANON_KEY`:
```bash
cd admin
npm install
npm run build        # الناتج في admin/dist — يُرفع على أي استضافة ملفات ثابتة
npm run dev          # للتجربة محلياً
```

### 5) الحسابات
- من صفحة **"المروجون والموظفون"** أنشئ المروجين (رقم الهاتف + كلمة مرور مؤقتة). يُطلب من المروج تغييرها عند أول دخول.
- **مروجو النسخة الأولى** ليس لهم حساب دخول بعد (عليهم علامة "بلا كلمة مرور"): اضغط **"إنشاء دخول"** لكل واحد منهم.
- لكل مروج: أسند السوبرماركتات (زر **"السوبرات"**)، وحدّد هيكل الراتب (زر **"الراتب"**)، والفترات، والمشرف. المشرف يرى فقط المروجين الذين اختير هو مشرفاً لهم.

### 6) تطبيق المروج
```bash
cd app
flutter pub get
flutter test
flutter build apk --release --split-per-abi --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
# أو عبر ملف محلي متجاهل من Git:
# flutter run --dart-define-from-file=env.local.json
```
أو شغّل `build_release.ps1`. الحد الأدنى لإصدار Flutter هو 3.35 (Dart 3.9).

---

## القواعد التي يفرضها الخادم (`sync_push`)
- **الحضور:** يجب أن يكون السوبرماركت مُسنداً للمروج، وألا يكون له دوام مفتوح آخر، وأن يكون داخل النطاق الجغرافي (عند انقطاع الإنترنت يُقبل التسجيل لكن يُعلَّم للمراجعة). يُكتشف الموقع الوهمي وانحراف ساعة الجهاز، ويُحسب التأخير بتوقيت `Asia/Aden`.
- **المبيعات:** الأسعار والإجمالي يحسبها الخادم من الكتالوج، والتعديل مسموح خلال `report_edit_lock_hours`.
- **أمر الشراء الرسمي:** يتطلب PO وبيانات المسؤول ومرفقاً واحداً على الأقل، والأولوية "عالية" يفرضها الخادم.
- **السلفة:** لا تتجاوز سقف المروج (أو `advance_max_pct` من الأساسي) مطروحاً منه السلف القائمة، وبحد أقصى `max_advances_month` شهرياً.
- **السحب:** لا يتجاوز رصيد المحفظة مطروحاً منه طلبات السحب المعلقة.
- **المحفظة:** تتغير عبر المشغّلات فقط: `+` عند دفع الراتب أو الإيداع، `-` عند تنفيذ السحب أو الحوالة الصادرة. كل تغيير يُسجَّل في `audit_log`.
- **الراتب:** الصافي = الأساسي + العمولة + البدلات − الغياب − التأخير − السلف المصروفة. إعادة الإصدار آمنة، والكشوف المعتمدة لا تتغير.

---

## اختبارات قاعدة البيانات والأتمتة (CI/CD)
```bash
python -m venv .venv && .venv/Scripts/pip install pgserver "psycopg[binary]"
.venv/Scripts/python -I supabase/tests/test_setup.py supabase/FULL_DATABASE_SETUP.sql
```

كل رفع إلى فرع `main` يشغّل تلقائياً فحص واختبارات Flutter، وبناء لوحة React، واختبارات قاعدة البيانات عبر GitHub Actions. وعند رفع أي وسْم إصدار (`v*`) يتم نشر حزمتي APK ولوحة الإدارة في صفحة Releases.

## ملاحظات
- `supabase/legacy/` و`admin/legacy/` تحتوي النسخ القديمة للمرجع فقط، فلا تشغّلها.
- الإشعارات تُحفظ في جدول `notifications` وتصل للتطبيق مع المزامنة. إرسال FCM الفعلي في `functions/notify` لم يُربط بعد (اختياري، T11).
