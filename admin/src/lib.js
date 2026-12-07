// admin/src/lib.js — Supabase client, roles, helpers
import { createClient } from '@supabase/supabase-js';

// Public anon key only. Security = Supabase Auth + RLS (FULL_DATABASE_SETUP.sql).
// Override with VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY in admin/.env
export const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL || 'https://YOUR_PROJECT_REF.supabase.co';
const ANON =
  import.meta.env.VITE_SUPABASE_ANON_KEY ||
  'YOUR_SUPABASE_ANON_KEY';

export const sb = createClient(SUPABASE_URL, ANON);

// keep in sync with app/lib/core/auth/auth_service.dart and functions/admin-users
export const PHONE_DOMAIN = 'phone.cleanlife.app';
export const loginToEmail = (v) => {
  const s = v.trim();
  if (s.includes('@')) return s.toLowerCase();
  let d = s.replace(/\D/g, '');
  if (d.startsWith('00967')) d = d.slice(5);
  if (d.startsWith('967') && d.length > 9) d = d.slice(3);
  if (d.startsWith('0')) d = d.slice(1);
  return `${d}@${PHONE_DOMAIN}`;
};

export const ROLE_AR = {
  promoter: 'مروج', supervisor: 'مشرف', hr: 'موارد بشرية', accountant: 'محاسب', warehouse: 'مستودع', admin: 'مدير النظام',
};

// what each role may DO (RLS enforces the same on the server)
export const can = (role, action) => {
  const m = {
    'attendance.review': ['admin', 'hr', 'supervisor'],
    'sales.review': ['admin', 'supervisor'],
    'requests.status': ['admin', 'warehouse', 'supervisor'],
    'advances.decide': ['admin', 'accountant', 'supervisor', 'hr'],
    'advances.pay': ['admin', 'accountant'],
    'payouts.decide': ['admin', 'accountant'],
    'transfers.create': ['admin', 'accountant'],
    'objections.reply': ['admin', 'accountant', 'hr'],
    'payroll.manage': ['admin', 'accountant'],
    'promoters.manage': ['admin', 'hr'],
    'promoters.money': ['admin', 'hr', 'accountant'],
    'salary.manage': ['admin', 'accountant', 'hr'],
    'assignments.manage': ['admin', 'hr', 'supervisor'],
    'supermarkets.manage': ['admin', 'hr', 'supervisor'],
    'products.manage': ['admin', 'warehouse'],
    'settings.manage': ['admin'],
    'staff.manage': ['admin'],
  };
  return (m[action] || []).includes(role);
};

export const money = (v) => `${Math.round(Number(v || 0)).toLocaleString('en-US')} ر.ي`;
export const dt = (v) => (v ? new Date(v).toLocaleString('ar-YE', { dateStyle: 'short', timeStyle: 'short' }) : '—');
export const d = (v) => (v ? new Date(v).toLocaleDateString('ar-YE') : '—');
export const todayISO = () => {
  const n = new Date();
  return new Date(n.getFullYear(), n.getMonth(), n.getDate()).toISOString();
};

export const errText = (e) => {
  const m = e?.message || String(e);
  const map = {
    INVALID_TRANSITION: 'انتقال حالة غير مسموح',
    PAYOUT_ALREADY_DECIDED: 'تم البت في هذا الطلب مسبقاً',
    INSUFFICIENT_BALANCE: 'رصيد المروج غير كافٍ',
    ACCOUNTANT_MONEY_FIELDS_ONLY: 'المحاسب يعدّل الحقول المالية فقط',
    ONLY_ADMIN_CHANGES_ROLES: 'تغيير الأدوار للمدير فقط',
    FORBIDDEN: 'غير مسموح لدورك',
    ACCOUNT_EXISTS: 'يوجد حساب بنفس الرقم/البريد',
    WEAK_PASSWORD: 'كلمة المرور يجب ألا تقل عن 6 خانات',
  };
  const k = Object.keys(map).find((x) => m.includes(x));
  return k ? map[k] : m;
};

export const toCSV = (rows, cols) => {
  const esc = (v) => `"${String(v ?? '').replace(/"/g, '""')}"`;
  const head = cols.map((c) => esc(c.label)).join(',');
  const body = rows.map((r) => cols.map((c) => esc(c.csv ? c.csv(r) : r[c.key])).join(',')).join('\n');
  const blob = new Blob(['﻿' + head + '\n' + body], { type: 'text/csv;charset=utf-8' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = `export_${new Date().toISOString().slice(0, 10)}.csv`;
  a.click();
  URL.revokeObjectURL(a.href);
};

export const parseCSV = (text) => {
  const lines = text.replace(/^﻿/, '').split(/\r?\n/).filter((l) => l.trim());
  const split = (l) => {
    const out = []; let cur = ''; let q = false;
    for (let i = 0; i < l.length; i++) {
      const ch = l[i];
      if (q) { if (ch === '"' && l[i + 1] === '"') { cur += '"'; i++; } else if (ch === '"') q = false; else cur += ch; }
      else if (ch === '"') q = true; else if (ch === ',') { out.push(cur); cur = ''; } else cur += ch;
    }
    out.push(cur); return out.map((s) => s.trim());
  };
  const [h, ...rest] = lines.map(split);
  return rest.map((r) => Object.fromEntries(h.map((k, i) => [k, r[i]])));
};

/** Calls the admin-users Edge Function with the staff member's JWT. */
export const adminUsers = async (body) => {
  const { data, error } = await sb.functions.invoke('admin-users', { body });
  if (error) {
    if (error.name === 'FunctionsFetchError' || /Failed to send/i.test(error.message)) {
      throw new Error('دالة admin-users غير منشورة على Supabase (أو لا يوجد اتصال). انشرها من Edge Functions ثم أعد المحاولة.');
    }
    let msg = error.message;
    try { msg = (await error.context.json()).error || msg; } catch { /* ignore */ }
    throw new Error(msg);
  }
  if (data?.error) throw new Error(data.error);
  return data;
};

export const signedUrl = async (bucket, path) => {
  const { data, error } = await sb.storage.from(bucket).createSignedUrl(path, 600);
  if (error) throw new Error('الملف لم يُرفع بعد من جهاز المروج');
  return data.signedUrl;
};
