"""Test harness for supabase/FULL_DATABASE_SETUP.sql on an embedded Postgres.

Stubs the Supabase-provided auth/storage schemas and roles, loads the v1 schema
(supabase/legacy/v1_FULL_DATABASE_SETUP.sql) with v1-style data, then runs the
new setup TWICE (migration + idempotency) and exercises RLS, sync_push rules,
wallet triggers, payroll and cron.

Usage (isolated venv recommended):
    python -m venv .venv && .venv/Scripts/pip install pgserver "psycopg[binary]"
    .venv/Scripts/python -I supabase/tests/test_setup.py supabase/FULL_DATABASE_SETUP.sql
"""
import json, re, sys, tempfile, uuid, pathlib
import pgserver, psycopg

SCRATCH = pathlib.Path(__file__).resolve().parent.parent / "legacy"
strip_ext = lambda t: re.sub(r'create extension if not exists [^;]+;', '', t)
NEW_SQL = strip_ext(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
V1_SQL = strip_ext((SCRATCH / "v1_FULL_DATABASE_SETUP.sql").read_text(encoding="utf-8"))

STUBS = r"""
create or replace function public.uuid_generate_v4() returns uuid language sql as $f$ select gen_random_uuid() $f$;
do $$ begin create role anon nologin; exception when duplicate_object then null; end $$;
do $$ begin create role authenticated nologin; exception when duplicate_object then null; end $$;
do $$ begin create role service_role nologin bypassrls; exception when duplicate_object then null; end $$;
create schema if not exists auth;
create table if not exists auth.users(id uuid primary key, email text);
create or replace function auth.uid() returns uuid language sql stable as
  $f$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $f$;
create schema if not exists storage;
create table if not exists storage.buckets(id text primary key, name text, public boolean);
create table if not exists storage.objects(id uuid primary key default gen_random_uuid(), bucket_id text, name text);
alter table storage.objects enable row level security;
create or replace function storage.foldername(name text) returns text[] language sql immutable as
  $f$ select (string_to_array(name, '/'))[1:array_length(string_to_array(name, '/'),1)-1] $f$;
grant usage on schema public, auth, storage to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated;
alter default privileges in schema public grant all on sequences to anon, authenticated;
alter default privileges in schema public grant execute on functions to anon, authenticated;
grant all on all tables in schema storage to authenticated;
"""

PROMOTER = 'b7f41728-b557-4d8f-d02c-4567890123ef'
SM_IN = 'd3b07384-d113-494b-9c8e-0123456789ab'   # 15.3265, 44.1852
SM_OTHER = 'a6e30617-a446-4c7e-cf1b-3456789012de'

ok_count = 0
fail_count = 0
def check(name, cond, info=''):
    global ok_count, fail_count
    if cond:
        ok_count += 1; print('  PASS', name)
    else:
        fail_count += 1; print('  FAIL', name, info)

tmp = tempfile.mkdtemp(prefix='pgtest_')
srv = pgserver.get_server(tmp, cleanup_mode='delete')
uri = srv.get_uri()
with psycopg.connect(uri, autocommit=True) as c:
    c.execute(STUBS)
    print('== v1 schema'); c.execute(V1_SQL)
    # v1-style data
    c.execute("""update profiles set supervisor_notes =
      'INITIAL_PWD:password123;MUST_CHANGE:true;BIOMETRIC_REQ:false;SHIFTS_COUNT:2;SHIFT1_START:09:00;SHIFT1_END:13:00;SHIFT2_START:16:00;SHIFT2_END:21:00;LATE_GRACE:30;MIN_BAL_FOR_ADVANCE:500000;التزام ممتاز'
      where id = %s""", (PROMOTER,))
    c.execute("insert into attendance(promoter_id, supermarket_id, flag_reason, status) values (%s, %s, 'SHIFT:2;الفترة الثانية', 'closed')", (PROMOTER, SM_IN))
    c.execute("insert into product_requests(promoter_id, kind, priority, status, attachment_url) values (%s, 'formal_order', 'urgent', 'submitted', 'x/y.jpg')", (PROMOTER,))
    c.execute("insert into assignments(promoter_id, supermarket_id) values (%s, %s)", (PROMOTER, SM_IN))  # duplicate

    print('== new schema (run 1)'); c.execute(NEW_SQL)
    print('== new schema (run 2, idempotency)'); c.execute(NEW_SQL)
    # test Postgres on Windows has no tz database: emulate Asia/Aden (+03, no DST)
    c.execute("create or replace function local_ts(p timestamptz) returns timestamp language sql stable as $f$ select p at time zone interval '+03:00' $f$")

    r = c.execute("select shifts, late_grace_min, must_change_password, supervisor_notes, min_bal_for_advance from profiles where id=%s", (PROMOTER,)).fetchone()
    check('notes migrated: 2 shifts', len(r[0]) == 2 and r[0][1]['start'] == '16:00', r)
    check('notes migrated: grace 30', r[1] == 30, r)
    check('notes migrated: must_change', r[2] is True, r)
    check('plaintext password removed', 'INITIAL_PWD' not in (r[3] or '') and 'password123' not in (r[3] or ''), r[3])
    r = c.execute("select shift_idx, flag_reason from attendance where promoter_id=%s", (PROMOTER,)).fetchone()
    check('attendance shift migrated', r[0] == 2 and r[1] is None, r)
    r = c.execute("select type, priority, status from product_requests").fetchone()
    check('requests migrated', r == ('formal_order', 'high', 'new'), r)
    check('attachment migrated', c.execute("select count(*) from request_attachments").fetchone()[0] == 1)
    check('assignments deduped', c.execute("select count(*) from assignments where promoter_id=%s and supermarket_id=%s", (PROMOTER, SM_IN)).fetchone()[0] == 1)
    check('no permissive policies left', c.execute("select count(*) from pg_policies where policyname like 'public_%%'").fetchone()[0] == 0)

    # ---- link accounts
    uid_p, uid_p2, uid_acc, uid_adm = (str(uuid.uuid4()) for _ in range(4))
    for u in (uid_p, uid_p2, uid_acc, uid_adm):
        c.execute("insert into auth.users(id, email) values (%s, %s)", (u, u + '@x'))
    c.execute("update profiles set auth_user_id=%s, min_bal_for_advance=0, wallet_balance=100000, advance_limit=null where id=%s", (uid_p, PROMOTER))
    p2 = c.execute("insert into profiles(full_name, role, auth_user_id) values ('مروج 2','promoter',%s) returning id", (uid_p2,)).fetchone()[0]
    acc = c.execute("insert into profiles(full_name, role, auth_user_id) values ('محاسب','accountant',%s) returning id", (uid_acc,)).fetchone()[0]
    c.execute("insert into profiles(full_name, role, auth_user_id) values ('مدير','admin',%s)", (uid_adm,))
    c.execute("insert into salary_structures(promoter_id, basic, commission_rate, allowances, late_penalty, absence_deduction_per_day, working_days) values (%s, 150000, 0.05, 25000, 2500, 5000, 26)", (PROMOTER,))
    prod = c.execute("select id, price from products order by name limit 1").fetchone()

    def as_user(uid):
        c.execute("reset role"); c.execute("select set_config('request.jwt.claim.sub', %s, false)", (uid,))
        c.execute("set role authenticated")

    def push(uid, items):
        as_user(uid)
        res = c.execute("select sync_push(%s::jsonb)", (json.dumps(items),)).fetchone()[0]
        c.execute("reset role")
        return res

    from datetime import datetime, timezone, timedelta
    now = datetime.now(timezone.utc)
    iso = lambda d: d.isoformat()

    print('== RLS isolation')
    att_b = str(uuid.uuid4())
    c.execute("insert into attendance(id, promoter_id, supermarket_id, in_client_time, status) values (%s,%s,%s,now(),'closed')", (att_b, p2, SM_IN))
    as_user(uid_p)
    vis = c.execute("select count(*) from attendance where promoter_id=%s", (p2,)).fetchone()[0]
    check('promoter A cannot see promoter B rows', vis == 0, vis)
    try:
        c.execute("update profiles set wallet_balance = 99999999 where id=%s", (PROMOTER,))
        changed = c.execute("select wallet_balance from profiles where id=%s", (PROMOTER,)).fetchone()[0]
        check('promoter cannot raise own wallet', float(changed) == 100000, changed)
    except Exception as e:
        check('promoter cannot raise own wallet', True)
    try:
        c.execute("insert into advances(id, promoter_id, amount) values (%s,%s,5)", (str(uuid.uuid4()), PROMOTER))
        check('promoter cannot insert directly', False)
    except Exception:
        check('promoter cannot insert directly', True)
    c.execute("reset role")
    c.execute("select set_config('request.jwt.claim.sub', '', false)"); c.execute("set role anon")
    try:
        n = c.execute("select count(*) from profiles").fetchone()[0]
        check('anon cannot read profiles', n == 0, n)
    except Exception:
        check('anon cannot read profiles', True)
    c.execute("reset role")

    print('== attendance')
    a1 = str(uuid.uuid4())
    base = {'tbl': 'attendance', 'op': 'upsert'}
    r = push(uid_p, [{**base, 'payload': {'id': a1, 'supermarket_id': SM_IN, 'shift_idx': 1, 'in_client_time': iso(now), 'in_lat': 15.3266, 'in_lng': 44.1853, 'in_offline': False, '_sent_at': iso(now)}}])
    check('in-range sign-in ok', r[0]['ok'], r)
    a2 = str(uuid.uuid4())
    r = push(uid_p, [{**base, 'payload': {'id': a2, 'supermarket_id': SM_IN, 'in_client_time': iso(now), 'in_lat': 15.3266, 'in_lng': 44.1853}}])
    check('double sign-in rejected', r[0] == {'id': a2, 'ok': False, 'error': 'ALREADY_OPEN'}, r)
    r = push(uid_p, [{**base, 'payload': {'id': a1, 'supermarket_id': SM_IN, 'shift_idx': 1, 'in_client_time': iso(now), 'in_lat': 15.3266, 'in_lng': 44.1853}}])
    check('replay of same sign-in is idempotent', r[0]['ok'] and c.execute("select count(*) from attendance where id=%s", (a1,)).fetchone()[0] == 1, r)
    r = push(uid_p, [{**base, 'payload': {'id': a1, 'in_client_time': iso(now), 'out_client_time': iso(now + timedelta(hours=4)), 'out_lat': 15.3266, 'out_lng': 44.1853}}])
    row = c.execute("select status, minutes from attendance where id=%s", (a1,)).fetchone()
    check('sign-out closes with server minutes', r[0]['ok'] and row == ('closed', 240), (r, row))
    a3 = str(uuid.uuid4())
    r = push(uid_p, [{**base, 'payload': {'id': a3, 'supermarket_id': SM_IN, 'in_client_time': iso(now), 'in_lat': 15.40, 'in_lng': 44.30, 'in_offline': False}}])
    check('out-of-range sign-in rejected', r[0].get('error') == 'OUT_OF_RANGE', r)
    r = push(uid_p, [{**base, 'payload': {'id': a3, 'supermarket_id': SM_IN, 'in_client_time': iso(now), 'in_lat': 15.40, 'in_lng': 44.30, 'in_offline': True, 'mocked': True}}])
    row = c.execute("select flagged, flag_reason from attendance where id=%s", (a3,)).fetchone()
    check('offline out-of-range accepted but flagged', r[0]['ok'] and row[0] and 'out_of_range_offline' in row[1] and 'mock_location' in row[1], (r, row))
    a4 = str(uuid.uuid4())
    push(uid_p, [{**base, 'payload': {'id': a3, 'in_client_time': iso(now), 'out_client_time': iso(now + timedelta(minutes=5))}}])
    c.execute("delete from assignments where promoter_id=%s and supermarket_id=%s", (PROMOTER, SM_OTHER))
    r = push(uid_p, [{**base, 'payload': {'id': a4, 'supermarket_id': SM_OTHER, 'in_client_time': iso(now), 'in_lat': 15.358, 'in_lng': 44.198}}])
    check('unassigned supermarket rejected', r[0].get('error') == 'NOT_ASSIGNED', r)
    a5 = str(uuid.uuid4())
    r = push(uid_p, [{**base, 'payload': {'id': a5, 'supermarket_id': SM_IN, 'in_client_time': iso(now - timedelta(hours=2)), 'out_client_time': iso(now - timedelta(hours=1)), 'in_lat': 15.3266, 'in_lng': 44.1853, 'in_offline': True, '_sent_at': iso(now - timedelta(hours=3))}}])
    row = c.execute("select status, minutes, flag_reason from attendance where id=%s", (a5,)).fetchone()
    check('offline in+out in one payload; clock drift flagged', r[0]['ok'] and row[0] == 'closed' and row[1] == 60 and 'clock_drift' in (row[2] or ''), (r, row))
    # late computation: shift1 starts 09:00 Aden; sign-in at 10:00 Aden = 07:00 UTC
    a6 = str(uuid.uuid4())
    t_late = now.replace(hour=7, minute=0, second=0, microsecond=0)
    push(uid_p, [{**base, 'payload': {'id': a6, 'supermarket_id': SM_IN, 'shift_idx': 1, 'in_client_time': iso(t_late), 'in_lat': 15.3266, 'in_lng': 44.1853}}])
    row = c.execute("select late, late_minutes from attendance where id=%s", (a6,)).fetchone()
    check('late uses Asia/Aden time & profile grace (60 > 30)', row == (True, 60), row)
    push(uid_p, [{**base, 'payload': {'id': a6, 'in_client_time': iso(t_late), 'out_client_time': iso(t_late + timedelta(hours=3))}}])

    print('== sales report')
    s1 = str(uuid.uuid4())
    payload = {'id': s1, 'supermarket_id': SM_IN, 'report_date': now.date().isoformat(), 'notes': 'x', 'client_time': iso(now),
               'items': [{'product_id': str(prod[0]), 'qty': 3, 'unit_price': 1}],
               'photos': [{'id': str(uuid.uuid4()), 'path': f'{PROMOTER}/{uuid.uuid4()}.jpg'}]}
    r = push(uid_p, [{'tbl': 'sales_reports', 'op': 'upsert', 'payload': payload}])
    tot = c.execute("select total from sales_reports where id=%s", (s1,)).fetchone()
    check('report total recomputed from server prices', r[0]['ok'] and float(tot[0]) == 3 * float(prod[1]), (r, tot))
    r = push(uid_p, [{'tbl': 'sales_reports', 'op': 'upsert', 'payload': {**payload, 'items': [{'product_id': str(prod[0]), 'qty': 1}]}}])
    n = c.execute("select count(*), sum(qty) from sales_items where report_id=%s", (s1,)).fetchone()
    check('report edit replaces items (no duplicates)', r[0]['ok'] and n == (1, 1), (r, n))
    check('photo removed on edit is deleted', c.execute("select count(*) from report_photos where report_id=%s", (s1,)).fetchone()[0] == 1)
    push(uid_p, [{'tbl': 'sales_reports', 'op': 'upsert', 'payload': {**payload, 'photos': []}}])
    check('photo removed on edit is deleted', c.execute("select count(*) from report_photos where report_id=%s", (s1,)).fetchone()[0] == 0)
    bad = {**payload, 'id': str(uuid.uuid4()), 'photos': [{'id': str(uuid.uuid4()), 'path': f'{p2}/a.jpg'}]}
    r = push(uid_p, [{'tbl': 'sales_reports', 'op': 'upsert', 'payload': bad}])
    check('photo path in other user folder rejected', r[0].get('error') == 'BAD_PATH', r)

    print('== product requests')
    q1 = str(uuid.uuid4())
    r = push(uid_p, [{'tbl': 'product_requests', 'op': 'upsert', 'payload': {'id': q1, 'type': 'formal_order', 'supermarket_id': SM_IN, 'contact_name': 'a', 'contact_phone': '1', 'attachments': [{'id': str(uuid.uuid4()), 'path': f'{PROMOTER}/a.jpg'}]}}])
    check('formal order without PO rejected', r[0].get('error') == 'FORMAL_INCOMPLETE', r)
    r = push(uid_p, [{'tbl': 'product_requests', 'op': 'upsert', 'payload': {'id': q1, 'type': 'formal_order', 'supermarket_id': SM_IN, 'po_number': 'PO-1', 'contact_name': 'a', 'contact_phone': '1', 'attachments': []}}])
    check('formal order without attachment rejected', r[0].get('error') == 'FORMAL_INCOMPLETE', r)
    r = push(uid_p, [{'tbl': 'product_requests', 'op': 'upsert', 'payload': {'id': q1, 'type': 'formal_order', 'priority': 'normal', 'supermarket_id': SM_IN, 'po_number': 'PO-1', 'contact_name': 'a', 'contact_phone': '1', 'attachments': [{'id': str(uuid.uuid4()), 'path': f'{PROMOTER}/a.jpg'}], 'items': [{'product_id': str(prod[0]), 'qty': 2}]}}])
    row = c.execute("select priority from product_requests where id=%s", (q1,)).fetchone()
    check('formal order accepted, priority forced high', r[0]['ok'] and row[0] == 'high', (r, row))
    check('warehouse/admin notified', c.execute("select count(*) from notifications where ref=%s", ('request:' + q1,)).fetchone()[0] >= 1)

    print('== advances')
    # limit = 50% of 150000 = 75000
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'amount': 80000}}])
    check('advance over limit rejected', r[0].get('error') == 'OVER_LIMIT', r)
    v1 = str(uuid.uuid4())
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': v1, 'amount': 30000, 'reason': 'x', 'client_time': iso(now)}}])
    check('advance within limit ok', r[0]['ok'], r)
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'amount': 50000}}])
    check('outstanding advances count toward limit', r[0].get('error') == 'OVER_LIMIT', r)
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'amount': 1000}}])
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'amount': 1000}}])
    check('3rd advance in month rejected', r[0].get('error') == 'MONTH_LIMIT', r)
    c.execute("update profiles set min_bal_for_advance = 50000 where id=%s", (PROMOTER,))
    r = push(uid_p, [{'tbl': 'advances', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'amount': 1}}])
    check('wallet above threshold blocks advance', r[0].get('error') == 'BALANCE_SUFFICIENT', r)
    c.execute("update profiles set min_bal_for_advance = 0 where id=%s", (PROMOTER,))

    print('== payouts / wallet')
    o1 = str(uuid.uuid4())
    r = push(uid_p, [{'tbl': 'payout_requests', 'op': 'upsert', 'payload': {'id': o1, 'category': 'محفظة', 'sub_channel': 'جوالي', 'recipient_name': 'a', 'account_or_phone': '77', 'amount': 120000}}])
    check('payout above wallet rejected', r[0].get('error') == 'INSUFFICIENT_BALANCE', r)
    r = push(uid_p, [{'tbl': 'payout_requests', 'op': 'upsert', 'payload': {'id': o1, 'category': 'محفظة', 'sub_channel': 'جوالي', 'recipient_name': 'a', 'account_or_phone': '77', 'amount': 60000}}])
    check('payout ok', r[0]['ok'], r)
    r = push(uid_p, [{'tbl': 'payout_requests', 'op': 'upsert', 'payload': {'id': str(uuid.uuid4()), 'category': 'محفظة', 'sub_channel': 'جوالي', 'recipient_name': 'a', 'account_or_phone': '77', 'amount': 50000}}])
    check('pending payouts reserve balance', r[0].get('error') == 'INSUFFICIENT_BALANCE', r)
    as_user(uid_acc)
    c.execute("update payout_requests set status='completed', reference_no='R1' where id=%s", (o1,))
    c.execute("reset role")
    w = c.execute("select wallet_balance from profiles where id=%s", (PROMOTER,)).fetchone()[0]
    check('completed payout decrements wallet once', float(w) == 40000, w)
    as_user(uid_acc)
    try:
        c.execute("update payout_requests set status='rejected' where id=%s", (o1,))
        check('decided payout cannot change again', False)
    except Exception:
        check('decided payout cannot change again', True)
    c.execute("reset role")
    as_user(uid_acc)
    c.execute("insert into company_transfers(promoter_id, title, type, method, amount) values (%s, 'bonus', 'company_deposit', 'x', 5000)", (PROMOTER,))
    c.execute("reset role")
    w = c.execute("select wallet_balance from profiles where id=%s", (PROMOTER,)).fetchone()[0]
    check('deposit credits wallet', float(w) == 45000, w)
    as_user(uid_acc)
    try:
        c.execute("update profiles set full_name='hack' where id=%s", (PROMOTER,))
        check('accountant cannot edit non-money fields', False)
    except Exception:
        check('accountant cannot edit non-money fields', True)
    c.execute("reset role")

    print('== advance workflow + payroll')
    as_user(uid_acc)
    c.execute("update advances set status='approved' where id=%s", (v1,))
    c.execute("update advances set status='paid' where id=%s", (v1,))
    try:
        c.execute("update advances set status='pending' where id=%s", (v1,))
        check('invalid advance transition blocked', False)
    except Exception:
        check('invalid advance transition blocked', True)
    c.execute("reset role")
    as_user(uid_acc)
    month = now.date().replace(day=1).isoformat()
    res = c.execute("select payroll_generate(%s::date)", (month,)).fetchone()[0]
    res2 = c.execute("select payroll_generate(%s::date)", (month,)).fetchone()[0]   # regenerate
    c.execute("reset role")
    pr = c.execute("select basic, commission, allowances, deductions, advances_deducted, net, detail from payroll where promoter_id=%s", (PROMOTER,)).fetchone()
    d = pr[6]
    days = d['attended_days']; late = d['late_count']; sales = float(d['sales_total'])
    expected = 150000 + round(0.05 * sales, 2) + 25000 - (max(0, 26 - days) * 5000 + late * 2500) - 30000
    check('payroll math matches hand calculation', abs(float(pr[5]) - expected) < 0.01, (pr, expected))
    check('regeneration keeps advance deduction', float(pr[4]) == 30000, pr)
    print('     payroll detail:', d)
    as_user(uid_acc)
    pid = c.execute("select id from payroll where promoter_id=%s", (PROMOTER,)).fetchone()[0]
    c.execute("update payroll set status='approved' where id=%s", (pid,))
    c.execute("update payroll set status='paid' where id=%s", (pid,))
    c.execute("reset role")
    w = c.execute("select wallet_balance from profiles where id=%s", (PROMOTER,)).fetchone()[0]
    check('paid payroll credits wallet with net', abs(float(w) - (45000 + float(pr[5]))) < 0.01, w)
    as_user(uid_p)
    n = c.execute("select count(*) from notifications").fetchone()[0]
    check('promoter received notifications', n > 0, n)
    c.execute("reset role")

    print('== supervisor scope')
    uid_sup = str(uuid.uuid4())
    c.execute("insert into auth.users(id, email) values (%s, 'sup@x')", (uid_sup,))
    sup = c.execute("insert into profiles(full_name, role, auth_user_id) values ('مشرف','supervisor',%s) returning id", (uid_sup,)).fetchone()[0]
    c.execute("update profiles set supervisor_id=%s where id=%s", (sup, PROMOTER))
    as_user(uid_sup)
    seen = {r[0] for r in c.execute("select distinct promoter_id::text from attendance").fetchall()}
    check('supervisor sees only own promoters', seen == {PROMOTER}, seen)
    c.execute("update attendance set flagged=false where promoter_id=%s", (p2,))
    c.execute("reset role")
    still = c.execute("select count(*) from attendance where promoter_id=%s and status='closed'", (p2,)).fetchone()[0]
    as_user(uid_sup)
    n = c.execute("update attendance set flag_reason='x' where promoter_id=%s returning id", (p2,)).fetchall()
    c.execute("reset role")
    check('supervisor cannot update other promoters', len(n) == 0, n)

    print('== cron')
    c.execute("insert into attendance(id, promoter_id, supermarket_id, in_client_time, status) values (%s,%s,%s, now() - interval '20 hours', 'open')", (str(uuid.uuid4()), p2, SM_IN))
    c.execute("select cron_close_forgotten_attendance()")
    check('forgotten sign-out -> incomplete', c.execute("select count(*) from attendance where status='open' and promoter_id=%s", (p2,)).fetchone()[0] == 0)
    c.execute("select cron_remind_missing_sales_reports()")

print(f'\nRESULT: {ok_count} passed, {fail_count} failed')
sys.exit(1 if fail_count else 0)
