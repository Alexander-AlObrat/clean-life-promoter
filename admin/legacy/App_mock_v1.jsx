import React, { useState } from 'react';
import { 
  LayoutDashboard, 
  Clock, 
  ShoppingBag, 
  FileText, 
  CreditCard, 
  Store, 
  AlertTriangle, 
  CheckCircle2, 
  XCircle,
  Download,
  Users,
  Wallet,
  Scale,
  Cloud
} from 'lucide-react';

export default function App() {
  const [activeTab, setActiveTab] = useState('dashboard');

  // Promoters & Manager-defined Advance Limits & Supervisor Evaluations
  const [promoters, setPromoters] = useState([
    {
      id: 'b7f41728-b557-4d8f-d02c-4567890123ef',
      name: 'أحمد محمد العولقي',
      phone: '770123456',
      city: 'صنعاء',
      advanceLimit: 80000,
      walletBalance: 185000,
      performanceRating: 4.8,
      supervisorName: 'م. خالد الصنعاني',
      supervisorNotes: 'التزام ممتاز بالزي الميداني وترتيب الرفوف وتحقيق التارغت.',
      assignedStores: ['سوبرماركت بن داود - حدة', 'مركز الجندول - الستين', 'هايبر شاهر - الصافية', 'كارفور - الزبيري']
    },
    {
      id: 'c8a52839-c668-4e9a-e13d-5678901234fa',
      name: 'سارة محمد العلي',
      phone: '771234567',
      city: 'صنعاء',
      advanceLimit: 100000,
      walletBalance: 210000,
      performanceRating: 4.6,
      supervisorName: 'م. خالد الصنعاني',
      supervisorNotes: 'نشاط عالي في توزيع العينات والتواصل مع مسؤولي الفروع.',
      assignedStores: ['مركز الجندول - الستين', 'هايبر شاهر - الصافية']
    }
  ]);

  // Payout Requests & Company Transfers
  const [payoutRequests, setPayoutRequests] = useState([
    {
      id: 'REQ-101',
      promoter: 'أحمد محمد العولقي',
      category: 'محفظة إلكترونية',
      subChannel: 'محفظة جوالي (Jawaali)',
      amount: 50000,
      recipient: '770123456 (أحمد العولقي)',
      date: '2026-10-24',
      status: 'pending'
    }
  ]);

  const [companyTransfers, setCompanyTransfers] = useState([
    {
      id: 'TRX-9012',
      promoter: 'أحمد محمد العولقي',
      title: 'حوالة صادرة من الشركة عبر الكريمي',
      method: 'الكريمي إكسبرس',
      amount: 50000,
      refNo: '98234102',
      date: '2026-10-18',
      status: 'completed'
    }
  ]);

  // Financial Objections
  const [objections, setObjections] = useState([
    {
      id: 'OBJ-104',
      promoter: 'أحمد محمد العولقي',
      title: 'اعتراض على خصم يوم غياب 12 أكتوبر',
      category: 'اعتراض على خصم غياب',
      month: 'أكتوبر 2026',
      amount: 5769,
      reason: 'كنت حاضراً في سوبرماركت بن داود وتم تأكيد الحضور من قِبل مسؤول الفرع',
      date: '2026-10-14',
      status: 'resolved',
      adminReply: 'تم التأكد من سجل البصمة اليدوي وإلغاء الخصم وإضافة المبلغ لرصيدك في المحفظة.'
    }
  ]);

  // Orders
  const [orders, setOrders] = useState([
    { 
      id: 'REQ-901', 
      type: 'formal_order', 
      priority: 'high', 
      supermarket: 'سوبرماركت بن داود - فرع حدة', 
      promoter: 'أحمد محمد العولقي',
      poNumber: 'PO-BD-9041',
      contact: 'أ. صالح مهدي (777123456)',
      items: '50 كرتون بخاخ متعدد، 30 كرتون غسيل أرضيات', 
      status: 'new',
      slaHours: 'خلال 24 ساعة'
    }
  ]);

  const [editingPromoter, setEditingPromoter] = useState(null);

  return (
    <div className="min-h-screen flex bg-slate-100 text-slate-800 font-sans" dir="rtl">
      {/* Sidebar */}
      <aside className="w-64 bg-slate-900 text-white flex flex-col p-4 shadow-xl">
        <div className="flex items-center gap-3 px-2 py-4 border-b border-slate-800">
          <div className="w-10 h-10 rounded-xl bg-emerald-600 flex items-center justify-center font-black text-xl">CL</div>
          <div>
            <h1 className="font-bold text-base leading-tight">Clean Life 🌱</h1>
            <p className="text-xs text-slate-400">لوحة تحكم الإدارة • اليمن</p>
          </div>
        </div>

        <nav className="mt-6 flex-1 space-y-1">
          {[
            { id: 'dashboard', label: 'الرئيسية والمؤشرات', icon: LayoutDashboard },
            { id: 'promoters', label: 'المروجين وسقف السلف', icon: Users, badge: 'يدوي' },
            { id: 'payouts', label: 'المحفظة وطلبات السحب', icon: Wallet },
            { id: 'objections', label: 'الاعتراضات المالية', icon: Scale },
            { id: 'orders', label: 'طلبات وأوامر الشراء', icon: ShoppingBag, badge: 'عاجل' },
            { id: 'supermarkets', label: 'السوبرماركتات المسجلة', icon: Store },
          ].map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => setActiveTab(item.id)}
                className={`w-full flex items-center justify-between px-3.5 py-3 rounded-xl text-sm font-semibold transition ${
                  active ? 'bg-emerald-600 text-white' : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                }`}
              >
                <div className="flex items-center gap-3">
                  <Icon className="w-4 h-4" />
                  <span>{item.label}</span>
                </div>
                {item.badge && (
                  <span className={`text-[10px] font-bold px-1.5 py-0.5 rounded ${
                    item.badge === 'عاجل' ? 'bg-red-500 text-white animate-pulse' : 'bg-amber-400 text-slate-950 font-black'
                  }`}>
                    {item.badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        <div className="p-3 bg-slate-800 rounded-xl text-xs text-slate-400">
          <p className="font-bold text-slate-200">الفرع الرئيسي • صنعاء</p>
          <p className="mt-1 text-emerald-400 font-bold">العملة: ريال يمني (ر.ي)</p>
        </div>
      </aside>

      {/* Main Content */}
      <main className="flex-1 flex flex-col overflow-y-auto">
        <header className="h-16 bg-white border-b border-slate-200 px-8 flex items-center justify-between">
          <h2 className="text-lg font-bold text-slate-800">
            {activeTab === 'dashboard' && 'نظرة عامة على أداء المروجين اليوم (صنعاء)'}
            {activeTab === 'promoters' && 'إدارة المروجين وسقف السلف اليدوي وتقييم المشرفين'}
            {activeTab === 'payouts' && 'المحفظة وطلبات السحب والتحويلات اليدوية الصادرة'}
            {activeTab === 'objections' && 'الاعتراضات والاستفسارات المالية الواردة'}
            {activeTab === 'orders' && 'طابور أوامر الشراء الرسمية (PO)'}
            {activeTab === 'supermarkets' && 'السوبرماركتات والمراكز المسجلة'}
          </h2>
          <div className="flex items-center gap-3">
            <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse"></span>
            <span className="text-xs font-bold text-slate-600">متصل بسحابة Supabase 🟢</span>
          </div>
        </header>

        <div className="p-8 space-y-6">
          {activeTab === 'dashboard' && (
            <div className="space-y-6">
              <div className="grid grid-cols-4 gap-5">
                <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                  <p className="text-xs font-bold text-slate-400">مجموع المبيعات اليوم</p>
                  <p className="text-2xl font-black text-slate-800 mt-1">1,485,000 ر.ي</p>
                  <p className="text-xs text-emerald-600 font-bold mt-2">↑ +18% عن الأمس</p>
                </div>
                <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                  <p className="text-xs font-bold text-slate-400">أوامر شراء عاجلة (PO)</p>
                  <p className="text-2xl font-black text-red-600 mt-1">1 طلب عاجل</p>
                  <p className="text-xs text-red-500 font-bold mt-2">بن داود حدة</p>
                </div>
                <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                  <p className="text-xs font-bold text-slate-400">المروجين الحاضرين</p>
                  <p className="text-2xl font-black text-slate-800 mt-1">4 / 4</p>
                  <p className="text-xs text-emerald-600 font-bold mt-2">منتظمين ✓</p>
                </div>
                <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                  <p className="text-xs font-bold text-slate-400">سلف معتمدة هذا الشهر</p>
                  <p className="text-2xl font-black text-amber-600 mt-1">60,000 ر.ي</p>
                  <p className="text-xs text-slate-500 font-bold mt-2">ضمن الأسقف المحددة</p>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'promoters' && (
            <div className="space-y-4">
              <h3 className="font-bold text-base">أسقف السلف وتقييمات المشرفين الميدانيين</h3>
              <div className="grid grid-cols-2 gap-4">
                {promoters.map((p) => (
                  <div key={p.id} className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-3 text-xs">
                    <div className="flex justify-between items-center border-b pb-2">
                      <span className="font-bold text-sm text-slate-800">{p.name}</span>
                      <span className="font-bold text-amber-600">{p.performanceRating} / 5 ⭐ ممتاز</span>
                    </div>
                    <p><span className="text-slate-500">سقف السلفة المحدد يدوياً:</span> <strong className="text-emerald-700 text-sm font-black">{p.advanceLimit.toLocaleString()} ر.ي</strong></p>
                    <p><span className="text-slate-500">رصيد المحفظة المتاح:</span> <strong className="text-slate-800">{p.walletBalance.toLocaleString()} ر.ي</strong></p>
                    <p className="bg-slate-50 p-2 rounded border italic">"{p.supervisorNotes}" ({p.supervisorName})</p>
                    <button 
                      onClick={() => {
                        const newLimit = prompt('أدخل سقف السلفة الجديد بالريال اليمني:', p.advanceLimit);
                        if (newLimit) {
                          setPromoters(promoters.map(item => item.id === p.id ? { ...item, advanceLimit: Number(newLimit) } : item));
                        }
                      }}
                      className="w-full bg-slate-900 text-white py-2 rounded-xl font-bold mt-2 hover:bg-slate-800"
                    >
                      تعديل سقف السلفة المحدد للمروج
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </main>
    </div>
  );
}
