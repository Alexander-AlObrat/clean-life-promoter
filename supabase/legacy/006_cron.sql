-- 006_cron.sql: Scheduled Jobs via pg_cron

create extension if not exists pg_cron;

-- 1. Nightly Job (02:00 AM): Auto-close open attendance older than 18 hours
create or replace function cron_close_forgotten_attendance()
returns void language plpgsql security definer as $$
begin
  update attendance
  set 
    status = 'incomplete',
    flagged = true,
    flag_reason = coalesce(flag_reason || ';', '') || 'auto_closed_18h_timeout',
    minutes = round(extract(epoch from (now() - in_client_time)) / 60),
    updated_at = now()
  where 
    status = 'open' 
    and in_client_time < (now() - interval '18 hours');
end $$;

-- 2. Daily 6:00 PM Job: Reminder notification to promoters who have not submitted sales reports today
create or replace function cron_remind_missing_sales_reports()
returns void language plpgsql security definer as $$
begin
  insert into notifications (user_id, title, body, ref)
  select 
    a.promoter_id,
    'تذكير: لم يتم إرسال تقرير المبيعات اليومي',
    'يرجى تسجيل وإرسال تقرير مبيعات منتجات كلين لايف قبل نهاية اليوم.',
    'sales_report_reminder'
  from attendance a
  where 
    a.in_client_time::date = current_date
    and not exists (
      select 1 from sales_reports s
      where s.promoter_id = a.promoter_id 
        and s.report_date = current_date
    );
end $$;

-- Schedule jobs (Uncomment in Supabase Dashboard with pg_cron enabled)
-- select cron.schedule('auto-close-attendance-nightly', '0 2 * * *', 'select cron_close_forgotten_attendance();');
-- select cron.schedule('remind-sales-reports-6pm', '0 18 * * *', 'select cron_remind_missing_sales_reports();');
