# Promoter App — Agent Build Spec (token-lean)

> For AI coding agents. Decisions are FIXED. Do not re-debate the stack. Execute tasks T00→T15 in order. Read only the task you are on + sections "Rules", "Schema", "Sync" when referenced.

## 0. Rules (read once)

1. One task at a time. Finish its **Done when** checks, commit, then next.
2. Don't paste whole files back in chat; edit in place, show only diffs/summary.
3. No new dependencies beyond the list in §2. Ask before adding.
4. **Offline-first**: UI reads/writes the LOCAL DB only. Network happens only in the sync engine (§4).
5. **Low-end budget**: APK ≤ 15 MB per ABI, cold start ≤ 3 s on 2 GB RAM / Android 7, no animations beyond default transitions, lists use `ListView.builder` with pagination (page=30).
6. **Bad-network budget**: every request ≤ 20 KB (photos excepted), 15 s timeout, retry with backoff, never block UI on network, gzip on.
7. All user text via i18n keys. Default `ar`, RTL, fallback `en`.
8. Server is the source of truth for time, geofence, limits, money. Client checks are UX only.
9. Client generates UUIDv4 for every created row (idempotent sync).
10. Never store secrets in the app. Use only the Supabase anon key + RLS.

## 1. Scope (v1)

Promoter: login · sign in/out · salary view · advance (سلفة) request · daily sales report (+optional photos) · product request (normal | formal supermarket order = high priority + required attachment).
Admin web: approvals, attendance, sales, orders queue, payroll.

## 2. Stack (fixed)

| Layer | Choice | Why |
|---|---|---|
| App | Flutter (Android first), Dart | one codebase, runs on weak phones in release mode |
| State | `riverpod` | small, testable |
| Local DB | `drift` (SQLite) | offline-first |
| HTTP | `dio` + gzip + retry interceptor | timeouts, backoff |
| Backend | Supabase (Postgres + Auth + Storage + RPC + Edge Functions) | no server to maintain |
| Location | `geolocator` (no maps SDK) | light |
| Images | `image_picker` + `flutter_image_compress` | shrink before upload |
| Connectivity | `connectivity_plus` | trigger sync |
| Push | `firebase_messaging` (optional, T11) | tiny payload; fallback = pull on app open |
| Secure storage | `flutter_secure_storage` | tokens |
| Admin web | Vite + React + `@supabase/supabase-js` + TanStack Table | static hosting |

**Avoid:** realtime websockets, Google Maps SDK, big UI kits, Lottie, heavy fonts (bundle ONE Arabic font, e.g. Tajawal, subset to Regular+Bold).

## 3. Repo layout

```
/app
  lib/
    core/        (db/, net/, sync/, i18n/, theme/, utils/)
    features/    (auth/, attendance/, sales/, requests/, advance/, salary/, home/)
    main.dart
  test/
/supabase
  migrations/    (001_schema.sql, 002_rls.sql, 003_rpc.sql, 004_payroll.sql)
  functions/     (notify/)
/admin           (Vite React app)
SPEC.md          (this file)
```

Each feature folder: `data/` (drift DAO), `ui/` (screens), `state/` (providers). Keep files < 250 lines.

## 4. Sync engine (core of offline + slow-net support)

**Local tables:** each synced table mirrored in drift + `outbox` + `sync_meta`.

```
outbox(id uuid pk, tbl text, op text['upsert'], payload json, status text['pending','sending','failed'], attempts int, next_try_at int, created_at int)
sync_meta(key text pk, value text)   -- e.g. last_pull_<table>
file_queue(id uuid pk, local_path text, bucket text, remote_path text, status text, attempts int, next_try_at int, parent_tbl text, parent_id uuid)
```

**Write path (any feature):**
1. In ONE drift transaction: write row to local table (`sync_state='pending'`) + insert outbox row. UI updates instantly.
2. Show a small "pending ⏳ / synced ✓" badge per item.

**Push loop** (triggers: app start, connectivity regained, after any write, every 60 s while online & foreground):
1. Take up to 20 `pending` outbox rows ordered by `created_at`.
2. POST one batch to RPC `sync_push(batch jsonb)` (gzip). Server upserts by `id` (idempotent), returns per-row `{id, ok, error?}`.
3. ok → mark local row `synced`, delete outbox row. error (business, e.g. limit) → mark `rejected` with message, show to user. Network/5xx → `attempts++`, `next_try_at = now + min(2^attempts*5s, 15min)`.
4. Never run two push loops at once (mutex).

**Pull loop** (app start, pull-to-refresh, after push, every 5 min foreground):
- Per table: `select <needed columns> where updated_at > last_pull order by updated_at limit 50`; loop until < 50 returned. Save new `last_pull`.
- Pull only the user's own rows + master data (`products`, `supermarkets`, `my assignments`, `my payroll`).

**Files:** photo saved locally → compress (max 1024 px long edge, JPEG q=70, target ≤ 150 KB) → `file_queue`. Uploader sends one file at a time to Storage with 60 s timeout, retry w/ backoff; on success updates the parent row's `photo_url` through outbox. Parent record syncs WITHOUT waiting for photos. Delete local file after confirmed upload.

**Time:** every event stores `client_time` (device) AND server sets `received_at`. If `|received_at - client_time| > 5 min` server sets `flagged=true, flag_reason='clock_drift'`.

**Conflicts:** promoter-owned rows: client wins until server status leaves `submitted`. After that rows are read-only on client. Server-owned rows (payroll, statuses): server wins always.

## 5. Schema (migration 001) — copy as is

```sql
create extension if not exists "uuid-ossp";
create type role_t as enum ('promoter','supervisor','hr','accountant','warehouse','admin');

create table profiles(
  id uuid primary key references auth.users on delete cascade,
  full_name text not null, phone text, role role_t not null default 'promoter',
  supervisor_id uuid references profiles(id), active boolean default true,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table supermarkets(
  id uuid primary key default uuid_generate_v4(), name text not null, chain text,
  lat double precision not null, lng double precision not null,
  radius_m int not null default 150, active boolean default true,
  updated_at timestamptz default now());

create table assignments(
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id),
  supermarket_id uuid not null references supermarkets(id),
  shift_start time, shift_end time, active boolean default true,
  updated_at timestamptz default now());

create table attendance(
  id uuid primary key, promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id),
  in_client_time timestamptz not null, in_received_at timestamptz default now(),
  in_lat double precision, in_lng double precision, in_offline boolean default false,
  out_client_time timestamptz, out_received_at timestamptz,
  out_lat double precision, out_lng double precision,
  minutes int, status text default 'open', -- open|closed|incomplete
  late boolean default false, flagged boolean default false, flag_reason text,
  selfie_url text, updated_at timestamptz default now());

create table products(
  id uuid primary key default uuid_generate_v4(), name text not null, sku text,
  price numeric(12,2) default 0, active boolean default true, updated_at timestamptz default now());

create table sales_reports(
  id uuid primary key, promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id), report_date date not null,
  total numeric(12,2) default 0, notes text, status text default 'submitted',
  client_time timestamptz, received_at timestamptz default now(), updated_at timestamptz default now());

create table sales_items(
  id uuid primary key, report_id uuid not null references sales_reports(id) on delete cascade,
  product_id uuid references products(id), qty int not null, unit_price numeric(12,2) not null,
  updated_at timestamptz default now());

create table report_photos(
  id uuid primary key, report_id uuid not null references sales_reports(id) on delete cascade,
  url text, caption text, updated_at timestamptz default now());

create table product_requests(
  id uuid primary key, promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id),
  type text not null default 'normal',            -- normal|formal_order
  priority text not null default 'normal',        -- set by server: formal_order => high
  status text not null default 'new',             -- new|in_review|approved|preparing|shipped|delivered|rejected
  needed_by date, notes text,
  po_number text, contact_name text, contact_phone text,   -- required when formal_order
  assigned_to uuid references profiles(id), client_time timestamptz,
  received_at timestamptz default now(), updated_at timestamptz default now());

create table request_items(
  id uuid primary key, request_id uuid not null references product_requests(id) on delete cascade,
  product_id uuid references products(id), qty int not null, updated_at timestamptz default now());

create table request_attachments(
  id uuid primary key, request_id uuid not null references product_requests(id) on delete cascade,
  url text, kind text, updated_at timestamptz default now());

create table advances(
  id uuid primary key, promoter_id uuid not null references profiles(id),
  amount numeric(12,2) not null, reason text,
  status text not null default 'pending',         -- pending|approved|rejected|paid|repaid
  decided_by uuid references profiles(id), decided_at timestamptz, reject_reason text,
  paid_at timestamptz, client_time timestamptz, received_at timestamptz default now(),
  updated_at timestamptz default now());

create table salary_structures(
  promoter_id uuid primary key references profiles(id),
  basic numeric(12,2) default 0, commission_rate numeric(5,4) default 0,
  allowances numeric(12,2) default 0, late_penalty numeric(12,2) default 0,
  absence_deduction_per_day numeric(12,2) default 0, working_days int default 26,
  updated_at timestamptz default now());

create table payroll(
  id uuid primary key default uuid_generate_v4(), promoter_id uuid not null references profiles(id),
  month date not null, basic numeric(12,2), commission numeric(12,2), allowances numeric(12,2),
  deductions numeric(12,2), advances_deducted numeric(12,2), net numeric(12,2),
  status text default 'draft',                    -- draft|approved|paid
  detail jsonb, updated_at timestamptz default now(), unique(promoter_id, month));

create table notifications(
  id uuid primary key default uuid_generate_v4(), user_id uuid references profiles(id),
  title text, body text, ref text, read boolean default false,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table device_tokens(user_id uuid references profiles(id), token text primary key);
create table audit_log(id bigserial primary key, actor uuid, action text, entity text, entity_id text, data jsonb, at timestamptz default now());

-- keep updated_at fresh (needed by delta pull)
create or replace function touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
-- attach: create trigger t_touch before update on <each table> for each row execute function touch();

-- indexes
create index on attendance(promoter_id, in_client_time desc);
create index on sales_reports(promoter_id, report_date desc);
create index on product_requests(status, priority, received_at desc);
create index on advances(promoter_id, status);
create index on attendance(updated_at); create index on sales_reports(updated_at);
create index on product_requests(updated_at); create index on advances(updated_at);
```

## 6. RLS (migration 002) — rules, implement with `auth.uid()`

- Helper `is_staff()` = role in (supervisor,hr,accountant,warehouse,admin); `my_role()` returns role.
- **promoter**: `select` own rows only (`promoter_id = auth.uid()`); `insert` own rows only; `update` own rows only while `status in ('open','submitted','new','pending')`; no delete.
- **master data** (`products`, `supermarkets`, own `assignments`, own `salary_structures`, own `payroll` where status<>'draft'): promoter read-only.
- **supervisor**: read rows of promoters where `profiles.supervisor_id = auth.uid()`.
- **hr/accountant/warehouse/admin**: read all; write only their domain (accountant: advances paid + payroll; warehouse: request status; hr: profiles/assignments; admin: all).
- Storage buckets (private): `selfies`, `reports`, `orders`. Path = `<promoter_id>/<uuid>.jpg`; promoter can write/read only own folder; staff read via signed URL.

## 7. RPC (migration 003)

`sync_push(batch jsonb) returns jsonb` — security definer; loops items `{tbl, op, payload}`; allow-list tables: attendance, sales_reports, sales_items, report_photos, product_requests, request_items, request_attachments, advances. For each:
- Force `promoter_id = auth.uid()`.
- **attendance (in):** find assignment → haversine distance(in_lat,in_lng, supermarket) > radius_m ⇒ if `in_offline` set `flagged`, else reject `OUT_OF_RANGE`. Reject if another `open` row exists (`ALREADY_OPEN`). `late = in_client_time::time > shift_start + 15min`.
- **attendance (out):** compute `minutes`, set `status='closed'`; out of range ⇒ `flagged`.
- **advances:** reject if `amount > 0.5 * basic` (`OVER_LIMIT`), or ≥ 2 requests this month (`MONTH_LIMIT`). (Constants in a `settings` table.)
- **product_requests:** if `type='formal_order'` then require `po_number`, contact fields and ≥1 attachment row within the same batch or already stored, else `FORMAL_INCOMPLETE`; force `priority='high'`; insert into `notifications` for warehouse+supervisor+admin and call the `notify` edge function.
- **sales_reports:** recompute `total = sum(qty*unit_price)` from items.
- Clock drift flag per §4.
- Return `[{id, ok, error}]`.

`pull` uses plain PostgREST `select=cols&updated_at=gt.<ts>&order=updated_at&limit=50` (RLS filters).

## 8. Payroll (migration 004)

`payroll_generate(p_month date)` (accountant/admin only), per promoter:
```
commission = commission_rate * sum(sales_reports.total in month, status<>'rejected')
absent_days = working_days - count(distinct attendance day with status='closed')
deductions  = absent_days*absence_deduction_per_day + late_count*late_penalty
advances_deducted = sum(advances.amount where status='paid' and not yet repaid)  → mark 'repaid'
net = basic + commission + allowances - deductions - advances_deducted
```
Store breakdown in `detail` jsonb. Upsert with `status='draft'`. Live estimate on the client uses the same formula locally over synced data.

## 9. Tasks

Each task: **Do** → **Done when**. Commit after each.

### T00 Setup
Do: `flutter create app`, add deps (§2), set `minSdkVersion 21`, enable R8/shrink, ABI split in `build.gradle`. Create Supabase project, put URL+anon key in `--dart-define`. Add repo layout (§3).
Done when: `flutter build apk --split-per-abi --release` works; arm APK < 15 MB.

### T01 Database
Do: write migrations 001–002 (§5, §6), attach `touch` triggers to every table, create storage buckets, seed 2 supermarkets, 10 products, 1 promoter, 1 supervisor, 1 accountant, 1 admin.
Done when: promoter A cannot `select` promoter B's rows (SQL test with two JWTs).

### T02 RPCs
Do: migration 003 (§7) + 004 (§8).
Done when: SQL tests pass: in-range sign-in ok, out-of-range rejected, double sign-in rejected, advance over limit rejected, formal order without PO rejected, payroll math matches a hand-calculated example.

### T03 App skeleton
Do: theme (light only, 1 primary color, system text scale respected), `ar`/`en` i18n (RTL), bundled font, bottom nav with 5 tabs (Home, Report, Requests, Advance, Salary), `ConnectivityBanner` (thin bar: offline / pending N).
Done when: runs on a 2 GB emulator with no jank; Arabic shows RTL.

### T04 Local DB + sync engine
Do: drift schema mirroring §5 (+ `sync_state` column) + `outbox`, `sync_meta`, `file_queue`; implement push loop, pull loop, file uploader exactly as §4; `SyncService` singleton with `kick()`.
Done when: with airplane mode ON, creating records works and shows ⏳; turning network on syncs them within 60 s; killing the app mid-sync loses nothing; duplicate push creates no duplicate rows (test by replaying a batch).

### T05 Auth
Do: phone+password (or OTP) login via Supabase; store session in secure storage; keep user logged in offline (never force re-login without network); on first run request Location, Camera, Notifications permissions with short Arabic explanations; initial pull of master data.
Done when: app opens offline after first login and shows cached data.

### T06 Attendance
Do: Home screen big button Sign In/Out (state from local DB). On tap: `geolocator` (accuracy medium, timeout 10 s; fall back to last known), detect mock location (flag), optional selfie (compressed, queued), write local row + outbox with `in_offline = !online`. History list (30/page).
Done when: sign-in/out works offline and syncs; server flags out-of-range; second tap while open does not create duplicate; forgot-sign-out rows show `incomplete`.

### T07 Daily sales report
Do: form: supermarket (default from open attendance) → product search (local) → qty list → auto total → notes → optional photos (max 5, compress → `file_queue`). Edit allowed until server locks. List of my reports.
Done when: report with 5 photos on throttled 2G emulation submits instantly; text syncs first, photos follow later; each photo ≤ 150 KB.

### T08 Product requests
Do: segmented control **Normal | Formal order**. Normal: products+qty+notes+needed_by. Formal: also supermarket, PO number, contact name/phone, delivery date, **required** attachment (photo/PDF ≤ 1 MB after compression). Status timeline from pulled `product_requests.status`. Red "FORMAL" badge.
Done when: formal order cannot be submitted without attachment+PO (UI) and server rejects it if bypassed; high priority set by server.

### T09 Advance (سلفة)
Do: screen shows allowed max (0.5 × basic − unpaid advances), amount+reason form, list with status badges; rejected rows show server message.
Done when: over-limit request shows the server error; approved/paid status appears after pull or push notification.

### T10 Salary
Do: current month live estimate (local formula §8) + list of approved/paid `payroll` months with breakdown from `detail`. "Report issue" button → creates a `notifications` row to HR (via simple RPC `report_payslip_issue`).
Done when: estimate equals `payroll_generate` output on seed data (±0.01).

### T11 Notifications (optional, low cost)
Do: Edge Function `notify` sends FCM data messages (title/body only, < 1 KB) on: advance decision, request status change, formal order created (to staff). Client registers token into `device_tokens`. On any push or app open → `SyncService.kick()`.
Done when: app that never receives push still shows the same info after pull.

### T12 Admin web
Do: Vite React, Supabase login (staff only). Pages (table + filters + CSV export, server-side pagination 50): Dashboard (today counts), Attendance (flagged first), Sales (photo via signed URL, lazy), Requests (formal orders pinned top, status change + comment), Advances (approve/reject/mark paid), Payroll (generate/approve/paid, export), Promoters/Supermarkets/Products CRUD (CSV import).
Done when: each role sees only permitted actions; formal orders appear first.

### T13 Scheduled jobs
Do: `pg_cron`: nightly mark `open` attendance older than 18 h as `incomplete,flagged`; 6 pm reminder list of promoters without sales report (notification).
Done when: jobs run on a test schedule.

### T14 Tests
Do: unit tests (sync backoff, outbox idempotency, geofence math, salary formula), 1 integration test per feature in offline mode, manual checklist on a real low-end phone with network throttled (Android Studio "Network speed: GPRS/EDGE").
Done when: all pass; no feature requires network to open or submit.

### T15 Release
Do: `flutter build apk --split-per-abi --release --obfuscate --split-debug-info=build/symbols`; sign; distribute via Play internal testing or direct APK; pilot with 10–20 promoters for 2 weeks; collect crashes (Sentry/Crashlytics free tier).
Done when: pilot success rate ≥ 95% attendance records synced, zero data-loss reports.

## 10. Low-end & slow-net checklist (verify at T14)

- [ ] Release build only; APK per ABI < 15 MB
- [ ] No list loads > 30 rows at once; images in lists are thumbnails or none
- [ ] No network call on any screen build; UI reads local DB streams
- [ ] All requests: timeout 15 s, retry w/ backoff, gzip, ≤ 20 KB
- [ ] Photos ≤ 150 KB, sent one at a time, resumable by retry, never block text sync
- [ ] No websockets / realtime / background polling faster than 5 min
- [ ] GPS: single fix, medium accuracy, 10 s timeout, last-known fallback
- [ ] Memory: dispose controllers; no image cache over 20 MB (`PaintingBinding.instance.imageCache.maximumSizeBytes`)
- [ ] Battery: no continuous location tracking, only at sign-in/out
- [ ] App usable with network off from first login onward

## 11. Prompt template for each task (token-saver)

```
Project: Promoter App. Spec: SPEC.md (follow §0 Rules, §4 Sync, §5 Schema).
Task: <Txx name>. Implement only its "Do" and satisfy "Done when".
Reply with: files changed (list) + 3-line summary + any blocker. No code dumps.
```

## 12. Open decisions to set before T02 (put values in a `settings` table)

late grace minutes (default 15) · geofence radius (default 150 m) · advance max % of basic (default 50) · max advances/month (default 2) · report edit lock (default end of day) · formal-order SLA hours (default 1) · selfie required (default off).
