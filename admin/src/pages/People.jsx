import React, { useEffect, useState } from 'react';
import { sb, money, ROLE_AR, adminUsers } from '../lib';
import { DataTable, Badge, Btn, Modal, Field, Input, Select, useAuth, useAction } from '../ui';

const DEFAULT_SHIFTS = [{ idx: 1, name: 'فترة كاملة', start: '09:00', end: '17:00' }];
const MONEY_FIELDS = ['advance_limit', 'wallet_balance', 'min_bal_for_advance'];

function ShiftsEditor({ value, onChange }) {
  const shifts = value?.length ? value : DEFAULT_SHIFTS;
  const set = (i, k, v) => onChange(shifts.map((s, j) => (j === i ? { ...s, [k]: v } : s)));
  return (
    <div className="space-y-2">
      {shifts.map((s, i) => (
        <div key={i} className="flex gap-2 items-center">
          <Input value={s.name} onChange={(e) => set(i, 'name', e.target.value)} className="!w-40" />
          <Input type="time" value={s.start} onChange={(e) => set(i, 'start', e.target.value)} />
          <Input type="time" value={s.end} onChange={(e) => set(i, 'end', e.target.value)} />
          {shifts.length > 1 && <Btn kind="ghost" onClick={() => onChange(shifts.filter((_, j) => j !== i).map((x, j) => ({ ...x, idx: j + 1 })))}>×</Btn>}
        </div>
      ))}
      {shifts.length < 3 && (
        <Btn kind="ghost" onClick={() => onChange([...shifts, { idx: shifts.length + 1, name: `الفترة ${shifts.length + 1}`, start: '16:00', end: '21:00' }])}>+ فترة</Btn>
      )}
    </div>
  );
}

function ProfileModal({ data, onClose, onSaved }) {
  const { me, can, promoters } = useAuth();
  const act = useAction();
  const isNew = !data.id;
  const [f, setF] = useState({ role: 'promoter', shifts: DEFAULT_SHIFTS, active: true, ...data, password: '' });
  const up = (k) => (e) => setF({ ...f, [k]: e.target.type === 'checkbox' ? e.target.checked : e.target.value });
  const num = (v) => (v === '' || v === null || v === undefined ? null : Number(v));
  const moneyOnly = me.role === 'accountant';
  const isPromoter = f.role === 'promoter';

  const save = () => act(async () => {
    const fields = {
      full_name: f.full_name, phone: f.phone || null, city: f.city || null,
      supervisor_id: f.supervisor_id || null, supervisor_name: f.supervisor_name || null, supervisor_notes: f.supervisor_notes || null,
      performance_rating: num(f.performance_rating), evaluation_date: f.evaluation_date || null,
      advance_limit: num(f.advance_limit), wallet_balance: num(f.wallet_balance) ?? 0, min_bal_for_advance: num(f.min_bal_for_advance) ?? 0,
      daily_target: num(f.daily_target) ?? 0, late_grace_min: num(f.late_grace_min), biometric_required: !!f.biometric_required,
      shifts: f.shifts,
    };
    if (isNew) {
      if (!f.full_name || !f.password || (isPromoter ? !f.phone : !(f.email || f.phone))) throw new Error('الاسم وكلمة المرور ورقم الهاتف (أو البريد للموظف) مطلوبة');
      await adminUsers({ action: 'create', ...fields, role: f.role, email: f.email || undefined, password: f.password });
    } else {
      const patch = moneyOnly ? Object.fromEntries(MONEY_FIELDS.map((k) => [k, fields[k]])) : fields;
      if (!moneyOnly && me.role === 'admin') patch.role = f.role;
      const { error } = await sb.from('profiles').update(patch).eq('id', f.id);
      if (error) throw error;
    }
    onSaved(); onClose();
  }, isNew ? 'تم إنشاء الحساب — سيُطلب من المستخدم تغيير كلمة المرور عند أول دخول' : 'تم الحفظ');

  const supervisors = promoters.filter((p) => p.role === 'supervisor');
  const dis = moneyOnly;
  return (
    <Modal title={isNew ? 'حساب جديد' : `تعديل: ${data.full_name}`} onClose={onClose} wide>
      <div className="grid grid-cols-2 gap-3">
        <Field label="الاسم الكامل *"><Input value={f.full_name || ''} onChange={up('full_name')} disabled={dis} /></Field>
        <Field label="الدور">
          <Select value={f.role} onChange={up('role')} disabled={!(isNew ? can('staff.manage') : me.role === 'admin')}
            options={Object.entries(ROLE_AR)} />
        </Field>
        <Field label={isPromoter ? 'رقم الهاتف (اسم الدخول) *' : 'رقم الهاتف'}><Input value={f.phone || ''} onChange={up('phone')} dir="ltr" disabled={dis || (!isNew && isPromoter)} /></Field>
        {!isPromoter && <Field label="البريد الإلكتروني (اسم الدخول)"><Input value={f.email || ''} onChange={up('email')} dir="ltr" disabled={!isNew} /></Field>}
        {isNew && <Field label="كلمة مرور مؤقتة * (6 خانات على الأقل)"><Input value={f.password} onChange={up('password')} dir="ltr" /></Field>}
        <Field label="المدينة"><Input value={f.city || ''} onChange={up('city')} disabled={dis} /></Field>
      </div>
      {isPromoter && <>
        <h4 className="font-bold text-sm pt-2">المالية</h4>
        <div className="grid grid-cols-3 gap-3">
          <Field label="سقف السلفة (فارغ = النسبة من الأساسي)"><Input type="number" value={f.advance_limit ?? ''} onChange={up('advance_limit')} /></Field>
          <Field label="رصيد المحفظة (تعديل يدوي يُسجّل)"><Input type="number" value={f.wallet_balance ?? 0} onChange={up('wallet_balance')} /></Field>
          <Field label="منع السلفة إذا الرصيد ≥ (0 = معطل)"><Input type="number" value={f.min_bal_for_advance ?? 0} onChange={up('min_bal_for_advance')} /></Field>
        </div>
        <h4 className="font-bold text-sm pt-2">الدوام والتقييم</h4>
        <div className="grid grid-cols-3 gap-3">
          <Field label="المشرف">
            <Select value={f.supervisor_id || ''} onChange={up('supervisor_id')} disabled={dis}
              options={[['', '—'], ...supervisors.map((s) => [s.id, s.full_name])]} />
          </Field>
          <Field label="سماحية التأخير (دقيقة، فارغ = الإعداد العام)"><Input type="number" value={f.late_grace_min ?? ''} onChange={up('late_grace_min')} disabled={dis} /></Field>
          <Field label="الهدف اليومي للمبيعات"><Input type="number" value={f.daily_target ?? 0} onChange={up('daily_target')} disabled={dis} /></Field>
          <Field label="تقييم المشرف (من 5)"><Input type="number" step="0.1" max="5" value={f.performance_rating ?? ''} onChange={up('performance_rating')} disabled={dis} /></Field>
          <Field label="تاريخ التقييم"><Input type="date" value={f.evaluation_date || ''} onChange={up('evaluation_date')} disabled={dis} /></Field>
          <Field label="اسم المشرف المعروض"><Input value={f.supervisor_name || ''} onChange={up('supervisor_name')} disabled={dis} /></Field>
        </div>
        <Field label="ملاحظات المشرف (تظهر للمروج)"><Input value={f.supervisor_notes || ''} onChange={up('supervisor_notes')} disabled={dis} /></Field>
        <Field label="فترات الدوام (حتى 3)">{dis ? null : <ShiftsEditor value={f.shifts} onChange={(s) => setF({ ...f, shifts: s })} />}</Field>
        <label className="text-xs flex items-center gap-2"><input type="checkbox" checked={!!f.biometric_required} onChange={up('biometric_required')} disabled={dis} />طلب البصمة عند فتح التطبيق</label>
      </>}
      <div className="flex justify-end gap-2 pt-2"><Btn kind="ghost" onClick={onClose}>إلغاء</Btn><Btn onClick={save}>حفظ</Btn></div>
    </Modal>
  );
}

function SalaryModal({ p, onClose }) {
  const act = useAction();
  const [s, setS] = useState(null);
  useEffect(() => {
    sb.from('salary_structures').select('*').eq('promoter_id', p.id).maybeSingle()
      .then(({ data }) => setS(data || { promoter_id: p.id, basic: 0, commission_rate: 0, allowances: 0, late_penalty: 0, absence_deduction_per_day: 0, working_days: 26 }));
  }, [p.id]);
  if (!s) return null;
  const up = (k) => (e) => setS({ ...s, [k]: e.target.value });
  const save = () => act(async () => {
    const row = Object.fromEntries(Object.entries(s).filter(([k]) => k !== 'updated_at').map(([k, v]) => [k, k === 'promoter_id' ? v : Number(v)]));
    const { error } = await sb.from('salary_structures').upsert(row);
    if (error) throw error; onClose();
  }, 'تم حفظ هيكل الراتب');
  return (
    <Modal title={`هيكل راتب: ${p.full_name}`} onClose={onClose}>
      <div className="grid grid-cols-2 gap-3">
        <Field label="الراتب الأساسي"><Input type="number" value={s.basic} onChange={up('basic')} /></Field>
        <Field label="نسبة العمولة (0.05 = 5%)"><Input type="number" step="0.001" value={s.commission_rate} onChange={up('commission_rate')} /></Field>
        <Field label="البدلات"><Input type="number" value={s.allowances} onChange={up('allowances')} /></Field>
        <Field label="أيام العمل في الشهر"><Input type="number" value={s.working_days} onChange={up('working_days')} /></Field>
        <Field label="خصم يوم الغياب"><Input type="number" value={s.absence_deduction_per_day} onChange={up('absence_deduction_per_day')} /></Field>
        <Field label="غرامة التأخير (للمرة)"><Input type="number" value={s.late_penalty} onChange={up('late_penalty')} /></Field>
      </div>
      <div className="flex justify-end gap-2"><Btn kind="ghost" onClick={onClose}>إلغاء</Btn><Btn onClick={save}>حفظ</Btn></div>
    </Modal>
  );
}

function AssignModal({ p, onClose }) {
  const act = useAction();
  const [rows, setRows] = useState([]);
  const [stores, setStores] = useState([]);
  const [n, setN] = useState({ supermarket_id: '', shift_start: '09:00', shift_end: '17:00' });
  const load = async () => {
    const [{ data: a }, { data: s }] = await Promise.all([
      sb.from('assignments').select('*, supermarket:supermarkets(name)').eq('promoter_id', p.id),
      sb.from('supermarkets').select('id, name').eq('active', true).order('name'),
    ]);
    setRows(a || []); setStores(s || []);
  };
  useEffect(() => { load(); }, [p.id]); // eslint-disable-line react-hooks/exhaustive-deps
  return (
    <Modal title={`السوبرماركتات المُسندة: ${p.full_name}`} onClose={onClose}>
      {rows.length === 0 && <p className="text-xs text-slate-500">لا توجد إسنادات. المروج لن يستطيع تسجيل الحضور.</p>}
      {rows.map((r) => (
        <div key={r.id} className="flex items-center gap-2 text-sm border-b py-2">
          <span className="flex-1 font-bold">{r.supermarket?.name}</span>
          <span className="text-xs text-slate-500">{r.shift_start?.slice(0, 5)} - {r.shift_end?.slice(0, 5)}</span>
          <Btn kind="danger" onClick={() => window.confirm('إلغاء الإسناد؟') && act(async () => {
            const { error } = await sb.from('assignments').delete().eq('id', r.id); if (error) throw error; load();
          }, 'تم الإلغاء')}>إلغاء</Btn>
        </div>
      ))}
      <div className="flex gap-2 items-end pt-2">
        <div className="flex-1"><Field label="سوبرماركت"><Select value={n.supermarket_id} onChange={(e) => setN({ ...n, supermarket_id: e.target.value })}
          options={[['', 'اختر...'], ...stores.filter((s) => !rows.some((r) => r.supermarket_id === s.id)).map((s) => [s.id, s.name])]} /></Field></div>
        <Input type="time" value={n.shift_start} onChange={(e) => setN({ ...n, shift_start: e.target.value })} className="!w-28" />
        <Input type="time" value={n.shift_end} onChange={(e) => setN({ ...n, shift_end: e.target.value })} className="!w-28" />
        <Btn disabled={!n.supermarket_id} onClick={() => act(async () => {
          const { error } = await sb.from('assignments').insert({ promoter_id: p.id, ...n, active: true }); if (error) throw error;
          setN({ ...n, supermarket_id: '' }); load();
        }, 'تم الإسناد')}>إضافة</Btn>
      </div>
    </Modal>
  );
}

export default function People() {
  const { can, me, reloadPromoters } = useAuth();
  const act = useAction();
  const [role, setRole] = useState('promoter');
  const [q, setQ] = useState('');
  const [modal, setModal] = useState(null);
  const [reload, setReload] = useState(0);
  const refresh = () => { setReload((x) => x + 1); reloadPromoters(); };

  const setPassword = (p) => {
    const pw = window.prompt(`كلمة مرور مؤقتة جديدة لـ ${p.full_name} (6 خانات على الأقل).\n${p.auth_user_id ? '' : 'سيتم إنشاء حساب دخول لهذا الملف.'}`);
    if (pw) act(() => adminUsers({ action: 'set_password', profile_id: p.id, password: pw }).then(refresh), 'تم — سيُطلب تغييرها عند أول دخول');
  };
  const toggle = (p) => window.confirm(p.active ? `إيقاف حساب ${p.full_name}؟ سيتم تسجيل خروجه من التطبيق.` : `تفعيل حساب ${p.full_name}؟`) &&
    act(() => adminUsers({ action: 'set_active', profile_id: p.id, active: !p.active }).then(refresh), 'تم');

  return (
    <>
      <DataTable
        title="الحسابات"
        reloadKey={reload}
        deps={[role, q]}
        query={(a, b) => {
          let x = sb.from('profiles').select('*', { count: 'exact' }).order('full_name').range(a, b);
          if (role === 'staff') x = x.neq('role', 'promoter'); else x = x.eq('role', 'promoter');
          if (q) x = x.or(`full_name.ilike.%${q.replace(/[,()]/g, '')}%,phone.ilike.%${q.replace(/[,()]/g, '')}%`);
          return x;
        }}
        toolbar={<>
          <Input placeholder="بحث بالاسم أو الهاتف" value={q} onChange={(e) => setQ(e.target.value)} className="!w-48" />
          <div className="w-32"><Select value={role} onChange={(e) => setRole(e.target.value)} options={[['promoter', 'المروجون'], ['staff', 'الموظفون']]} /></div>
          {can('promoters.manage') && <Btn onClick={() => setModal({ type: 'profile', data: { role: role === 'staff' && can('staff.manage') ? 'supervisor' : 'promoter' } })}>+ حساب جديد</Btn>}
        </>}
        rowClass={(r) => (r.active === false ? 'opacity-50' : '')}
        columns={[
          { label: 'الاسم', render: (r) => <b>{r.full_name}</b>, csv: (r) => r.full_name },
          { label: 'الهاتف / البريد', render: (r) => <span dir="ltr">{r.phone || r.email}</span>, csv: (r) => r.phone || r.email },
          { label: 'الدور', render: (r) => ROLE_AR[r.role], csv: (r) => r.role },
          { label: 'المحفظة', render: (r) => (r.role === 'promoter' ? money(r.wallet_balance) : '—'), csv: (r) => r.wallet_balance },
          { label: 'سقف السلفة', render: (r) => (r.role === 'promoter' ? (r.advance_limit == null ? 'نسبة من الأساسي' : money(r.advance_limit)) : '—'), csv: (r) => r.advance_limit },
          { label: 'الفترات', render: (r) => (r.shifts || []).map((s) => `${s.start}-${s.end}`).join(' / '), csv: (r) => JSON.stringify(r.shifts) },
          { label: 'التقييم', render: (r) => (r.performance_rating ? `${r.performance_rating} ⭐` : '—'), csv: (r) => r.performance_rating },
          { label: 'الدخول', render: (r) => (r.auth_user_id ? <Badge color="green">مفعّل</Badge> : <Badge color="red">بلا كلمة مرور</Badge>), csv: (r) => !!r.auth_user_id },
          { label: 'الحالة', render: (r) => (r.active === false ? <Badge color="red">موقوف</Badge> : <Badge color="green">نشط</Badge>), csv: (r) => r.active },
        ]}
        actions={(r) => {
          const manageable = r.role === 'promoter' || me.role === 'admin';
          return (
            <>
              {(can('promoters.manage') || can('promoters.money')) && manageable && <Btn kind="ghost" onClick={() => setModal({ type: 'profile', data: r })}>تعديل</Btn>}
              {r.role === 'promoter' && can('salary.manage') && <Btn kind="ghost" onClick={() => setModal({ type: 'salary', p: r })}>الراتب</Btn>}
              {r.role === 'promoter' && can('assignments.manage') && <Btn kind="ghost" onClick={() => setModal({ type: 'assign', p: r })}>السوبرات</Btn>}
              {can('promoters.manage') && manageable && r.id !== me.id && <>
                <Btn kind="ghost" onClick={() => setPassword(r)}>{r.auth_user_id ? 'كلمة مرور' : 'إنشاء دخول'}</Btn>
                <Btn kind={r.active === false ? 'primary' : 'danger'} onClick={() => toggle(r)}>{r.active === false ? 'تفعيل' : 'إيقاف'}</Btn>
              </>}
            </>
          );
        }}
      />
      {modal?.type === 'profile' && <ProfileModal data={modal.data} onClose={() => setModal(null)} onSaved={refresh} />}
      {modal?.type === 'salary' && <SalaryModal p={modal.p} onClose={() => setModal(null)} />}
      {modal?.type === 'assign' && <AssignModal p={modal.p} onClose={() => setModal(null)} />}
    </>
  );
}
