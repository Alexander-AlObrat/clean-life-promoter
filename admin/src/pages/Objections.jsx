import React, { useState } from 'react';
import { sb, money, dt } from '../lib';
import { DataTable, Badge, Btn, useAuth, useAction, usePrompt } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

export default function Objections() {
  const { can } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('pending');

  const reply = (r, st, reload) => act(async () => {
    const text = await ask(st === 'resolved' ? 'رد التسوية الرسمي (يظهر للمروج)' : 'سبب رفض الاعتراض');
    if (!text) return false;
    const { error } = await sb.from('financial_objections').update({ status: st, admin_reply: text }).eq('id', r.id);
    if (error) throw error; reload();
  }, 'تم حفظ الرد وإشعار المروج');

  return (
    <>
      {promptEl}
      <DataTable
        title="الاعتراضات والاستفسارات المالية"
        deps={[promoter, status]}
        query={(a, b) => {
          let q = sb.from('financial_objections').select(`*, ${PROMOTER_SEL}`, { count: 'exact' }).order('created_at', { ascending: false }).range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          if (status !== 'all') q = q.eq('status', status);
          return q;
        }}
        toolbar={<>
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={[['pending', 'معلق'], ['resolved', 'تمت التسوية'], ['rejected', 'مرفوض']]} />
        </>}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'التصنيف', key: 'category' },
          { label: 'الشهر', key: 'month' },
          { label: 'العنوان', render: (r) => <b>{r.title}</b>, csv: (r) => r.title },
          { label: 'المبلغ', render: (r) => (r.amount ? money(r.amount) : '—'), csv: (r) => r.amount },
          { label: 'التفاصيل', render: (r) => <div className="max-w-xs whitespace-pre-wrap">{r.reason}</div>, csv: (r) => r.reason },
          { label: 'التاريخ', render: (r) => dt(r.created_at), csv: (r) => r.created_at },
          { label: 'الحالة', render: (r) => <Badge color={r.status === 'resolved' ? 'green' : r.status === 'rejected' ? 'red' : 'amber'}>{{ pending: 'معلق', resolved: 'تمت التسوية', rejected: 'مرفوض' }[r.status]}</Badge>, csv: (r) => r.status },
          { label: 'الرد', key: 'admin_reply' },
        ]}
        actions={(r, reload) => r.status === 'pending' && can('objections.reply') && (
          <>
            <Btn onClick={() => reply(r, 'resolved', reload)}>تسوية</Btn>
            <Btn kind="danger" onClick={() => reply(r, 'rejected', reload)}>رفض</Btn>
          </>
        )}
      />
    </>
  );
}
