import React, { useState } from 'react';
import { sb, parseCSV } from '../lib';
import { DataTable, Badge, Btn, Modal, Field, Input, useAuth, useAction } from '../ui';

export default function Supermarkets() {
  const { can } = useAuth();
  const act = useAction();
  const [m, setM] = useState(null);
  const [reload, setReload] = useState(0);
  const up = (k) => (e) => setM({ ...m, [k]: e.target.value });

  const save = () => act(async () => {
    const row = { name: m.name, chain: m.chain || null, city: m.city || null, lat: Number(m.lat), lng: Number(m.lng), radius_m: Number(m.radius_m || 150), active: m.active !== false };
    if (!row.name || !isFinite(row.lat) || !isFinite(row.lng) || !row.lat || !row.lng) throw new Error('الاسم والإحداثيات مطلوبة');
    const { error } = m.id ? await sb.from('supermarkets').update(row).eq('id', m.id) : await sb.from('supermarkets').insert(row);
    if (error) throw error;
    setM(null); setReload((x) => x + 1);
  }, 'تم الحفظ');

  const importCSV = (file) => act(async () => {
    const rows = parseCSV(await file.text()).map((r) => ({
      name: r.name, chain: r.chain || null, city: r.city || null, lat: Number(r.lat), lng: Number(r.lng), radius_m: Number(r.radius_m || 150), active: true,
    })).filter((r) => r.name && r.lat && r.lng);
    if (!rows.length) throw new Error('الملف يجب أن يحتوي الأعمدة: name, chain, city, lat, lng, radius_m');
    const { error } = await sb.from('supermarkets').insert(rows);
    if (error) throw error;
    setReload((x) => x + 1);
  }, 'تم الاستيراد');

  return (
    <>
      <DataTable
        title="السوبرماركتات"
        reloadKey={reload}
        query={(a, b) => sb.from('supermarkets').select('*', { count: 'exact' }).order('name').range(a, b)}
        toolbar={can('supermarkets.manage') && <>
          <label className="px-3 py-1.5 rounded-lg text-xs font-bold bg-white border border-slate-300 cursor-pointer">
            استيراد CSV<input type="file" accept=".csv" className="hidden" onChange={(e) => e.target.files[0] && importCSV(e.target.files[0])} />
          </label>
          <Btn onClick={() => setM({ radius_m: 150, city: 'صنعاء' })}>+ سوبرماركت</Btn>
        </>}
        columns={[
          { label: 'الاسم', render: (r) => <b>{r.name}</b>, csv: (r) => r.name },
          { label: 'السلسلة', key: 'chain' },
          { label: 'المدينة', key: 'city' },
          { label: 'الإحداثيات', render: (r) => <a className="text-sky-700 underline" dir="ltr" target="_blank" rel="noreferrer" href={`https://maps.google.com/?q=${r.lat},${r.lng}`}>{r.lat}, {r.lng}</a>, csv: (r) => `${r.lat},${r.lng}` },
          { label: 'نطاق الحضور', render: (r) => `${r.radius_m} م`, csv: (r) => r.radius_m },
          { label: 'الحالة', render: (r) => (r.active ? <Badge color="green">فعّال</Badge> : <Badge color="red">معطل</Badge>), csv: (r) => r.active },
        ]}
        actions={(r) => can('supermarkets.manage') && <Btn kind="ghost" onClick={() => setM(r)}>تعديل</Btn>}
      />
      <p className="text-xs text-slate-500">لإسناد سوبرماركت لمروج: صفحة "المروجون والموظفون" ← زر "السوبرات".</p>
      {m && (
        <Modal title={m.id ? 'تعديل سوبرماركت' : 'سوبرماركت جديد'} onClose={() => setM(null)}>
          <Field label="الاسم *"><Input value={m.name || ''} onChange={up('name')} /></Field>
          <div className="grid grid-cols-2 gap-3">
            <Field label="السلسلة"><Input value={m.chain || ''} onChange={up('chain')} /></Field>
            <Field label="المدينة"><Input value={m.city || ''} onChange={up('city')} /></Field>
            <Field label="خط العرض (lat) *"><Input type="number" step="any" value={m.lat ?? ''} onChange={up('lat')} dir="ltr" /></Field>
            <Field label="خط الطول (lng) *"><Input type="number" step="any" value={m.lng ?? ''} onChange={up('lng')} dir="ltr" /></Field>
            <Field label="نطاق الحضور (متر)"><Input type="number" value={m.radius_m ?? 150} onChange={up('radius_m')} /></Field>
          </div>
          {m.id && <label className="text-xs flex items-center gap-2"><input type="checkbox" checked={m.active !== false} onChange={(e) => setM({ ...m, active: e.target.checked })} />فعّال</label>}
          <p className="text-[11px] text-slate-500">احصل على الإحداثيات من خرائط Google: اضغط مطولاً على الموقع وانسخ الرقمين.</p>
          <div className="flex justify-end gap-2"><Btn kind="ghost" onClick={() => setM(null)}>إلغاء</Btn><Btn onClick={save}>حفظ</Btn></div>
        </Modal>
      )}
    </>
  );
}
