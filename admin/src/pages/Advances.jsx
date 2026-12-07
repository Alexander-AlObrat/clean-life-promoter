import React, { useState } from 'react';
import { sb, money, dt } from '../lib';
import { DataTable, Badge, Btn, useAuth, useAction, usePrompt } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

const ST = { pending: ['قيد المراجعة', 'amber'], approved: ['موافق عليها', 'blue'], paid: ['مصروفة', 'green'], repaid: ['خُصمت من الراتب', 'slate'], rejected: ['مرفوضة', 'red'] };

export default function Advances() {
  const { can } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('pending');

  const update = (id, patch, reload, msg) => act(async () => {
    const { error } = await sb.from('advances').update(patch).eq('id', id);
    if (error) throw error; reload();
  }, msg);

  return (
    <>
      {promptEl}
      <p className="text-xs text-slate-500">
        دورة السلفة: قيد المراجعة ← موافق عليها ← مصروفة (تسليم المبلغ) ← تُخصم تلقائياً عند إصدار كشف الراتب. سقف السلفة وعدد الطلبات الشهرية يتحقق منهما الخادم عند الطلب.
      </p>
      <DataTable
        title="طلبات السلف"
        deps={[promoter, status]}
        query={(a, b) => {
          let q = sb.from('advances').select(`*, ${PROMOTER_SEL}`, { count: 'exact' }).order('received_at', { ascending: false }).range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          if (status !== 'all') q = q.eq('status', status);
          return q;
        }}
        toolbar={<>
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={Object.entries(ST).map(([k, v]) => [k, v[0]])} />
        </>}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'المبلغ', render: (r) => <b>{money(r.amount)}</b>, csv: (r) => r.amount },
          { label: 'السبب', key: 'reason' },
          { label: 'تاريخ الطلب', render: (r) => dt(r.received_at), csv: (r) => r.received_at },
          { label: 'الحالة', render: (r) => <Badge color={ST[r.status]?.[1]}>{ST[r.status]?.[0] || r.status}</Badge>, csv: (r) => r.status },
          { label: 'سبب الرفض', key: 'reject_reason' },
        ]}
        actions={(r, reload) => (
          <>
            {r.status === 'pending' && can('advances.decide') && <>
              <Btn onClick={() => window.confirm(`اعتماد سلفة ${money(r.amount)}؟`) && update(r.id, { status: 'approved' }, reload, 'تم الاعتماد')}>اعتماد</Btn>
              <Btn kind="danger" onClick={async () => {
                const reason = await ask('سبب الرفض (يظهر للمروج)');
                if (reason) update(r.id, { status: 'rejected', reject_reason: reason }, reload, 'تم الرفض');
              }}>رفض</Btn>
            </>}
            {r.status === 'approved' && can('advances.pay') && <>
              <Btn kind="dark" onClick={() => window.confirm('تأكيد تسليم المبلغ للمروج؟') && update(r.id, { status: 'paid' }, reload, 'تم تسجيل الصرف')}>تسجيل الصرف</Btn>
              <Btn kind="danger" onClick={async () => {
                const reason = await ask('سبب الإلغاء');
                if (reason) update(r.id, { status: 'rejected', reject_reason: reason }, reload, 'تم الإلغاء');
              }}>إلغاء</Btn>
            </>}
          </>
        )}
      />
    </>
  );
}
