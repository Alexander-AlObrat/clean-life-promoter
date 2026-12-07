import React, { useState } from 'react';
import { sb, money, parseCSV } from '../lib';
import { DataTable, Badge, Btn, Modal, Field, Input, useAuth, useAction } from '../ui';

export default function Products() {
  const { can } = useAuth();
  const act = useAction();
  const [m, setM] = useState(null);
  const [reload, setReload] = useState(0);
  const up = (k) => (e) => setM({ ...m, [k]: e.target.value });

  const save = () => act(async () => {
    const row = { name: m.name, sku: m.sku || null, price: Number(m.price || 0), unit: m.unit || null, active: m.active !== false };
    if (!row.name) throw new Error('اسم الصنف مطلوب');
    const { error } = m.id ? await sb.from('products').update(row).eq('id', m.id) : await sb.from('products').insert(row);
    if (error) throw error;
    setM(null); setReload((x) => x + 1);
  }, 'تم الحفظ');

  const importCSV = (file) => act(async () => {
    const rows = parseCSV(await file.text()).map((r) => ({ name: r.name, sku: r.sku || null, price: Number(r.price || 0), unit: r.unit || null, active: true })).filter((r) => r.name);
    if (!rows.length) throw new Error('الملف يجب أن يحتوي الأعمدة: name, sku, price, unit');
    const { error } = await sb.from('products').insert(rows);
    if (error) throw error;
    setReload((x) => x + 1);
  }, 'تم الاستيراد');

  return (
    <>
      <DataTable
        title="كتالوج الأصناف"
        reloadKey={reload}
        query={(a, b) => sb.from('products').select('*', { count: 'exact' }).order('name').range(a, b)}
        toolbar={can('products.manage') && <>
          <label className="px-3 py-1.5 rounded-lg text-xs font-bold bg-white border border-slate-300 cursor-pointer">
            استيراد CSV<input type="file" accept=".csv" className="hidden" onChange={(e) => e.target.files[0] && importCSV(e.target.files[0])} />
          </label>
          <Btn onClick={() => setM({})}>+ صنف</Btn>
        </>}
        columns={[
          { label: 'الصنف', render: (r) => <b>{r.name}</b>, csv: (r) => r.name },
          { label: 'SKU', key: 'sku' },
          { label: 'الوحدة', key: 'unit' },
          { label: 'السعر', render: (r) => money(r.price), csv: (r) => r.price },
          { label: 'الحالة', render: (r) => (r.active ? <Badge color="green">فعّال</Badge> : <Badge color="red">موقوف</Badge>), csv: (r) => r.active },
        ]}
        actions={(r) => can('products.manage') && <Btn kind="ghost" onClick={() => setM(r)}>تعديل</Btn>}
      />
      <p className="text-xs text-slate-500">الأصناف الموقوفة تختفي من التطبيق ولا تُحذف حتى لا تتأثر التقارير القديمة. السعر المعتمد في التقارير يأخذه الخادم من هنا.</p>
      {m && (
        <Modal title={m.id ? 'تعديل صنف' : 'صنف جديد'} onClose={() => setM(null)}>
          <Field label="الاسم *"><Input value={m.name || ''} onChange={up('name')} /></Field>
          <div className="grid grid-cols-3 gap-3">
            <Field label="SKU"><Input value={m.sku || ''} onChange={up('sku')} dir="ltr" /></Field>
            <Field label="الوحدة"><Input value={m.unit || ''} onChange={up('unit')} /></Field>
            <Field label="السعر (ر.ي)"><Input type="number" value={m.price ?? ''} onChange={up('price')} /></Field>
          </div>
          {m.id && <label className="text-xs flex items-center gap-2"><input type="checkbox" checked={m.active !== false} onChange={(e) => setM({ ...m, active: e.target.checked })} />فعّال</label>}
          <div className="flex justify-end gap-2"><Btn kind="ghost" onClick={() => setM(null)}>إلغاء</Btn><Btn onClick={save}>حفظ</Btn></div>
        </Modal>
      )}
    </>
  );
}
