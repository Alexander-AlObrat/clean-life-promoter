-- 003_rpc.sql: Sync Engine RPC and Validation Logic

-- Haversine distance in meters
create or replace function haversine_distance(lat1 double precision, lon1 double precision, lat2 double precision, lon2 double precision)
returns double precision language plpgsql immutable as $$
declare
  r double precision := 6371000; -- Earth radius in meters
  dlat double precision := radians(lat2 - lat1);
  dlon double precision := radians(lon2 - lon1);
  a double precision;
  c double precision;
begin
  a := sin(dlat/2)^2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon/2)^2;
  c := 2 * atan2(sqrt(a), sqrt(1-a));
  return r * c;
end $$;

-- RPC: sync_push(batch jsonb)
create or replace function sync_push(batch jsonb)
returns jsonb language plpgsql security definer as $$
declare
  item jsonb;
  v_tbl text;
  v_op text;
  v_payload jsonb;
  v_id uuid;
  v_res jsonb := '[]'::jsonb;
  v_promoter_id uuid := auth.uid();
  v_now timestamptz := now();
  v_client_time timestamptz;
  v_flagged boolean := false;
  v_flag_reason text := null;
  v_dist double precision;
  v_sm_lat double precision;
  v_sm_lng double precision;
  v_radius int;
  v_basic numeric(12,2);
  v_adv_month_count int;
  v_has_open int;
  v_shift_start time;
  v_late boolean := false;
  v_calc_total numeric(12,2);
begin
  if v_promoter_id is null then
    raise exception 'Unauthorized';
  end if;

  for item in select * from jsonb_array_elements(batch)
  loop
    v_tbl := item->>'tbl';
    v_op := item->>'op';
    v_payload := item->'payload';
    v_id := (v_payload->>'id')::uuid;
    v_flagged := false;
    v_flag_reason := null;

    -- Clock drift detection (> 5 min)
    if v_payload ? 'client_time' or v_payload ? 'in_client_time' then
      v_client_time := coalesce((v_payload->>'in_client_time')::timestamptz, (v_payload->>'client_time')::timestamptz);
      if abs(extract(epoch from (v_now - v_client_time))) > 300 then
        v_flagged := true;
        v_flag_reason := 'clock_drift';
      end if;
    end if;

    begin
      -- 1. ATTENDANCE
      if v_tbl = 'attendance' then
        if v_op = 'upsert' then
          -- Sign in
          if v_payload ? 'in_client_time' and not (v_payload ? 'out_client_time') then
            -- Check double open sign-in
            select count(*) into v_has_open from attendance
            where promoter_id = v_promoter_id and status = 'open' and id <> v_id;
            if v_has_open > 0 then
              v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'ALREADY_OPEN');
              continue;
            end if;

            -- Geofence verification
            if (v_payload->>'supermarket_id') is not null then
              select lat, lng, radius_m into v_sm_lat, v_sm_lng, v_radius
              from supermarkets where id = (v_payload->>'supermarket_id')::uuid;

              if v_sm_lat is not null and (v_payload->>'in_lat') is not null then
                v_dist := haversine_distance((v_payload->>'in_lat')::double precision, (v_payload->>'in_lng')::double precision, v_sm_lat, v_sm_lng);
                if v_dist > coalesce(v_radius, 150) then
                  if coalesce((v_payload->>'in_offline')::boolean, false) then
                    v_flagged := true;
                    v_flag_reason := coalesce(v_flag_reason || ';', '') || 'out_of_range_offline';
                  else
                    v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'OUT_OF_RANGE');
                    continue;
                  end if;
                end if;
              end if;
            end if;

            -- Check late vs shift start
            select shift_start into v_shift_start from assignments
            where promoter_id = v_promoter_id and active = true limit 1;
            if v_shift_start is not null then
              if (v_payload->>'in_client_time')::time > (v_shift_start + interval '15 minutes') then
                v_late := true;
              end if;
            end if;

            insert into attendance(
              id, promoter_id, supermarket_id, in_client_time, in_received_at, in_lat, in_lng,
              in_offline, status, late, flagged, flag_reason, selfie_url, updated_at
            ) values (
              v_id, v_promoter_id, (v_payload->>'supermarket_id')::uuid,
              (v_payload->>'in_client_time')::timestamptz, v_now,
              (v_payload->>'in_lat')::double precision, (v_payload->>'in_lng')::double precision,
              coalesce((v_payload->>'in_offline')::boolean, false), 'open',
              v_late, v_flagged, v_flag_reason, v_payload->>'selfie_url', v_now
            ) on conflict (id) do update set
              in_received_at = excluded.in_received_at,
              updated_at = v_now;

          -- Sign out
          elsif v_payload ? 'out_client_time' then
            -- Geofence check on checkout
            if (v_payload->>'out_lat') is not null and (v_payload->>'supermarket_id') is not null then
              select lat, lng, radius_m into v_sm_lat, v_sm_lng, v_radius
              from supermarkets where id = (v_payload->>'supermarket_id')::uuid;
              if v_sm_lat is not null then
                v_dist := haversine_distance((v_payload->>'out_lat')::double precision, (v_payload->>'out_lng')::double precision, v_sm_lat, v_sm_lng);
                if v_dist > coalesce(v_radius, 150) then
                  v_flagged := true;
                  v_flag_reason := coalesce(v_flag_reason || ';', '') || 'out_checkout_range';
                end if;
              end if;
            end if;

            update attendance set
              out_client_time = (v_payload->>'out_client_time')::timestamptz,
              out_received_at = v_now,
              out_lat = (v_payload->>'out_lat')::double precision,
              out_lng = (v_payload->>'out_lng')::double precision,
              minutes = round(extract(epoch from ((v_payload->>'out_client_time')::timestamptz - in_client_time)) / 60),
              status = 'closed',
              flagged = flagged or v_flagged,
              flag_reason = coalesce(flag_reason || ';', '') || coalesce(v_flag_reason, ''),
              updated_at = v_now
            where id = v_id and promoter_id = v_promoter_id;
          end if;

          v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);
        end if;

      -- 2. SALES REPORTS
      elsif v_tbl = 'sales_reports' then
        insert into sales_reports(
          id, promoter_id, supermarket_id, report_date, total, notes, status, client_time, received_at, updated_at
        ) values (
          v_id, v_promoter_id, (v_payload->>'supermarket_id')::uuid,
          (v_payload->>'report_date')::date, coalesce((v_payload->>'total')::numeric, 0),
          v_payload->>'notes', 'submitted',
          (v_payload->>'client_time')::timestamptz, v_now, v_now
        ) on conflict (id) do update set
          notes = excluded.notes,
          updated_at = v_now;

        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 3. SALES ITEMS
      elsif v_tbl = 'sales_items' then
        insert into sales_items(
          id, report_id, product_id, qty, unit_price, updated_at
        ) values (
          v_id, (v_payload->>'report_id')::uuid, (v_payload->>'product_id')::uuid,
          (v_payload->>'qty')::int, (v_payload->>'unit_price')::numeric, v_now
        ) on conflict (id) do update set
          qty = excluded.qty,
          unit_price = excluded.unit_price,
          updated_at = v_now;

        -- Recompute parent report total
        select coalesce(sum(qty * unit_price), 0) into v_calc_total from sales_items
        where report_id = (v_payload->>'report_id')::uuid;

        update sales_reports set total = v_calc_total, updated_at = v_now
        where id = (v_payload->>'report_id')::uuid;

        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 4. REPORT PHOTOS
      elsif v_tbl = 'report_photos' then
        insert into report_photos(id, report_id, url, caption, updated_at)
        values (v_id, (v_payload->>'report_id')::uuid, v_payload->>'url', v_payload->>'caption', v_now)
        on conflict (id) do nothing;
        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 5. ADVANCES (سلفة)
      elsif v_tbl = 'advances' then
        -- Check salary structure limit (max 50% basic)
        select basic into v_basic from salary_structures where promoter_id = v_promoter_id;
        if v_basic is null or v_basic <= 0 then
          v_basic := 2000; -- default fallback
        end if;

        if (v_payload->>'amount')::numeric > (0.5 * v_basic) then
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'OVER_LIMIT');
          continue;
        end if;

        -- Check monthly count limit (max 2)
        select count(*) into v_adv_month_count from advances
        where promoter_id = v_promoter_id
          and date_trunc('month', received_at) = date_trunc('month', v_now)
          and status not in ('rejected', 'cancelled');

        if v_adv_month_count >= 2 then
          v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'MONTH_LIMIT');
          continue;
        end if;

        insert into advances(
          id, promoter_id, amount, reason, status, client_time, received_at, updated_at
        ) values (
          v_id, v_promoter_id, (v_payload->>'amount')::numeric,
          v_payload->>'reason', 'pending',
          (v_payload->>'client_time')::timestamptz, v_now, v_now
        ) on conflict (id) do nothing;

        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 6. PRODUCT REQUESTS (Normal | Formal Order)
      elsif v_tbl = 'product_requests' then
        -- If formal_order, require po_number and contacts
        if (v_payload->>'type') = 'formal_order' then
          if (v_payload->>'po_number') is null or (v_payload->>'contact_name') is null or (v_payload->>'contact_phone') is null then
            v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'FORMAL_INCOMPLETE');
            continue;
          end if;

          insert into product_requests(
            id, promoter_id, supermarket_id, type, priority, status, needed_by, notes,
            po_number, contact_name, contact_phone, client_time, received_at, updated_at
          ) values (
            v_id, v_promoter_id, (v_payload->>'supermarket_id')::uuid,
            'formal_order', 'high', 'new', (v_payload->>'needed_by')::date,
            v_payload->>'notes', v_payload->>'po_number', v_payload->>'contact_name',
            v_payload->>'contact_phone', (v_payload->>'client_time')::timestamptz, v_now, v_now
          ) on conflict (id) do nothing;

          -- Notify warehouse and supervisor
          insert into notifications(user_id, title, body, ref)
          select p.id, 'طلب رسمي عاجل من سوبرماركت', 'تم تسجيل طلب رسمي عاجل برقم أمر الشراء: ' || coalesce(v_payload->>'po_number', ''), v_id::text
          from profiles p where p.role in ('warehouse', 'supervisor', 'admin');

        else
          insert into product_requests(
            id, promoter_id, supermarket_id, type, priority, status, needed_by, notes,
            client_time, received_at, updated_at
          ) values (
            v_id, v_promoter_id, (v_payload->>'supermarket_id')::uuid,
            'normal', 'normal', 'new', (v_payload->>'needed_by')::date,
            v_payload->>'notes', (v_payload->>'client_time')::timestamptz, v_now, v_now
          ) on conflict (id) do nothing;
        end if;

        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 7. REQUEST ITEMS
      elsif v_tbl = 'request_items' then
        insert into request_items(id, request_id, product_id, qty, updated_at)
        values (v_id, (v_payload->>'request_id')::uuid, (v_payload->>'product_id')::uuid, (v_payload->>'qty')::int, v_now)
        on conflict (id) do nothing;
        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      -- 8. REQUEST ATTACHMENTS
      elsif v_tbl = 'request_attachments' then
        insert into request_attachments(id, request_id, url, kind, updated_at)
        values (v_id, (v_payload->>'request_id')::uuid, v_payload->>'url', v_payload->>'kind', v_now)
        on conflict (id) do nothing;
        v_res := v_res || jsonb_build_object('id', v_id, 'ok', true);

      else
        v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', 'UNKNOWN_TABLE');
      end if;

    exception when others then
      v_res := v_res || jsonb_build_object('id', v_id, 'ok', false, 'error', SQLERRM);
    end;
  end loop;

  return v_res;
end $$;
