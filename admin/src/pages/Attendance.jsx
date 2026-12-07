import React, { useState } from 'react';
import { sb, dt } from '../lib';
import { DataTable, Badge, Btn, Input, useAuth, useAction, usePrompt, FileLink } from '../ui';
import { PromoterFilter, StatusFilter, PromoterCell, PROMOTER_SEL } from './common';

const FLAG_AR = {
  out_of_range_offline: 'خارج النطاق (بدون اتصال)', mock_location: 'موقع وهمي', no_gps: 'بدون GPS', clock_drift: 'ساعة الجهاز غير مضبوطة',
  out_checkout_range: 'انصراف خارج النطاق', forgot_signout: 'لم يسجل الانصراف', late_signout_sync: 'انصراف وصل متأخراً',
};
const flagText = (f) => (f || '').split(';').filter(Boolean).map((x) => {
  const [k, v] = x.split(':');
  return (FLAG_AR[k] || k) + (v ? ` (${v})` : '');
}).join('، ');

export default function Attendance() {
  const { can } = useAuth();
  const act = useAction();
  const [ask, promptEl] = usePrompt();
  const [promoter, setPromoter] = useState('all');
  const [status, setStatus] = useState('all');
  const [from, setFrom] = useState(new Date(Date.now() - 7 * 864e5).toISOString().slice(0, 10));
  const [flaggedOnly, setFlaggedOnly] = useState(false);

  const query = (a, b) => {
    let q = sb.from('attendance').select(`*, ${PROMOTER_SEL}, supermarket:supermarkets(name)`, { count: 'exact' })
      .gte('in_client_time', from)
      .order('flagged', { ascending: false }) // flagged first
      .order('in_client_time', { ascending: false })
      .range(a, b);
    if (promoter !== 'all') q = q.eq('promoter_id', promoter);
    if (status !== 'all') q = q.eq('status', status);
    if (flaggedOnly) q = q.eq('flagged', true);
    return q;
  };

  return (
    <>
      {promptEl}
      <DataTable
        title="سجلات الحضور (المعلَّمة أولاً)"
        deps={[promoter, status, from, flaggedOnly]}
        query={query}
        rowClass={(r) => (r.flagged ? 'bg-red-50/60' : '')}
        toolbar={<>
          <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} className="!w-40" />
          <PromoterFilter value={promoter} onChange={setPromoter} />
          <StatusFilter value={status} onChange={setStatus} options={[['open', 'مفتوح'], ['closed', 'مكتمل'], ['incomplete', 'بدون انصراف']]} />
          <label className="text-xs flex items-center gap-1"><input type="checkbox" checked={flaggedOnly} onChange={(e) => setFlaggedOnly(e.target.checked)} />للمراجعة فقط</label>
        </>}
        columns={[
          { label: 'المروج', render: (r) => <PromoterCell r={r} />, csv: (r) => r.promoter?.full_name },
          { label: 'السوبرماركت', render: (r) => r.supermarket?.name, csv: (r) => r.supermarket?.name },
          { label: 'الفترة', key: 'shift_idx' },
          { label: 'الحضور', render: (r) => dt(r.in_client_time), csv: (r) => r.in_client_time },
          { label: 'الانصراف', render: (r) => dt(r.out_client_time), csv: (r) => r.out_client_time },
          { label: 'الدقائق', key: 'minutes' },
          { label: 'الحالة', render: (r) => <Badge color={r.status === 'open' ? 'green' : r.status === 'incomplete' ? 'red' : 'slate'}>{{ open: 'مفتوح', closed: 'مكتمل', incomplete: 'بدون انصراف' }[r.status] || r.status}</Badge>, csv: (r) => r.status },
          { label: 'تأخير', render: (r) => (r.late ? <Badge color="amber">{r.late_minutes} د</Badge> : '—'), csv: (r) => r.late_minutes },
          { label: 'ملاحظات النظام', render: (r) => <span className="text-red-700">{flagText(r.flag_reason)}</span>, csv: (r) => r.flag_reason },
          { label: 'سيلفي', render: (r) => (r.selfie_url ? <FileLink bucket="selfies" path={r.selfie_url} /> : '—') },
          { label: 'الموقع', render: (r) => (r.in_lat ? <a className="text-sky-700 underline" target="_blank" rel="noreferrer" href={`https://maps.google.com/?q=${r.in_lat},${r.in_lng}`}>خريطة</a> : '—') },
        ]}
        actions={(r, reload) => can('attendance.review') && (
          <>
            {r.flagged && <Btn kind="ghost" onClick={async () => {
              const note = await ask('ملاحظة المراجعة (سيُحتفظ بها في السجل)');
              if (note) await act(async () => {
                const { error } = await sb.from('attendance').update({ flagged: false, flag_reason: `${r.flag_reason || ''};reviewed:${note}` }).eq('id', r.id);
                if (error) throw error; reload();
              }, 'تمت المراجعة');
            }}>اعتماد</Btn>}
            {r.status !== 'closed' && <Btn kind="ghost" onClick={async () => {
              const t = await ask('وقت الانصراف الفعلي (مثال 2026-11-12 17:00)', { initial: new Date().toISOString().slice(0, 16).replace('T', ' ') });
              if (t) await act(async () => {
                const out = new Date(t.replace(' ', 'T'));
                if (isNaN(out)) throw new Error('صيغة الوقت غير صحيحة');
                const minutes = Math.round((out - new Date(r.in_client_time)) / 60000);
                if (minutes < 0) throw new Error('وقت الانصراف قبل الحضور');
                const { error } = await sb.from('attendance').update({ out_client_time: out.toISOString(), minutes, status: 'closed', flag_reason: `${r.flag_reason || ''};manual_close` }).eq('id', r.id);
                if (error) throw error; reload();
              }, 'تم إغلاق السجل يدوياً');
            }}>إغلاق يدوي</Btn>}
          </>
        )}
      />
    </>
  );
}
