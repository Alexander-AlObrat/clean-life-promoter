
    const { useState, useEffect, useMemo } = React;

    const SUPABASE_URL = "https://YOUR_PROJECT_REF.supabase.co";
    const SUPABASE_ANON = "YOUR_SUPABASE_ANON_KEY";
    
    const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON);

    // Helpers to parse & serialize supervisor_notes key-values
    const parseNotesConfig = (notes = '') => {
      const config = {
        INITIAL_PWD: '',
        MUST_CHANGE: 'false',
        BIOMETRIC_REQ: 'false',
        MIN_BAL_FOR_ADVANCE: '50000',
        SHIFTS_COUNT: '1',
        SHIFT1_START: '09:00',
        SHIFT1_END: '17:00',
        SHIFT2_START: '16:00',
        SHIFT2_END: '21:00',
        SHIFT3_START: '21:00',
        SHIFT3_END: '01:00',
        WORK_START: '09:00',
        WORK_END: '17:00',
        LATE_GRACE: '30',
        EXCEPTION_DAYS: '',
        textNotes: ''
      };
      const parts = notes.split(';');
      const remaining = [];
      for (const part of parts) {
        if (!part.trim()) continue;
        const idx = part.indexOf(':');
        if (idx !== -1) {
          const key = part.slice(0, idx).trim();
          const val = part.slice(idx + 1).trim();
          if (key in config) {
            config[key] = val;
            continue;
          }
        }
        remaining.push(part.trim());
      }
      config.textNotes = remaining.join(' - ');
      return config;
    };

    const serializeNotesConfig = (cfg, textNotes = '') => {
      const kv = [
        INITIAL_PWD:,
        MUST_CHANGE:,
        BIOMETRIC_REQ:,
        MIN_BAL_FOR_ADVANCE:,
        SHIFTS_COUNT:,
        SHIFT1_START:,
        SHIFT1_END:,
        SHIFT2_START:,
        SHIFT2_END:,
        SHIFT3_START:,
        SHIFT3_END:,
        WORK_START:,
        WORK_END:,
        LATE_GRACE:,
        EXCEPTION_DAYS:
      ];
      return ${kv.join(';')}; .trim();
    };

    function AdminApp() {
      const [activeTab, setActiveTab] = useState('dashboard');
      const [cloudStatus, setCloudStatus] = useState('connecting');
      const [isLoading, setIsLoading] = useState(true);

      // Data Tables from Supabase
      const [promoters, setPromoters] = useState([]);
      const [supermarkets, setSupermarkets] = useState([]);
      const [assignments, setAssignments] = useState([]);
      const [products, setProducts] = useState([]);
      const [advances, setAdvances] = useState([]);
      const [salesReports, setSalesReports] = useState([]);
      const [orders, setOrders] = useState([]);
      const [payoutRequests, setPayoutRequests] = useState([]);
      const [companyTransfers, setCompanyTransfers] = useState([]);
      const [objections, setObjections] = useState([]);
      const [attendance, setAttendance] = useState([]);

      // Filters
      const [reportFilterPromoter, setReportFilterPromoter] = useState('all');
      const [productFilterSupermarket, setProductFilterSupermarket] = useState('all');

      // Modals State
      const [promoterModal, setPromoterModal] = useState({ open: false, isNew: false, data: null });
      const [supermarketModal, setSupermarketModal] = useState({ open: false, isNew: false, data: null });
      const [assignModal, setAssignModal] = useState({ open: false, promoter_id: '', supermarket_id: '', shift_start: '09:00:00', shift_end: '17:00:00' });
      const [productModal, setProductModal] = useState({ open: false, isNew: false, data: null });
      const [replyObjectionModal, setReplyObjectionModal] = useState(null);
      const [replyText, setReplyText] = useState('');
      const [newTransferModal, setNewTransferModal] = useState(false);
      const [transferData, setTransferData] = useState({ promoter_id: '', amount: '', method: 'الكريمي إكسبرس', refNo: '', title: 'حوالة مستحقات مروج' });

      // Fetch all live data
      const fetchAllData = async () => {
        try {
          const [
            { data: profData },
            { data: smData },
            { data: assignData },
            { data: prodData },
            { data: advData },
            { data: salesData },
            { data: ordData },
            { data: payData },
            { data: trxData },
            { data: objData },
            { data: attData }
          ] = await Promise.all([
            supabaseClient.from('profiles').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('supermarkets').select('*').order('name'),
            supabaseClient.from('assignments').select('*'),
            supabaseClient.from('products').select('*').order('name'),
            supabaseClient.from('advances').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('sales_reports').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('product_requests').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('payout_requests').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('company_transfers').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('financial_objections').select('*').order('created_at', { ascending: false }),
            supabaseClient.from('attendance').select('*').order('in_client_time', { ascending: false }).limit(50)
          ]);

          if (profData) setPromoters(profData);
          if (smData) setSupermarkets(smData);
          if (assignData) setAssignments(assignData);
          if (prodData) setProducts(prodData);
          if (advData) setAdvances(advData);
          if (salesData) setSalesReports(salesData);
          if (ordData) setOrders(ordData);
          if (payData) setPayoutRequests(payData);
          if (trxData) setCompanyTransfers(trxData);
          if (objData) setObjections(objData);
          if (attData) setAttendance(attData);

          setCloudStatus('connected');
        } catch (err) {
          console.error("Supabase fetch error:", err);
          setCloudStatus('error');
        } finally {
          setIsLoading(false);
        }
      };

      useEffect(() => {
        fetchAllData();

        // Realtime Subscription on all tables
        const channel = supabaseClient
          .channel('clean-life-dashboard-sync')
          .on('postgres_changes', { event: '*', schema: 'public' }, () => {
            fetchAllData();
          })
          .subscribe();

        return () => {
          supabaseClient.removeChannel(channel);
        };
      }, []);

      // -------------------------------------------------------------
      // 1. ADVANCES APPROVAL & REJECTION (Rule 7 & 8)
      // -------------------------------------------------------------
      const handleApproveAdvance = async (adv) => {
        const confirmApproval = window.confirm(
          `هل أنت متأكد من اعتماد سلفة بمبلغ ${adv.amount.toLocaleString()} ر.ي؟\nسيتم تغيير سقف السلفة وتحديث حساب المروج تلقائياً.`
        );
        if (!confirmApproval) return;

        try {
          // 1. Update advance status
          const { error: advErr } = await supabaseClient
            .from('advances')
            .update({ status: 'approved' })
            .eq('id', adv.id);
          if (advErr) throw advErr;

          // 2. Fetch promoter profile to deduct advance limit & update balance
          const promoter = promoters.find(p => p.id === adv.promoter_id);
          if (promoter) {
            const currentLimit = Number(promoter.advance_limit || 80000);
            const currentWallet = Number(promoter.wallet_balance || 0);
            const newLimit = Math.max(0, currentLimit - Number(adv.amount));
            const newWallet = currentWallet - Number(adv.amount);

            await supabaseClient.from('profiles').update({
              advance_limit: newLimit,
              wallet_balance: newWallet,
              updated_at: new Date().toISOString()
            }).eq('id', promoter.id);
          }

          alert('✓ تم اعتماد السلفة بنجاح وخصمها من سقف السلفة للشهر الجاري!');
          fetchAllData();
        } catch (err) {
          alert('خطأ أثناء اعتماد السلفة: ' + err.message);
        }
      };

      const handleRejectAdvance = async (advId) => {
        const reason = window.prompt('يرجى كتابة سبب رفض السلفة لتوضيحه للمروج في التطبيق:');
        if (!reason) return;

        try {
          const { error } = await supabaseClient
            .from('advances')
            .update({ status: 'rejected', reject_reason: reason })
            .eq('id', advId);
          if (error) throw error;
          alert('✓ تم تسجيل رفض السلفة وتوثيق السبب في السحابة.');
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      // -------------------------------------------------------------
      // 2. PROMOTERS MANAGEMENT (Rule 4, 8, 9)
      // -------------------------------------------------------------
      const handleSavePromoter = async (e) => {
        e.preventDefault();
        const { isNew, data } = promoterModal;
        try {
          const notesStr = serializeNotesConfig(data.config, data.config.textNotes);
          
          if (isNew) {
            const newId = crypto.randomUUID();
            const { error } = await supabaseClient.from('profiles').insert({
              id: newId,
              full_name: data.full_name,
              phone: data.phone,
              role: 'promoter',
              advance_limit: Number(data.advance_limit || 80000),
              wallet_balance: Number(data.wallet_balance || 0),
              performance_rating: Number(data.performance_rating || 4.8),
              supervisor_name: data.supervisor_name || 'م. خالد الصنعاني',
              supervisor_notes: notesStr,
              evaluation_date: new Date().toISOString().split('T')[0],
              active: true
            });
            if (error) throw error;
            alert('✓ تم إضافة المروج الجديد وتعيين كلمة المرور وساعات العمل بنجاح!');
          } else {
            const { error } = await supabaseClient.from('profiles').update({
              full_name: data.full_name,
              phone: data.phone,
              advance_limit: Number(data.advance_limit || 80000),
              wallet_balance: Number(data.wallet_balance || 0),
              performance_rating: Number(data.performance_rating || 4.8),
              supervisor_name: data.supervisor_name || 'م. خالد الصنعاني',
              supervisor_notes: notesStr,
              active: data.active,
              updated_at: new Date().toISOString()
            }).eq('id', data.id);
            if (error) throw error;
            alert('✓ تم تحديث بيانات المروج وإعدادات الحضور والسلف بالسحابة!');
          }

          setPromoterModal({ open: false, isNew: false, data: null });
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      const handleTogglePromoterActive = async (p) => {
        const nextState = !p.active;
        const msg = nextState ? `هل تريد تفعيل حساب المروج (${p.full_name})؟` : `هل تريد إيقاف حساب المروج (${p.full_name}) ومنعه من تسجيل الدخول مؤقتاً؟`;
        if (!window.confirm(msg)) return;

        try {
          const { error } = await supabaseClient.from('profiles').update({ active: nextState }).eq('id', p.id);
          if (error) throw error;
          alert(`✓ تم ${nextState ? 'تفعيل' : 'إيقاف'} المروج بنجاح!`);
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      // -------------------------------------------------------------
      // 3. SUPERMARKETS & PROMOTER ASSIGNMENTS (Rule 3 & 6)
      // -------------------------------------------------------------
      const handleSaveSupermarket = async (e) => {
        e.preventDefault();
        const { isNew, data } = supermarketModal;
        try {
          if (isNew) {
            const { error } = await supabaseClient.from('supermarkets').insert({
              name: data.name,
              chain: data.chain || 'سلسلة مستقلة',
              city: data.city || 'صنعاء',
              lat: Number(data.lat || 15.3694),
              lng: Number(data.lng || 44.1910),
              radius_m: Number(data.radius_m || 200),
              active: true
            });
            if (error) throw error;
            alert('✓ تم تسجيل السوبرماركت وإحداثيات الموقع بنجاح!');
          } else {
            const { error } = await supabaseClient.from('supermarkets').update({
              name: data.name,
              chain: data.chain,
              city: data.city,
              lat: Number(data.lat),
              lng: Number(data.lng),
              radius_m: Number(data.radius_m),
              active: data.active
            }).eq('id', data.id);
            if (error) throw error;
            alert('✓ تم تحديث بيانات السوبرماركت في السحابة!');
          }
          setSupermarketModal({ open: false, isNew: false, data: null });
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      const handleAssignSupermarket = async (e) => {
        e.preventDefault();
        if (!assignModal.promoter_id || !assignModal.supermarket_id) {
          alert('يرجى اختيار المروج والسوبرماركت');
          return;
        }

        try {
          const { error } = await supabaseClient.from('assignments').insert({
            promoter_id: assignModal.promoter_id,
            supermarket_id: assignModal.supermarket_id,
            shift_start: assignModal.shift_start || '09:00:00',
            shift_end: assignModal.shift_end || '17:00:00',
            active: true
          });
          if (error) throw error;
          alert('✓ تم تعيين السوبرماركت للمروج بنجاح وسيظهر فوراً في تطبيقه!');
          setAssignModal({ open: false, promoter_id: '', supermarket_id: '', shift_start: '09:00:00', shift_end: '17:00:00' });
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      const handleRemoveAssignment = async (assignId) => {
        if (!window.confirm('هل تريد إلغاء تعيين هذا السوبرماركت للمروج؟')) return;
        try {
          const { error } = await supabaseClient.from('assignments').delete().eq('id', assignId);
          if (error) throw error;
          alert('✓ تم إلغاء التعيين بنجاح!');
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      // -------------------------------------------------------------
      // 4. PRODUCT CATALOG MANAGEMENT (CRUD) (Rule 3)
      // -------------------------------------------------------------
      const handleSaveProduct = async (e) => {
        e.preventDefault();
        const { isNew, data } = productModal;
        try {
          if (isNew) {
            const { error } = await supabaseClient.from('products').insert({
              name: data.name,
              sku: data.sku || 'CL-' + Math.floor(100 + Math.random() * 900),
              price: Number(data.price),
              unit: data.unit || 'كرتون',
              active: true
            });
            if (error) throw error;
            alert('✓ تم إضافة الصنف الجديد لكتالوج كلين لايف بنجاح!');
          } else {
            const { error } = await supabaseClient.from('products').update({
              name: data.name,
              sku: data.sku,
              price: Number(data.price),
              unit: data.unit,
              active: data.active
            }).eq('id', data.id);
            if (error) throw error;
            alert('✓ تم تعديل بيانات الصنف وحفظها سحابياً!');
          }
          setProductModal({ open: false, isNew: false, data: null });
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      const handleToggleProductActive = async (prod) => {
        try {
          const { error } = await supabaseClient.from('products').update({ active: !prod.active }).eq('id', prod.id);
          if (error) throw error;
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      const handleDeleteProduct = async (prodId) => {
        if (!window.confirm('هل أنت متأكد من حذف هذا الصنف نهائياً من الكتالوج؟')) return;
        try {
          const { error } = await supabaseClient.from('products').delete().eq('id', prodId);
          if (error) throw error;
          alert('✓ تم حذف الصنف بنجاح!');
          fetchAllData();
        } catch (err) {
          alert('خطأ: ' + err.message);
        }
      };

      // -------------------------------------------------------------
      // 5. PAYOUTS & TRANSFERS & OBJECTIONS
      // -------------------------------------------------------------
      const handleApprovePayout = async (reqId) => {
        const ref = window.prompt('أدخل رقم مرجع الحوالة البنكية أو إشعار الصرافة:');
        if (!ref) return;

        try {
          const { error } = await supabaseClient.from('payout_requests').update({
            status: 'completed',
            reference_no: ref
          }).eq('id', reqId);
          if (error) throw error;
          alert('✓ تم اعتماد وصرف الحوالة وتوثيقها سحابياً!');
          fetchAllData();
        } catch (e) {
          alert('خطأ: ' + e.message);
        }
      };

      const handleResolveObjection = async (objId) => {
        if (!replyText.trim()) {
          alert('يرجى كتابة رد الإدارة المالية الرسمي والتسوية');
          return;
        }

        try {
          const { error } = await supabaseClient.from('financial_objections').update({
            status: 'resolved',
            admin_reply: replyText.trim()
          }).eq('id', objId);
          if (error) throw error;
          alert('✓ تم حفظ قرار التسوية في Supabase وسيظهر فوراً في تطبيق المروج!');
          setReplyObjectionModal(null);
          setReplyText('');
          fetchAllData();
        } catch (e) {
          alert('خطأ: ' + e.message);
        }
      };

      const handleAddCompanyTransfer = async (e) => {
        e.preventDefault();
        const amt = Number(transferData.amount);
        if (!amt || amt <= 0) return alert('يرجى إدخال مبلغ صحيح');

        const promId = transferData.promoter_id || (promoters[0] && promoters[0].id);
        if (!promId) return alert('يرجى اختيار مروج');

        try {
          const { error } = await supabaseClient.from('company_transfers').insert({
            promoter_id: promId,
            title: transferData.title || 'تحويل مستحقات من الشركة',
            method: transferData.method,
            amount: amt,
            reference_no: transferData.refNo || 'TX-' + Math.floor(100000 + Math.random() * 900000),
            status: 'completed'
          });
          if (error) throw error;

          alert('✓ تم تسجيل الحوالة اليدوية وحفظها سحابياً بنجاح!');
          setNewTransferModal(false);
          setTransferData({ promoter_id: '', amount: '', method: 'الكريمي إكسبرس', refNo: '', title: 'حوالة مستحقات مروج' });
          fetchAllData();
        } catch (e) {
          alert('خطأ: ' + e.message);
        }
      };

      // Helper Lookups
      const getPromoterName = (id) => {
        const p = promoters.find(item => item.id === id);
        return p ? p.full_name : 'غير محدد';
      };

      const getSupermarketName = (id) => {
        const s = supermarkets.find(item => item.id === id);
        return s ? s.name : 'غير محدد';
      };

      const filteredReports = useMemo(() => {
        if (reportFilterPromoter === 'all') return salesReports;
        return salesReports.filter(r => r.promoter_id === reportFilterPromoter);
      }, [salesReports, reportFilterPromoter]);

      return (
        <div className="min-h-screen flex bg-slate-100 text-slate-800">
          {/* Sidebar */}
          <aside className="w-64 bg-slate-900 text-white flex flex-col p-4 shadow-2xl flex-shrink-0">
            <div className="flex items-center gap-3 px-2 py-4 border-b border-slate-800">
              <div className="w-10 h-10 rounded-xl bg-emerald-600 flex items-center justify-center font-black text-xl shadow-lg shadow-emerald-900/50">CL</div>
              <div>
                <h1 className="font-bold text-base leading-tight">Clean Life 🌱</h1>
                <p className="text-xs text-slate-400">لوحة تحكم الإدارة الشاملة</p>
              </div>
            </div>

            <nav className="mt-5 flex-1 space-y-1 overflow-y-auto">
              {[
                { id: 'dashboard', label: 'الرئيسية والمؤشرات', icon: '📊' },
                { id: 'advances', label: 'طلبات السلف والاعتماد', icon: '💰', badge: advances.filter(a => a.status === 'pending').length },
                { id: 'promoters', label: 'المروجين والدوام والسلف', icon: '👥', badge: promoters.filter(p => p.active).length },
                { id: 'supermarkets', label: 'السوبرات وتوزيع المروجين', icon: '🏪', badge: supermarkets.length },
                { id: 'products', label: 'كتالوج الأصناف والأسعار', icon: '🏷️', badge: products.length },
                { id: 'reports', label: 'تقارير المبيعات وأوامر الشراء', icon: '📈', badge: orders.filter(o => o.kind === 'formal_order').length },
                { id: 'payouts', label: 'المحفظة وطلبات السحب', icon: '💳', badge: payoutRequests.filter(r => r.status === 'pending').length },
                { id: 'objections', label: 'الاعتراضات والشكاوى', icon: '⚖️', badge: objections.filter(o => o.status === 'pending').length },
              ].map((item) => (
                <button
                  key={item.id}
                  onClick={() => setActiveTab(item.id)}
                  className={`w-full flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-bold transition ${
                    activeTab === item.id 
                      ? 'bg-emerald-600 text-white shadow-md shadow-emerald-950/50' 
                      : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                  }`}
                >
                  <div className="flex items-center gap-2.5">
                    <span className="text-base">{item.icon}</span>
                    <span>{item.label}</span>
                  </div>
                  {item.badge !== undefined && item.badge !== 0 && (
                    <span className={`text-[10px] font-black px-2 py-0.5 rounded-full ${
                      item.id === 'advances' || item.id === 'reports' ? 'bg-amber-400 text-slate-950 animate-pulse' : 'bg-slate-700 text-slate-200'
                    }`}>
                      {item.badge}
                    </span>
                  )}
                </button>
              ))}
            </nav>

            {/* Cloud Status Footer */}
            <div className="p-3 bg-slate-800/90 rounded-xl text-xs space-y-1.5 border border-slate-700/60 mt-3">
              <div className="flex items-center justify-between">
                <span className="font-bold text-slate-200">Supabase Realtime:</span>
                <span className={`inline-block w-2.5 h-2.5 rounded-full ${cloudStatus === 'connected' ? 'bg-emerald-400 animate-pulse' : 'bg-red-400'}`}></span>
              </div>
              <p className="text-[10px] text-slate-400 truncate">تحديث تلقائي فوري دون إعادة تحميل</p>
              <div className="flex items-center justify-between text-[10px] pt-1 border-t border-slate-700">
                <span className="text-emerald-400 font-bold">متصل بالسحابة ✓</span>
                <button onClick={fetchAllData} className="text-slate-300 hover:text-white underline">تحديث ↻</button>
              </div>
            </div>
          </aside>

          {/* Main Content */}
          <main className="flex-1 flex flex-col overflow-y-auto">
            {/* Topbar */}
            <header className="h-16 bg-white border-b border-slate-200 px-8 flex items-center justify-between shadow-sm sticky top-0 z-20">
              <div className="flex items-center gap-3">
                <h2 className="text-lg font-extrabold text-slate-800">
                  {activeTab === 'dashboard' && 'نظرة عامة والمؤشرات الميدانية المباشرة'}
                  {activeTab === 'advances' && 'إدارة طلبات السلف المالية وتعديل الأسقف والخصم'}
                  {activeTab === 'promoters' && 'إدارة المروجين وساعات العمل والاستثناءات والبصمة'}
                  {activeTab === 'supermarkets' && 'إدارة السوبرماركتات والمواقع وتوزيع المروجين'}
                  {activeTab === 'products' && 'كتالوج المنتجات والأسعار وتخصيص الفروع'}
                  {activeTab === 'reports' && 'تقارير مبيعات المروجين وأوامر الشراء (PO)'}
                  {activeTab === 'payouts' && 'المحفظة وطلبات السحب والتحويلات الصادرة'}
                  {activeTab === 'objections' && 'صندوق الاعتراضات والشكاوى المالية الواردة'}
                </h2>
                {isLoading && (
                  <span className="text-xs bg-emerald-50 text-emerald-700 border border-emerald-200 px-2.5 py-1 rounded-full animate-pulse font-bold">
                    جارِ مزامنة السحابة...
                  </span>
                )}
              </div>
              <div className="flex items-center gap-3">
                <button onClick={fetchAllData} className="bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold text-xs px-3.5 py-2 rounded-xl flex items-center gap-1.5 transition">
                  <span>تحديث السحابة ↻</span>
                </button>
                <span className="bg-emerald-50 text-emerald-700 border border-emerald-200 text-xs font-black px-3.5 py-2 rounded-xl flex items-center gap-1.5 shadow-sm">
                  <span className="w-2 h-2 rounded-full bg-emerald-500"></span>
                  العملة المعتمدة: ريال يمني (ر.ي)
                </span>
              </div>
            </header>

            {/* TAB CONTENTS */}
            <div className="p-8 space-y-6">

              {/* ========================================================= */}
              {/* TAB 1: DASHBOARD */}
              {/* ========================================================= */}
              {activeTab === 'dashboard' && (
                <div className="space-y-6">
                  {/* KPI Row */}
                  <div className="grid grid-cols-4 gap-5">
                    <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                      <p className="text-xs font-bold text-slate-400">إجمالي المروجين النشطين</p>
                      <p className="text-2xl font-black text-slate-800 mt-1">{promoters.filter(p => p.active).length} مروجين</p>
                      <p className="text-xs text-emerald-600 font-bold mt-2">من أصل {promoters.length} مسجلين</p>
                    </div>
                    <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                      <p className="text-xs font-bold text-slate-400">السوبرماركتات والمراكز</p>
                      <p className="text-2xl font-black text-emerald-700 mt-1">{supermarkets.length} مراكز</p>
                      <p className="text-xs text-slate-500 font-bold mt-2">مواقع جغرافية محددة بدقة</p>
                    </div>
                    <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                      <p className="text-xs font-bold text-slate-400">طلبات سلف بانتظار الاعتماد</p>
                      <p className="text-2xl font-black text-amber-600 mt-1">
                        {advances.filter(a => a.status === 'pending').length} طلبات
                      </p>
                      <p className="text-xs text-amber-700 font-bold mt-2">تحتاج مراجعة فورية</p>
                    </div>
                    <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
                      <p className="text-xs font-bold text-slate-400">أوامر شراء رسمية (PO)</p>
                      <p className="text-2xl font-black text-red-600 mt-1">
                        {orders.filter(o => o.kind === 'formal_order').length} طلبات عاجلة
                      </p>
                      <p className="text-xs text-red-500 font-bold mt-2">مطلوبة من الفروع</p>
                    </div>
                  </div>

                  {/* Quick Action Tables */}
                  <div className="grid grid-cols-2 gap-6">
                    {/* Pending Advances Card */}
                    <div className="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm space-y-4">
                      <div className="flex items-center justify-between border-b pb-3">
                        <h3 className="font-extrabold text-sm text-slate-800">أحدث طلبات السلف الواردة</h3>
                        <button onClick={() => setActiveTab('advances')} className="text-xs font-bold text-emerald-600 hover:underline">
                          عرض كل السلف ←
                        </button>
                      </div>
                      {advances.length === 0 ? (
                        <p className="text-xs text-slate-400 py-4 text-center">لا توجد طلبات سلف حالياً</p>
                      ) : (
                        <div className="space-y-3">
                          {advances.slice(0, 4).map(adv => (
                            <div key={adv.id} className="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-100 text-xs">
                              <div>
                                <p className="font-bold text-slate-800">{getPromoterName(adv.promoter_id)}</p>
                                <p className="text-slate-500">{adv.reason || 'سلفة نقدية'} • {new Date(adv.created_at).toLocaleDateString('ar-YE')}</p>
                              </div>
                              <div className="text-left flex items-center gap-2">
                                <span className="font-black text-emerald-700">{Number(adv.amount).toLocaleString()} ر.ي</span>
                                {adv.status === 'pending' ? (
                                  <button onClick={() => handleApproveAdvance(adv)} className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold px-2.5 py-1 rounded-lg text-[11px]">
                                    اعتماد ✓
                                  </button>
                                ) : (
                                  <span className={`text-[10px] font-bold px-2 py-0.5 rounded ${adv.status === 'approved' ? 'bg-emerald-100 text-emerald-800' : 'bg-red-100 text-red-800'}`}>
                                    {adv.status === 'approved' ? 'معتمد' : 'مرفوض'}
                                  </span>
                                )}
                              </div>
                            </div>
                          ))}
                        </div>
                      )}
                    </div>

                    {/* Urgent Orders Card */}
                    <div className="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm space-y-4">
                      <div className="flex items-center justify-between border-b pb-3">
                        <h3 className="font-extrabold text-sm text-slate-800">أحدث أوامر الشراء العاجلة (PO)</h3>
                        <button onClick={() => setActiveTab('reports')} className="text-xs font-bold text-emerald-600 hover:underline">
                          عرض كل الطلبات ←
                        </button>
                      </div>
                      {orders.length === 0 ? (
                        <p className="text-xs text-slate-400 py-4 text-center">لا توجد أوامر شراء مسجلة</p>
                      ) : (
                        <div className="space-y-3">
                          {orders.slice(0, 4).map(ord => (
                            <div key={ord.id} className="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-100 text-xs">
                              <div>
                                <p className="font-bold text-slate-800">{ord.po_number ? `PO: ${ord.po_number}` : 'طلب بضاعة'}</p>
                                <p className="text-slate-500">{getPromoterName(ord.promoter_id)} • {new Date(ord.created_at).toLocaleDateString('ar-YE')}</p>
                              </div>
                              <div>
                                {ord.kind === 'formal_order' ? (
                                  <span className="bg-red-500 text-white text-[10px] font-bold px-2 py-0.5 rounded">عاجل PO</span>
                                ) : (
                                  <span className="bg-blue-100 text-blue-800 text-[10px] font-bold px-2 py-0.5 rounded">روتيني</span>
                                )}
                              </div>
                            </div>
                          ))}
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 2: ADVANCES MANAGEMENT (Rule 3, 7, 8) */}
              {/* ========================================================= */}
              {activeTab === 'advances' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">إدارة واعتماد طلبات السلف وتأثيرها المالي التلقائي</h3>
                      <p className="text-xs text-slate-500 mt-0.5">عند الموافقة على السلفة يتم خصم المبلغ تلقائياً من سقف السلفة للشهر الجاري وتحديث رصيد المروج في السحابة.</p>
                    </div>
                  </div>

                  <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
                    {advances.length === 0 ? (
                      <p className="text-xs text-slate-400 py-8 text-center">لا توجد طلبات سلف مسجلة في قاعدة البيانات السحابية.</p>
                    ) : (
                      <div className="overflow-x-auto">
                        <table className="w-full text-right text-xs">
                          <thead className="bg-slate-50 text-slate-500 font-bold border-b">
                            <tr>
                              <th className="py-3.5 px-4">اسم المروج</th>
                              <th className="py-3.5 px-4">المبلغ المطلوب</th>
                              <th className="py-3.5 px-4">سقف السلفة الحالي</th>
                              <th className="py-3.5 px-4">رصيد المحفظة الحالي</th>
                              <th className="py-3.5 px-4">السبب المذكور</th>
                              <th className="py-3.5 px-4">التاريخ</th>
                              <th className="py-3.5 px-4">الحالة</th>
                              <th className="py-3.5 px-4 text-center">الإجراءات التفاعلية</th>
                            </tr>
                          </thead>
                          <tbody className="divide-y divide-slate-100">
                            {advances.map(adv => {
                              const promoter = promoters.find(p => p.id === adv.promoter_id);
                              return (
                                <tr key={adv.id} className="hover:bg-slate-50 transition">
                                  <td className="py-3.5 px-4 font-bold text-slate-800">{getPromoterName(adv.promoter_id)}</td>
                                  <td className="py-3.5 px-4 font-black text-emerald-700 text-sm">{Number(adv.amount).toLocaleString()} ر.ي</td>
                                  <td className="py-3.5 px-4 font-bold text-slate-600">{(promoter?.advance_limit || 80000).toLocaleString()} ر.ي</td>
                                  <td className="py-3.5 px-4 font-mono text-slate-700">{(promoter?.wallet_balance || 0).toLocaleString()} ر.ي</td>
                                  <td className="py-3.5 px-4 max-w-xs truncate text-slate-600">{adv.reason || 'سلفة نقدية'}</td>
                                  <td className="py-3.5 px-4 text-slate-500">{new Date(adv.created_at).toLocaleDateString('ar-YE')}</td>
                                  <td className="py-3.5 px-4">
                                    <span className={`px-2.5 py-1 rounded-full font-bold text-[11px] ${
                                      adv.status === 'approved' ? 'bg-emerald-100 text-emerald-800' :
                                      adv.status === 'rejected' ? 'bg-red-100 text-red-800' :
                                      'bg-amber-100 text-amber-800 animate-pulse'
                                    }`}>
                                      {adv.status === 'approved' ? 'موافق عليها ✓' : adv.status === 'rejected' ? 'مرفوضة ✕' : 'بانتظار الاعتماد ⏳'}
                                    </span>
                                  </td>
                                  <td className="py-3.5 px-4 text-center">
                                    {adv.status === 'pending' ? (
                                      <div className="flex items-center justify-center gap-2">
                                        <button
                                          onClick={() => handleApproveAdvance(adv)}
                                          className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold px-3 py-1.5 rounded-lg text-xs shadow-sm transition"
                                        >
                                          ✓ موافقة وخصم
                                        </button>
                                        <button
                                          onClick={() => handleRejectAdvance(adv.id)}
                                          className="bg-red-50 hover:bg-red-100 text-red-700 border border-red-200 font-bold px-3 py-1.5 rounded-lg text-xs transition"
                                        >
                                          ✕ رفض
                                        </button>
                                      </div>
                                    ) : (
                                      <span className="text-slate-400 text-[11px]">مكتمل</span>
                                    )}
                                  </td>
                                </tr>
                              );
                            })}
                          </tbody>
                        </table>
                      </div>
                    )}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 3: PROMOTERS MANAGEMENT (Rule 3, 4, 8, 9) */}
              {/* ========================================================= */}
              {activeTab === 'promoters' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">إدارة حسابات المروجين وساعات العمل والبصمة والأسقف</h3>
                      <p className="text-xs text-slate-500 mt-0.5">يمكنك إضافة مروجين جدد، توليد كلمة مرور أولية، تفعيل البصمة، وتحديد فترات التأخير والاستثناءات.</p>
                    </div>
                    <button
                      onClick={() => {
                        setPromoterModal({
                          open: true,
                          isNew: true,
                          data: {
                            full_name: '',
                            phone: '',
                            advance_limit: 80000,
                            wallet_balance: 0,
                            performance_rating: 4.8,
                            supervisor_name: 'م. خالد الصنعاني',
                            active: true,
                            config: {
                              INITIAL_PWD: 'Clean' + Math.floor(1000 + Math.random() * 9000),
                              MUST_CHANGE: true,
                              BIOMETRIC_REQ: true,
                              MIN_BAL_FOR_ADVANCE: '50000',
                              WORK_START: '09:00',
                              WORK_END: '17:00',
                              LATE_GRACE: '30',
                              EXCEPTION_DAYS: '',
                              textNotes: 'التزام ممتاز بالزي الميداني والمبيعات'
                            }
                          }
                        });
                      }}
                      className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs px-4 py-2.5 rounded-xl shadow transition flex items-center gap-1.5"
                    >
                      <span>➕</span>
                      <span>إضافة مروج جديد مع إعدادات الأمان</span>
                    </button>
                  </div>

                  <div className="grid grid-cols-2 gap-6">
                    {promoters.map(p => {
                      const cfg = parseNotesConfig(p.supervisor_notes || '');
                      const promoterAssignments = assignments.filter(a => a.promoter_id === p.id);
                      return (
                        <div key={p.id} className="bg-white rounded-2xl border border-slate-200 p-6 shadow-sm space-y-4">
                          <div className="flex items-start justify-between border-b pb-3">
                            <div>
                              <div className="flex items-center gap-2">
                                <h4 className="font-extrabold text-base text-slate-800">{p.full_name}</h4>
                                <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full ${p.active ? 'bg-emerald-100 text-emerald-800' : 'bg-red-100 text-red-800'}`}>
                                  {p.active ? 'نشط ميدانياً ✓' : 'حساب موقوف ✕'}
                                </span>
                              </div>
                              <p className="text-xs text-slate-500 font-mono mt-0.5">الهاتف: {p.phone} • المشرف: {p.supervisor_name || 'م. خالد'}</p>
                            </div>
                            <span className="font-black text-amber-600 text-xs bg-amber-50 px-2.5 py-1 rounded-lg border border-amber-200">
                              ⭐ {p.performance_rating || 4.8} / 5
                            </span>
                          </div>

                          {/* Quick Config Badges */}
                          <div className="grid grid-cols-2 gap-2.5 text-xs">
                            <div className="bg-slate-50 p-2.5 rounded-xl border border-slate-100">
                              <span className="text-slate-400 font-bold block text-[11px]">سقف السلفة للشهر:</span>
                              <strong className="text-emerald-700 font-black text-sm">{(p.advance_limit || 80000).toLocaleString()} ر.ي</strong>
                            </div>
                            <div className="bg-slate-50 p-2.5 rounded-xl border border-slate-100">
                              <span className="text-slate-400 font-bold block text-[11px]">رصيد المحفظة المتاح:</span>
                              <strong className="text-slate-800 font-black text-sm">{(p.wallet_balance || 0).toLocaleString()} ر.ي</strong>
                            </div>
                            <div className="bg-slate-50 p-2.5 rounded-xl border border-slate-100">
                              <span className="text-slate-400 font-bold block text-[11px]">ساعات الدوام اليومي:</span>
                              <span className="font-bold text-slate-700">{cfg.SHIFTS_COUNT === '2' ? `فترتان: (${cfg.SHIFT1_START || '09:00'}-${cfg.SHIFT1_END || '13:00'}) و (${cfg.SHIFT2_START || '16:00'}-${cfg.SHIFT2_END || '21:00'})` : (cfg.SHIFTS_COUNT === '3' ? `3 فترات: ف1 (${cfg.SHIFT1_START || '08:00'}-${cfg.SHIFT1_END || '12:00'}) • ف2 (${cfg.SHIFT2_START || '13:00'}-${cfg.SHIFT2_END || '17:00'}) • ف3 (${cfg.SHIFT3_START || '18:00'}-${cfg.SHIFT3_END || '22:00'})` : `${cfg.WORK_START || '09:00'} - ${cfg.WORK_END || '17:00'} (سماح ${cfg.LATE_GRACE || 30} دقيقة)`)}</span>
                            </div>
                            <div className="bg-slate-50 p-2.5 rounded-xl border border-slate-100">
                              <span className="text-slate-400 font-bold block text-[11px]">حد طلب السلفة (الحد الأدنى):</span>
                              <span className="font-bold text-purple-700">{Number(cfg.MIN_BAL_FOR_ADVANCE || 50000).toLocaleString()} ر.ي</span>
                            </div>
                          </div>

                          {/* Security & Features */}
                          <div className="bg-slate-50 p-3 rounded-xl border border-slate-100 text-[11px] space-y-1">
                            <div className="flex items-center justify-between">
                              <span className="text-slate-600">كلمة المرور المبدئية:</span>
                              <span className="font-mono font-bold text-emerald-700">{cfg.INITIAL_PWD || 'غير محددة'}</span>
                            </div>
                            <div className="flex items-center justify-between">
                              <span className="text-slate-600">إلزام تغيير كلمة المرور:</span>
                              <span className="font-bold">{cfg.MUST_CHANGE === 'true' ? 'نعم (إلزامي في أول تسجيل)' : 'لا'}</span>
                            </div>
                            <div className="flex items-center justify-between">
                              <span className="text-slate-600">المصادقة الحيوية (البصمة):</span>
                              <span className="font-bold text-emerald-700">{cfg.BIOMETRIC_REQ === 'true' ? 'مفعلة من الإدارة ✓' : 'معطلة'}</span>
                            </div>
                            {cfg.EXCEPTION_DAYS && (
                              <div className="flex items-center justify-between">
                                <span className="text-slate-600">أيام استثنائية:</span>
                                <span className="font-bold text-amber-700">{cfg.EXCEPTION_DAYS}</span>
                              </div>
                            )}
                          </div>

                          {/* Assigned Supermarkets */}
                          <div className="text-xs">
                            <span className="text-slate-400 font-bold block mb-1">السوبرماركتات المعينة ({promoterAssignments.length}):</span>
                            {promoterAssignments.length === 0 ? (
                              <p className="text-slate-400 italic text-[11px]">لم يتم تعيين فروع بعد لهذا المروج</p>
                            ) : (
                              <div className="flex flex-wrap gap-1.5">
                                {promoterAssignments.map(a => (
                                  <span key={a.id} className="bg-emerald-50 text-emerald-800 border border-emerald-200 px-2 py-0.5 rounded text-[11px] font-bold">
                                    {getSupermarketName(a.supermarket_id)}
                                  </span>
                                ))}
                              </div>
                            )}
                          </div>

                          {/* Actions */}
                          <div className="flex items-center gap-2 pt-2 border-t">
                            <button
                              onClick={() => {
                                setPromoterModal({
                                  open: true,
                                  isNew: false,
                                  data: {
                                    id: p.id,
                                    full_name: p.full_name,
                                    phone: p.phone,
                                    advance_limit: p.advance_limit || 80000,
                                    wallet_balance: p.wallet_balance || 0,
                                    performance_rating: p.performance_rating || 4.8,
                                    supervisor_name: p.supervisor_name || 'م. خالد الصنعاني',
                                    active: p.active,
                                    config: parseNotesConfig(p.supervisor_notes || '')
                                  }
                                });
                              }}
                              className="flex-1 bg-slate-900 hover:bg-slate-800 text-white font-bold py-2 rounded-xl text-xs transition"
                            >
                              ✏️ تعديل الإعدادات والدوام
                            </button>
                            <button
                              onClick={() => handleTogglePromoterActive(p)}
                              className={`px-3 py-2 rounded-xl text-xs font-bold transition ${
                                p.active ? 'bg-red-50 text-red-700 hover:bg-red-100 border border-red-200' : 'bg-emerald-50 text-emerald-700 hover:bg-emerald-100 border border-emerald-200'
                              }`}
                            >
                              {p.active ? 'إيقاف المروج' : 'تفعيل'}
                            </button>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 4: SUPERMARKETS & ASSIGNMENTS (Rule 3 & 6) */}
              {/* ========================================================= */}
              {activeTab === 'supermarkets' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">إدارة السوبرماركتات وتوزيعها على المروجين مع الإحداثيات</h3>
                      <p className="text-xs text-slate-500 mt-0.5">يتم تحديد النطاق الجغرافي (Radius) بحيث يتعرف التطبيق تلقائياً إذا كان المروج داخل السوبرماركت.</p>
                    </div>
                    <div className="flex items-center gap-2">
                      <button
                        onClick={() => {
                          setAssignModal({
                            open: true,
                            promoter_id: promoters[0]?.id || '',
                            supermarket_id: supermarkets[0]?.id || '',
                            shift_start: '09:00:00',
                            shift_end: '17:00:00'
                          });
                        }}
                        className="bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition shadow flex items-center gap-1.5"
                      >
                        <span>🔗</span>
                        <span>تعيين سوبرماركت لمروج</span>
                      </button>
                      <button
                        onClick={() => {
                          setSupermarketModal({
                            open: true,
                            isNew: true,
                            data: { name: '', chain: 'مستقل', city: 'صنعاء', lat: 15.3694, lng: 44.1910, radius_m: 200, active: true }
                          });
                        }}
                        className="bg-slate-900 hover:bg-slate-800 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition shadow flex items-center gap-1.5"
                      >
                        <span>➕</span>
                        <span>إضافة سوبرماركت جديد</span>
                      </button>
                    </div>
                  </div>

                  {/* Supermarkets Grid */}
                  <div className="grid grid-cols-2 gap-4">
                    {supermarkets.map(sm => {
                      const smAssignments = assignments.filter(a => a.supermarket_id === sm.id);
                      return (
                        <div key={sm.id} className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm space-y-3">
                          <div className="flex items-start justify-between border-b pb-2.5">
                            <div>
                              <h4 className="font-extrabold text-slate-800 text-sm">{sm.name}</h4>
                              <p className="text-xs text-slate-500">{sm.chain || 'سلسلة تجارية'} • {sm.city || 'صنعاء'}</p>
                            </div>
                            <span className="bg-emerald-50 text-emerald-800 border border-emerald-200 text-[10px] font-bold px-2 py-0.5 rounded">
                              نطاق: {sm.radius_m || 200} متر
                            </span>
                          </div>

                          <div className="text-xs text-slate-600 space-y-1">
                            <p><span className="text-slate-400 font-bold">الإحداثيات الجغرافية:</span> <span className="font-mono font-bold text-slate-700">{sm.lat || 15.3694}, {sm.lng || 44.1910}</span></p>
                          </div>

                          {/* Assigned Promoters for this Supermarket */}
                          <div className="text-xs pt-1 border-t">
                            <span className="text-slate-400 font-bold block mb-1">المروجين المعينين في هذا الفرع ({smAssignments.length}):</span>
                            {smAssignments.length === 0 ? (
                              <p className="text-slate-400 italic text-[11px]">لا يوجد مروج معين حالياً</p>
                            ) : (
                              <div className="space-y-1.5">
                                {smAssignments.map(a => (
                                  <div key={a.id} className="flex items-center justify-between bg-slate-50 p-2 rounded-lg border border-slate-100">
                                    <span className="font-bold text-slate-800 text-xs">{getPromoterName(a.promoter_id)}</span>
                                    <div className="flex items-center gap-2">
                                      <span className="text-[10px] text-slate-500 font-mono">{a.shift_start?.slice(0,5)} - {a.shift_end?.slice(0,5)}</span>
                                      <button
                                        onClick={() => handleRemoveAssignment(a.id)}
                                        className="text-red-500 hover:text-red-700 text-xs font-bold"
                                        title="إلغاء التعيين"
                                      >
                                        ✕
                                      </button>
                                    </div>
                                  </div>
                                ))}
                              </div>
                            )}
                          </div>

                          <button
                            onClick={() => {
                              setSupermarketModal({
                                open: true,
                                isNew: false,
                                data: { ...sm }
                              });
                            }}
                            className="w-full bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold py-1.5 rounded-lg text-xs transition"
                          >
                            ✏️ تعديل بيانات الفرع والإحداثيات
                          </button>
                        </div>
                      );
                    })}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 5: PRODUCTS CATALOG (Rule 3) */}
              {/* ========================================================= */}
              {activeTab === 'products' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">إدارة كتالوج الأصناف والأسعار (جدول products)</h3>
                      <p className="text-xs text-slate-500 mt-0.5">الأصناف المضافة والمفعلة هنا تظهر للمروجين مباشرة في تطبيقهم الميداني عند رفع طلبات البضاعة.</p>
                    </div>
                    <button
                      onClick={() => {
                        setProductModal({
                          open: true,
                          isNew: true,
                          data: { name: '', sku: 'CL-' + Math.floor(100 + Math.random() * 900), price: '', unit: 'كرتون (12 حبة)', active: true }
                        });
                      }}
                      className="bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition shadow flex items-center gap-1.5"
                    >
                      <span>➕</span>
                      <span>إضافة صنف جديد للكتالوج</span>
                    </button>
                  </div>

                  <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
                    {products.length === 0 ? (
                      <p className="text-xs text-slate-400 py-8 text-center">لا توجد أصناف في الكتالوج حالياً.</p>
                    ) : (
                      <table className="w-full text-right text-xs">
                        <thead className="bg-slate-50 text-slate-500 font-bold border-b">
                          <tr>
                            <th className="py-3 px-4">اسم المنتج</th>
                            <th className="py-3 px-4">رمز الصنف (SKU)</th>
                            <th className="py-3 px-4">السعر الرسمي</th>
                            <th className="py-3 px-4">وحدة التعبئة</th>
                            <th className="py-3 px-4">الحالة</th>
                            <th className="py-3 px-4 text-center">الإجراءات</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {products.map(p => (
                            <tr key={p.id} className="hover:bg-slate-50 transition">
                              <td className="py-3.5 px-4 font-bold text-slate-800">{p.name}</td>
                              <td className="py-3.5 px-4 font-mono text-slate-600">{p.sku}</td>
                              <td className="py-3.5 px-4 font-black text-emerald-700">{Number(p.price).toLocaleString()} ر.ي</td>
                              <td className="py-3.5 px-4 text-slate-600">{p.unit}</td>
                              <td className="py-3.5 px-4">
                                <span className={`px-2.5 py-0.5 rounded-full font-bold text-[10px] ${
                                  p.active ? 'bg-emerald-100 text-emerald-800' : 'bg-red-100 text-red-800'
                                }`}>
                                  {p.active ? 'متاح للطلب ✓' : 'معطل'}
                                </span>
                              </td>
                              <td className="py-3.5 px-4 text-center">
                                <div className="flex items-center justify-center gap-2">
                                  <button
                                    onClick={() => {
                                      setProductModal({
                                        open: true,
                                        isNew: false,
                                        data: { ...p }
                                      });
                                    }}
                                    className="text-slate-700 hover:text-slate-900 font-bold text-xs"
                                  >
                                    تعديل ✏️
                                  </button>
                                  <button
                                    onClick={() => handleToggleProductActive(p)}
                                    className="text-amber-600 hover:text-amber-800 font-bold text-xs"
                                  >
                                    {p.active ? 'تعطيل' : 'تفعيل'}
                                  </button>
                                  <button
                                    onClick={() => handleDeleteProduct(p.id)}
                                    className="text-red-600 hover:text-red-800 font-bold text-xs"
                                  >
                                    حذف 🗑️
                                  </button>
                                </div>
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    )}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 6: REPORTS & ORDERS (Rule 3) */}
              {/* ========================================================= */}
              {activeTab === 'reports' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">تقارير المبيعات وأوامر الشراء الرسمية (PO)</h3>
                      <p className="text-xs text-slate-500 mt-0.5">متابعة دقيقة لكل مبيعات المروجين الميدانية وطلبات التغذية وأوامر الشراء العاجلة.</p>
                    </div>
                    {/* Promoter Filter */}
                    <div className="flex items-center gap-2 text-xs">
                      <span className="font-bold text-slate-600">تصفية حسب المروج:</span>
                      <select
                        value={reportFilterPromoter}
                        onChange={(e) => setReportFilterPromoter(e.target.value)}
                        className="border rounded-xl px-3 py-1.5 font-bold bg-white text-slate-800"
                      >
                        <option value="all">جميع المروجين</option>
                        {promoters.map(p => (
                          <option key={p.id} value={p.id}>{p.full_name}</option>
                        ))}
                      </select>
                    </div>
                  </div>

                  {/* Orders Section */}
                  <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 space-y-4">
                    <h4 className="font-extrabold text-sm text-slate-800 border-b pb-2">طابور أوامر الشراء الرسمية (PO) وطلبات البضاعة</h4>
                    {orders.length === 0 ? (
                      <p className="text-xs text-slate-400 py-4 text-center">لا توجد أوامر شراء أو طلبات بضاعة مسجلة</p>
                    ) : (
                      <div className="space-y-3">
                        {orders.map(ord => (
                          <div key={ord.id} className="p-4 rounded-xl bg-slate-50 border border-slate-200 text-xs space-y-2">
                            <div className="flex items-center justify-between">
                              <div className="flex items-center gap-2">
                                <span className="font-extrabold text-slate-800 text-sm">
                                  {ord.po_number ? `أمر شراء: ${ord.po_number}` : `طلب تغذية: ${ord.id.slice(0, 8)}`}
                                </span>
                                {ord.kind === 'formal_order' ? (
                                  <span className="bg-red-500 text-white font-bold text-[10px] px-2 py-0.5 rounded animate-pulse">
                                    أمر رسمي عاجل 🚨
                                  </span>
                                ) : (
                                  <span className="bg-blue-100 text-blue-800 font-bold text-[10px] px-2 py-0.5 rounded">
                                    طلب روتيني
                                  </span>
                                )}
                              </div>
                              <span className="text-slate-500">{new Date(ord.created_at).toLocaleDateString('ar-YE')}</span>
                            </div>
                            <div className="text-slate-600 space-y-1">
                              <p><span className="font-bold">المروج الميداني:</span> {getPromoterName(ord.promoter_id)}</p>
                              {ord.contact_name && (
                                <p><span className="font-bold">مسؤول الاستلام بالسوبرماركت:</span> {ord.contact_name} ({ord.contact_phone})</p>
                              )}
                              <p><span className="font-bold">الأصناف والبيان:</span> {ord.notes || 'طلب تغذية روتيني'}</p>
                            </div>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>

                  {/* Sales Reports Section */}
                  <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 space-y-4">
                    <h4 className="font-extrabold text-sm text-slate-800 border-b pb-2">سجل تقارير المبيعات الميدانية اليومية</h4>
                    {filteredReports.length === 0 ? (
                      <p className="text-xs text-slate-400 py-6 text-center">لا توجد تقارير مبيعات للمروج المختار</p>
                    ) : (
                      <table className="w-full text-right text-xs">
                        <thead className="bg-slate-50 text-slate-500 font-bold border-b">
                          <tr>
                            <th className="py-3 px-4">اسم المروج</th>
                            <th className="py-3 px-4">تاريخ التقرير</th>
                            <th className="py-3 px-4">إجمالي مبيعات اليوم</th>
                            <th className="py-3 px-4">ملاحظات المروج</th>
                            <th className="py-3 px-4">الحالة</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {filteredReports.map(rep => (
                            <tr key={rep.id} className="hover:bg-slate-50">
                              <td className="py-3 px-4 font-bold text-slate-800">{getPromoterName(rep.promoter_id)}</td>
                              <td className="py-3 px-4 text-slate-600">{rep.report_date || new Date(rep.created_at).toLocaleDateString('ar-YE')}</td>
                              <td className="py-3 px-4 font-black text-emerald-700">{Number(rep.total || 0).toLocaleString()} ر.ي</td>
                              <td className="py-3 px-4 text-slate-600">{rep.notes || 'تقرير منتظم'}</td>
                              <td className="py-3 px-4">
                                <span className="bg-emerald-100 text-emerald-800 px-2 py-0.5 rounded font-bold text-[10px]">
                                  موثق بالسحابة ✓
                                </span>
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    )}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 7: PAYOUTS & TRANSFERS */}
              {/* ========================================================= */}
              {activeTab === 'payouts' && (
                <div className="space-y-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-base font-extrabold text-slate-800">محفظة المروجين وطلبات السحب والتحويلات الصادرة</h3>
                      <p className="text-xs text-slate-500 mt-0.5">إدارة طلبات السحب وصرف الحوالات وتسجيل إيداعات الشركة.</p>
                    </div>
                    <button
                      onClick={() => setNewTransferModal(true)}
                      className="bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition shadow flex items-center gap-1.5"
                    >
                      <span>➕</span>
                      <span>تسجيل حوالة يدوية صادرة للمروج</span>
                    </button>
                  </div>

                  {/* Payout Requests */}
                  <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 space-y-4">
                    <h4 className="font-extrabold text-sm text-slate-800">طلبات السحب الواردة من المروجين</h4>
                    {payoutRequests.length === 0 ? (
                      <p className="text-xs text-slate-400 py-6 text-center">لا توجد طلبات سحب معلقة حالياً في السحابة.</p>
                    ) : (
                      <div className="overflow-x-auto">
                        <table className="w-full text-right text-xs">
                          <thead className="bg-slate-50 text-slate-500 font-bold border-b">
                            <tr>
                              <th className="py-3 px-4">اسم المستلم</th>
                              <th className="py-3 px-4">نوع الوسيلة</th>
                              <th className="py-3 px-4">المحفظة / الشبكة</th>
                              <th className="py-3 px-4">رقم الهاتف / الحساب</th>
                              <th className="py-3 px-4">المبلغ</th>
                              <th className="py-3 px-4">الحالة</th>
                              <th className="py-3 px-4 text-center">الإجراء</th>
                            </tr>
                          </thead>
                          <tbody className="divide-y divide-slate-100">
                            {payoutRequests.map(r => (
                              <tr key={r.id} className="hover:bg-slate-50">
                                <td className="py-3.5 px-4 font-bold text-slate-800">{r.recipient_name}</td>
                                <td className="py-3.5 px-4">{r.category}</td>
                                <td className="py-3.5 px-4 font-bold text-emerald-700">{r.sub_channel}</td>
                                <td className="py-3.5 px-4 font-mono text-slate-700">{r.account_or_phone}</td>
                                <td className="py-3.5 px-4 font-black text-slate-900">{Number(r.amount).toLocaleString()} ر.ي</td>
                                <td className="py-3.5 px-4">
                                  {r.status === 'pending' ? (
                                    <span className="bg-amber-100 text-amber-800 px-2.5 py-1 rounded-full font-bold text-[11px]">
                                      بانتظار الصرف ⏳
                                    </span>
                                  ) : (
                                    <span className="bg-emerald-100 text-emerald-800 px-2.5 py-1 rounded-full font-bold text-[11px]">
                                      تم التحويل ✓ ({r.reference_no})
                                    </span>
                                  )}
                                </td>
                                <td className="py-3.5 px-4 text-center">
                                  {r.status === 'pending' && (
                                    <button
                                      onClick={() => handleApprovePayout(r.id)}
                                      className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold px-3 py-1.5 rounded-lg text-xs"
                                    >
                                      اعتماد وصرف
                                    </button>
                                  )}
                                </td>
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    )}
                  </div>
                </div>
              )}

              {/* ========================================================= */}
              {/* TAB 8: OBJECTIONS */}
              {/* ========================================================= */}
              {activeTab === 'objections' && (
                <div className="space-y-6">
                  <div>
                    <h3 className="text-base font-extrabold text-slate-800">صندوق الاعتراضات والشكاوى المالية الحية</h3>
                    <p className="text-xs text-slate-500 mt-0.5">ردود الإدارة المالية هنا تظهر في تطبيق المروج وتوفر توثيقاً رسمياً للنزاعات.</p>
                  </div>

                  {objections.length === 0 ? (
                    <div className="bg-white p-8 rounded-2xl border text-center text-xs text-slate-400">
                      لا توجد اعتراضات أو شكاوى مالية مسجلة حالياً.
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {objections.map(obj => (
                        <div key={obj.id} className="bg-white rounded-2xl border border-slate-200 p-6 shadow-sm space-y-3">
                          <div className="flex items-start justify-between border-b pb-3">
                            <div>
                              <div className="flex items-center gap-2">
                                <h4 className="font-bold text-base text-slate-800">{obj.title}</h4>
                                <span className="bg-slate-100 text-slate-600 px-2.5 py-0.5 rounded text-[11px] font-bold">
                                  {obj.category}
                                </span>
                              </div>
                              <p className="text-xs text-slate-500 mt-1">المروج: {getPromoterName(obj.promoter_id)} • الشهر: {obj.month}</p>
                            </div>
                            <div>
                              {obj.status === 'resolved' ? (
                                <span className="bg-emerald-100 text-emerald-800 text-xs font-bold px-3 py-1 rounded-full">
                                  تمت التسوية والرد ✓
                                </span>
                              ) : (
                                <span className="bg-amber-100 text-amber-800 text-xs font-bold px-3 py-1 rounded-full animate-pulse">
                                  قيد دراسة المحاسبة ⏳
                                </span>
                              )}
                            </div>
                          </div>

                          <div className="text-xs space-y-2">
                            {obj.amount && (
                              <p><span className="font-bold text-slate-700">المبلغ محل الاعتراض:</span> <span className="font-black text-red-600">{Number(obj.amount).toLocaleString()} ر.ي</span></p>
                            )}
                            <p className="bg-slate-50 p-3 rounded-xl border text-slate-700 leading-relaxed"><span className="font-bold">مبررات المروج:</span> {obj.reason}</p>
                            {obj.admin_reply && (
                              <div className="bg-emerald-50 border border-emerald-200 p-3 rounded-xl text-emerald-800">
                                <span className="font-bold">رد الإدارة المالية الرسمي:</span> {obj.admin_reply}
                              </div>
                            )}
                          </div>

                          {obj.status === 'pending' && (
                            <div className="pt-2">
                              <button
                                onClick={() => { setReplyObjectionModal(obj); setReplyText(''); }}
                                className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold px-4 py-2 rounded-xl text-xs transition"
                              >
                                ✍️ كتابة الرد الرسمي واعتماد التسوية السحابية
                              </button>
                            </div>
                          )}
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

            </div>
          </main>

          {/* ========================================================= */}
          {/* MODALS */}
          {/* ========================================================= */}

          {/* 1. Promoter Modal (Add / Edit) */}
          {promoterModal.open && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50 overflow-y-auto">
              <form onSubmit={handleSavePromoter} className="bg-white rounded-2xl max-w-2xl w-full p-6 shadow-2xl space-y-4 my-8">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">
                  {promoterModal.isNew ? 'إضافة مروج مبيعات جديد وضبط إعدادات الأمان' : `تعديل بيانات وإعدادات المروج: ${promoterModal.data.full_name}`}
                </h3>

                <div className="grid grid-cols-2 gap-4 text-xs">
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">الاسم الكامل *:</label>
                    <input
                      type="text"
                      required
                      value={promoterModal.data.full_name}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, full_name: e.target.value } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>

                  <div>
                    <label className="font-bold text-slate-700 block mb-1">رقم الهاتف (لتسجيل الدخول) *:</label>
                    <input
                      type="text"
                      required
                      value={promoterModal.data.phone}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, phone: e.target.value } })}
                      className="w-full border rounded-xl p-2.5 font-mono"
                    />
                  </div>

                  <div>
                    <label className="font-bold text-slate-700 block mb-1">كلمة المرور المبدئية (لأول تسجيل دخول):</label>
                    <input
                      type="text"
                      value={promoterModal.data.config.INITIAL_PWD}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, INITIAL_PWD: e.target.value } } })}
                      className="w-full border rounded-xl p-2.5 font-mono font-bold text-emerald-700"
                    />
                  </div>

                  <div>
                    <label className="font-bold text-slate-700 block mb-1">سقف السلفة المحدد (ر.ي):</label>
                    <input
                      type="number"
                      value={promoterModal.data.advance_limit}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, advance_limit: Number(e.target.value) } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>

                  <div className="col-span-2 bg-indigo-50/50 p-3.5 rounded-2xl border border-indigo-100 space-y-3">
                    <div className="flex items-center justify-between">
                      <label className="font-extrabold text-indigo-900 text-xs">نظام فترات الدوام اليومي للمروج:</label>
                      <select
                        value={promoterModal.data.config.SHIFTS_COUNT || '1'}
                        onChange={(e) => setPromoterModal({
                          ...promoterModal,
                          data: {
                            ...promoterModal.data,
                            config: {
                              ...promoterModal.data.config,
                              SHIFTS_COUNT: e.target.value
                            }
                          }
                        })}
                        className="bg-white border border-indigo-300 rounded-lg px-3 py-1 font-bold text-indigo-900 text-xs focus:ring-2 focus:ring-indigo-500"
                      >
                        <option value="1">فترة واحدة (دوام كامل)</option>
                        <option value="2">فترتان (صباحية ومسائية)</option>
                        <option value="3">ثلاث فترات (صباحية ومسائية وليلية)</option>
                      </select>
                    </div>

                    <div className="grid grid-cols-2 gap-3 text-xs">
                      <div>
                        <label className="font-bold text-slate-700 block mb-1">بدء الفترة 1 (الصباحية):</label>
                        <input
                          type="time"
                          value={promoterModal.data.config.SHIFT1_START || promoterModal.data.config.WORK_START || '09:00'}
                          onChange={(e) => setPromoterModal({
                            ...promoterModal,
                            data: {
                              ...promoterModal.data,
                              config: {
                                ...promoterModal.data.config,
                                SHIFT1_START: e.target.value,
                                WORK_START: e.target.value
                              }
                            }
                          })}
                          className="w-full border rounded-xl p-2 font-bold bg-white"
                        />
                      </div>
                      <div>
                        <label className="font-bold text-slate-700 block mb-1">نهاية الفترة 1:</label>
                        <input
                          type="time"
                          value={promoterModal.data.config.SHIFT1_END || promoterModal.data.config.WORK_END || '13:00'}
                          onChange={(e) => setPromoterModal({
                            ...promoterModal,
                            data: {
                              ...promoterModal.data,
                              config: {
                                ...promoterModal.data.config,
                                SHIFT1_END: e.target.value,
                                WORK_END: (promoterModal.data.config.SHIFTS_COUNT === '1' ? e.target.value : promoterModal.data.config.WORK_END)
                              }
                            }
                          })}
                          className="w-full border rounded-xl p-2 font-bold bg-white"
                        />
                      </div>

                      {Number(promoterModal.data.config.SHIFTS_COUNT) >= 2 && (
                        <>
                          <div>
                            <label className="font-bold text-slate-700 block mb-1">بدء الفترة 2 (المسائية):</label>
                            <input
                              type="time"
                              value={promoterModal.data.config.SHIFT2_START || '16:00'}
                              onChange={(e) => setPromoterModal({
                                ...promoterModal,
                                data: {
                                  ...promoterModal.data,
                                  config: {
                                    ...promoterModal.data.config,
                                    SHIFT2_START: e.target.value
                                  }
                                }
                              })}
                              className="w-full border rounded-xl p-2 font-bold bg-white"
                            />
                          </div>
                          <div>
                            <label className="font-bold text-slate-700 block mb-1">نهاية الفترة 2:</label>
                            <input
                              type="time"
                              value={promoterModal.data.config.SHIFT2_END || '21:00'}
                              onChange={(e) => setPromoterModal({
                                ...promoterModal,
                                data: {
                                  ...promoterModal.data,
                                  config: {
                                    ...promoterModal.data.config,
                                    SHIFT2_END: e.target.value,
                                    WORK_END: (promoterModal.data.config.SHIFTS_COUNT === '2' ? e.target.value : promoterModal.data.config.WORK_END)
                                  }
                                }
                              })}
                              className="w-full border rounded-xl p-2 font-bold bg-white"
                            />
                          </div>
                        </>
                      )}

                      {Number(promoterModal.data.config.SHIFTS_COUNT) >= 3 && (
                        <>
                          <div>
                            <label className="font-bold text-slate-700 block mb-1">بدء الفترة 3 (الليلية):</label>
                            <input
                              type="time"
                              value={promoterModal.data.config.SHIFT3_START || '21:00'}
                              onChange={(e) => setPromoterModal({
                                ...promoterModal,
                                data: {
                                  ...promoterModal.data,
                                  config: {
                                    ...promoterModal.data.config,
                                    SHIFT3_START: e.target.value
                                  }
                                }
                              })}
                              className="w-full border rounded-xl p-2 font-bold bg-white"
                            />
                          </div>
                          <div>
                            <label className="font-bold text-slate-700 block mb-1">نهاية الفترة 3:</label>
                            <input
                              type="time"
                              value={promoterModal.data.config.SHIFT3_END || '01:00'}
                              onChange={(e) => setPromoterModal({
                                ...promoterModal,
                                data: {
                                  ...promoterModal.data,
                                  config: {
                                    ...promoterModal.data.config,
                                    SHIFT3_END: e.target.value,
                                    WORK_END: e.target.value
                                  }
                                }
                              })}
                              className="w-full border rounded-xl p-2 font-bold bg-white"
                            />
                          </div>
                        </>
                      )}
                    </div>
                  </div>

                  <div>
                    <label className="font-bold text-slate-700 block mb-1">فترة السماح قبل احتساب التأخير (بالدقائق):</label>
                    <input
                      type="number"
                      value={promoterModal.data.config.LATE_GRACE}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, LATE_GRACE: e.target.value } } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>

                  <div>
                    <label className="font-bold text-slate-700 block mb-1">الحد المانع للسلفة (ر.ي) - حظر إذا تجاوز الرصيد:</label>
                    <input
                      type="number"
                      value={promoterModal.data.config.MIN_BAL_FOR_ADVANCE}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, MIN_BAL_FOR_ADVANCE: e.target.value } } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>

                  <div className="col-span-2">
                    <label className="font-bold text-slate-700 block mb-1">أيام استثنائية (مواعيد مختلفة):</label>
                    <input
                      type="text"
                      placeholder="مثال: الخميس (10:00 - 15:00) أو الجمعة (عطلة رسمية)"
                      value={promoterModal.data.config.EXCEPTION_DAYS}
                      onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, EXCEPTION_DAYS: e.target.value } } })}
                      className="w-full border rounded-xl p-2.5"
                    />
                  </div>

                  <div className="col-span-2 flex items-center gap-6 pt-2">
                    <label className="flex items-center gap-2 cursor-pointer font-bold">
                      <input
                        type="checkbox"
                        checked={promoterModal.data.config.MUST_CHANGE === 'true' || promoterModal.data.config.MUST_CHANGE === true}
                        onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, MUST_CHANGE: e.target.checked } } })}
                        className="w-4 h-4 text-emerald-600 rounded"
                      />
                      <span>إلزام المروج بتغيير كلمة المرور فور أول تسجيل دخول</span>
                    </label>

                    <label className="flex items-center gap-2 cursor-pointer font-bold">
                      <input
                        type="checkbox"
                        checked={promoterModal.data.config.BIOMETRIC_REQ === 'true' || promoterModal.data.config.BIOMETRIC_REQ === true}
                        onChange={(e) => setPromoterModal({ ...promoterModal, data: { ...promoterModal.data, config: { ...promoterModal.data.config, BIOMETRIC_REQ: e.target.checked } } })}
                        className="w-4 h-4 text-emerald-600 rounded"
                      />
                      <span>تفعيل المصادقة الحيوية (البصمة) عبر الداش لضمان الحضور</span>
                    </label>
                  </div>
                </div>

                <div className="flex gap-2 pt-4 border-t">
                  <button type="submit" className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs">
                    حفظ في Supabase السحابية
                  </button>
                  <button
                    type="button"
                    onClick={() => setPromoterModal({ open: false, isNew: false, data: null })}
                    className="bg-slate-200 text-slate-700 font-bold px-5 py-2.5 rounded-xl text-xs"
                  >
                    إلغاء
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* 2. Supermarket Modal */}
          {supermarketModal.open && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50">
              <form onSubmit={handleSaveSupermarket} className="bg-white rounded-2xl max-w-lg w-full p-6 shadow-2xl space-y-4">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">
                  {supermarketModal.isNew ? 'إضافة سوبرماركت جديد مع الإحداثيات' : 'تعديل بيانات السوبرماركت'}
                </h3>
                <div className="space-y-3 text-xs">
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">اسم السوبرماركت والفرع *:</label>
                    <input
                      type="text"
                      required
                      value={supermarketModal.data.name}
                      onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, name: e.target.value } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">المدينة:</label>
                      <input
                        type="text"
                        value={supermarketModal.data.city}
                        onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, city: e.target.value } })}
                        className="w-full border rounded-xl p-2.5"
                      />
                    </div>
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">السلسلة / المركز:</label>
                      <input
                        type="text"
                        value={supermarketModal.data.chain}
                        onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, chain: e.target.value } })}
                        className="w-full border rounded-xl p-2.5"
                      />
                    </div>
                  </div>
                  <div className="grid grid-cols-3 gap-3">
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">خط العرض (Lat):</label>
                      <input
                        type="number"
                        step="0.000001"
                        value={supermarketModal.data.lat}
                        onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, lat: e.target.value } })}
                        className="w-full border rounded-xl p-2.5 font-mono"
                      />
                    </div>
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">خط الطول (Lng):</label>
                      <input
                        type="number"
                        step="0.000001"
                        value={supermarketModal.data.lng}
                        onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, lng: e.target.value } })}
                        className="w-full border rounded-xl p-2.5 font-mono"
                      />
                    </div>
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">النطاق الجغرافي (متر):</label>
                      <input
                        type="number"
                        value={supermarketModal.data.radius_m}
                        onChange={(e) => setSupermarketModal({ ...supermarketModal, data: { ...supermarketModal.data, radius_m: e.target.value } })}
                        className="w-full border rounded-xl p-2.5 font-bold text-emerald-700"
                      />
                    </div>
                  </div>
                </div>
                <div className="flex gap-2 pt-3 border-t">
                  <button type="submit" className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs">
                    حفظ السوبرماركت في السحابة
                  </button>
                  <button
                    type="button"
                    onClick={() => setSupermarketModal({ open: false, isNew: false, data: null })}
                    className="bg-slate-200 text-slate-700 font-bold px-5 py-2.5 rounded-xl text-xs"
                  >
                    إلغاء
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* 3. Assign Supermarket Modal */}
          {assignModal.open && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50">
              <form onSubmit={handleAssignSupermarket} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl space-y-4">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">تعيين سوبرماركت لمروج مبيعات</h3>
                <div className="space-y-3 text-xs">
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">المروج:</label>
                    <select
                      value={assignModal.promoter_id}
                      onChange={(e) => setAssignModal({ ...assignModal, promoter_id: e.target.value })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    >
                      {promoters.map(p => (
                        <option key={p.id} value={p.id}>{p.full_name}</option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">السوبرماركت المراد تعيينه:</label>
                    <select
                      value={assignModal.supermarket_id}
                      onChange={(e) => setAssignModal({ ...assignModal, supermarket_id: e.target.value })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    >
                      {supermarkets.map(s => (
                        <option key={s.id} value={s.id}>{s.name} ({s.city})</option>
                      ))}
                    </select>
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">بداية الوردية:</label>
                      <input
                        type="time"
                        value={assignModal.shift_start.slice(0, 5)}
                        onChange={(e) => setAssignModal({ ...assignModal, shift_start: e.target.value + ':00' })}
                        className="w-full border rounded-xl p-2.5 font-bold"
                      />
                    </div>
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">نهاية الوردية:</label>
                      <input
                        type="time"
                        value={assignModal.shift_end.slice(0, 5)}
                        onChange={(e) => setAssignModal({ ...assignModal, shift_end: e.target.value + ':00' })}
                        className="w-full border rounded-xl p-2.5 font-bold"
                      />
                    </div>
                  </div>
                </div>
                <div className="flex gap-2 pt-3 border-t">
                  <button type="submit" className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs">
                    تأكيد التعيين بالسحابة
                  </button>
                  <button
                    type="button"
                    onClick={() => setAssignModal({ open: false, promoter_id: '', supermarket_id: '', shift_start: '09:00:00', shift_end: '17:00:00' })}
                    className="bg-slate-200 text-slate-700 font-bold px-4 py-2.5 rounded-xl text-xs"
                  >
                    إلغاء
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* 4. Product Modal */}
          {productModal.open && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50">
              <form onSubmit={handleSaveProduct} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl space-y-4">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">
                  {productModal.isNew ? 'إضافة صنف جديد لكتالوج كلين لايف' : 'تعديل بيانات الصنف'}
                </h3>
                <div className="space-y-3 text-xs">
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">اسم المنتج *:</label>
                    <input
                      type="text"
                      required
                      value={productModal.data.name}
                      onChange={(e) => setProductModal({ ...productModal, data: { ...productModal.data, name: e.target.value } })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">رمز الصنف (SKU):</label>
                    <input
                      type="text"
                      value={productModal.data.sku}
                      onChange={(e) => setProductModal({ ...productModal, data: { ...productModal.data, sku: e.target.value } })}
                      className="w-full border rounded-xl p-2.5 font-mono"
                    />
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">السعر الرسمي (ر.ي) *:</label>
                      <input
                        type="number"
                        required
                        value={productModal.data.price}
                        onChange={(e) => setProductModal({ ...productModal, data: { ...productModal.data, price: e.target.value } })}
                        className="w-full border rounded-xl p-2.5 font-black text-emerald-700"
                      />
                    </div>
                    <div>
                      <label className="font-bold text-slate-700 block mb-1">وحدة التعبئة:</label>
                      <input
                        type="text"
                        placeholder="كرتون (12 حبة)"
                        value={productModal.data.unit}
                        onChange={(e) => setProductModal({ ...productModal, data: { ...productModal.data, unit: e.target.value } })}
                        className="w-full border rounded-xl p-2.5 font-bold"
                      />
                    </div>
                  </div>
                  <div>
                    <label className="flex items-center gap-2 cursor-pointer font-bold pt-1">
                      <input
                        type="checkbox"
                        checked={productModal.data.active}
                        onChange={(e) => setProductModal({ ...productModal, data: { ...productModal.data, active: e.target.checked } })}
                        className="w-4 h-4 text-emerald-600 rounded"
                      />
                      <span>صنف نشط ومتاح لطلب المروجين</span>
                    </label>
                  </div>
                </div>
                <div className="flex gap-2 pt-3 border-t">
                  <button type="submit" className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs">
                    حفظ الصنف في الكتالوج
                  </button>
                  <button
                    type="button"
                    onClick={() => setProductModal({ open: false, isNew: false, data: null })}
                    className="bg-slate-200 text-slate-700 font-bold px-4 py-2.5 rounded-xl text-xs"
                  >
                    إلغاء
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* 5. Reply Objection Modal */}
          {replyObjectionModal && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50">
              <div className="bg-white rounded-2xl max-w-lg w-full p-6 shadow-2xl space-y-4">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">
                  الرد السحابي على اعتراض: {replyObjectionModal.title}
                </h3>
                <div className="text-xs space-y-2">
                  <textarea
                    rows="4"
                    value={replyText}
                    onChange={(e) => setReplyText(e.target.value)}
                    placeholder="اكتب توضيح الإدارة المالية للمروج والقرار المعتمد ليظهر له في التطبيق فوراً..."
                    className="w-full border rounded-xl p-3 text-xs"
                  ></textarea>
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={() => handleResolveObjection(replyObjectionModal.id)}
                    className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs"
                  >
                    حفظ الرد في Supabase وإشعار المروج
                  </button>
                  <button
                    onClick={() => setReplyObjectionModal(null)}
                    className="bg-slate-200 text-slate-700 font-bold px-4 py-2.5 rounded-xl text-xs"
                  >
                    إلغاء
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* 6. Company Transfer Modal */}
          {newTransferModal && (
            <div className="fixed inset-0 bg-slate-900/60 flex items-center justify-center p-4 z-50">
              <form onSubmit={handleAddCompanyTransfer} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl space-y-4">
                <h3 className="font-extrabold text-base text-slate-800 border-b pb-3">إدخال حوالة / تحويل يدوي وحفظه في Supabase</h3>
                <div className="space-y-3 text-xs">
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">المروج المستلم:</label>
                    <select
                      value={transferData.promoter_id}
                      onChange={(e) => setTransferData({ ...transferData, promoter_id: e.target.value })}
                      className="w-full border rounded-xl p-2.5 font-bold"
                    >
                      {promoters.map((p) => (
                        <option key={p.id} value={p.id}>{p.full_name}</option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">المبلغ المحول (ر.ي):</label>
                    <input
                      type="number"
                      required
                      value={transferData.amount}
                      onChange={(e) => setTransferData({ ...transferData, amount: e.target.value })}
                      placeholder="مثال: 50000"
                      className="w-full border rounded-xl p-2.5 font-bold"
                    />
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">طريقة الإرسال:</label>
                    <select
                      value={transferData.method}
                      onChange={(e) => setTransferData({ ...transferData, method: e.target.value })}
                      className="w-full border rounded-xl p-2.5"
                    >
                      <option value="الكريمي إكسبرس">الكريمي إكسبرس</option>
                      <option value="النجم للحوالات">النجم للحوالات</option>
                      <option value="محفظة جوالي">محفظة جوالي</option>
                      <option value="محفظة ون كاش">محفظة ون كاش</option>
                      <option value="تسليم نقدي مباشر">تسليم نقدي مباشر من الصندوق</option>
                    </select>
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">رقم الحوالة / السند المرجعي:</label>
                    <input
                      type="text"
                      value={transferData.refNo}
                      onChange={(e) => setTransferData({ ...transferData, refNo: e.target.value })}
                      placeholder="مثال: 98410294"
                      className="w-full border rounded-xl p-2.5 font-mono"
                    />
                  </div>
                  <div>
                    <label className="font-bold text-slate-700 block mb-1">بيان الحوالة:</label>
                    <input
                      type="text"
                      value={transferData.title}
                      onChange={(e) => setTransferData({ ...transferData, title: e.target.value })}
                      className="w-full border rounded-xl p-2.5"
                    />
                  </div>
                </div>
                <div className="flex gap-2 pt-3 border-t">
                  <button type="submit" className="flex-1 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-2.5 rounded-xl text-xs">
                    تسجيل وحفظ في Supabase السحابية
                  </button>
                  <button type="button" onClick={() => setNewTransferModal(false)} className="bg-slate-200 text-slate-700 font-bold px-4 py-2.5 rounded-xl text-xs">
                    إلغاء
                  </button>
                </div>
              </form>
            </div>
          )}

        </div>
      );
    }

    ReactDOM.createRoot(document.getElementById('root')).render(<AdminApp />);
  