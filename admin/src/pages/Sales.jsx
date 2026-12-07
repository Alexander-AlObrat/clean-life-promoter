import React, { useState } from 'react';
import { sb, money, d } from '../lib';
import { DataTable, Badge, Btn, Input, useAuth, useAction, usePrompt, FileLink } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

export default function Sales() {
  const { can } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('all');
  const [from, setFrom] = useState(new Date(Date.now() - 30 * 864e5).toISOString().slice(0, 10));

  const setStatusOf = (r, st, reload) => act(async () => {
    const note = st === 'rejected' ? await ask('سبب رفض التقرير') : '';
    if (st === 'rejected' && !note) return false;
    const { error } = await sb.from('sales_reports').update({ status: st, review_note: note || null }).eq('id', r.id);
    if (error) throw error; reload();
  }, 'تم التحديث');

  return (
    <>
      {promptEl}
      <DataTable
        title="تقارير المبيعات"
        deps={[promoter, status, from]}
        query={(a, b) => {
          let q = sb.from('sales_reports')
            .select(`*, ${PROMOTER_SEL}, supermarket:supermarkets(name), sales_items(product_name, qty, unit_price), report_photos(id, url)`, { count: 'exact' })
            .gte('report_date', from).order('report_date', { ascending: false }).order('received_at', { ascending: false }).range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          if (status !== 'all') q = q.eq('status', status);
          return q;
        }}
        toolbar={<>
          <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} className="!w-40" />
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={[['submitted', 'مُرسل'], ['reviewed', 'تمت المراجعة'], ['rejected', 'مرفوض']]} />
        </>}
        columns={[
          { label: 'التاريخ', render: (r) => d(r.report_date), csv: (r) => r.report_date },
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'السوبرماركت', render: (r) => r.supermarket?.name, csv: (r) => r.supermarket?.name },
          { label: 'الأصناف', render: (r) => (r.sales_items || []).map((i) => `${i.product_name} × ${i.qty}`).join('، '),
            csv: (r) => (r.sales_items || []).map((i) => `${i.product_name} x ${i.qty} @ ${i.unit_price}`).join(' | ') },
          { label: 'الإجمالي', render: (r) => <b>{money(r.total)}</b>, csv: (r) => r.total },
          { label: 'الصور', render: (r) => (r.report_photos || []).map((p, i) => <FileLink key={p.id} bucket="reports" path={p.url} label={`صورة ${i + 1}`} />) },
          { label: 'ملاحظات', key: 'notes' },
          { label: 'الحالة', render: (r) => <Badge color={r.status === 'reviewed' ? 'green' : r.status === 'rejected' ? 'red' : 'blue'}>{{ submitted: 'مُرسل', reviewed: 'تمت المراجعة', rejected: 'مرفوض' }[r.status]}</Badge>, csv: (r) => r.status },
        ]}
        actions={(r, reload) => can('sales.review') && r.status === 'submitted' && (
          <>
            <Btn onClick={() => setStatusOf(r, 'reviewed', reload)}>اعتماد</Btn>
            <Btn kind="danger" onClick={() => setStatusOf(r, 'rejected', reload)}>رفض</Btn>
          </>
        )}
      />
    </>
  );
}
