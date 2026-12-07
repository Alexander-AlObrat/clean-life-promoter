import React, { useState } from 'react';
import { sb, money, dt } from '../lib';
import { DataTable, Badge, Btn, Modal, Field, Input, Select, useAuth, useAction, usePrompt } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

const METHODS = ['الكريمي إكسبرس', 'النجم للحوالات', 'الامتياز إكسبرس', 'التضامن كاش', 'جوالي', 'ون كاش', 'تحويل بنكي', 'نقدي'];

export default function WalletPage() {
  const { can, promoters } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('pending');
  const [tModal, setTModal] = useState(null);
  const [reload, setReload] = useState(0);

  const decide = (r, st, reloadFn) => act(async () => {
    const text = await ask(st === 'completed' ? 'رقم مرجع الحوالة / الإشعار' : 'سبب الرفض (يظهر للمروج)');
    if (!text) return false;
    const patch = st === 'completed' ? { status: st, reference_no: text } : { status: st, admin_notes: text };
    const { error } = await sb.from('payout_requests').update(patch).eq('id', r.id);
    if (error) throw error; reloadFn();
  }, st === 'completed' ? 'تم التنفيذ وخصم المبلغ من المحفظة' : 'تم الرفض');

  const saveTransfer = () => act(async () => {
    const t = tModal;
    if (!t.promoter_id || !(Number(t.amount) > 0)) throw new Error('اختر المروج وأدخل مبلغاً صحيحاً');
    const { error } = await sb.from('company_transfers').insert({
      promoter_id: t.promoter_id, title: t.title, type: t.type, method: t.method, amount: Number(t.amount), reference_no: t.reference_no || null, status: 'completed',
    });
    if (error) throw error;
    setTModal(null); setReload((x) => x + 1);
  }, 'تم تسجيل العملية وتحديث رصيد المحفظة');

  return (
    <>
      {promptEl}
      <p className="text-xs text-slate-500">
        رصيد المحفظة يتغير تلقائياً على الخادم فقط: يزيد عند إيداع الراتب أو الإيداع اليدوي، ويقل عند تنفيذ طلب سحب أو حوالة صادرة.
      </p>
      <DataTable
        title="طلبات السحب من المحفظة"
        deps={[promoter, status]}
        query={(a, b) => {
          let q = sb.from('payout_requests').select(`*, ${PROMOTER_SEL}`, { count: 'exact' }).order('created_at', { ascending: false }).range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          if (status !== 'all') q = q.eq('status', status);
          return q;
        }}
        toolbar={<>
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={[['pending', 'معلق'], ['completed', 'منفذ'], ['rejected', 'مرفوض']]} />
        </>}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'المبلغ', render: (r) => <b>{money(r.amount)}</b>, csv: (r) => r.amount },
          { label: 'القناة', render: (r) => `${r.category} • ${r.sub_channel}`, csv: (r) => `${r.category} - ${r.sub_channel}` },
          { label: 'المستلم', render: (r) => <div>{r.recipient_name}<div className="text-slate-400" dir="ltr">{r.account_or_phone}</div></div>, csv: (r) => `${r.recipient_name} ${r.account_or_phone}` },
          { label: 'ملاحظات', key: 'notes' },
          { label: 'التاريخ', render: (r) => dt(r.created_at), csv: (r) => r.created_at },
          { label: 'الحالة', render: (r) => <Badge color={r.status === 'completed' ? 'green' : r.status === 'rejected' ? 'red' : 'amber'}>{{ pending: 'معلق', completed: 'منفذ', rejected: 'مرفوض' }[r.status]}</Badge>, csv: (r) => r.status },
          { label: 'المرجع / الرد', render: (r) => r.reference_no || r.admin_notes, csv: (r) => r.reference_no || r.admin_notes },
        ]}
        actions={(r, reloadFn) => r.status === 'pending' && can('payouts.decide') && (
          <>
            <Btn onClick={() => decide(r, 'completed', reloadFn)}>تنفيذ</Btn>
            <Btn kind="danger" onClick={() => decide(r, 'rejected', reloadFn)}>رفض</Btn>
          </>
        )}
      />

      <DataTable
        title="الحوالات والإيداعات اليدوية"
        reloadKey={reload}
        deps={[promoter]}
        query={(a, b) => {
          let q = sb.from('company_transfers').select(`*, ${PROMOTER_SEL}`, { count: 'exact' }).order('created_at', { ascending: false }).range(a, b);
          if (promoter !== 'all') q = q.eq('promoter_id', promoter);
          return q;
        }}
        toolbar={can('transfers.create') && (
          <Btn onClick={() => setTModal({ promoter_id: '', title: 'حوالة مستحقات', type: 'company_transfer', method: METHODS[0], amount: '', reference_no: '' })}>+ عملية جديدة</Btn>
        )}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'النوع', render: (r) => (r.type === 'company_deposit' ? <Badge color="green">إيداع +</Badge> : <Badge color="blue">حوالة صادرة −</Badge>), csv: (r) => r.type },
          { label: 'البيان', key: 'title' },
          { label: 'الطريقة', key: 'method' },
          { label: 'المبلغ', render: (r) => <b>{money(r.amount)}</b>, csv: (r) => r.amount },
          { label: 'المرجع', key: 'reference_no' },
          { label: 'التاريخ', render: (r) => dt(r.created_at), csv: (r) => r.created_at },
        ]}
      />

      {tModal && (
        <Modal title="تسجيل حوالة / إيداع" onClose={() => setTModal(null)}>
          <Field label="المروج">
            <Select value={tModal.promoter_id} onChange={(e) => setTModal({ ...tModal, promoter_id: e.target.value })}
              options={[['', 'اختر...'], ...promoters.filter((p) => p.role === 'promoter').map((p) => [p.id, p.full_name])]} />
          </Field>
          <Field label="النوع">
            <Select value={tModal.type} onChange={(e) => setTModal({ ...tModal, type: e.target.value })}
              options={[['company_transfer', 'حوالة صادرة للمروج (تُخصم من المحفظة)'], ['company_deposit', 'إيداع/مكافأة في المحفظة (تُضاف)']]} />
          </Field>
          <Field label="البيان"><Input value={tModal.title} onChange={(e) => setTModal({ ...tModal, title: e.target.value })} /></Field>
          <Field label="الطريقة"><Select value={tModal.method} onChange={(e) => setTModal({ ...tModal, method: e.target.value })} options={METHODS} /></Field>
          <Field label="المبلغ (ر.ي)"><Input type="number" value={tModal.amount} onChange={(e) => setTModal({ ...tModal, amount: e.target.value })} /></Field>
          <Field label="رقم المرجع"><Input value={tModal.reference_no} onChange={(e) => setTModal({ ...tModal, reference_no: e.target.value })} /></Field>
          <div className="flex justify-end gap-2"><Btn kind="ghost" onClick={() => setTModal(null)}>إلغاء</Btn><Btn onClick={saveTransfer}>حفظ</Btn></div>
        </Modal>
      )}
    </>
  );
}
