import React, { useState } from 'react';
import { sb, money } from '../lib';
import { DataTable, Badge, Btn, Input, useAuth, useAction } from '../ui';
import { PromoterCell, PROMOTER_SEL } from './common';

const ST = { draft: ['مسودة', 'amber'], approved: ['معتمد (يراه المروج)', 'blue'], paid: ['مدفوع في المحفظة', 'green'] };

export default function Payroll() {
  const { can } = useAuth();
  const act = useAction();
  const now = new Date();
  const [month, setMonth] = useState(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`);
  const [reload, setReload] = useState(0);
  const [busy, setBusy] = useState(false);
  const monthDate = `${month}-01`;

  const generate = async () => {
    if (!window.confirm(`إصدار/إعادة حساب مسودات رواتب ${month}؟\nالكشوف المعتمدة أو المدفوعة لن تتغير، والسلف المصروفة ستُخصم.`)) return;
    setBusy(true);
    await act(async () => {
      const { data, error } = await sb.rpc('payroll_generate', { p_month: monthDate });
      if (error) throw error;
      setReload((x) => x + 1);
      return data;
    }, 'تم إصدار المسودات (المروجون بدون هيكل راتب يتم تخطيهم)');
    setBusy(false);
  };

  const setStatus = (ids, st) => act(async () => {
    for (const id of ids) {
      const { error } = await sb.from('payroll').update({ status: st }).eq('id', id);
      if (error) throw error;
    }
    setReload((x) => x + 1);
  }, 'تم التحديث');

  const bulk = async (from, to, msg) => {
    const { data } = await sb.from('payroll').select('id').eq('month', monthDate).eq('status', from);
    if (!data?.length) return;
    if (window.confirm(`${msg} (${data.length} كشف)؟`)) setStatus(data.map((x) => x.id), to);
  };

  return (
    <>
      <div className="flex flex-wrap items-end gap-3 bg-white rounded-2xl border p-4">
        <label className="text-xs font-bold">الشهر<Input type="month" value={month} onChange={(e) => setMonth(e.target.value)} className="!w-44 mt-1" /></label>
        {can('payroll.manage') && <>
          <Btn onClick={generate} disabled={busy}>{busy ? '...' : 'إصدار / إعادة حساب المسودات'}</Btn>
          <Btn kind="ghost" onClick={() => bulk('draft', 'approved', 'اعتماد كل المسودات')}>اعتماد الكل</Btn>
          <Btn kind="dark" onClick={() => bulk('approved', 'paid', 'إيداع كل المعتمد في المحافظ')}>إيداع الكل في المحافظ</Btn>
        </>}
        <p className="text-xs text-slate-500 w-full">
          الصافي = الأساسي + العمولة + البدلات − (أيام الغياب × خصم اليوم + مرات التأخير × غرامة التأخير) − السلف المصروفة.
          "مدفوع" يضيف الصافي إلى رصيد محفظة المروج تلقائياً.
        </p>
      </div>
      <DataTable
        title={`كشوف رواتب ${month}`}
        reloadKey={reload}
        deps={[month]}
        query={(a, b) => sb.from('payroll').select(`*, ${PROMOTER_SEL}`, { count: 'exact' }).eq('month', monthDate).order('net', { ascending: false }).range(a, b)}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'الأساسي', render: (r) => money(r.basic), csv: (r) => r.basic },
          { label: 'المبيعات', render: (r) => money(r.detail?.sales_total), csv: (r) => r.detail?.sales_total },
          { label: 'العمولة', render: (r) => money(r.commission), csv: (r) => r.commission },
          { label: 'البدلات', render: (r) => money(r.allowances), csv: (r) => r.allowances },
          { label: 'الحضور / الغياب', render: (r) => `${r.detail?.attended_days ?? 0} / ${r.detail?.absent_days ?? 0}`, csv: (r) => `${r.detail?.attended_days}/${r.detail?.absent_days}` },
          { label: 'التأخير', render: (r) => r.detail?.late_count ?? 0, csv: (r) => r.detail?.late_count },
          { label: 'الخصومات', render: (r) => <span className="text-red-700">{money(r.deductions)}</span>, csv: (r) => r.deductions },
          { label: 'السلف', render: (r) => <span className="text-red-700">{money(r.advances_deducted)}</span>, csv: (r) => r.advances_deducted },
          { label: 'الصافي', render: (r) => <b>{money(r.net)}</b>, csv: (r) => r.net },
          { label: 'الحالة', render: (r) => <Badge color={ST[r.status]?.[1]}>{ST[r.status]?.[0]}</Badge>, csv: (r) => r.status },
        ]}
        actions={(r) => can('payroll.manage') && (
          <>
            {r.status === 'draft' && <Btn onClick={() => setStatus([r.id], 'approved')}>اعتماد</Btn>}
            {r.status === 'approved' && <>
              <Btn kind="dark" onClick={() => window.confirm(`إيداع ${money(r.net)} في محفظة ${r.promoter?.full_name}؟`) && setStatus([r.id], 'paid')}>إيداع</Btn>
              <Btn kind="ghost" onClick={() => setStatus([r.id], 'draft')}>إرجاع لمسودة</Btn>
            </>}
          </>
        )}
      />
    </>
  );
}
