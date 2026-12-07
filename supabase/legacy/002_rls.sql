-- 002_rls.sql: Row Level Security Policies

-- Helper functions
create or replace function my_role() returns role_t language plpgsql stable security definer as $$
declare
  r role_t;
begin
  select role into r from profiles where id = auth.uid();
  return r;
end $$;

create or replace function is_staff() returns boolean language plpgsql stable security definer as $$
begin
  return my_role() in ('supervisor', 'hr', 'accountant', 'warehouse', 'admin');
end $$;

-- Enable RLS on all tables
alter table profiles enable row level security;
alter table supermarkets enable row level security;
alter table assignments enable row level security;
alter table attendance enable row level security;
alter table products enable row level security;
alter table sales_reports enable row level security;
alter table sales_items enable row level security;
alter table report_photos enable row level security;
alter table product_requests enable row level security;
alter table request_items enable row level security;
alter table request_attachments enable row level security;
alter table advances enable row level security;
alter table salary_structures enable row level security;
alter table payroll enable row level security;
alter table notifications enable row level security;
alter table device_tokens enable row level security;
alter table audit_log enable row level security;
alter table settings enable row level security;

-- PROFILES
create policy "profiles_select_own_or_staff" on profiles for select using (
  id = auth.uid() or is_staff() or (my_role() = 'supervisor' and supervisor_id = auth.uid())
);
create policy "profiles_update_own" on profiles for update using (id = auth.uid());
create policy "profiles_staff_all" on profiles for all using (my_role() in ('hr', 'admin'));

-- SUPERMARKETS (Master data: read-only for promoters)
create policy "supermarkets_read" on supermarkets for select using (true);
create policy "supermarkets_write_staff" on supermarkets for all using (my_role() in ('admin', 'hr'));

-- PRODUCTS (Master data: read-only for promoters)
create policy "products_read" on products for select using (true);
create policy "products_write_staff" on products for all using (my_role() in ('admin', 'warehouse'));

-- ASSIGNMENTS
create policy "assignments_select" on assignments for select using (
  promoter_id = auth.uid() or is_staff()
);
create policy "assignments_write_staff" on assignments for all using (my_role() in ('admin', 'hr', 'supervisor'));

-- ATTENDANCE
create policy "attendance_promoter_select" on attendance for select using (
  promoter_id = auth.uid() or is_staff()
);
create policy "attendance_promoter_insert" on attendance for insert with check (
  promoter_id = auth.uid()
);
create policy "attendance_promoter_update" on attendance for update using (
  promoter_id = auth.uid() and status = 'open'
);
create policy "attendance_staff_all" on attendance for all using (is_staff());

-- SALES REPORTS
create policy "sales_reports_select" on sales_reports for select using (
  promoter_id = auth.uid() or is_staff()
);
create policy "sales_reports_insert" on sales_reports for insert with check (
  promoter_id = auth.uid()
);
create policy "sales_reports_update" on sales_reports for update using (
  promoter_id = auth.uid() and status = 'submitted'
);
create policy "sales_reports_staff_all" on sales_reports for all using (is_staff());

-- SALES ITEMS
create policy "sales_items_select" on sales_items for select using (
  exists (select 1 from sales_reports r where r.id = report_id and (r.promoter_id = auth.uid() or is_staff()))
);
create policy "sales_items_insert" on sales_items for insert with check (
  exists (select 1 from sales_reports r where r.id = report_id and r.promoter_id = auth.uid() and r.status = 'submitted')
);
create policy "sales_items_update" on sales_items for update using (
  exists (select 1 from sales_reports r where r.id = report_id and r.promoter_id = auth.uid() and r.status = 'submitted')
);
create policy "sales_items_staff_all" on sales_items for all using (is_staff());

-- REPORT PHOTOS
create policy "report_photos_select" on report_photos for select using (
  exists (select 1 from sales_reports r where r.id = report_id and (r.promoter_id = auth.uid() or is_staff()))
);
create policy "report_photos_insert" on report_photos for insert with check (
  exists (select 1 from sales_reports r where r.id = report_id and r.promoter_id = auth.uid())
);
create policy "report_photos_staff_all" on report_photos for all using (is_staff());

-- PRODUCT REQUESTS
create policy "product_requests_select" on product_requests for select using (
  promoter_id = auth.uid() or is_staff()
);
create policy "product_requests_insert" on product_requests for insert with check (
  promoter_id = auth.uid()
);
create policy "product_requests_update" on product_requests for update using (
  (promoter_id = auth.uid() and status in ('new', 'in_review')) or is_staff()
);

-- REQUEST ITEMS
create policy "request_items_select" on request_items for select using (
  exists (select 1 from product_requests q where q.id = request_id and (q.promoter_id = auth.uid() or is_staff()))
);
create policy "request_items_insert" on request_items for insert with check (
  exists (select 1 from product_requests q where q.id = request_id and q.promoter_id = auth.uid())
);

-- REQUEST ATTACHMENTS
create policy "request_attachments_select" on request_attachments for select using (
  exists (select 1 from product_requests q where q.id = request_id and (q.promoter_id = auth.uid() or is_staff()))
);
create policy "request_attachments_insert" on request_attachments for insert with check (
  exists (select 1 from product_requests q where q.id = request_id and q.promoter_id = auth.uid())
);

-- ADVANCES
create policy "advances_select" on advances for select using (
  promoter_id = auth.uid() or is_staff()
);
create policy "advances_insert" on advances for insert with check (
  promoter_id = auth.uid()
);
create policy "advances_update" on advances for update using (
  (promoter_id = auth.uid() and status = 'pending') or my_role() in ('accountant', 'admin', 'supervisor')
);

-- SALARY STRUCTURES (Promoter can read own)
create policy "salary_structures_select" on salary_structures for select using (
  promoter_id = auth.uid() or my_role() in ('accountant', 'hr', 'admin')
);
create policy "salary_structures_write" on salary_structures for all using (
  my_role() in ('accountant', 'hr', 'admin')
);

-- PAYROLL (Promoter can read own approved/paid)
create policy "payroll_select" on payroll for select using (
  (promoter_id = auth.uid() and status <> 'draft') or my_role() in ('accountant', 'admin', 'hr')
);
create policy "payroll_write" on payroll for all using (
  my_role() in ('accountant', 'admin')
);

-- NOTIFICATIONS
create policy "notifications_select" on notifications for select using (
  user_id = auth.uid() or is_staff()
);
create policy "notifications_update" on notifications for update using (
  user_id = auth.uid()
);

-- DEVICE TOKENS
create policy "device_tokens_own" on device_tokens for all using (
  user_id = auth.uid()
);

-- SETTINGS (Public read, admin write)
create policy "settings_select" on settings for select using (true);
create policy "settings_write" on settings for all using (my_role() = 'admin');

-- AUDIT LOG (Staff only read, insert system)
create policy "audit_log_select" on audit_log for select using (my_role() in ('admin', 'hr'));

-- STORAGE BUCKETS (Private)
insert into storage.buckets (id, name, public) values 
  ('selfies', 'selfies', false),
  ('reports', 'reports', false),
  ('orders', 'orders', false)
on conflict (id) do nothing;

-- Storage RLS: Promoter writes/reads only own folder <promoter_id>/*
create policy "storage_promoter_selfies" on storage.objects for all using (
  bucket_id = 'selfies' and (auth.uid()::text = (storage.foldername(name))[1] or is_staff())
);
create policy "storage_promoter_reports" on storage.objects for all using (
  bucket_id = 'reports' and (auth.uid()::text = (storage.foldername(name))[1] or is_staff())
);
create policy "storage_promoter_orders" on storage.objects for all using (
  bucket_id = 'orders' and (auth.uid()::text = (storage.foldername(name))[1] or is_staff())
);
