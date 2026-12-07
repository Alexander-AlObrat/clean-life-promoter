// admin/src/ui.jsx — small UI kit (Tailwind)
import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { X, Download, ChevronRight, ChevronLeft, Loader2 } from 'lucide-react';
import { errText, toCSV, signedUrl } from './lib';

export const AuthCtx = createContext(null);
export const useAuth = () => useContext(AuthCtx);

const ToastCtx = createContext(() => {});
export const useToast = () => useContext(ToastCtx);
export function ToastProvider({ children }) {
  const [t, setT] = useState(null);
  const show = useCallback((msg, ok = true) => {
    setT({ msg, ok });
    setTimeout(() => setT(null), 3500);
  }, []);
  return (
    <ToastCtx.Provider value={show}>
      {children}
      {t && (
        <div className={`fixed bottom-6 left-6 z-50 px-4 py-3 rounded-xl shadow-lg text-white text-sm font-bold ${t.ok ? 'bg-emerald-600' : 'bg-red-600'}`}>
          {t.msg}
        </div>
      )}
    </ToastCtx.Provider>
  );
}

/** Runs an async action with toast feedback. */
export function useAction() {
  const toast = useToast();
  return async (fn, okMsg) => {
    try {
      const r = await fn();
      if (r === false) return false; // cancelled by the user
      if (okMsg) toast(okMsg);
      return true;
    } catch (e) {
      toast(errText(e), false);
      return false;
    }
  };
}

export const Btn = ({ children, kind = 'primary', className = '', ...p }) => {
  const k = {
    primary: 'bg-emerald-600 hover:bg-emerald-700 text-white',
    danger: 'bg-red-600 hover:bg-red-700 text-white',
    ghost: 'bg-white border border-slate-300 hover:bg-slate-50 text-slate-700',
    dark: 'bg-slate-900 hover:bg-slate-800 text-white',
  }[kind];
  return (
    <button {...p} className={`px-3 py-1.5 rounded-lg text-xs font-bold disabled:opacity-40 ${k} ${className}`}>
      {children}
    </button>
  );
};

export const Badge = ({ children, color = 'slate' }) => {
  const c = {
    slate: 'bg-slate-100 text-slate-700', green: 'bg-emerald-100 text-emerald-800', red: 'bg-red-100 text-red-700',
    amber: 'bg-amber-100 text-amber-800', blue: 'bg-sky-100 text-sky-800',
  }[color];
  return <span className={`inline-block px-2 py-0.5 rounded-md text-[11px] font-bold whitespace-nowrap ${c}`}>{children}</span>;
};

export const Field = ({ label, children }) => (
  <label className="block text-xs font-bold text-slate-600 space-y-1">
    <span>{label}</span>
    {children}
  </label>
);
export const inputCls = 'w-full border border-slate-300 rounded-lg px-3 py-2 text-sm font-normal text-slate-900 focus:outline-none focus:ring-2 focus:ring-emerald-500';
export const Input = (p) => <input {...p} className={`${inputCls} ${p.className || ''}`} />;
export const Select = ({ options, ...p }) => (
  <select {...p} className={inputCls}>
    {options.map((o) => (Array.isArray(o) ? <option key={o[0]} value={o[0]}>{o[1]}</option> : <option key={o} value={o}>{o}</option>))}
  </select>
);

export function Modal({ title, onClose, children, wide }) {
  return (
    <div className="fixed inset-0 z-40 bg-black/40 flex items-start justify-center p-4 overflow-y-auto" onMouseDown={onClose}>
      <div className={`bg-white rounded-2xl shadow-xl w-full ${wide ? 'max-w-3xl' : 'max-w-lg'} mt-10`} onMouseDown={(e) => e.stopPropagation()}>
        <div className="flex items-center justify-between px-5 py-3 border-b">
          <h3 className="font-bold">{title}</h3>
          <button onClick={onClose}><X className="w-5 h-5" /></button>
        </div>
        <div className="p-5 space-y-3">{children}</div>
      </div>
    </div>
  );
}

/** Prompt-like modal returning the entered text (or null). */
export function usePrompt() {
  const [st, setSt] = useState(null);
  const ask = (title, { placeholder = '', initial = '', required = true } = {}) =>
    new Promise((resolve) => setSt({ title, placeholder, value: initial, required, resolve }));
  const el = st && (
    <Modal title={st.title} onClose={() => { st.resolve(null); setSt(null); }}>
      <textarea className={inputCls} rows={3} autoFocus placeholder={st.placeholder} value={st.value}
        onChange={(e) => setSt({ ...st, value: e.target.value })} />
      <div className="flex gap-2 justify-end">
        <Btn kind="ghost" onClick={() => { st.resolve(null); setSt(null); }}>إلغاء</Btn>
        <Btn disabled={st.required && !st.value.trim()} onClick={() => { st.resolve(st.value.trim()); setSt(null); }}>تأكيد</Btn>
      </div>
    </Modal>
  );
  return [ask, el];
}

/**
 * Server-side paginated table (50 rows/page) with CSV export of the current filter.
 * `query(from, to)` must return a supabase query builder (with count: 'exact').
 */
export function DataTable({ title, columns, query, deps = [], actions, toolbar, rowClass, reloadKey }) {
  const [rows, setRows] = useState([]);
  const [count, setCount] = useState(0);
  const [page, setPage] = useState(0);
  const [loading, setLoading] = useState(true);
  const [err, setErr] = useState(null);
  const size = 50;

  const load = useCallback(async () => {
    setLoading(true);
    setErr(null);
    const { data, error, count: c } = await query(page * size, page * size + size - 1);
    if (error) setErr(errText(error));
    setRows(data || []);
    setCount(c || 0);
    setLoading(false);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [page, reloadKey, ...deps]);

  useEffect(() => { load(); }, [load]);
  useEffect(() => { setPage(0); }, deps); // eslint-disable-line react-hooks/exhaustive-deps

  const exportAll = async () => {
    const all = [];
    for (let p = 0; p < 40; p++) {
      const { data } = await query(p * 500, p * 500 + 499);
      all.push(...(data || []));
      if (!data || data.length < 500) break;
    }
    toCSV(all, columns.filter((c) => c.key || c.csv));
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-200 shadow-sm">
      <div className="flex flex-wrap items-center gap-2 px-4 py-3 border-b">
        <h3 className="font-bold text-sm flex-1">{title} <span className="text-slate-400 font-normal">({count})</span></h3>
        {toolbar}
        <Btn kind="ghost" onClick={exportAll}><Download className="w-3.5 h-3.5 inline ml-1" />CSV</Btn>
      </div>
      {err && <div className="p-4 text-sm text-red-600">{err}</div>}
      <div className="overflow-x-auto">
        <table className="w-full text-xs">
          <thead className="bg-slate-50 text-slate-500">
            <tr>
              {columns.map((c) => <th key={c.label} className="text-right font-bold px-3 py-2 whitespace-nowrap">{c.label}</th>)}
              {actions && <th className="px-3 py-2" />}
            </tr>
          </thead>
          <tbody>
            {loading ? (
              <tr><td colSpan={columns.length + 1} className="p-6 text-center"><Loader2 className="w-5 h-5 animate-spin inline" /></td></tr>
            ) : rows.length === 0 ? (
              <tr><td colSpan={columns.length + 1} className="p-6 text-center text-slate-400">لا توجد بيانات</td></tr>
            ) : (
              rows.map((r) => (
                <tr key={r.id || r.key || JSON.stringify(r)} className={`border-t align-top ${rowClass ? rowClass(r) : ''}`}>
                  {columns.map((c) => <td key={c.label} className="px-3 py-2">{c.render ? c.render(r, load) : r[c.key]}</td>)}
                  {actions && <td className="px-3 py-2 whitespace-nowrap space-x-1 space-x-reverse">{actions(r, load)}</td>}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
      <div className="flex items-center justify-between px-4 py-2 border-t text-xs text-slate-500">
        <span>صفحة {page + 1} من {Math.max(1, Math.ceil(count / size))}</span>
        <div className="flex gap-1">
          <Btn kind="ghost" disabled={page === 0} onClick={() => setPage(page - 1)}><ChevronRight className="w-4 h-4" /></Btn>
          <Btn kind="ghost" disabled={(page + 1) * size >= count} onClick={() => setPage(page + 1)}><ChevronLeft className="w-4 h-4" /></Btn>
        </div>
      </div>
    </div>
  );
}

/** Lazy link to a private Storage file (signed URL on click). */
export function FileLink({ bucket, path, label = 'عرض' }) {
  const toast = useToast();
  return (
    <button className="text-sky-700 underline text-xs ml-2" onClick={async () => {
      try { window.open(await signedUrl(bucket, path), '_blank'); } catch (e) { toast(e.message, false); }
    }}>{label}</button>
  );
}

export const Stat = ({ label, value, sub, color = 'text-slate-800' }) => (
  <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
    <p className="text-xs font-bold text-slate-400">{label}</p>
    <p className={`text-2xl font-black mt-1 ${color}`}>{value}</p>
    {sub && <p className="text-xs text-slate-500 font-bold mt-2">{sub}</p>}
  </div>
);
