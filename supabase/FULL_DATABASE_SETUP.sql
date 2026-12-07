-- =====================================================================
-- Clean Life Promoter Platform — Unified & Secured Supabase Setup (v2)
-- =====================================================================
-- Run the whole file in the Supabase SQL Editor (role: postgres).
-- It is IDEMPOTENT: safe on a fresh project AND as a migration on top of
-- the previous (v1) setup. Existing data is kept and migrated.
--
-- Security model:
--   * Every user (promoter or staff) is a Supabase Auth user linked to a
--     row in `profiles` through `profiles.auth_user_id`.
--   * Promoters can only READ their own rows. All promoter WRITES go
--     through the `sync_push` RPC, which enforces geofence, limits, money
--     and time rules on the server (SPEC §7).
--   * Staff permissions are role based (SPEC §6).
--   * Money balances are changed only by triggers (payouts, transfers,
--     payroll) or explicitly by admin/accountant — never by the app.
--
-- After running: create the first admin (see section 99 at the bottom),
-- and deploy the Edge Function `admin-users` (supabase/functions).
-- =====================================================================

create extension if not exists "uuid-ossp";
create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
-- 1. Types
-- ---------------------------------------------------------------------
do $$ begin
  create type role_t as enum ('promoter','supervisor','hr','accountant','warehouse','admin');
exception when duplicate_object then null; end $$;

-- ---------------------------------------------------------------------
-- 2. Generic helpers
-- ---------------------------------------------------------------------
create or replace function touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;

-- ---------------------------------------------------------------------
-- 3. Settings (business rules, SPEC §12)
-- ---------------------------------------------------------------------
create table if not exists settings (
  key text primary key,
  value text not null,
  updated_at timestamptz default now()
);

insert into settings(key, value) values
  ('timezone', 'Asia/Aden'),
  ('late_grace_minutes', '15'),
  ('geofence_radius_m', '150'),
  ('advance_max_pct', '50'),
  ('max_advances_month', '2'),
  ('report_edit_lock_hours', '24'),
  ('formal_order_sla_hours', '1'),
  ('selfie_required', 'false'),
  ('forgot_signout_hours', '18'),
  ('currency', 'ر.ي'),
  ('currency_name', 'ريال يمني')
on conflict (key) do nothing;

create or replace function setting(p_key text, p_default text) returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select value from settings where key = p_key), p_default)
$$;

-- ---------------------------------------------------------------------
-- 4. Profiles
-- ---------------------------------------------------------------------
create table if not exists profiles (
  id uuid primary key default uuid_generate_v4(),
  full_name text not null,
  phone text,
  role role_t not null default 'promoter',
  active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table profiles add column if not exists auth_user_id uuid unique references auth.users(id) on delete set null;
alter table profiles add column if not exists email text;
alter table profiles add column if not exists supervisor_id uuid references profiles(id) on delete set null;
alter table profiles add column if not exists supervisor_name text;
alter table profiles add column if not exists supervisor_notes text;
alter table profiles add column if not exists performance_rating numeric(3,2) default 0;
alter table profiles add column if not exists evaluation_date date;
alter table profiles add column if not exists city text default 'صنعاء';
-- Money (changed only by staff / triggers)
alter table profiles add column if not exists advance_limit numeric(12,2);           -- null => advance_max_pct * basic
alter table profiles add column if not exists wallet_balance numeric(12,2) default 0;
alter table profiles add column if not exists min_bal_for_advance numeric(12,2) default 0; -- 0 = rule disabled
-- Work rules (replace the old key:value hack inside supervisor_notes)
alter table profiles add column if not exists shifts jsonb
  default '[{"idx":1,"name":"فترة كاملة","start":"09:00","end":"17:00"}]'::jsonb;
alter table profiles add column if not exists late_grace_min int;                    -- null => settings.late_grace_minutes
alter table profiles add column if not exists daily_target numeric(12,2) default 0;
alter table profiles add column if not exists must_change_password boolean default false;
alter table profiles add column if not exists biometric_required boolean default false;
alter table profiles add column if not exists updated_at timestamptz default now();

-- v1 seeded fake defaults: neutralise them for new rows
alter table profiles alter column wallet_balance set default 0;
alter table profiles alter column performance_rating set default 0;
alter table profiles alter column supervisor_name drop default;
alter table profiles alter column supervisor_notes drop default;
alter table profiles alter column advance_limit drop default;

-- Migrate v1 config stored as "KEY:VALUE;" pairs inside supervisor_notes,
-- and REMOVE the plaintext INITIAL_PWD from the database.
do $$
declare
  r record;
  v_cnt int;
  v_shifts jsonb;
  v_s1s text; v_s1e text; v_s2s text; v_s2e text; v_s3s text; v_s3e text;
  v_m text[];
begin
  for r in select id, supervisor_notes as n from profiles
           where supervisor_notes ~ '(INITIAL_PWD|SHIFTS_COUNT|WORK_START|LATE_GRACE|MUST_CHANGE|BIOMETRIC_REQ|MIN_BAL_FOR_ADVANCE|DAILY_TARGET):'
  loop
    v_cnt := coalesce((regexp_match(r.n, 'SHIFTS_COUNT:\s*(\d)'))[1]::int, 1);
    v_s1s := coalesce((regexp_match(r.n, 'SHIFT1_START:\s*([0-9:]+)'))[1], (regexp_match(r.n, 'WORK_START:\s*([0-9:]+)'))[1], '09:00');
    v_s1e := coalesce((regexp_match(r.n, 'SHIFT1_END:\s*([0-9:]+)'))[1], (regexp_match(r.n, 'WORK_END:\s*([0-9:]+)'))[1], '17:00');
    v_s2s := coalesce((regexp_match(r.n, 'SHIFT2_START:\s*([0-9:]+)'))[1], '16:00');
    v_s2e := coalesce((regexp_match(r.n, 'SHIFT2_END:\s*([0-9:]+)'))[1], '21:00');
    v_s3s := coalesce((regexp_match(r.n, 'SHIFT3_START:\s*([0-9:]+)'))[1], '18:00');
    v_s3e := coalesce((regexp_match(r.n, 'SHIFT3_END:\s*([0-9:]+)'))[1], '22:00');
    v_shifts := jsonb_build_array(jsonb_build_object('idx',1,'name', case when v_cnt = 1 then 'فترة كاملة' else 'الفترة الأولى' end,'start',v_s1s,'end',v_s1e));
    if v_cnt >= 2 then v_shifts := v_shifts || jsonb_build_object('idx',2,'name','الفترة الثانية','start',v_s2s,'end',v_s2e); end if;
    if v_cnt >= 3 then v_shifts := v_shifts || jsonb_build_object('idx',3,'name','الفترة الثالثة','start',v_s3s,'end',v_s3e); end if;

    update profiles set
      shifts = v_shifts,
      late_grace_min = coalesce((regexp_match(r.n, 'LATE_GRACE:\s*(\d+)'))[1]::int, late_grace_min),
      min_bal_for_advance = coalesce((regexp_match(r.n, 'MIN_BAL_FOR_ADVANCE:\s*([0-9.]+)'))[1]::numeric, min_bal_for_advance),
      daily_target = coalesce((regexp_match(r.n, 'DAILY_TARGET:\s*([0-9.]+)'))[1]::numeric, daily_target),
      must_change_password = coalesce((regexp_match(r.n, 'MUST_CHANGE:\s*(true|false)'))[1]::boolean, must_change_password),
      biometric_required = coalesce((regexp_match(r.n, 'BIOMETRIC_REQ:\s*(true|false)'))[1]::boolean, biometric_required),
      supervisor_notes = nullif(btrim(regexp_replace(r.n,
        '(INITIAL_PWD|MUST_CHANGE|BIOMETRIC_REQ|SHIFTS_COUNT|SHIFT[123]_START|SHIFT[123]_END|WORK_START|WORK_END|LATE_GRACE|MIN_BAL_FOR_ADVANCE|DAILY_TARGET|SAMPLES_TARGET|EXCEPTION_DAYS):[^;]*;?',
        '', 'g'), ' ;-'), '')
    where id = r.id;
  end loop;
end $$;

-- ---------------------------------------------------------------------
-- 5. Master data
-- ---------------------------------------------------------------------
create table if not exists supermarkets (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  chain text,
  city text default 'صنعاء',
  lat double precision not null,
  lng double precision not null,
  radius_m int not null default 150,
  active boolean default true,
  updated_at timestamptz default now()
);
alter table supermarkets add column if not exists city text default 'صنعاء';
alter table supermarkets add column if not exists updated_at timestamptz default now();

create table if not exists assignments (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid not null references supermarkets(id) on delete cascade,
  shift_start time default '09:00:00',
  shift_end time default '17:00:00',
  active boolean default true,
  updated_at timestamptz default now()
);
alter table assignments add column if not exists updated_at timestamptz default now();
-- remove duplicated assignments left by v1, then enforce uniqueness
delete from assignments a using assignments b
 where a.promoter_id = b.promoter_id and a.supermarket_id = b.supermarket_id and a.ctid > b.ctid;
create unique index if not exists assignments_promoter_sm_uq on assignments(promoter_id, supermarket_id);

create table if not exists products (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  sku text,
  price numeric(12,2) default 0,
  unit text default 'قطعة',
  active boolean default true,
  updated_at timestamptz default now()
);
alter table products add column if not exists unit text default 'قطعة';
alter table products add column if not exists updated_at timestamptz default now();

-- ---------------------------------------------------------------------
-- 6. Attendance
-- ---------------------------------------------------------------------
create table if not exists attendance (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  in_client_time timestamptz not null,
  in_lat double precision, in_lng double precision,
  in_offline boolean default false,
  out_client_time timestamptz,
  out_lat double precision, out_lng double precision,
  minutes int,
  status text default 'open',            -- open | closed | incomplete
  late boolean default false,
  flagged boolean default false,
  flag_reason text,
  selfie_url text,
  updated_at timestamptz default now()
);
alter table attendance add column if not exists shift_idx int default 1;
alter table attendance add column if not exists in_received_at timestamptz default now();
alter table attendance add column if not exists out_received_at timestamptz;
alter table attendance add column if not exists late_minutes int default 0;
alter table attendance add column if not exists updated_at timestamptz default now();
alter table attendance alter column id drop default;

-- v1 stored the shift as "SHIFT:n;" inside flag_reason — move it to shift_idx
update attendance
   set shift_idx = coalesce((regexp_match(flag_reason, 'SHIFT:(\d)'))[1]::int, 1),
       flag_reason = nullif(btrim(regexp_replace(flag_reason, 'SHIFT:\d;?[^;]*;?', '', 'g'), ' ;'), '')
 where flag_reason like 'SHIFT:%';

-- ---------------------------------------------------------------------
-- 7. Sales reports (+ items, photos)
-- ---------------------------------------------------------------------
create table if not exists sales_reports (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  report_date date not null default current_date,
  total numeric(12,2) default 0,
  notes text,
  status text default 'submitted',      -- submitted | reviewed | rejected
  created_at timestamptz default now()
);
alter table sales_reports add column if not exists client_time timestamptz;
alter table sales_reports add column if not exists received_at timestamptz default now();
alter table sales_reports add column if not exists review_note text;
alter table sales_reports add column if not exists created_at timestamptz default now();
alter table sales_reports add column if not exists updated_at timestamptz default now();
alter table sales_reports alter column id drop default;

create table if not exists sales_items (
  id uuid primary key default uuid_generate_v4(),
  report_id uuid not null references sales_reports(id) on delete cascade,
  product_id uuid references products(id),
  product_name text,
  qty int not null check (qty > 0),
  unit_price numeric(12,2) not null,
  updated_at timestamptz default now()
);

create table if not exists report_photos (
  id uuid primary key,
  report_id uuid not null references sales_reports(id) on delete cascade,
  url text not null,                    -- storage path inside bucket "reports"
  caption text,
  updated_at timestamptz default now()
);

-- ---------------------------------------------------------------------
-- 8. Product requests (+ items, attachments)
-- ---------------------------------------------------------------------
create table if not exists product_requests (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  notes text,
  po_number text, contact_name text, contact_phone text,
  status text default 'new',
  priority text default 'normal',
  created_at timestamptz default now()
);
alter table product_requests add column if not exists type text default 'normal';           -- normal | formal_order
alter table product_requests add column if not exists needed_by date;
alter table product_requests add column if not exists assigned_to uuid references profiles(id);
alter table product_requests add column if not exists status_note text;
alter table product_requests add column if not exists client_time timestamptz;
alter table product_requests add column if not exists received_at timestamptz default now();
alter table product_requests add column if not exists created_at timestamptz default now();
alter table product_requests add column if not exists updated_at timestamptz default now();
alter table product_requests alter column id drop default;
alter table product_requests alter column status set default 'new';

-- v1 used "kind" and status "submitted" / priority "urgent"
do $$ begin
  if exists (select 1 from information_schema.columns where table_name='product_requests' and column_name='kind') then
    execute 'update product_requests set type = coalesce(kind, type) where kind is not null and kind <> type';
  end if;
end $$;
update product_requests set status = 'new' where status = 'submitted';
update product_requests set priority = 'high' where priority = 'urgent' or type = 'formal_order';

create table if not exists request_items (
  id uuid primary key default uuid_generate_v4(),
  request_id uuid not null references product_requests(id) on delete cascade,
  product_id uuid references products(id),
  product_name text,
  qty int not null check (qty > 0),
  updated_at timestamptz default now()
);

create table if not exists request_attachments (
  id uuid primary key,
  request_id uuid not null references product_requests(id) on delete cascade,
  url text not null,                    -- storage path inside bucket "orders"
  kind text default 'image',
  updated_at timestamptz default now()
);

-- v1 single attachment_url column -> attachments table
do $$ begin
  if exists (select 1 from information_schema.columns where table_name='product_requests' and column_name='attachment_url') then
    execute $q$
      insert into request_attachments(id, request_id, url, kind)
      select uuid_generate_v4(), id, attachment_url, 'image' from product_requests r
       where attachment_url is not null
         and not exists (select 1 from request_attachments a where a.request_id = r.id)
    $q$;
  end if;
end $$;

-- ---------------------------------------------------------------------
-- 9. Advances (سلف)
-- ---------------------------------------------------------------------
create table if not exists advances (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  amount numeric(12,2) not null check (amount > 0),
  reason text,
  status text default 'pending',        -- pending | approved | rejected | paid | repaid
  reject_reason text,
  client_time timestamptz default now(),
  created_at timestamptz default now()
);
alter table advances add column if not exists decided_by uuid references profiles(id);
alter table advances add column if not exists decided_at timestamptz;
alter table advances add column if not exists paid_at timestamptz;
alter table advances add column if not exists repaid_in_payroll uuid;
alter table advances add column if not exists received_at timestamptz default now();
alter table advances add column if not exists created_at timestamptz default now();
alter table advances add column if not exists updated_at timestamptz default now();
alter table advances alter column id drop default;

-- ---------------------------------------------------------------------
-- 10. Wallet: payout requests, company transfers, financial objections
-- ---------------------------------------------------------------------
create table if not exists payout_requests (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  category text not null,
  sub_channel text not null,
  recipient_name text not null,
  account_or_phone text not null,
  amount numeric(12,2) not null check (amount > 0),
  notes text,
  status text default 'pending',        -- pending | completed | rejected
  reference_no text,
  admin_notes text,
  created_at timestamptz default now()
);
alter table payout_requests add column if not exists client_time timestamptz;
alter table payout_requests add column if not exists decided_by uuid references profiles(id);
alter table payout_requests add column if not exists decided_at timestamptz;
alter table payout_requests add column if not exists updated_at timestamptz default now();
alter table payout_requests alter column id drop default;

create table if not exists company_transfers (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  title text not null,
  type text default 'company_transfer', -- company_transfer (money sent => wallet -) | company_deposit (credit => wallet +)
  method text not null,
  amount numeric(12,2) not null check (amount > 0),
  reference_no text,
  status text default 'completed',
  created_at timestamptz default now()
);
alter table company_transfers add column if not exists created_by uuid references profiles(id);
alter table company_transfers add column if not exists updated_at timestamptz default now();

create table if not exists financial_objections (
  id uuid primary key,
  promoter_id uuid not null references profiles(id) on delete cascade,
  category text not null,
  month text not null,
  title text not null,
  amount numeric(12,2),
  reason text not null,
  attachment_url text,
  status text default 'pending',        -- pending | resolved | rejected
  admin_reply text,
  created_at timestamptz default now()
);
alter table financial_objections add column if not exists payroll_id uuid;
alter table financial_objections add column if not exists client_time timestamptz;
alter table financial_objections add column if not exists updated_at timestamptz default now();
alter table financial_objections alter column id drop default;

-- ---------------------------------------------------------------------
-- 11. Salary & payroll (SPEC §8)
-- ---------------------------------------------------------------------
create table if not exists salary_structures (
  promoter_id uuid primary key references profiles(id) on delete cascade,
  basic numeric(12,2) default 0,
  commission_rate numeric(5,4) default 0,
  allowances numeric(12,2) default 0,
  late_penalty numeric(12,2) default 0,
  absence_deduction_per_day numeric(12,2) default 0,
  working_days int default 26,
  updated_at timestamptz default now()
);

create table if not exists payroll (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  month date not null,
  basic numeric(12,2), commission numeric(12,2), allowances numeric(12,2),
  deductions numeric(12,2), advances_deducted numeric(12,2), net numeric(12,2),
  status text default 'draft',          -- draft | approved | paid
  detail jsonb,
  updated_at timestamptz default now(),
  unique(promoter_id, month)
);

-- ---------------------------------------------------------------------
-- 12. Notifications, device tokens, audit
-- ---------------------------------------------------------------------
create table if not exists notifications (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  title text, body text, ref text,
  read boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
create table if not exists device_tokens (
  user_id uuid references profiles(id) on delete cascade,
  token text primary key,
  updated_at timestamptz default now()
);
alter table device_tokens add column if not exists updated_at timestamptz default now();
alter table notifications add column if not exists updated_at timestamptz default now();
create table if not exists audit_log (
  id bigserial primary key,
  actor uuid, action text, entity text, entity_id text, data jsonb,
  at timestamptz default now()
);

-- ---------------------------------------------------------------------
-- 13. updated_at triggers + indexes
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['settings','profiles','supermarkets','assignments','products','attendance',
    'sales_reports','sales_items','report_photos','product_requests','request_items','request_attachments',
    'advances','payout_requests','company_transfers','financial_objections','salary_structures','payroll',
    'notifications','device_tokens']
  loop
    execute format('drop trigger if exists t_touch on %I', t);
    execute format('create trigger t_touch before update on %I for each row execute function touch()', t);
  end loop;
end $$;

create index if not exists attendance_promoter_time_idx on attendance(promoter_id, in_client_time desc);
create index if not exists attendance_updated_idx on attendance(updated_at);
create index if not exists sales_reports_promoter_date_idx on sales_reports(promoter_id, report_date desc);
create index if not exists sales_reports_updated_idx on sales_reports(updated_at);
create index if not exists product_requests_queue_idx on product_requests(status, priority, received_at desc);
create index if not exists product_requests_updated_idx on product_requests(updated_at);
create index if not exists advances_promoter_status_idx on advances(promoter_id, status);
create index if not exists advances_updated_idx on advances(updated_at);
create index if not exists payout_requests_updated_idx on payout_requests(updated_at);
create index if not exists objections_updated_idx on financial_objections(updated_at);
create index if not exists transfers_updated_idx on company_transfers(updated_at);
create index if not exists notifications_user_idx on notifications(user_id, updated_at);

-- ---------------------------------------------------------------------
-- 14. Identity helpers
-- ---------------------------------------------------------------------
create or replace function me() returns uuid
language sql stable security definer set search_path = public as $$
  select id from profiles where auth_user_id = auth.uid() and coalesce(active, true) limit 1
$$;

create or replace function my_role() returns role_t
language sql stable security definer set search_path = public as $$
  select role from profiles where auth_user_id = auth.uid() and coalesce(active, true) limit 1
$$;

create or replace function is_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(my_role() in ('supervisor','hr','accountant','warehouse','admin'), false)
$$;

create or replace function has_role(variadic p_roles role_t[]) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(my_role() = any(p_roles), false)
$$;

-- Can the current user see data of promoter p?
create or replace function can_see_promoter(p uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select p = me()
      or has_role('hr','accountant','warehouse','admin')
      or (has_role('supervisor') and exists (select 1 from profiles x where x.id = p and x.supervisor_id = me()))
$$;

-- ---------------------------------------------------------------------
-- 15. Row Level Security
-- ---------------------------------------------------------------------
-- Drop every existing policy on our tables (v1 had "using (true)" for anon!)
do $$
declare r record;
begin
  for r in select schemaname, tablename, policyname from pg_policies
           where schemaname = 'public' and tablename in ('settings','profiles','supermarkets','assignments',
             'products','attendance','sales_reports','sales_items','report_photos','product_requests',
             'request_items','request_attachments','advances','payout_requests','company_transfers',
             'financial_objections','salary_structures','payroll','notifications','device_tokens','audit_log')
  loop
    execute format('drop policy if exists %I on %I.%I', r.policyname, r.schemaname, r.tablename);
  end loop;
end $$;

do $$
declare t text;
begin
  foreach t in array array['settings','profiles','supermarkets','assignments','products','attendance',
    'sales_reports','sales_items','report_photos','product_requests','request_items','request_attachments',
    'advances','payout_requests','company_transfers','financial_objections','salary_structures','payroll',
    'notifications','device_tokens','audit_log']
  loop
    execute format('alter table %I enable row level security', t);
    execute format('revoke all on %I from anon', t);
  end loop;
end $$;

-- settings / master data: any signed-in user reads, specific roles write
create policy settings_read on settings for select to authenticated using (true);
create policy settings_write on settings for all to authenticated using (has_role('admin')) with check (has_role('admin'));

create policy supermarkets_read on supermarkets for select to authenticated using (true);
create policy supermarkets_write on supermarkets for all to authenticated
  using (has_role('admin','hr','supervisor')) with check (has_role('admin','hr','supervisor'));

create policy products_read on products for select to authenticated using (true);
create policy products_write on products for all to authenticated
  using (has_role('admin','warehouse')) with check (has_role('admin','warehouse'));

create policy assignments_read on assignments for select to authenticated using (can_see_promoter(promoter_id));
-- supervisors only manage their own promoters (profiles.supervisor_id)
create or replace function staff_can_write(p uuid, variadic p_roles role_t[]) returns boolean
language sql stable security definer set search_path = public as $$
  select has_role(variadic p_roles) and (not has_role('supervisor') or can_see_promoter(p))
$$;

create policy assignments_write on assignments for all to authenticated
  using (staff_can_write(promoter_id, 'admin','hr','supervisor')) with check (staff_can_write(promoter_id, 'admin','hr','supervisor'));

-- profiles: own row or staff. Only hr/admin/accountant modify (accountant: money fields).
create policy profiles_read on profiles for select to authenticated using (id = me() or is_staff());
create policy profiles_write on profiles for all to authenticated
  using (has_role('admin','hr','accountant')) with check (has_role('admin','hr','accountant'));

-- promoter-owned business rows: read own / supervised / staff. Writes by staff only
-- (promoters write exclusively through sync_push).
create policy attendance_read on attendance for select to authenticated using (can_see_promoter(promoter_id));
create policy attendance_staff on attendance for update to authenticated using (staff_can_write(promoter_id, 'admin','hr','supervisor'));

create policy sales_reports_read on sales_reports for select to authenticated using (can_see_promoter(promoter_id));
create policy sales_reports_staff on sales_reports for update to authenticated using (staff_can_write(promoter_id, 'admin','supervisor'));
create policy sales_items_read on sales_items for select to authenticated
  using (exists (select 1 from sales_reports r where r.id = report_id and can_see_promoter(r.promoter_id)));
create policy report_photos_read on report_photos for select to authenticated
  using (exists (select 1 from sales_reports r where r.id = report_id and can_see_promoter(r.promoter_id)));

create policy product_requests_read on product_requests for select to authenticated using (can_see_promoter(promoter_id));
create policy product_requests_staff on product_requests for update to authenticated using (staff_can_write(promoter_id, 'admin','warehouse','supervisor'));
create policy request_items_read on request_items for select to authenticated
  using (exists (select 1 from product_requests r where r.id = request_id and can_see_promoter(r.promoter_id)));
create policy request_attachments_read on request_attachments for select to authenticated
  using (exists (select 1 from product_requests r where r.id = request_id and can_see_promoter(r.promoter_id)));

create policy advances_read on advances for select to authenticated using (can_see_promoter(promoter_id));
create policy advances_staff on advances for update to authenticated using (staff_can_write(promoter_id, 'admin','accountant','supervisor','hr'));

create policy payouts_read on payout_requests for select to authenticated using (can_see_promoter(promoter_id));
create policy payouts_staff on payout_requests for update to authenticated using (has_role('admin','accountant'));

create policy transfers_read on company_transfers for select to authenticated using (can_see_promoter(promoter_id));
create policy transfers_insert on company_transfers for insert to authenticated with check (has_role('admin','accountant'));

create policy objections_read on financial_objections for select to authenticated using (can_see_promoter(promoter_id));
create policy objections_staff on financial_objections for update to authenticated using (has_role('admin','accountant','hr'));

create policy salary_read on salary_structures for select to authenticated
  using (promoter_id = me() or has_role('admin','accountant','hr'));
create policy salary_write on salary_structures for all to authenticated
  using (has_role('admin','accountant','hr')) with check (has_role('admin','accountant','hr'));

create policy payroll_read on payroll for select to authenticated
  using ((promoter_id = me() and status <> 'draft') or has_role('admin','accountant','hr'));
create policy payroll_write on payroll for update to authenticated using (has_role('admin','accountant'));

create policy notifications_read on notifications for select to authenticated using (user_id = me());
create policy notifications_mark on notifications for update to authenticated using (user_id = me()) with check (user_id = me());

create policy device_tokens_own on device_tokens for all to authenticated using (user_id = me()) with check (user_id = me());

create policy audit_read on audit_log for select to authenticated using (has_role('admin','hr'));

-- Staff may delete only as admin
create policy attendance_admin_del on attendance for delete to authenticated using (has_role('admin'));
create policy sales_admin_del on sales_reports for delete to authenticated using (has_role('admin'));
create policy requests_admin_del on product_requests for delete to authenticated using (has_role('admin'));

-- ---------------------------------------------------------------------
-- 16. Guards, notifications & wallet triggers
-- ---------------------------------------------------------------------
create or replace function notify_user(p_user uuid, p_title text, p_body text, p_ref text)
returns void language sql security definer set search_path = public as $$
  insert into notifications(user_id, title, body, ref) select p_user, p_title, p_body, p_ref where p_user is not null
$$;

create or replace function notify_roles(p_roles role_t[], p_title text, p_body text, p_ref text)
returns void language sql security definer set search_path = public as $$
  insert into notifications(user_id, title, body, ref)
  select id, p_title, p_body, p_ref from profiles where role = any(p_roles) and coalesce(active, true)
$$;

create or replace function wallet_add(p_promoter uuid, p_delta numeric, p_reason text, p_ref text)
returns void language plpgsql security definer set search_path = public as $$
begin
  update profiles set wallet_balance = coalesce(wallet_balance, 0) + p_delta where id = p_promoter;
  insert into audit_log(actor, action, entity, entity_id, data)
  values (me(), 'wallet_change', 'profiles', p_promoter::text,
          jsonb_build_object('delta', p_delta, 'reason', p_reason, 'ref', p_ref));
end $$;

-- Profiles: accountant may only touch money fields; audit money changes
create or replace function profiles_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;       -- SQL editor / service role
  if has_role('accountant') and not has_role('admin','hr') then
    if (new.full_name, new.phone, new.role, new.active, new.auth_user_id, new.shifts, new.supervisor_id)
       is distinct from (old.full_name, old.phone, old.role, old.active, old.auth_user_id, old.shifts, old.supervisor_id) then
      raise exception 'ACCOUNTANT_MONEY_FIELDS_ONLY';
    end if;
  end if;
  if new.role is distinct from old.role and not has_role('admin') then
    raise exception 'ONLY_ADMIN_CHANGES_ROLES';
  end if;
  if (new.wallet_balance, new.advance_limit) is distinct from (old.wallet_balance, old.advance_limit) then
    insert into audit_log(actor, action, entity, entity_id, data)
    values (me(), 'money_fields_update', 'profiles', new.id::text, jsonb_build_object(
      'wallet_old', old.wallet_balance, 'wallet_new', new.wallet_balance,
      'limit_old', old.advance_limit, 'limit_new', new.advance_limit));
  end if;
  return new;
end $$;
drop trigger if exists t_profiles_guard on profiles;
create trigger t_profiles_guard before update on profiles for each row execute function profiles_guard();

-- Advances: valid transitions + stamp + notify promoter
create or replace function advances_status() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is not distinct from old.status then return new; end if;
  if not ((old.status = 'pending' and new.status in ('approved','rejected'))
       or (old.status = 'approved' and new.status in ('paid','rejected'))
       or (old.status = 'paid' and new.status = 'repaid')) then
    raise exception 'INVALID_TRANSITION % -> %', old.status, new.status;
  end if;
  if new.status in ('approved','rejected') then new.decided_by := me(); new.decided_at := now(); end if;
  if new.status = 'paid' then new.paid_at := now(); end if;
  perform notify_user(new.promoter_id,
    case new.status when 'approved' then 'تمت الموافقة على السلفة'
                    when 'rejected' then 'تم رفض طلب السلفة'
                    when 'paid' then 'تم صرف السلفة'
                    else 'تحديث على السلفة' end,
    new.amount::text || ' ' || setting('currency','ر.ي') || coalesce(' — ' || new.reject_reason, ''),
    'advance:' || new.id);
  return new;
end $$;
drop trigger if exists t_advances_status on advances;
create trigger t_advances_status before update on advances for each row execute function advances_status();

-- Payouts: completed => wallet decreases (once). Notify promoter.
create or replace function payouts_status() returns trigger language plpgsql security definer set search_path = public as $$
declare v_bal numeric;
begin
  if new.status is not distinct from old.status then return new; end if;
  if old.status <> 'pending' then raise exception 'PAYOUT_ALREADY_DECIDED'; end if;
  if new.status not in ('completed','rejected') then raise exception 'INVALID_STATUS'; end if;
  new.decided_by := me(); new.decided_at := now();
  if new.status = 'completed' then
    select wallet_balance into v_bal from profiles where id = new.promoter_id for update;
    if coalesce(v_bal, 0) < new.amount then raise exception 'INSUFFICIENT_BALANCE'; end if;
    perform wallet_add(new.promoter_id, -new.amount, 'payout', new.id::text);
  end if;
  perform notify_user(new.promoter_id,
    case when new.status = 'completed' then 'تم تنفيذ طلب السحب' else 'تم رفض طلب السحب' end,
    new.amount::text || ' ' || setting('currency','ر.ي') || coalesce(' — ' || new.reference_no, '') || coalesce(' — ' || new.admin_notes, ''),
    'payout:' || new.id);
  return new;
end $$;
drop trigger if exists t_payouts_status on payout_requests;
create trigger t_payouts_status before update on payout_requests for each row execute function payouts_status();

-- Company transfers: money sent (-) or credited (+)
create or replace function transfers_wallet() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.created_by := coalesce(new.created_by, me());
  if new.status = 'completed' then
    perform wallet_add(new.promoter_id,
      case when new.type = 'company_deposit' then new.amount else -new.amount end,
      new.type, new.id::text);
    perform notify_user(new.promoter_id,
      case when new.type = 'company_deposit' then 'إيداع في محفظتك' else 'حوالة صادرة من الشركة' end,
      new.title || ' — ' || new.amount::text || ' ' || setting('currency','ر.ي'), 'transfer:' || new.id);
  end if;
  return new;
end $$;
drop trigger if exists t_transfers_wallet on company_transfers;
create trigger t_transfers_wallet before insert on company_transfers for each row execute function transfers_wallet();

-- Payroll: draft -> approved -> paid ; paid credits wallet with net
create or replace function payroll_status() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is not distinct from old.status then return new; end if;
  if not ((old.status = 'draft' and new.status = 'approved') or (old.status = 'approved' and new.status in ('paid','draft'))) then
    raise exception 'INVALID_TRANSITION % -> %', old.status, new.status;
  end if;
  if new.status = 'paid' then
    perform wallet_add(new.promoter_id, coalesce(new.net, 0), 'payroll', new.id::text);
  end if;
  if new.status in ('approved','paid') then
    perform notify_user(new.promoter_id,
      case when new.status = 'paid' then 'تم إيداع الراتب في محفظتك' else 'كشف الراتب جاهز' end,
      to_char(new.month, 'YYYY-MM') || ' — ' || coalesce(new.net, 0)::text || ' ' || setting('currency','ر.ي'),
      'payroll:' || new.id);
  end if;
  return new;
end $$;
drop trigger if exists t_payroll_status on payroll;
create trigger t_payroll_status before update on payroll for each row execute function payroll_status();

-- Requests / objections / reports: notify promoter on status change
create or replace function requests_status() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform notify_user(new.promoter_id, 'تحديث حالة طلب البضاعة',
      coalesce(new.po_number || ' — ', '') || new.status || coalesce(' — ' || new.status_note, ''), 'request:' || new.id);
  end if;
  return new;
end $$;
drop trigger if exists t_requests_status on product_requests;
create trigger t_requests_status after update on product_requests for each row execute function requests_status();

create or replace function objections_status() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform notify_user(new.promoter_id, 'رد على الاعتراض المالي', new.title || coalesce(' — ' || new.admin_reply, ''), 'objection:' || new.id);
  end if;
  return new;
end $$;
drop trigger if exists t_objections_status on financial_objections;
create trigger t_objections_status after update on financial_objections for each row execute function objections_status();

-- ---------------------------------------------------------------------
-- 17. Geo / time helpers
-- ---------------------------------------------------------------------
create or replace function haversine_distance(lat1 double precision, lon1 double precision, lat2 double precision, lon2 double precision)
returns double precision language plpgsql immutable as $$
declare
  r double precision := 6371000;
  dlat double precision := radians(lat2 - lat1);
  dlon double precision := radians(lon2 - lon1);
  a double precision;
begin
  a := sin(dlat/2)^2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon/2)^2;
  return r * 2 * atan2(sqrt(a), sqrt(1-a));
end $$;

create or replace function local_ts(p timestamptz) returns timestamp
language sql stable security definer set search_path = public as $$
  select p at time zone setting('timezone', 'Asia/Aden')
$$;

-- ---------------------------------------------------------------------
-- 18. sync_push(batch) — the only write path for promoters (SPEC §7)
-- ---------------------------------------------------------------------
-- batch = [{tbl, op:'upsert', payload:{...}}]; returns [{id, ok, error?}]
-- Error codes are stable strings mapped to Arabic messages in the app.
create or replace function sync_push(batch jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  item jsonb; p jsonb; v_tbl text; v_id uuid;
  v_me uuid := me();
  v_now timestamptz := now();
  v_res jsonb := '[]'::jsonb;
  v_err text;
  v_flags text[];
  v_drift boolean;
  v_prof profiles%rowtype;
  v_sm supermarkets%rowtype;
  v_row record;
  v_dist double precision;
  v_shift jsonb; v_start time; v_grace int; v_in_local timestamp; v_late_min int;
  v_limit numeric; v_outstanding numeric; v_count int; v_basic numeric; v_pending numeric;
  v_total numeric; v_it jsonb; v_price numeric; v_pname text; v_n int;
  v_status text; v_lock_h int;
begin
  if v_me is null then raise exception 'NOT_LINKED'; end if;
  select * into v_prof from profiles where id = v_me;
  if v_prof.role <> 'promoter' then raise exception 'NOT_PROMOTER'; end if;
  if jsonb_typeof(batch) <> 'array' or jsonb_array_length(batch) > 50 then raise exception 'BAD_BATCH'; end if;

  for item in select * from jsonb_array_elements(batch) loop
    v_tbl := item->>'tbl';
    p := item->'payload';
    v_id := null;
    v_err := null;
    v_flags := array[]::text[];
    begin
      v_id := (p->>'id')::uuid;
      -- device clock check: _sent_at is the device clock at push time
      v_drift := (p ? '_sent_at') and abs(extract(epoch from (v_now - (p->>'_sent_at')::timestamptz))) > 300;
      if v_drift then v_flags := array_append(v_flags, 'clock_drift'::text); end if;

      -- ============ ATTENDANCE ============
      if v_tbl = 'attendance' then
        select * into v_row from attendance where id = v_id;
        if found and v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;

        if not found then
          -- ---- sign in ----
          if exists (select 1 from attendance where promoter_id = v_me and status = 'open') then
            raise exception 'ALREADY_OPEN';
          end if;
          select s.* into v_sm from supermarkets s
            join assignments a on a.supermarket_id = s.id and a.promoter_id = v_me and a.active
           where s.id = (p->>'supermarket_id')::uuid and s.active;
          if not found then raise exception 'NOT_ASSIGNED'; end if;

          if (p->>'in_lat') is null then
            v_flags := array_append(v_flags, 'no_gps'::text);
          else
            v_dist := haversine_distance((p->>'in_lat')::float8, (p->>'in_lng')::float8, v_sm.lat, v_sm.lng);
            if v_dist > coalesce(v_sm.radius_m, setting('geofence_radius_m','150')::int) then
              if coalesce((p->>'in_offline')::boolean, false) then
                v_flags := array_append(v_flags, 'out_of_range_offline:' || round(v_dist)::text || 'm');
              else
                raise exception 'OUT_OF_RANGE';
              end if;
            end if;
          end if;
          if coalesce((p->>'mocked')::boolean, false) then v_flags := array_append(v_flags, 'mock_location'::text); end if;

          -- lateness vs. the chosen shift (local time zone)
          select s into v_shift from jsonb_array_elements(coalesce(v_prof.shifts, '[]'::jsonb)) s
           where (s->>'idx')::int = coalesce((p->>'shift_idx')::int, 1) limit 1;
          v_start := coalesce((v_shift->>'start')::time,
                              (select shift_start from assignments where promoter_id = v_me and supermarket_id = v_sm.id),
                              '09:00'::time);
          v_grace := coalesce(v_prof.late_grace_min, setting('late_grace_minutes','15')::int);
          v_in_local := local_ts((p->>'in_client_time')::timestamptz);
          v_late_min := greatest(0, floor(extract(epoch from (v_in_local::time - v_start)) / 60)::int);
          if v_late_min > 12 * 60 then v_late_min := 0; end if;   -- signed in before a shift that starts later / overnight

          insert into attendance(id, promoter_id, supermarket_id, shift_idx, in_client_time, in_received_at,
                                 in_lat, in_lng, in_offline, status, late, late_minutes, flagged, flag_reason, selfie_url)
          values (v_id, v_me, v_sm.id, coalesce((p->>'shift_idx')::int, 1), (p->>'in_client_time')::timestamptz, v_now,
                  (p->>'in_lat')::float8, (p->>'in_lng')::float8, coalesce((p->>'in_offline')::boolean, false),
                  'open', v_late_min > v_grace, v_late_min, cardinality(v_flags) > 0,
                  nullif(array_to_string(v_flags, ';'), ''), p->>'selfie_url');
          select * into v_row from attendance where id = v_id;
          v_flags := array[]::text[];
        end if;

        -- ---- sign out (same payload may carry both) ----
        if (p->>'out_client_time') is not null and v_row.out_client_time is null then
          if (p->>'out_client_time')::timestamptz < v_row.in_client_time then raise exception 'BAD_TIME'; end if;
          select * into v_sm from supermarkets where id = v_row.supermarket_id;
          if (p->>'out_lat') is not null and v_sm.id is not null then
            v_dist := haversine_distance((p->>'out_lat')::float8, (p->>'out_lng')::float8, v_sm.lat, v_sm.lng);
            if v_dist > coalesce(v_sm.radius_m, 150) then v_flags := array_append(v_flags, 'out_checkout_range:' || round(v_dist)::text || 'm'); end if;
          end if;
          if v_row.status = 'incomplete' then v_flags := array_append(v_flags, 'late_signout_sync'::text); end if;
          update attendance set
            out_client_time = (p->>'out_client_time')::timestamptz,
            out_received_at = v_now,
            out_lat = (p->>'out_lat')::float8,
            out_lng = (p->>'out_lng')::float8,
            minutes = round(extract(epoch from ((p->>'out_client_time')::timestamptz - in_client_time)) / 60),
            status = 'closed',
            flagged = flagged or cardinality(v_flags) > 0,
            flag_reason = nullif(concat_ws(';', flag_reason, nullif(array_to_string(v_flags, ';'), '')), '')
          where id = v_id;
        end if;

      -- ============ SALES REPORT (items + photos embedded) ============
      elsif v_tbl = 'sales_reports' then
        select * into v_row from sales_reports where id = v_id;
        if found then
          if v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;
          v_lock_h := setting('report_edit_lock_hours','24')::int;
          if v_row.status <> 'submitted' or v_row.received_at < v_now - make_interval(hours => v_lock_h) then
            raise exception 'LOCKED';
          end if;
        end if;
        if (p->>'supermarket_id') is not null and not exists (
             select 1 from assignments where promoter_id = v_me and supermarket_id = (p->>'supermarket_id')::uuid) then
          raise exception 'NOT_ASSIGNED';
        end if;
        if jsonb_array_length(coalesce(p->'items','[]'::jsonb)) = 0 then raise exception 'NO_ITEMS'; end if;

        insert into sales_reports(id, promoter_id, supermarket_id, report_date, notes, status, client_time, received_at)
        values (v_id, v_me, (p->>'supermarket_id')::uuid, coalesce((p->>'report_date')::date, local_ts(v_now)::date),
                p->>'notes', 'submitted', (p->>'client_time')::timestamptz, v_now)
        on conflict (id) do update set supermarket_id = excluded.supermarket_id, notes = excluded.notes,
                                       report_date = excluded.report_date;

        delete from sales_items where report_id = v_id;
        v_total := 0;
        for v_it in select * from jsonb_array_elements(p->'items') loop
          if coalesce((v_it->>'qty')::int, 0) <= 0 then continue; end if;
          select price, name into v_price, v_pname from products where id = (v_it->>'product_id')::uuid;
          if not found then raise exception 'UNKNOWN_PRODUCT'; end if;
          insert into sales_items(report_id, product_id, product_name, qty, unit_price)
          values (v_id, (v_it->>'product_id')::uuid, v_pname, (v_it->>'qty')::int, v_price);   -- price from server
          v_total := v_total + v_price * (v_it->>'qty')::int;
        end loop;
        update sales_reports set total = v_total where id = v_id;

        -- photos removed while editing
        delete from report_photos where report_id = v_id
           and id::text not in (select x->>'id' from jsonb_array_elements(coalesce(p->'photos','[]'::jsonb)) x);
        for v_it in select * from jsonb_array_elements(coalesce(p->'photos','[]'::jsonb)) loop
          if split_part(v_it->>'path', '/', 1) <> v_me::text then raise exception 'BAD_PATH'; end if;
          insert into report_photos(id, report_id, url) values ((v_it->>'id')::uuid, v_id, v_it->>'path')
          on conflict (id) do nothing;
        end loop;

      -- ============ PRODUCT REQUEST (items + attachments embedded) ============
      elsif v_tbl = 'product_requests' then
        select * into v_row from product_requests where id = v_id;
        if found then
          if v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;
          -- already stored: idempotent replay
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
          continue;
        end if;
        v_n := jsonb_array_length(coalesce(p->'attachments','[]'::jsonb));
        if (p->>'type') = 'formal_order' then
          if coalesce(btrim(p->>'po_number'),'') = '' or coalesce(btrim(p->>'contact_name'),'') = ''
             or coalesce(btrim(p->>'contact_phone'),'') = '' or (p->>'supermarket_id') is null or v_n = 0 then
            raise exception 'FORMAL_INCOMPLETE';
          end if;
        elsif jsonb_array_length(coalesce(p->'items','[]'::jsonb)) = 0 and coalesce(btrim(p->>'notes'),'') = '' then
          raise exception 'NO_ITEMS';
        end if;

        insert into product_requests(id, promoter_id, supermarket_id, type, priority, status, needed_by, notes,
                                     po_number, contact_name, contact_phone, client_time, received_at)
        values (v_id, v_me, (p->>'supermarket_id')::uuid,
                case when p->>'type' = 'formal_order' then 'formal_order' else 'normal' end,
                case when p->>'type' = 'formal_order' then 'high' else 'normal' end,     -- priority set by server
                'new', (p->>'needed_by')::date, p->>'notes',
                p->>'po_number', p->>'contact_name', p->>'contact_phone', (p->>'client_time')::timestamptz, v_now);

        for v_it in select * from jsonb_array_elements(coalesce(p->'items','[]'::jsonb)) loop
          if coalesce((v_it->>'qty')::int, 0) <= 0 then continue; end if;
          select name into v_pname from products where id = (v_it->>'product_id')::uuid;
          if not found then raise exception 'UNKNOWN_PRODUCT'; end if;
          insert into request_items(request_id, product_id, product_name, qty)
          values (v_id, (v_it->>'product_id')::uuid, v_pname, (v_it->>'qty')::int);
        end loop;
        for v_it in select * from jsonb_array_elements(coalesce(p->'attachments','[]'::jsonb)) loop
          if split_part(v_it->>'path', '/', 1) <> v_me::text then raise exception 'BAD_PATH'; end if;
          insert into request_attachments(id, request_id, url, kind)
          values ((v_it->>'id')::uuid, v_id, v_it->>'path', coalesce(v_it->>'kind','image'));
        end loop;

        if p->>'type' = 'formal_order' then
          perform notify_roles(array['warehouse','supervisor','admin']::role_t[], 'طلب رسمي عاجل (PO)',
            v_prof.full_name || ' — أمر شراء ' || (p->>'po_number'), 'request:' || v_id);
        else
          perform notify_roles(array['warehouse']::role_t[], 'طلب بضاعة جديد', v_prof.full_name, 'request:' || v_id);
        end if;

      -- ============ ADVANCE ============
      elsif v_tbl = 'advances' then
        select * into v_row from advances where id = v_id;
        if found then
          if v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
          continue;
        end if;
        if coalesce((p->>'amount')::numeric, 0) <= 0 then raise exception 'BAD_AMOUNT'; end if;

        if coalesce(v_prof.min_bal_for_advance, 0) > 0 and coalesce(v_prof.wallet_balance, 0) >= v_prof.min_bal_for_advance then
          raise exception 'BALANCE_SUFFICIENT';
        end if;

        select basic into v_basic from salary_structures where promoter_id = v_me;
        v_limit := coalesce(v_prof.advance_limit, setting('advance_max_pct','50')::numeric / 100 * coalesce(v_basic, 0));
        select coalesce(sum(amount), 0) into v_outstanding from advances
         where promoter_id = v_me and status in ('pending','approved','paid');
        if (p->>'amount')::numeric > v_limit - v_outstanding then raise exception 'OVER_LIMIT'; end if;

        select count(*) into v_count from advances
         where promoter_id = v_me and status <> 'rejected'
           and date_trunc('month', local_ts(received_at)) = date_trunc('month', local_ts(v_now));
        if v_count >= setting('max_advances_month','2')::int then raise exception 'MONTH_LIMIT'; end if;

        insert into advances(id, promoter_id, amount, reason, status, client_time, received_at)
        values (v_id, v_me, (p->>'amount')::numeric, p->>'reason', 'pending', (p->>'client_time')::timestamptz, v_now);
        perform notify_roles(array['accountant','admin']::role_t[], 'طلب سلفة جديد',
          v_prof.full_name || ' — ' || (p->>'amount'), 'advance:' || v_id);

      -- ============ PAYOUT REQUEST ============
      elsif v_tbl = 'payout_requests' then
        select * into v_row from payout_requests where id = v_id;
        if found then
          if v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
          continue;
        end if;
        if coalesce((p->>'amount')::numeric, 0) <= 0 then raise exception 'BAD_AMOUNT'; end if;
        if coalesce(btrim(p->>'recipient_name'),'') = '' or coalesce(btrim(p->>'account_or_phone'),'') = ''
           or coalesce(btrim(p->>'category'),'') = '' or coalesce(btrim(p->>'sub_channel'),'') = '' then
          raise exception 'MISSING_FIELDS';
        end if;
        select coalesce(sum(amount), 0) into v_pending from payout_requests where promoter_id = v_me and status = 'pending';
        if (p->>'amount')::numeric > coalesce(v_prof.wallet_balance, 0) - v_pending then raise exception 'INSUFFICIENT_BALANCE'; end if;

        insert into payout_requests(id, promoter_id, category, sub_channel, recipient_name, account_or_phone, amount, notes, status, client_time)
        values (v_id, v_me, p->>'category', p->>'sub_channel', p->>'recipient_name', p->>'account_or_phone',
                (p->>'amount')::numeric, p->>'notes', 'pending', (p->>'client_time')::timestamptz);
        perform notify_roles(array['accountant','admin']::role_t[], 'طلب سحب من المحفظة',
          v_prof.full_name || ' — ' || (p->>'amount') || ' عبر ' || (p->>'sub_channel'), 'payout:' || v_id);

      -- ============ FINANCIAL OBJECTION ============
      elsif v_tbl = 'financial_objections' then
        select * into v_row from financial_objections where id = v_id;
        if found then
          if v_row.promoter_id <> v_me then raise exception 'FORBIDDEN'; end if;
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
          continue;
        end if;
        if coalesce(btrim(p->>'title'),'') = '' or coalesce(btrim(p->>'reason'),'') = '' then raise exception 'MISSING_FIELDS'; end if;
        insert into financial_objections(id, promoter_id, category, month, title, amount, reason, payroll_id, status, client_time)
        values (v_id, v_me, coalesce(p->>'category','استفسار عام'), coalesce(p->>'month', to_char(local_ts(v_now),'YYYY-MM')),
                p->>'title', (p->>'amount')::numeric, p->>'reason', (p->>'payroll_id')::uuid, 'pending', (p->>'client_time')::timestamptz);
        perform notify_roles(array['accountant','hr','admin']::role_t[], 'اعتراض مالي جديد',
          v_prof.full_name || ' — ' || (p->>'title'), 'objection:' || v_id);

      -- ============ NOTIFICATION READ ============
      elsif v_tbl = 'notifications' then
        update notifications set read = true where id = v_id and user_id = v_me;

      else
        raise exception 'UNKNOWN_TABLE';
      end if;

      v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
    exception when others then
      -- business errors are UPPER_CASE codes; everything else is reported generically
      v_err := case when SQLERRM ~ '^[A-Z_]+$' then SQLERRM else 'SERVER_ERROR: ' || left(SQLERRM, 200) end;
      v_res := v_res || jsonb_build_object('id', coalesce(v_id::text, p->>'id'), 'ok', false, 'error', v_err);
    end;
  end loop;
  return v_res;
end $$;

revoke all on function sync_push(jsonb) from anon, public;
grant execute on function sync_push(jsonb) to authenticated;

-- Promoter clears the "must change password" flag after changing it in Auth
create or replace function mark_password_changed() returns void
language sql security definer set search_path = public as $$
  update profiles set must_change_password = false where id = me()
$$;
revoke all on function mark_password_changed() from anon, public;
grant execute on function mark_password_changed() to authenticated;

-- ---------------------------------------------------------------------
-- 19. Payroll generation (SPEC §8) — accountant / admin
-- ---------------------------------------------------------------------
create or replace function payroll_generate(p_month date)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_p record; v_s salary_structures%rowtype; v_pay payroll%rowtype;
  v_start date := date_trunc('month', p_month)::date;
  v_end date := (date_trunc('month', p_month) + interval '1 month')::date;
  v_sales numeric; v_comm numeric; v_days int; v_absent int; v_late int;
  v_ded numeric; v_adv numeric; v_net numeric; v_count int := 0; v_skipped int := 0;
  v_pid uuid;
begin
  if not has_role('accountant','admin') then raise exception 'FORBIDDEN'; end if;

  for v_p in select id from profiles where role = 'promoter' and coalesce(active, true) loop
    select * into v_s from salary_structures where promoter_id = v_p.id;
    if not found then v_skipped := v_skipped + 1; continue; end if;

    select * into v_pay from payroll where promoter_id = v_p.id and month = v_start;
    if found and v_pay.status <> 'draft' then v_skipped := v_skipped + 1; continue; end if;   -- never touch approved/paid
    v_pid := coalesce(v_pay.id, uuid_generate_v4());

    select coalesce(sum(total), 0) into v_sales from sales_reports
     where promoter_id = v_p.id and report_date >= v_start and report_date < v_end and status <> 'rejected';
    v_comm := round(coalesce(v_s.commission_rate, 0) * v_sales, 2);

    select count(distinct local_ts(in_client_time)::date) into v_days from attendance
     where promoter_id = v_p.id and status = 'closed'
       and local_ts(in_client_time)::date >= v_start and local_ts(in_client_time)::date < v_end;
    v_absent := greatest(0, coalesce(v_s.working_days, 26) - v_days);

    select count(*) into v_late from attendance
     where promoter_id = v_p.id and late
       and local_ts(in_client_time)::date >= v_start and local_ts(in_client_time)::date < v_end;

    v_ded := v_absent * coalesce(v_s.absence_deduction_per_day, 0) + v_late * coalesce(v_s.late_penalty, 0);

    -- paid advances not yet repaid, or already linked to THIS draft (regeneration-safe)
    update advances set status = 'repaid', repaid_in_payroll = v_pid
     where promoter_id = v_p.id and status = 'paid';
    select coalesce(sum(amount), 0) into v_adv from advances where repaid_in_payroll = v_pid;

    v_net := coalesce(v_s.basic, 0) + v_comm + coalesce(v_s.allowances, 0) - v_ded - v_adv;

    insert into payroll(id, promoter_id, month, basic, commission, allowances, deductions, advances_deducted, net, status, detail)
    values (v_pid, v_p.id, v_start, v_s.basic, v_comm, v_s.allowances, v_ded, v_adv, v_net, 'draft',
      jsonb_build_object('basic', v_s.basic, 'sales_total', v_sales, 'commission_rate', v_s.commission_rate,
        'commission', v_comm, 'allowances', v_s.allowances, 'working_days', v_s.working_days,
        'attended_days', v_days, 'absent_days', v_absent,
        'absence_deduction', v_absent * coalesce(v_s.absence_deduction_per_day, 0),
        'late_count', v_late, 'late_deduction', v_late * coalesce(v_s.late_penalty, 0),
        'total_deductions', v_ded, 'advances_deducted', v_adv, 'net', v_net))
    on conflict (promoter_id, month) do update set
      basic = excluded.basic, commission = excluded.commission, allowances = excluded.allowances,
      deductions = excluded.deductions, advances_deducted = excluded.advances_deducted,
      net = excluded.net, detail = excluded.detail;
    v_count := v_count + 1;
  end loop;

  return jsonb_build_object('success', true, 'promoters_processed', v_count, 'skipped', v_skipped);
end $$;
revoke all on function payroll_generate(date) from anon, public;
grant execute on function payroll_generate(date) to authenticated;

-- ---------------------------------------------------------------------
-- 20. Scheduled jobs (SPEC T13) — enable pg_cron in Dashboard > Database > Extensions
-- ---------------------------------------------------------------------
create or replace function cron_close_forgotten_attendance() returns void
language plpgsql security definer set search_path = public as $$
begin
  update attendance set status = 'incomplete', flagged = true,
         flag_reason = concat_ws(';', flag_reason, 'forgot_signout')
   where status = 'open'
     and in_client_time < now() - make_interval(hours => setting('forgot_signout_hours','18')::int);
end $$;

create or replace function cron_remind_missing_sales_reports() returns void
language plpgsql security definer set search_path = public as $$
begin
  insert into notifications(user_id, title, body, ref)
  select distinct a.promoter_id, 'تذكير: تقرير المبيعات اليومي',
         'لم يتم إرسال تقرير مبيعات اليوم بعد. يرجى إرساله قبل نهاية الدوام.', 'sales_report_reminder'
    from attendance a
   where local_ts(a.in_client_time)::date = local_ts(now())::date
     and not exists (select 1 from sales_reports s where s.promoter_id = a.promoter_id
                      and s.report_date = local_ts(now())::date);
end $$;

do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.unschedule(jobid) from cron.job where jobname in ('cl-close-attendance','cl-remind-sales');
    perform cron.schedule('cl-close-attendance', '0 * * * *', 'select cron_close_forgotten_attendance()');
    perform cron.schedule('cl-remind-sales', '0 15 * * *', 'select cron_remind_missing_sales_reports()'); -- 15:00 UTC = 18:00 Aden
  end if;
end $$;

-- ---------------------------------------------------------------------
-- 21. Storage buckets (private). Path = <profile_id>/<uuid>.jpg
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public) values
  ('selfies','selfies',false), ('reports','reports',false), ('orders','orders',false)
on conflict (id) do update set public = false;

drop policy if exists "storage_promoter_selfies" on storage.objects;
drop policy if exists "storage_promoter_reports" on storage.objects;
drop policy if exists "storage_promoter_orders" on storage.objects;
drop policy if exists cl_storage_insert_own on storage.objects;
drop policy if exists cl_storage_update_own on storage.objects;
drop policy if exists cl_storage_read on storage.objects;

create policy cl_storage_insert_own on storage.objects for insert to authenticated
  with check (bucket_id in ('selfies','reports','orders') and (storage.foldername(name))[1] = me()::text);
create policy cl_storage_update_own on storage.objects for update to authenticated
  using (bucket_id in ('selfies','reports','orders') and (storage.foldername(name))[1] = me()::text);
create policy cl_storage_read on storage.objects for select to authenticated
  using (bucket_id in ('selfies','reports','orders')
         and ((storage.foldername(name))[1] = me()::text or can_see_promoter(((storage.foldername(name))[1])::uuid)));

-- ---------------------------------------------------------------------
-- 22. Seed master data (only if empty)
-- ---------------------------------------------------------------------
insert into supermarkets (id, name, chain, city, lat, lng) values
  ('d3b07384-d113-494b-9c8e-0123456789ab', 'سوبرماركت بن داود - فرع حدة', 'بن داود', 'صنعاء', 15.3265, 44.1852),
  ('e4c18495-e224-4a5c-ad9f-1234567890bc', 'مركز الجندول التجاري - شارع الستين', 'الجندول', 'صنعاء', 15.3412, 44.1720),
  ('f5d29506-f335-4b6d-be0a-2345678901cd', 'هايبر شاهر - الصافية', 'شاهر', 'صنعاء', 15.3520, 44.2050),
  ('a6e30617-a446-4c7e-cf1b-3456789012de', 'كارفور - شارع الزبيري', 'كارفور', 'صنعاء', 15.3580, 44.1980)
on conflict (id) do nothing;

insert into products (name, sku, price, unit)
select * from (values
  ('بخاخ كلين لايف المتعدد 750 مل', 'CL-SPR-750', 3500.00, 'كرتون (12 حبة)'),
  ('غسيل أرضيات كلين لايف بروبيوتيك 1 لتر', 'CL-FLR-1L', 4800.00, 'كرتون (8 حبات)'),
  ('كبسولات غسيل إيكو كلين لايف 40 كبسولة', 'CL-CAP-40', 6500.00, 'كرتون (6 علب)'),
  ('رغوة معقم يدين طبيعي 250 مل', 'CL-SAN-250', 1800.00, 'كرتون (24 حبة)'),
  ('جل غسيل أطباق عضوي 500 مل', 'CL-DSH-500', 2400.00, 'كرتون (12 حبة)')
) v(name, sku, price, unit)
where not exists (select 1 from products);

-- =====================================================================
-- 99. FIRST ADMIN (run once, manually)
-- =====================================================================
-- 1) Dashboard > Authentication > Users > "Add user": e-mail + password,
--    tick "Auto Confirm User".
-- 2) Then run (replace the e-mail):
--
--   insert into profiles (full_name, role, email, auth_user_id)
--   select 'مدير النظام', 'admin', u.email, u.id from auth.users u
--   where u.email = 'admin@example.com'
--   on conflict (auth_user_id) do nothing;
--
-- All other accounts (promoters & staff) are created from the admin
-- portal, which calls the Edge Function `admin-users`.
-- Existing v1 promoter profiles have no login yet: open each one in the
-- portal and press "تعيين كلمة مرور / إنشاء دخول".
-- =====================================================================
