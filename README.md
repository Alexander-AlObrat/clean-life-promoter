[العربية](README.ar.md) | English

# Clean Life — Field Promoter Operations Platform | منصة المروجين الميدانيين

> **An offline-first field promoter platform combining a Flutter mobile app (`app/`), a role-based React/Vite admin portal (`admin/`), and a hardened PostgreSQL/Supabase backend (`supabase/`).**  
> **Developed by Eskander AlObrat**

[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Web%20Admin%20%7C%20Supabase-blue.svg)](#)
[![Mobile](https://img.shields.io/badge/Flutter-3.35%2B%20%7C%20Dart%203.9%2B-02569B.svg)](#)
[![Admin](https://img.shields.io/badge/React%2019-Vite%206%20%7C%20Tailwind-61DAFB.svg)](#)
[![Version](https://img.shields.io/badge/Version-1.0.0-purple.svg)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red.svg)](./LICENSE)

---

## 📥 Download Latest Releases

Builds are automatically compiled and verified by **GitHub Actions** and published under **Releases** whenever a version tag (e.g., `v1.0.0`) is pushed:

| Artifact | Download |
|---|---|
| **Promoter Android App (APK)** | [![Download Android](https://img.shields.io/badge/Download-Android%20(.apk)-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases/latest/download/clean-life-promoter-android.apk) |
| **Admin Portal Static Bundle** | [![Download Admin Web](https://img.shields.io/badge/Download-Admin%20Portal%20(.zip)-0078D6?style=for-the-badge&logo=react)](https://github.com/Alexander-AlObrat/clean-life-promoter/releases/latest/download/clean-life-admin-dist.zip) |
| **All Releases** | [View All Releases](https://github.com/Alexander-AlObrat/clean-life-promoter/releases) |

---

## 🔒 Copyright & Portfolio Notice

**All Rights Reserved © 2026 Eskander AlObrat.**  
This repository is made publicly visible strictly as a **portfolio and proof-of-work showcase**.  
This is **NOT** open-source software. Copying, modifying, distributing, or using this source code (personally or commercially) without explicit prior written permission from the author is strictly prohibited. See [`LICENSE`](./LICENSE).

---

## 🧩 Platform Components

| Component | Path | Description |
|---|---|---|
| **Promoter App (Android)** | `app/` | Offline-first Flutter app (`drift` local SQLite + outbox queue + `flutter_riverpod`), pushing all mutations through `sync_push` RPC |
| **Admin Portal (Web)** | `admin/` | Vite + React 19 + Tailwind CSS dashboard with role-based permissions (`admin`, `hr`, `supervisor`, `accountant`, `warehouse`) |
| **Database & Security** | `supabase/FULL_DATABASE_SETUP.sql` | Full PostgreSQL schema, Row-Level Security (RLS), server-side `sync_push` RPC, wallet triggers, payroll generation, and `pg_cron` jobs |
| **Account Management** | `supabase/functions/admin-users` | Supabase Edge Function for account creation and password management (`service_role` key stays server-side only) |
| **SQL Test Harness** | `supabase/tests/test_setup.py` | Embedded PostgreSQL integration test suite verifying migrations, idempotency, RLS isolation, payroll math, and cron rules |

---

## 🔒 Server-Enforced Rules (`sync_push` & RLS)

- **Geofenced Attendance:** Validates assigned supermarket, prevents concurrent open shifts, enforces geofence radius (flags offline entries for review), detects mock GPS / device clock skew, and computes lateness in `Asia/Aden` timezone.
- **Sales Reporting:** Unit prices and totals are computed server-side from the product catalog; edits are locked after `report_edit_lock_hours`.
- **Formal Purchase Orders:** Requires PO reference, contact details, at least one attachment, and server-enforced high priority.
- **Advances & Payouts:** Checks promoter advance cap (`advance_max_pct` minus active advances and `max_advances_month`), and prevents withdrawal requests exceeding wallet balance minus pending payouts.
- **Immutable Wallet Ledger:** Balances update solely through PostgreSQL triggers with full entries in `audit_log`.
- **Payroll Engine:** `net = basic + commission + allowances - absences - lateness - advances_deducted`; safe to regenerate before approval while locking approved sheets.

---

## 🚀 Setup & Local Development

### 1. Database & Edge Function
1. Run `supabase/FULL_DATABASE_SETUP.sql` in the Supabase SQL Editor (idempotent; safely migrates v1 schemas).
2. Optionally enable `pg_cron` and re-run the script for automated forgotten-shift closure and report reminders.
3. Deploy the account management Edge Function:
   ```bash
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy admin-users
   ```

### 2. Admin Portal (`admin/`)
Create `admin/.env` from `admin/.env.example` with your `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`, then:
```bash
cd admin
npm install
npm run dev      # Local development
npm run build    # Production bundle in admin/dist
```

### 3. Promoter App (`app/`)
```bash
cd app
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
# Or using a gitignored env.local.json:
flutter run --dart-define-from-file=env.local.json
```

---

## 🧪 Tests & CI/CD

- **Flutter App:**
  ```bash
  cd app
  flutter analyze
  flutter test
  ```
- **Embedded Postgres SQL Suite:**
  ```bash
  python -m venv .venv && .venv/Scripts/pip install pgserver "psycopg[binary]"
  .venv/Scripts/python -I supabase/tests/test_setup.py supabase/FULL_DATABASE_SETUP.sql
  ```

Every push to `main` automatically runs Flutter analysis/tests, builds the React Admin portal, and executes the embedded PostgreSQL test suite via GitHub Actions. Pushing any `v*` tag compiles and publishes release artifacts to GitHub Releases.
