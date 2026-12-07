-- 004_payroll.sql: Automated Payroll Generation

create or replace function payroll_generate(p_month date)
returns jsonb language plpgsql security definer as $$
declare
  v_promoter record;
  v_structure record;
  v_sales_total numeric(12,2);
  v_commission numeric(12,2);
  v_closed_days int;
  v_absent_days int;
  v_late_count int;
  v_deductions numeric(12,2);
  v_advances_deducted numeric(12,2);
  v_net numeric(12,2);
  v_month_start timestamptz := date_trunc('month', p_month::timestamptz);
  v_month_end timestamptz := (date_trunc('month', p_month::timestamptz) + interval '1 month');
  v_detail jsonb;
  v_count int := 0;
begin
  -- Only accountant or admin can generate payroll
  if not (is_staff() and my_role() in ('accountant', 'admin')) then
    raise exception 'Unauthorized: Only accountants and admins can generate payroll';
  end if;

  for v_promoter in
    select p.id, p.full_name from profiles p where p.role = 'promoter' and p.active = true
  loop
    -- Fetch salary structure
    select * into v_structure from salary_structures where promoter_id = v_promoter.id;
    if v_structure is null then
      continue;
    end if;

    -- Calculate total sales in month
    select coalesce(sum(total), 0) into v_sales_total
    from sales_reports
    where promoter_id = v_promoter.id
      and report_date >= v_month_start::date and report_date < v_month_end::date
      and status not in ('rejected');

    v_commission := round(coalesce(v_structure.commission_rate, 0) * v_sales_total, 2);

    -- Calculate attendance (closed days and late count)
    select count(distinct in_client_time::date) into v_closed_days
    from attendance
    where promoter_id = v_promoter.id
      and in_client_time >= v_month_start and in_client_time < v_month_end
      and status = 'closed';

    v_absent_days := greatest(0, coalesce(v_structure.working_days, 26) - v_closed_days);

    select count(*) into v_late_count
    from attendance
    where promoter_id = v_promoter.id
      and in_client_time >= v_month_start and in_client_time < v_month_end
      and late = true;

    v_deductions := (v_absent_days * coalesce(v_structure.absence_deduction_per_day, 0)) +
                    (v_late_count * coalesce(v_structure.late_penalty, 0));

    -- Sum of paid advances in this month or previous unpaid
    select coalesce(sum(amount), 0) into v_advances_deducted
    from advances
    where promoter_id = v_promoter.id and status = 'paid';

    -- Mark these advances as repaid
    update advances set status = 'repaid', updated_at = now()
    where promoter_id = v_promoter.id and status = 'paid';

    -- Net Salary formula (§8):
    -- net = basic + commission + allowances - deductions - advances_deducted
    v_net := coalesce(v_structure.basic, 0) + v_commission + coalesce(v_structure.allowances, 0) - v_deductions - v_advances_deducted;

    v_detail := jsonb_build_object(
      'basic', v_structure.basic,
      'sales_total', v_sales_total,
      'commission_rate', v_structure.commission_rate,
      'commission', v_commission,
      'allowances', v_structure.allowances,
      'working_days', v_structure.working_days,
      'attended_days', v_closed_days,
      'absent_days', v_absent_days,
      'absence_deduction', (v_absent_days * coalesce(v_structure.absence_deduction_per_day, 0)),
      'late_count', v_late_count,
      'late_deduction', (v_late_count * coalesce(v_structure.late_penalty, 0)),
      'total_deductions', v_deductions,
      'advances_deducted', v_advances_deducted,
      'net', v_net
    );

    insert into payroll(
      promoter_id, month, basic, commission, allowances, deductions,
      advances_deducted, net, status, detail, updated_at
    ) values (
      v_promoter.id, date_trunc('month', p_month::timestamptz)::date,
      v_structure.basic, v_commission, v_structure.allowances, v_deductions,
      v_advances_deducted, v_net, 'draft', v_detail, now()
    ) on conflict (promoter_id, month) do update set
      basic = excluded.basic,
      commission = excluded.commission,
      allowances = excluded.allowances,
      deductions = excluded.deductions,
      advances_deducted = excluded.advances_deducted,
      net = excluded.net,
      detail = excluded.detail,
      updated_at = now();

    v_count := v_count + 1;
  end loop;

  return jsonb_build_object('success', true, 'promoters_processed', v_count);
end $$;

-- RPC for dispute report on payslip
create or replace function report_payslip_issue(p_payroll_id uuid, p_issue_text text)
returns jsonb language plpgsql security definer as $$
declare
  v_promoter_name text;
begin
  select full_name into v_promoter_name from profiles where id = auth.uid();

  insert into notifications(user_id, title, body, ref)
  select p.id, 'اعتراض على قسيمة الراتب', 'سجل المروج ' || coalesce(v_promoter_name, 'Unknown') || ' اعتراضاً: ' || p_issue_text, p_payroll_id::text
  from profiles p where p.role in ('hr', 'accountant', 'admin');

  return jsonb_build_object('success', true);
end $$;
