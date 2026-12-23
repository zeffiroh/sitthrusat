-- Privacy, cancellation and booking-payment and together-test access fixes (2026-12-22). Safe to run more than once.
-- Already included in db/schema.sql; run this file once in the Neon SQL editor.

-- Students read only their OWN answers, scores and bookings. Class rows go through class_list().
CREATE OR REPLACE FUNCTION can_read(t text, d jsonb) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN t IN ('availability','lectures','notes','cohort_quizzes') THEN true
    WHEN auth.user_id() IS NULL THEN false
    WHEN is_tutor() THEN true
    WHEN t IN ('cohort_results','together_sessions','together_answers','whiteboards','duels') THEN true
    WHEN t IN ('responses','progress_snapshots','bookings','attendance','grades','scholarships','support_messages','wallet_requests')
      THEN d->>'student_code' = my_code()
    ELSE false END $$;

CREATE OR REPLACE FUNCTION can_write(t text, d jsonb) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN auth.user_id() IS NULL THEN false
    WHEN is_tutor() THEN true
    WHEN t IN ('cohort_results','together_answers','responses','progress_snapshots','bookings')
      THEN d->>'student_code' = my_code()
    -- refund requests are created only by cancel_spot(), for what was really paid
    WHEN t = 'wallet_requests' THEN d->>'student_code' = my_code() AND d->>'type' IN ('scholarship','recharge_request') AND d->>'status' = 'pending'
    WHEN t = 'support_messages' THEN d->>'student_code' = my_code() AND d->>'sender' = 'student'
    WHEN t = 'duels' THEN true
    ELSE false END $$;

CREATE OR REPLACE FUNCTION create_profile(p_name text, p_email text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_code text; v_name text := left(trim(translate(coalesce(p_name, ''), '<>', '')), 100);
BEGIN
  IF auth.user_id() IS NULL THEN RAISE EXCEPTION 'sign in required'; END IF;
  SELECT code INTO v_code FROM profiles WHERE user_id = auth.user_id();
  IF v_code IS NOT NULL THEN RETURN v_code; END IF;
  v_code := 'STS' || upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6));
  IF v_name = '' OR v_name LIKE '%@%' THEN v_name := 'Student ' || right(v_code, 3); END IF;
  INSERT INTO profiles(user_id, code, name, email) VALUES (auth.user_id(), v_code, v_name, lower(left(p_email, 200)));
  RETURN v_code;
END $$;

-- Leaderboard / roster: names + codes only. A name that is really an email address is masked.
CREATE OR REPLACE FUNCTION directory() RETURNS TABLE(code text, name text, enrolled_since date)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT p.code, CASE WHEN p.name LIKE '%@%' OR trim(p.name) = '' THEN 'Student ' || right(p.code, 3) ELSE translate(p.name, '<>', '') END, p.created_at::date
   FROM profiles p WHERE p.role = 'student' AND auth.user_id() IS NOT NULL $$;

-- Classes as a student may see them: Meet link, recording and notes only when enrolled, never the
-- other students' codes (just how many there are) or payments (just their own, as paid_amount).
CREATE OR REPLACE FUNCTION class_list() RETURNS SETOF jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT (CASE WHEN x.mine THEN r.data ELSE r.data || '{"meet_link":"","recording_yt_id":"","notes":""}'::jsonb END)
         - 'tutor_email' - 'paid'
         || jsonb_build_object('student_codes', CASE WHEN x.mine THEN x.me ELSE '' END, 'enrolled_count', x.n::text,
                               'paid_amount', CASE WHEN x.mine THEN coalesce(r.data->'paid'->>x.me, '0') ELSE '0' END)
  FROM records r
  CROSS JOIN LATERAL (SELECT my_code() AS me, count(*) AS n, coalesce(bool_or(trim(c) = my_code()), false) AS mine
                      FROM unnest(string_to_array(coalesce(r.data->>'student_codes', ''), ',')) c WHERE trim(c) <> '') x
  WHERE r.tbl = 'classes' AND auth.user_id() IS NOT NULL
  ORDER BY r.seq $$;

-- Does the caller hold a together-test seat that is "on" now? From 15 minutes before the class until
-- 24 hours after it starts, and for 24 hours after any live session run for that class (tests can run
-- off schedule). Follows the class row, so rescheduling moves it and cancelling ends it.
CREATE OR REPLACE FUNCTION together_seat() RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE me text;
BEGIN
  SELECT code INTO me FROM profiles WHERE user_id = auth.user_id();
  IF me IS NULL THEN RETURN false; END IF;
  RETURN EXISTS (
    SELECT 1 FROM records c
    WHERE c.tbl = 'classes' AND c.data->>'type' = 'together' AND coalesce(c.data->>'status', '') <> 'cancelled'
      AND me = ANY (string_to_array(replace(coalesce(c.data->>'student_codes', ''), ' ', ''), ','))
      AND (CASE WHEN (c.data->>'date') ~ '^\d{4}-\d{2}-\d{2}$' AND (c.data->>'start_time') ~ '^\d{1,2}:\d{2}$'
                THEN now() - (((c.data->>'date') || ' ' || (c.data->>'start_time'))::timestamp AT TIME ZONE 'Asia/Kolkata')
                     BETWEEN interval '-15 minutes' AND interval '24 hours'
                ELSE false END
           OR EXISTS (SELECT 1 FROM records s WHERE s.tbl = 'together_sessions' AND s.data->>'class_id' = c.id
                      AND s.updated_at > now() - interval '24 hours')));
END $$;

CREATE OR REPLACE FUNCTION has_access(p_item text) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT EXISTS (SELECT 1 FROM catalog c WHERE c.id = p_item AND ((c.price = 0 AND coalesce(c.parent,'') = '') OR is_tutor()
        OR EXISTS (SELECT 1 FROM entitlements e WHERE e.user_id = auth.user_id() AND (e.expires_at IS NULL OR e.expires_at > now())
          AND e.item_id = ANY (string_to_array(c.id || ',' || coalesce(c.parent, ''), ',')))
        OR CASE WHEN 'together' = ANY (string_to_array(c.id || ',' || coalesce(c.parent, ''), ',')) THEN together_seat() ELSE false END))  $$;

-- Tutor confirms a request: charge the wallet, give the seat and close the request, all or nothing.
-- The price comes from the class (join) or the catalog (new session), never from the student's request.
-- A class row's "paid" map {student code: amount} records who paid what; refunds read only that.
CREATE OR REPLACE FUNCTION confirm_booking(p_booking text, p_class jsonb DEFAULT NULL, p_slot text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE b jsonb; cl jsonb; codes text[]; cid text; stu text; uid text; price numeric := 0; bal numeric;
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  SELECT data INTO b FROM records WHERE tbl = 'bookings' AND id = p_booking FOR UPDATE;
  IF b IS NULL OR b->>'status' IS DISTINCT FROM 'pending' THEN RAISE EXCEPTION 'this request was already handled'; END IF;
  stu := b->>'student_code';
  SELECT user_id INTO uid FROM profiles WHERE code = stu;
  IF uid IS NULL THEN RAISE EXCEPTION 'no such student'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(uid));

  IF b->>'kind' = 'join' THEN
    cid := b->>'class_id';
    SELECT data INTO cl FROM records WHERE tbl = 'classes' AND id = cid FOR UPDATE;
    IF cl IS NULL OR coalesce(cl->>'status', '') IN ('done', 'cancelled') THEN RAISE EXCEPTION 'that class is no longer open'; END IF;
    SELECT coalesce(array_agg(trim(c)), '{}') INTO codes FROM unnest(string_to_array(coalesce(cl->>'student_codes', ''), ',')) c WHERE trim(c) <> '';
    IF NOT stu = ANY (codes) THEN                       -- already in the class: nothing to charge
      IF cardinality(codes) >= (SELECT c.capacity FROM catalog c WHERE c.id = cl->>'type') THEN RAISE EXCEPTION 'that class is full'; END IF;
      price := coalesce(nullif(cl->>'cost', '')::numeric, 0);
      codes := codes || stu;
    END IF;
  ELSE
    cid := p_class->>'id';
    IF coalesce(cid, '') = '' OR p_class->>'type' IS DISTINCT FROM b->>'class_type' THEN RAISE EXCEPTION 'class details do not match the request'; END IF;
    SELECT c.price INTO price FROM catalog c WHERE c.id = b->>'class_type' AND c.kind = 'class' AND c.active;
    IF NOT FOUND THEN RAISE EXCEPTION 'that session type is not for sale'; END IF;
    IF EXISTS (SELECT 1 FROM records r WHERE r.tbl = 'classes' AND r.data->>'status' = 'scheduled'
               AND r.data->>'date' = p_class->>'date' AND r.data->>'start_time' = p_class->>'start_time')
      THEN RAISE EXCEPTION 'you already have a class at that time'; END IF;
    codes := ARRAY[stu];
    cl := p_class || jsonb_build_object('cost', price::text, 'status', 'scheduled');
    INSERT INTO records(tbl, id, data) VALUES ('classes', cid, cl);
    IF p_slot IS NOT NULL THEN
      UPDATE records SET data = data || jsonb_build_object('status', 'booked', 'class_id', cid), updated_at = now()
        WHERE tbl = 'availability' AND id = p_slot AND data->>'status' = 'open';
      IF NOT FOUND THEN RAISE EXCEPTION 'that slot is no longer open'; END IF;
    END IF;
  END IF;

  SELECT coalesce(sum(CASE WHEN kind = 'debit' THEN -amount ELSE amount END), 0) INTO bal FROM wallet_ledger WHERE user_id = uid;
  IF price > 0 THEN
    IF bal < price THEN RAISE EXCEPTION 'their balance is ₹% and this costs ₹%', trim_scale(bal), trim_scale(price); END IF;
    INSERT INTO wallet_ledger(user_id, kind, amount, reason, payment_ref)
      VALUES (uid, 'debit', price, left(coalesce(nullif(cl->>'title', ''), 'Class') || ' — ' || coalesce(cl->>'date', ''), 200), 'booking:' || p_booking);
    cl := cl || jsonb_build_object('paid', coalesce(cl->'paid', '{}'::jsonb) || jsonb_build_object(stu, price));
  END IF;
  UPDATE records SET data = cl || jsonb_build_object('student_codes', array_to_string(codes, ',')), updated_at = now() WHERE tbl = 'classes' AND id = cid;
  UPDATE records SET data = data || jsonb_build_object('status', 'confirmed', 'class_id', cid), updated_at = now() WHERE tbl = 'bookings' AND id = p_booking;
  RETURN jsonb_build_object('class_id', cid, 'charged', price, 'balance', bal - price);
END $$;

-- Tutor creates a class and enrols students, all or nothing. With p_charge, each student pays the catalog
-- price; anyone short of it is left out and returned in "skipped". Without it they are added free.
-- The class keeps its price either way, so later join requests are charged.
CREATE OR REPLACE FUNCTION create_class(p_class jsonb, p_codes text, p_charge boolean) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE cid text := p_class->>'id'; price numeric; cap int; s record; bal numeric; paid jsonb := '{}'; enrolled text[] := '{}'; skipped text[] := '{}';
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  IF coalesce(cid, '') = '' OR coalesce(p_class->>'date', '') = '' OR coalesce(p_class->>'start_time', '') = '' THEN RAISE EXCEPTION 'class details are missing'; END IF;
  SELECT c.price, c.capacity INTO price, cap FROM catalog c WHERE c.id = p_class->>'type' AND c.kind = 'class' AND c.active;
  IF NOT FOUND THEN RAISE EXCEPTION 'that session type is not for sale'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext('create_class'));   -- a double click can't create or charge twice
  IF EXISTS (SELECT 1 FROM records r WHERE r.tbl = 'classes' AND r.data->>'status' = 'scheduled'
             AND r.data->>'date' = p_class->>'date' AND r.data->>'start_time' = p_class->>'start_time')
    THEN RAISE EXCEPTION 'you already have a class at that time'; END IF;

  FOR s IN SELECT p.user_id, p.code FROM profiles p WHERE p.role = 'student'
           AND p.code IN (SELECT trim(c) FROM unnest(string_to_array(coalesce(p_codes, ''), ',')) c) ORDER BY p.user_id LOOP
    IF p_charge AND price > 0 THEN
      PERFORM pg_advisory_xact_lock(hashtext(s.user_id));
      SELECT coalesce(sum(CASE WHEN kind = 'debit' THEN -amount ELSE amount END), 0) INTO bal FROM wallet_ledger WHERE user_id = s.user_id;
      IF bal < price THEN skipped := skipped || s.code; CONTINUE; END IF;
      INSERT INTO wallet_ledger(user_id, kind, amount, reason, payment_ref)
        VALUES (s.user_id, 'debit', price, left(coalesce(nullif(p_class->>'title', ''), 'Class') || ' — ' || (p_class->>'date'), 200), 'class:' || cid || ':' || s.code);
      paid := paid || jsonb_build_object(s.code, price);
    END IF;
    enrolled := enrolled || s.code;
  END LOOP;
  IF cardinality(enrolled) > cap THEN RAISE EXCEPTION 'this class type fits % students and you picked %; nobody was charged', cap, cardinality(enrolled) + cardinality(skipped); END IF;

  INSERT INTO records(tbl, id, data) VALUES ('classes', cid, p_class || jsonb_build_object(
    'cost', price::text, 'status', 'scheduled', 'student_codes', array_to_string(enrolled, ','), 'paid', paid));
  RETURN jsonb_build_object('class_id', cid, 'price', price, 'enrolled', to_jsonb(enrolled), 'skipped', to_jsonb(skipped),
                            'charged', (SELECT count(*) FROM jsonb_object_keys(paid)));
END $$;

-- Tutor approves or declines a wallet request. Pays at most once, however often it is clicked.
CREATE OR REPLACE FUNCTION settle_request(p_id text, p_status text, p_amount numeric DEFAULT NULL) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE d jsonb; amt numeric;
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  IF p_status NOT IN ('confirmed', 'declined') THEN RAISE EXCEPTION 'bad status'; END IF;
  SELECT data INTO d FROM records WHERE tbl = 'wallet_requests' AND id = p_id FOR UPDATE;
  IF d IS NULL OR d->>'status' IS DISTINCT FROM 'pending' THEN RAISE EXCEPTION 'this request was already handled'; END IF;
  amt := coalesce(p_amount, nullif(d->>'amount', '')::numeric);
  IF p_status = 'confirmed' THEN
    PERFORM tutor_credit(d->>'student_code', amt, replace(d->>'type', '_request', ''), d->>'reason');
  END IF;
  UPDATE records SET data = data || jsonb_build_object('status', p_status, 'amount', coalesce(amt::text, '')), updated_at = now()
    WHERE tbl = 'wallet_requests' AND id = p_id;
END $$;

-- A student leaves a class that hasn't started. If they paid, the same transaction files a refund
-- request for exactly that amount, pending until the tutor approves it. Returns the amount.
-- Class times are Indian time.
DROP FUNCTION IF EXISTS cancel_spot(text);
CREATE FUNCTION cancel_spot(p_class text) RETURNS numeric LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE me text := my_code(); d jsonb; codes text[]; owed numeric; rid text;
BEGIN
  IF me IS NULL THEN RAISE EXCEPTION 'sign in required'; END IF;
  SELECT data INTO d FROM records WHERE tbl = 'classes' AND id = p_class FOR UPDATE;
  SELECT array_agg(trim(c)) INTO codes FROM unnest(string_to_array(coalesce(d->>'student_codes', ''), ',')) c WHERE trim(c) <> '';
  IF d IS NULL OR NOT coalesce(me = ANY (codes), false) THEN RAISE EXCEPTION 'you are not enrolled in this class'; END IF;
  IF coalesce(d->>'status', '') IN ('done', 'cancelled')
     OR ((d->>'date') || ' ' || (d->>'start_time'))::timestamp AT TIME ZONE 'Asia/Kolkata' <= now()
    THEN RAISE EXCEPTION 'this class can no longer be cancelled'; END IF;
  owed := coalesce((d->'paid'->>me)::numeric, 0);
  UPDATE records SET data = data || jsonb_build_object('student_codes', array_to_string(array_remove(codes, me), ','),
                                                       'paid', coalesce(d->'paid', '{}'::jsonb) - me), updated_at = now()
    WHERE tbl = 'classes' AND id = p_class;
  IF owed > 0 THEN
    rid := 'WL' || replace(gen_random_uuid()::text, '-', '');
    INSERT INTO records(tbl, id, data) VALUES ('wallet_requests', rid, jsonb_build_object(
      'id', rid, 'student_code', me, 'type', 'refund', 'amount', owed::text, 'status', 'pending',
      'reason', 'Refund — cancelled spot in ' || coalesce(d->>'title', 'class'),
      'timestamp', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')));
  END IF;
  RETURN owed;
END $$;

-- Tutor cancels a class: everyone who paid gets exactly that back, once. Returns {refunded, total}.
CREATE OR REPLACE FUNCTION cancel_class(p_class text) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE d jsonb; n int; total numeric;
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  SELECT data INTO d FROM records WHERE tbl = 'classes' AND id = p_class FOR UPDATE;
  IF d IS NULL OR coalesce(d->>'status', '') IN ('done', 'cancelled') THEN RAISE EXCEPTION 'this class can no longer be cancelled'; END IF;
  WITH r AS (
    INSERT INTO wallet_ledger(user_id, kind, amount, reason, payment_ref)
    SELECT p.user_id, 'refund', x.value::numeric, left('Refund — ' || coalesce(d->>'title', 'class') || ' cancelled', 200), 'cancel:' || p_class || ':' || p.code
    FROM jsonb_each_text(coalesce(d->'paid', '{}'::jsonb)) x JOIN profiles p ON p.code = x.key WHERE x.value::numeric > 0
    RETURNING amount)
  SELECT count(*), coalesce(sum(amount), 0) INTO n, total FROM r;
  UPDATE records SET data = (data - 'paid') || '{"status":"cancelled"}'::jsonb, updated_at = now() WHERE tbl = 'classes' AND id = p_class;
  RETURN jsonb_build_object('refunded', n, 'total', total);
END $$;

-- A student changes their own display name.
CREATE OR REPLACE FUNCTION set_my_name(p_name text) RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v text := left(trim(translate(coalesce(p_name, ''), '<>', '')), 100);
BEGIN
  IF auth.user_id() IS NULL THEN RAISE EXCEPTION 'sign in required'; END IF;
  IF v = '' OR v LIKE '%@%' THEN RAISE EXCEPTION 'enter a name'; END IF;
  UPDATE profiles SET name = v WHERE user_id = auth.user_id();
  RETURN v;
END $$;

REVOKE ALL ON FUNCTION together_seat() FROM PUBLIC;
REVOKE ALL ON FUNCTION class_list(), cancel_spot(text), set_my_name(text), confirm_booking(text,jsonb,text), cancel_class(text), create_class(jsonb,text,boolean), settle_request(text,text,numeric) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION class_list(), cancel_spot(text), set_my_name(text), confirm_booking(text,jsonb,text), cancel_class(text), create_class(jsonb,text,boolean), settle_request(text,text,numeric) TO authenticated;
-- Group classes hold 8 students, and lecture access is off sale until there are lectures (as in data/catalog.tsv).
UPDATE catalog SET capacity = 8 WHERE id = 'group';
UPDATE catalog SET active = false WHERE id = 'member_lectures';
NOTIFY pgrst, 'reload schema';
