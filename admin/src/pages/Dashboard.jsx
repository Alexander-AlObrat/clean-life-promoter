import React, { useEffect, useState } from 'react';
import { sb, money, todayISO } from '../lib';
import { Stat, useAuth } from '../ui';

export default function Dashboard() {
  const { promoters } = useAuth();
  const [s, setS] = useState(null);

  useEffect(() => {
    (async () => {
      const t = todayISO();
      const today = t.slice(0, 10);
      const cnt = (q) => q.then((r) => r.count || 0);
      const [attToday, openNow, flagged, sales, advPending, payPending, formalOpen, objPending, reqNew] = await Promise.all([
        cnt(sb.from('attendance').select('id', { count: 'exact', head: true }).gte('in_client_time', t)),
        cnt(sb.from('attendance').select('id', { count: 'exact', head: true }).eq('status', 'open')),
        cnt(sb.from('attendance').select('id', { count: 'exact', head: true }).eq('flagged', true).gte('in_client_time', t)),
        sb.from('sales_reports').select('total').eq('report_date', today).neq('status', 'rejected').then((r) => (r.data || []).reduce((a, x) => a + Number(x.total || 0), 0)),
        cnt(sb.from('advances').select('id', { count: 'exact', head: true }).eq('status', 'pending')),
        cnt(sb.from('payout_requests').select('id', { count: 'exact', head: true }).eq('status', 'pending')),
        cnt(sb.from('product_requests').select('id', { count: 'exact', head: true }).eq('type', 'formal_order').not('status', 'in', '(delivered,rejected)')),
        cnt(sb.from('financial_objections').select('id', { count: 'exact', head: true }).eq('status', 'pending')),
        cnt(sb.from('product_requests').select('id', { count: 'exact', head: true }).eq('status', 'new')),
      ]);
      setS({ attToday, openNow, flagged, sales, advPending, payPending, formalOpen, objPending, reqNew });
    })();
  }, []);

  if (!s) return <p className="text-sm text-slate-500">جارٍ التحميل...</p>;
  const activePromoters = promoters.filter((p) => p.role === 'promoter' && p.active !== false).length;
  return (
    <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
      <Stat label="مبيعات اليوم" value={money(s.sales)} />
      <Stat label="الحاضرون الآن" value={`${s.openNow} / ${activePromoters}`} sub={`${s.attToday} تسجيل حضور اليوم`} />
      <Stat label="سجلات حضور للمراجعة اليوم" value={s.flagged} color={s.flagged ? 'text-red-600' : undefined} sub="خارج النطاق / موقع وهمي / بدون GPS" />
      <Stat label="أوامر شراء رسمية مفتوحة" value={s.formalOpen} color={s.formalOpen ? 'text-red-600' : undefined} sub={`${s.reqNew} طلب جديد`} />
      <Stat label="سلف بانتظار القرار" value={s.advPending} color="text-amber-600" />
      <Stat label="طلبات سحب معلقة" value={s.payPending} color="text-amber-600" />
      <Stat label="اعتراضات مالية معلقة" value={s.objPending} />
    </div>
  );
}
