# Clean Life — منصة المروجين الميدانيين

| المكوّن | المسار | الوصف |
|---|---|---|
| تطبيق المروج (Android) | `app/` | Flutter، يعمل بدون إنترنت (drift + outbox)، كل الكتابات تمر عبر `sync_push` |
| لوحة الإدارة | `admin/` | Vite + React، دخول للموظفين فقط وصلاحيات حسب الدور |
| قاعدة البيانات | `supabase/FULL_DATABASE_SETUP.sql` | المخطط الكامل + RLS + RPC + المشغّلات + الرواتب + المهام المجدولة |
| إدارة الحسابات | `supabase/functions/admin-users` | Edge Function لإنشاء الحسابات وتعيين كلمات المرور (مفتاح service_role يبقى على الخادم فقط) |
| اختبارات SQL | `supabase/tests/test_setup.py` | 51 اختباراً على Postgres مضمّن |

## خطوات التشغيل (بالترتيب)

### 1) قاعدة البيانات
1. افتح Supabase ← SQL Editor، وشغّل الملف `supabase/FULL_DATABASE_SETUP.sql` كاملاً.
   الملف آمن للتشغيل أكثر من مرة، ويحوّل بيانات النسخة الأولى (v1) تلقائياً.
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
```bash
cd admin
npm install
npm run build        # الناتج في admin/dist — يُرفع على أي استضافة ملفات ثابتة
npm run dev          # للتجربة محلياً
```
لمشروع Supabase مختلف أنشئ `admin/.env` (انظر `admin/.env.example`).

### 5) الحسابات
- من صفحة **"المروجون والموظفون"** أنشئ المروجين (رقم الهاتف + كلمة مرور مؤقتة). يُطلب من المروج تغييرها عند أول دخول.
- **مروجو النسخة الأولى** ليس لهم حساب دخول بعد (عليهم علامة "بلا كلمة مرور"): اضغط **"إنشاء دخول"** لكل واحد منهم.
- لكل مروج: أسند السوبرماركتات (زر **"السوبرات"**)، وحدّد هيكل الراتب (زر **"الراتب"**)، والفترات، والمشرف.
  المشرف يرى فقط المروجين الذين اختير هو مشرفاً لهم.

### 6) تطبيق المروج
```bash
cd app
flutter pub get
flutter test
flutter build apk --release --split-per-abi
# لمشروع Supabase آخر:
# flutter build apk --release --split-per-abi --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```
أو شغّل `build_release.ps1`. الحد الأدنى لإصدار Flutter هو 3.35 (Dart 3.9).

## القواعد التي يفرضها الخادم (`sync_push`)
- **الحضور:** يجب أن يكون السوبرماركت مُسنداً للمروج، وألا يكون له دوام مفتوح آخر، وأن يكون داخل النطاق الجغرافي (عند انقطاع الإنترنت يُقبل التسجيل لكن يُعلَّم للمراجعة). يُكتشف الموقع الوهمي وانحراف ساعة الجهاز، ويُحسب التأخير بتوقيت Asia/Aden.
- **المبيعات:** الأسعار والإجمالي يحسبها الخادم من الكتالوج، والتعديل مسموح خلال `report_edit_lock_hours`.
- **أمر الشراء الرسمي:** يتطلب PO وبيانات المسؤول ومرفقاً واحداً على الأقل، والأولوية "عالية" يفرضها الخادم.
- **السلفة:** لا تتجاوز سقف المروج (أو `advance_max_pct` من الأساسي) مطروحاً منه السلف القائمة، وبحد أقصى `max_advances_month` شهرياً.
- **السحب:** لا يتجاوز رصيد المحفظة مطروحاً منه طلبات السحب المعلقة.
- **المحفظة:** تتغير عبر المشغّلات فقط: + عند دفع الراتب أو الإيداع، − عند تنفيذ السحب أو الحوالة الصادرة. كل تغيير يُسجَّل في `audit_log`.
- **الراتب:** الصافي = الأساسي + العمولة + البدلات − الغياب − التأخير − السلف المصروفة. إعادة الإصدار آمنة، والكشوف المعتمدة لا تتغير.

## اختبارات قاعدة البيانات
```bash
python -m venv .venv && .venv/Scripts/pip install pgserver "psycopg[binary]"
.venv/Scripts/python -I supabase/tests/test_setup.py supabase/FULL_DATABASE_SETUP.sql
```

## ملاحظات
- `supabase/legacy/` و`admin/legacy/` تحتوي النسخ القديمة للمرجع فقط، فلا تشغّلها.
- الإشعارات تُحفظ في جدول `notifications` وتصل للتطبيق مع المزامنة. إرسال FCM الفعلي في `functions/notify` لم يُربط بعد (اختياري، T11).
