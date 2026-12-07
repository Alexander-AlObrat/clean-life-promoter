-- 001_schema.sql: Promoter Platform Database Schema
create extension if not exists "uuid-ossp";

-- Role definitions
do $$ begin
  create type role_t as enum ('promoter','supervisor','hr','accountant','warehouse','admin');
exception
  when duplicate_object then null;
end $$;

-- Settings table for business rules
create table if not exists settings (
  key text primary key,
  value text not null,
  updated_at timestamptz default now()
);

insert into settings(key, value) values
  ('late_grace_minutes', '15'),
  ('geofence_radius_m', '150'),
  ('advance_max_pct', '50'),
  ('max_advances_month', '2'),
  ('report_edit_lock_hours', '24'),
  ('formal_order_sla_hours', '1'),
  ('selfie_required', 'false')
on conflict (key) do nothing;

create table if not exists profiles(
  id uuid primary key references auth.users on delete cascade,
  full_name text not null,
  phone text,
  role role_t not null default 'promoter',
  supervisor_id uuid references profiles(id),
  active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists supermarkets(
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  chain text,
  lat double precision not null,
  lng double precision not null,
  radius_m int not null default 150,
  active boolean default true,
  updated_at timestamptz default now()
);

create table if not exists assignments(
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id),
  supermarket_id uuid not null references supermarkets(id),
  shift_start time,
  shift_end time,
  active boolean default true,
  updated_at timestamptz default now()
);

create table if not exists attendance(
  id uuid primary key,
  promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id),
  in_client_time timestamptz not null,
  in_received_at timestamptz default now(),
  in_lat double precision,
  in_lng double precision,
  in_offline boolean default false,
  out_client_time timestamptz,
  out_received_at timestamptz,
  out_lat double precision,
  out_lng double precision,
  minutes int,
  status text default 'open', -- open|closed|incomplete
  late boolean default false,
  flagged boolean default false,
  flag_reason text,
  selfie_url text,
  updated_at timestamptz default now()
);

create table if not exists products(
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  sku text,
  price numeric(12,2) default 0,
  active boolean default true,
  updated_at timestamptz default now()
);

create table if not exists sales_reports(
  id uuid primary key,
  promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id),
  report_date date not null,
  total numeric(12,2) default 0,
  notes text,
  status text default 'submitted', -- submitted|reviewed|flagged|rejected
  client_time timestamptz,
  received_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists sales_items(
  id uuid primary key,
  report_id uuid not null references sales_reports(id) on delete cascade,
  product_id uuid references products(id),
  qty int not null,
  unit_price numeric(12,2) not null,
  updated_at timestamptz default now()
);

create table if not exists report_photos(
  id uuid primary key,
  report_id uuid not null references sales_reports(id) on delete cascade,
  url text,
  caption text,
  updated_at timestamptz default now()
);

create table if not exists product_requests(
  id uuid primary key,
  promoter_id uuid not null references profiles(id),
  supermarket_id uuid references supermarkets(id),
  type text not null default 'normal',            -- normal|formal_order
  priority text not null default 'normal',        -- normal|high
  status text not null default 'new',             -- new|in_review|approved|preparing|shipped|delivered|rejected
  needed_by date,
  notes text,
  po_number text,
  contact_name text,
  contact_phone text,
  assigned_to uuid references profiles(id),
  client_time timestamptz,
  received_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists request_items(
  id uuid primary key,
  request_id uuid not null references product_requests(id) on delete cascade,
  product_id uuid references products(id),
  qty int not null,
  updated_at timestamptz default now()
);

create table if not exists request_attachments(
  id uuid primary key,
  request_id uuid not null references product_requests(id) on delete cascade,
  url text,
  kind text,
  updated_at timestamptz default now()
);

create table if not exists advances(
  id uuid primary key,
  promoter_id uuid not null references profiles(id),
  amount numeric(12,2) not null,
  reason text,
  status text not null default 'pending',         -- pending|approved|rejected|paid|repaid
  decided_by uuid references profiles(id),
  decided_at timestamptz,
  reject_reason text,
  paid_at timestamptz,
  client_time timestamptz,
  received_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists salary_structures(
  promoter_id uuid primary key references profiles(id),
  basic numeric(12,2) default 0,
  commission_rate numeric(5,4) default 0,
  allowances numeric(12,2) default 0,
  late_penalty numeric(12,2) default 0,
  absence_deduction_per_day numeric(12,2) default 0,
  working_days int default 26,
  updated_at timestamptz default now()
);

create table if not exists payroll(
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id),
  month date not null,
  basic numeric(12,2),
  commission numeric(12,2),
  allowances numeric(12,2),
  deductions numeric(12,2),
  advances_deducted numeric(12,2),
  net numeric(12,2),
  status text default 'draft',                    -- draft|approved|paid
  detail jsonb,
  updated_at timestamptz default now(),
  unique(promoter_id, month)
);

create table if not exists notifications(
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id),
  title text,
  body text,
  ref text,
  read boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists device_tokens(
  user_id uuid references profiles(id),
  token text primary key
);

create table if not exists audit_log(
  id bigserial primary key,
  actor uuid,
  action text,
  entity text,
  entity_id text,
  data jsonb,
  at timestamptz default now()
);

-- keep updated_at fresh (needed by delta pull)
create or replace function touch() returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- attach touch triggers
drop trigger if exists t_touch_profiles on profiles;
create trigger t_touch_profiles before update on profiles for each row execute function touch();

drop trigger if exists t_touch_supermarkets on supermarkets;
create trigger t_touch_supermarkets before update on supermarkets for each row execute function touch();

drop trigger if exists t_touch_assignments on assignments;
create trigger t_touch_assignments before update on assignments for each row execute function touch();

drop trigger if exists t_touch_attendance on attendance;
create trigger t_touch_attendance before update on attendance for each row execute function touch();

drop trigger if exists t_touch_products on products;
create trigger t_touch_products before update on products for each row execute function touch();

drop trigger if exists t_touch_sales_reports on sales_reports;
create trigger t_touch_sales_reports before update on sales_reports for each row execute function touch();

drop trigger if exists t_touch_sales_items on sales_items;
create trigger t_touch_sales_items before update on sales_items for each row execute function touch();

drop trigger if exists t_touch_product_requests on product_requests;
create trigger t_touch_product_requests before update on product_requests for each row execute function touch();

drop trigger if exists t_touch_advances on advances;
create trigger t_touch_advances before update on advances for each row execute function touch();

drop trigger if exists t_touch_salary_structures on salary_structures;
create trigger t_touch_salary_structures before update on salary_structures for each row execute function touch();

drop trigger if exists t_touch_payroll on payroll;
create trigger t_touch_payroll before update on payroll for each row execute function touch();

-- Indexes for performance
create index if not exists idx_attendance_promoter on attendance(promoter_id, in_client_time desc);
create index if not exists idx_attendance_updated on attendance(updated_at);
create index if not exists idx_sales_promoter on sales_reports(promoter_id, report_date desc);
create index if not exists idx_sales_updated on sales_reports(updated_at);
create index if not exists idx_requests_status on product_requests(status, priority, received_at desc);
create index if not exists idx_requests_updated on product_requests(updated_at);
create index if not exists idx_advances_promoter on advances(promoter_id, status);
create index if not exists idx_advances_updated on advances(updated_at);
create index if not exists idx_notifications_user on notifications(user_id, read);
