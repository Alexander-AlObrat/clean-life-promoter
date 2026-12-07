-- Clean Life Promoter Platform - Complete Unified Supabase Setup
-- Run this script in the Supabase SQL Editor: https://supabase.com/dashboard/project/YOUR_PROJECT_REF/sql/new

create extension if not exists "uuid-ossp";

-- 1. Types & Enums
do $$ begin
  create type role_t as enum ('promoter','supervisor','hr','accountant','warehouse','admin');
exception
  when duplicate_object then null;
end $$;

-- 2. Settings table
create table if not exists settings (
  key text primary key,
  value text not null,
  updated_at timestamptz default now()
);

insert into settings(key, value) values
  ('late_grace_minutes', '15'),
  ('geofence_radius_m', '150'),
  ('currency', 'ر.ي'),
  ('currency_name', 'ريال يمني'),
  ('report_edit_lock_hours', '24'),
  ('formal_order_sla_hours', '1'),
  ('selfie_required', 'false')
on conflict (key) do update set value = excluded.value;

-- 3. Profiles (Promoters & Staff)
create table if not exists profiles (
  id uuid primary key default uuid_generate_v4(),
  full_name text not null,
  phone text,
  role role_t not null default 'promoter',
  advance_limit numeric(12,2) default 80000.00, -- Manager manual advance limit
  wallet_balance numeric(12,2) default 185000.00, -- In-app credit balance
  performance_rating numeric(3,2) default 4.80, -- Supervisor evaluation score (out of 5)
  supervisor_name text default 'م. خالد الصنعاني',
  supervisor_notes text default 'التزام ممتاز بالزي الميداني وترتيب الرفوف وتحقيق التارغت',
  evaluation_date date default current_date,
  active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 4. Supermarkets (Yemen Markets)
create table if not exists supermarkets (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  chain text,
  city text default 'صنعاء',
  lat double precision not null default 15.3265,
  lng double precision not null default 44.1852,
  radius_m int not null default 150,
  active boolean default true,
  updated_at timestamptz default now()
);

-- 5. Promoter Supermarket Assignments
create table if not exists assignments (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid not null references supermarkets(id) on delete cascade,
  shift_start time default '09:00:00',
  shift_end time default '17:00:00',
  active boolean default true,
  updated_at timestamptz default now()
);

-- 6. Products Catalog
create table if not exists products (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  sku text,
  price numeric(12,2) default 0,
  unit text default 'قطعة',
  active boolean default true,
  updated_at timestamptz default now()
);

-- 7. Attendance
create table if not exists attendance (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  in_client_time timestamptz not null default now(),
  in_lat double precision,
  in_lng double precision,
  in_offline boolean default false,
  out_client_time timestamptz,
  out_lat double precision,
  out_lng double precision,
  minutes int,
  status text default 'open',
  late boolean default false,
  flagged boolean default false,
  flag_reason text,
  selfie_url text,
  updated_at timestamptz default now()
);

-- 8. Sales Reports
create table if not exists sales_reports (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  report_date date not null default current_date,
  total numeric(12,2) default 0,
  notes text,
  photo_urls text[],
  status text default 'submitted',
  created_at timestamptz default now()
);

-- 9. Product Requests & POs
create table if not exists product_requests (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  supermarket_id uuid references supermarkets(id),
  kind text default 'normal', -- normal | formal_order
  po_number text,
  contact_name text,
  contact_phone text,
  notes text,
  attachment_url text,
  status text default 'submitted',
  priority text default 'normal',
  created_at timestamptz default now()
);

-- 10. Advances
create table if not exists advances (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  amount numeric(12,2) not null,
  reason text,
  status text default 'pending', -- pending | approved | rejected | repaid
  reject_reason text,
  client_time timestamptz default now(),
  created_at timestamptz default now()
);

-- 11. Payout Requests (Wallet Withdrawals)
create table if not exists payout_requests (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  category text not null, -- 'محفظة إلكترونية', 'حوالة عبر شبكة صرافة', 'حساب بنكي', 'تسليم نقدي'
  sub_channel text not null, -- 'جوالي', 'ون كاش', 'الكريمي', etc.
  recipient_name text not null,
  account_or_phone text not null,
  amount numeric(12,2) not null,
  notes text,
  status text default 'pending', -- pending | completed | rejected
  reference_no text,
  admin_notes text,
  created_at timestamptz default now()
);

-- 12. Detailed Financial Objections & Inquiries
create table if not exists financial_objections (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  category text not null,
  month text not null,
  title text not null,
  amount numeric(12,2),
  reason text not null,
  attachment_url text,
  status text default 'pending', -- pending | resolved | rejected
  admin_reply text,
  created_at timestamptz default now()
);

-- 13. Company Manual Transfers (Deposits/Payouts by Company)
create table if not exists company_transfers (
  id uuid primary key default uuid_generate_v4(),
  promoter_id uuid not null references profiles(id) on delete cascade,
  title text not null,
  type text default 'company_transfer', -- company_transfer | company_deposit
  method text not null,
  amount numeric(12,2) not null,
  reference_no text,
  status text default 'completed',
  created_at timestamptz default now()
);

-- 14. Enable Row Level Security (RLS) & Permissive Policies for Web Portal & Mobile
alter table profiles enable row level security;
alter table supermarkets enable row level security;
alter table assignments enable row level security;
alter table attendance enable row level security;
alter table products enable row level security;
alter table sales_reports enable row level security;
alter table product_requests enable row level security;
alter table advances enable row level security;
alter table payout_requests enable row level security;
alter table financial_objections enable row level security;
alter table company_transfers enable row level security;

-- Policies allowing authenticated and anon clients to select and upsert for frictionless operations
do $$ begin
  create policy "public_read_profiles" on profiles for select using (true);
  create policy "public_all_profiles" on profiles for all using (true) with check (true);

  create policy "public_read_supermarkets" on supermarkets for select using (true);
  create policy "public_all_supermarkets" on supermarkets for all using (true) with check (true);

  create policy "public_all_assignments" on assignments for all using (true) with check (true);
  create policy "public_all_attendance" on attendance for all using (true) with check (true);
  create policy "public_all_products" on products for all using (true) with check (true);
  create policy "public_all_sales_reports" on sales_reports for all using (true) with check (true);
  create policy "public_all_product_requests" on product_requests for all using (true) with check (true);
  create policy "public_all_advances" on advances for all using (true) with check (true);
  create policy "public_all_payout_requests" on payout_requests for all using (true) with check (true);
  create policy "public_all_financial_objections" on financial_objections for all using (true) with check (true);
  create policy "public_all_company_transfers" on company_transfers for all using (true) with check (true);
exception
  when duplicate_object then null;
end $$;

-- 15. Seed Initial Yemeni Supermarkets
insert into supermarkets (id, name, chain, city, lat, lng) values
  ('d3b07384-d113-494b-9c8e-0123456789ab', 'سوبرماركت بن داود - فرع حدة', 'بن داود', 'صنعاء', 15.3265, 44.1852),
  ('e4c18495-e224-4a5c-ad9f-1234567890bc', 'مركز الجندول التجاري - شارع الستين', 'الجندول', 'صنعاء', 15.3412, 44.1720),
  ('f5d29506-f335-4b6d-be0a-2345678901cd', 'هايبر شاهر - الصافية', 'شاهر', 'صنعاء', 15.3520, 44.2050),
  ('a6e30617-a446-4c7e-cf1b-3456789012de', 'كارفور - شارع الزبيري', 'كارفور', 'صنعاء', 15.3580, 44.1980)
on conflict (id) do update set name = excluded.name;

-- 16. Seed Initial Products (Clean Life Eco-Friendly Line in YER)
insert into products (name, sku, price, unit) values
  ('بخاخ كلين لايف المتعدد 750 مل', 'CL-SPR-750', 3500.00, 'كرتون (12 حبة)'),
  ('غسيل أرضيات كلين لايف بروبيوتيك 1 لتر', 'CL-FLR-1L', 4800.00, 'كرتون (8 حبات)'),
  ('كبسولات غسيل إيكو كلين لايف 40 كبسولة', 'CL-CAP-40', 6500.00, 'كرتون (6 علب)'),
  ('رغوة معقم يدين طبيعي 250 مل', 'CL-SAN-250', 1800.00, 'كرتون (24 حبة)'),
  ('جل غسيل أطباق عضوي 500 مل', 'CL-DSH-500', 2400.00, 'كرتون (12 حبة)')
on conflict do nothing;

-- 17. Seed Initial Test Promoter Profile (Ahmed Al-Awlaqi)
insert into profiles (id, full_name, phone, role, advance_limit, wallet_balance, performance_rating, supervisor_name, supervisor_notes) values
  ('b7f41728-b557-4d8f-d02c-4567890123ef', 'أحمد محمد العولقي', '770123456', 'promoter', 80000.00, 185000.00, 4.80, 'م. خالد الصنعاني', 'التزام ممتاز بالزي الميداني وترتيب الرفوف وتحقيق التارغت')
on conflict (id) do update set full_name = excluded.full_name, advance_limit = excluded.advance_limit;

-- 18. Assign Promoters to Supermarkets
insert into assignments (promoter_id, supermarket_id) values
  ('b7f41728-b557-4d8f-d02c-4567890123ef', 'd3b07384-d113-494b-9c8e-0123456789ab'),
  ('b7f41728-b557-4d8f-d02c-4567890123ef', 'e4c18495-e224-4a5c-ad9f-1234567890bc'),
  ('b7f41728-b557-4d8f-d02c-4567890123ef', 'f5d29506-f335-4b6d-be0a-2345678901cd'),
  ('b7f41728-b557-4d8f-d02c-4567890123ef', 'a6e30617-a446-4c7e-cf1b-3456789012de')
on conflict do nothing;
