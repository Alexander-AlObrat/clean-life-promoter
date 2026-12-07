import React, { useEffect, useState } from 'react';
import { sb, dt } from '../lib';
import { Btn, Input, Field, useAction } from '../ui';

const LABELS = {
  timezone: 'المنطقة الزمنية (IANA)',
  late_grace_minutes: 'سماحية التأخير الافتراضية (دقيقة)',
  geofence_radius_m: 'نطاق الحضور الافتراضي (متر)',
  advance_max_pct: 'سقف السلفة % من الأساسي (إن لم يُحدد سقف يدوي)',
  max_advances_month: 'أقصى عدد طلبات سلفة شهرياً',
  report_edit_lock_hours: 'مهلة تعديل تقرير المبيعات (ساعة)',
  formal_order_sla_hours: 'مهلة الرد على الطلب الرسمي (ساعة)',
  selfie_required: 'إلزام صورة شخصية عند الحضور (true/false)',
  forgot_signout_hours: 'إغلاق الحضور المنسي بعد (ساعة)',
  currency: 'رمز العملة',
  currency_name: 'اسم العملة',
};

export default function SettingsPage() {
  const act = useAction();
  const [rows, setRows] = useState([]);
  const [audit, setAudit] = useState([]);
  const load = async () => {
    const [{ data }, { data: a }] = await Promise.all([
      sb.from('settings').select('*').order('key'),
      sb.from('audit_log').select('*').order('at', { ascending: false }).limit(30),
    ]);
    setRows(data || []); setAudit(a || []);
  };
  useEffect(() => { load(); }, []);

  return (
    <div className="grid lg:grid-cols-2 gap-5">
      <div className="bg-white rounded-2xl border p-5 space-y-3">
        <h3 className="font-bold text-sm">قواعد العمل</h3>
        {rows.map((r, i) => (
          <Field key={r.key} label={LABELS[r.key] || r.key}>
            <Input value={r.value} dir="ltr" onChange={(e) => setRows(rows.map((x, j) => (j === i ? { ...x, value: e.target.value } : x)))} />
          </Field>
        ))}
        <Btn onClick={() => act(async () => {
          const { error } = await sb.from('settings').upsert(rows.map(({ key, value }) => ({ key, value })));
          if (error) throw error; load();
        }, 'تم حفظ الإعدادات')}>حفظ</Btn>
      </div>
      <div className="bg-white rounded-2xl border p-5">
        <h3 className="font-bold text-sm mb-3">سجل التدقيق (آخر 30 عملية مالية/إدارية)</h3>
        <div className="space-y-2 text-xs">
          {audit.map((a) => (
            <div key={a.id} className="border-b pb-1">
              <b>{a.action}</b> • {a.entity} • {dt(a.at)}
              <div className="text-slate-500 break-all" dir="ltr">{JSON.stringify(a.data)}</div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
