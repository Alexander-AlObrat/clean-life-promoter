// admin/src/App.jsx — Clean Life admin portal (staff only)
import React, { useEffect, useMemo, useState } from 'react';
import {
  LayoutDashboard, Clock, BarChart3, ShoppingBag, CreditCard, Wallet, Scale, Receipt, Users, Store, Package, Settings, LogOut, Loader2,
} from 'lucide-react';
import { sb, loginToEmail, ROLE_AR, can, errText } from './lib';
import { AuthCtx, ToastProvider, Btn, Input, Field } from './ui';
import Dashboard from './pages/Dashboard';
import Attendance from './pages/Attendance';
import Sales from './pages/Sales';
import Requests from './pages/Requests';
import Advances from './pages/Advances';
import WalletPage from './pages/Wallet';
import Objections from './pages/Objections';
import Payroll from './pages/Payroll';
import People from './pages/People';
import Supermarkets from './pages/Supermarkets';
import Products from './pages/Products';
import SettingsPage from './pages/Settings';

const NAV = [
  { id: 'dashboard', label: 'الرئيسية', icon: LayoutDashboard, el: Dashboard },
  { id: 'attendance', label: 'الحضور', icon: Clock, el: Attendance },
  { id: 'sales', label: 'تقارير المبيعات', icon: BarChart3, el: Sales },
  { id: 'requests', label: 'الطلبات وأوامر الشراء', icon: ShoppingBag, el: Requests },
  { id: 'advances', label: 'السلف', icon: CreditCard, el: Advances, roles: ['admin', 'accountant', 'supervisor', 'hr'] },
  { id: 'wallet', label: 'المحفظة والسحوبات', icon: Wallet, el: WalletPage, roles: ['admin', 'accountant', 'hr', 'supervisor'] },
  { id: 'objections', label: 'الاعتراضات المالية', icon: Scale, el: Objections, roles: ['admin', 'accountant', 'hr', 'supervisor'] },
  { id: 'payroll', label: 'الرواتب', icon: Receipt, el: Payroll, roles: ['admin', 'accountant', 'hr'] },
  { id: 'people', label: 'المروجون والموظفون', icon: Users, el: People },
  { id: 'supermarkets', label: 'السوبرماركتات والتوزيع', icon: Store, el: Supermarkets },
  { id: 'products', label: 'الأصناف', icon: Package, el: Products },
  { id: 'settings', label: 'الإعدادات', icon: Settings, el: SettingsPage, roles: ['admin'] },
];

function Login({ onError }) {
  const [id, setId] = useState('');
  const [pw, setPw] = useState('');
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState(onError);
  const submit = async (e) => {
    e.preventDefault();
    setBusy(true);
    setErr(null);
    const { error } = await sb.auth.signInWithPassword({ email: loginToEmail(id), password: pw });
    if (error) setErr(error.message.includes('Invalid') ? 'بيانات الدخول غير صحيحة' : errText(error));
    setBusy(false);
  };
  return (
    <div className="min-h-screen flex items-center justify-center p-4" dir="rtl">
      <form onSubmit={submit} className="bg-white w-full max-w-sm rounded-2xl shadow p-6 space-y-4">
        <div className="text-center">
          <div className="w-12 h-12 mx-auto rounded-xl bg-emerald-600 text-white flex items-center justify-center font-black text-xl">CL</div>
          <h1 className="font-black text-lg mt-2">لوحة إدارة Clean Life</h1>
          <p className="text-xs text-slate-500">للموظفين فقط</p>
        </div>
        <Field label="البريد الإلكتروني أو رقم الهاتف"><Input value={id} onChange={(e) => setId(e.target.value)} dir="ltr" autoFocus /></Field>
        <Field label="كلمة المرور"><Input type="password" value={pw} onChange={(e) => setPw(e.target.value)} dir="ltr" /></Field>
        {err && <p className="text-xs text-red-600 font-bold">{err}</p>}
        <Btn className="w-full py-2.5 text-sm" disabled={busy || !id || !pw}>{busy ? '...' : 'دخول'}</Btn>
      </form>
    </div>
  );
}

export default function App() {
  const [session, setSession] = useState(undefined);
  const [me, setMe] = useState(null);
  const [denied, setDenied] = useState(null);
  const [promoters, setPromoters] = useState([]);
  const [tab, setTab] = useState(() => localStorage.getItem('cl_tab') || 'dashboard');

  useEffect(() => {
    sb.auth.getSession().then(({ data }) => setSession(data.session));
    const { data } = sb.auth.onAuthStateChange((_e, s) => setSession(s));
    return () => data.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (!session) { setMe(null); return; }
    (async () => {
      const { data } = await sb.from('profiles').select('*').eq('auth_user_id', session.user.id).maybeSingle();
      if (!data || data.active === false || data.role === 'promoter') {
        setDenied(!data ? 'الحساب غير مرتبط بملف موظف' : data.role === 'promoter' ? 'حسابات المروجين تستخدم تطبيق الجوال' : 'الحساب موقوف');
        await sb.auth.signOut();
        return;
      }
      setDenied(null);
      setMe(data);
    })();
  }, [session]);

  const reloadPromoters = async () => {
    const { data } = await sb.from('profiles').select('id, full_name, phone, role, active').order('full_name');
    setPromoters(data || []);
  };
  useEffect(() => { if (me) reloadPromoters(); }, [me]);

  const nav = useMemo(() => NAV.filter((n) => !n.roles || (me && n.roles.includes(me.role))), [me]);
  useEffect(() => { localStorage.setItem('cl_tab', tab); }, [tab]);

  if (session === undefined) return <div className="p-10 text-center"><Loader2 className="animate-spin inline" /></div>;
  if (!session || !me) return <ToastProvider><Login onError={denied} key={denied} /></ToastProvider>;

  const Page = (nav.find((n) => n.id === tab) || nav[0]).el;
  const ctx = {
    me, role: me.role, can: (a) => can(me.role, a), promoters, reloadPromoters,
    nameOf: (id) => promoters.find((p) => p.id === id)?.full_name || '—',
  };

  return (
    <AuthCtx.Provider value={ctx}>
      <ToastProvider>
        <div className="min-h-screen flex bg-slate-100 text-slate-800" dir="rtl">
          <aside className="w-60 shrink-0 bg-slate-900 text-white flex flex-col p-3">
            <div className="flex items-center gap-3 px-2 py-3 border-b border-slate-800">
              <div className="w-9 h-9 rounded-xl bg-emerald-600 flex items-center justify-center font-black">CL</div>
              <div>
                <p className="font-bold text-sm">Clean Life</p>
                <p className="text-[11px] text-slate-400">{me.full_name} • {ROLE_AR[me.role]}</p>
              </div>
            </div>
            <nav className="flex-1 mt-3 space-y-0.5">
              {nav.map((n) => {
                const I = n.icon;
                return (
                  <button key={n.id} onClick={() => setTab(n.id)}
                    className={`w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-semibold ${tab === n.id ? 'bg-emerald-600' : 'text-slate-300 hover:bg-slate-800'}`}>
                    <I className="w-4 h-4" />{n.label}
                  </button>
                );
              })}
            </nav>
            <button onClick={() => sb.auth.signOut()} className="flex items-center gap-2 px-3 py-2 text-sm text-slate-300 hover:text-white">
              <LogOut className="w-4 h-4" />تسجيل الخروج
            </button>
          </aside>
          <main className="flex-1 min-w-0 p-6 space-y-5 overflow-y-auto">
            <h2 className="text-lg font-black">{(nav.find((n) => n.id === tab) || nav[0]).label}</h2>
            <Page />
          </main>
        </div>
      </ToastProvider>
    </AuthCtx.Provider>
  );
}
