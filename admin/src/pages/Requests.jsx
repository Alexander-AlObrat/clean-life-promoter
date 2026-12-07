import React, { useState } from 'react';
import { sb, dt, d } from '../lib';
import { DataTable, Badge, Btn, Select, useAuth, useAction, usePrompt, FileLink } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

export const REQ_STATUS = [
  ['new', 'جديد'], ['in_review', 'قيد المراجعة'], ['approved', 'معتمد'], ['preparing', 'قيد التجهيز'],
  ['shipped', 'تم الشحن'], ['delivered', 'تم التسليم'], ['rejected', 'مرفوض'],
];
const label = Object.fromEntries(REQ_STATUS);

export default function Requests() {
  const { can } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('open');
  const [type, setType] = useState('all');

  const change = (r, st, reload) => act(async () => {
    const note = await ask(`ملاحظة للمروج (${label[st]})`, { required: st === 'rejected' });
    if (note === null) return false;
    const { error } = await sb.from('product_requests').update({ status: st, status_note: note || null }).eq('id', r.id);
    if (error) throw error; reload();
  }, 'تم تحديث الحالة وإشعار المروج');

  return (
    <>
      {promptEl}
      <DataTable
        title="طابور الطلبات (أوامر الشراء الرسمية أولاً)"
        deps={[promoter, status, type]}
        query={(a, b) => {
          let q = sb.from('product_requests')
            .select(`*, ${PROMOTER_SEL}, supermarket:supermarkets(name), request_items(product_name, qty), request_attachments(id, url)`, { count: 'exact' })
            .order('type', { ascending: true })     // formal_order < normal => pinned first
            .order('received_at', { ascending: false })
            .range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          if (status === 'open') q = q.not('status', 'in', '(delivered,rejected)');
          else if (status !== 'all') q = q.eq('status', status);
          if (type !== 'all') q = q.eq('type', type);
          return q;
        }}
        rowClass={(r) => (r.type === 'formal_order' && !['delivered', 'rejected'].includes(r.status) ? 'bg-red-50/60' : '')}
        toolbar={<>
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={[['open', 'المفتوحة'], ...REQ_STATUS]} />
          <div className="w-36"><Select value={type} onChange={(e) => setType(e.target.value)} options={[['all', 'كل الأنواع'], ['formal_order', 'أوامر رسمية'], ['normal', 'عادية']]} /></div>
        </>}
        columns={[
          { label: 'النوع', render: (r) => (r.type === 'formal_order' ? <Badge color="red">FORMAL • عاجل</Badge> : <Badge>عادي</Badge>), csv: (r) => r.type },
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'السوبرماركت', render: (r) => r.supermarket?.name, csv: (r) => r.supermarket?.name },
          { label: 'PO / المسؤول', render: (r) => (r.type === 'formal_order' ? <div><b>{r.po_number}</b><div>{r.contact_name} • {r.contact_phone}</div></div> : '—'),
            csv: (r) => [r.po_number, r.contact_name, r.contact_phone].filter(Boolean).join(' | ') },
          { label: 'الأصناف', render: (r) => (r.request_items || []).map((i) => `${i.product_name} × ${i.qty}`).join('، ') || r.notes,
            csv: (r) => (r.request_items || []).map((i) => `${i.product_name} x ${i.qty}`).join(' | ') },
          { label: 'المرفقات', render: (r) => (r.request_attachments || []).map((p, i) => <FileLink key={p.id} bucket="orders" path={p.url} label={`مرفق ${i + 1}`} />) },
          { label: 'مطلوب قبل', render: (r) => d(r.needed_by), csv: (r) => r.needed_by },
          { label: 'وصل', render: (r) => dt(r.received_at), csv: (r) => r.received_at },
          { label: 'الحالة', render: (r) => <Badge color={r.status === 'rejected' ? 'red' : r.status === 'delivered' ? 'green' : 'blue'}>{label[r.status] || r.status}</Badge>, csv: (r) => r.status },
        ]}
        actions={(r, reload) => can('requests.status') && !['delivered', 'rejected'].includes(r.status) && (
          <div className="w-36">
            <Select value="" onChange={(e) => e.target.value && change(r, e.target.value, reload)}
              options={[['', 'تغيير الحالة...'], ...REQ_STATUS.filter(([k]) => k !== r.status)]} />
          </div>
        )}
      />
    </>
  );
}
