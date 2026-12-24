-- SitThruSAT on Neon. Apply once (and again after edits; it is idempotent):
--   psql "$DATABASE_URL" -f db/schema.sql
-- The browser talks to Neon's Data API as role `authenticated`/`anonymous`.
-- Only the rules below stand between a student and the data, so every table
-- has RLS and writes happen only through the SECURITY DEFINER functions.
-- Credits are added ONLY by GitHub Actions (owner connection), never the browser.

CREATE TABLE IF NOT EXISTS profiles (
  user_id    TEXT PRIMARY KEY,                     -- auth.user_id() from the JWT
  code       TEXT UNIQUE NOT NULL,                 -- shown to the tutor / typed on the Razorpay page
  name       TEXT NOT NULL,
  email      TEXT NOT NULL,
  role       TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student','tutor')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Exactly one tutor. Promote yourself by hand in the Neon SQL editor:
--   UPDATE profiles SET role='tutor' WHERE email='you@example.com';
CREATE UNIQUE INDEX IF NOT EXISTS one_tutor_only ON profiles ((role)) WHERE role = 'tutor';

-- Everything for sale: content packs, courses, classes. Source of truth is
-- data/catalog.tsv in git; the deploy workflow upserts it here.
CREATE TABLE IF NOT EXISTS catalog (
  id        TEXT PRIMARY KEY,
  kind      TEXT NOT NULL CHECK (kind IN ('content','course','class')),
  title     TEXT NOT NULL,
  price     INT  NOT NULL DEFAULT 0 CHECK (price >= 0),   -- in credits (1 credit = Rs 1)
  parent    TEXT,                                         -- comma-separated item ids; owning ANY of them unlocks this item
  starts_at TIMESTAMPTZ,                                  -- classes
  capacity  INT,                                          -- classes; NULL = unlimited
  active    BOOLEAN NOT NULL DEFAULT true,
  repeatable BOOLEAN NOT NULL DEFAULT false,              -- can be bought again (e.g. a class seat)
  access_hours INT                                        -- NULL = permanent; else a rental that expires
);

-- Per-item decryption keys for vault/<id>.enc. Never directly readable: see get_key().
CREATE TABLE IF NOT EXISTS content_keys (item_id TEXT PRIMARY KEY REFERENCES catalog(id) ON DELETE CASCADE, key_b64 TEXT NOT NULL);

CREATE TABLE IF NOT EXISTS wallet_ledger (
  id          BIGSERIAL PRIMARY KEY,
  user_id     TEXT NOT NULL REFERENCES profiles(user_id),
  kind        TEXT NOT NULL CHECK (kind IN ('recharge','debit','scholarship','refund')),
  amount      NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  reason      TEXT,
  payment_ref TEXT UNIQUE,                             -- razorpay payment id => idempotent credit
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ledger_user ON wallet_ledger(user_id, id DESC);

CREATE TABLE IF NOT EXISTS entitlements (
  user_id    TEXT NOT NULL REFERENCES profiles(user_id),
  item_id    TEXT NOT NULL REFERENCES catalog(id),
  granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ,                              -- NULL = permanent
  PRIMARY KEY (user_id, item_id)
);

-- Razorpay payments that named no valid student code; the tutor resolves by hand.
CREATE TABLE IF NOT EXISTS unmatched_payments (payment_id TEXT PRIMARY KEY, rupees NUMERIC(12,2), notes JSONB, seen_at TIMESTAMPTZ DEFAULT now());

CREATE TABLE IF NOT EXISTS attempts (
  id BIGSERIAL PRIMARY KEY, user_id TEXT NOT NULL REFERENCES profiles(user_id) DEFAULT auth.user_id(),
  question_id TEXT NOT NULL, correct BOOLEAN NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS attempts_user ON attempts(user_id, created_at DESC);

-- ── helpers ──────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION is_tutor() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT EXISTS (SELECT 1 FROM profiles WHERE user_id = auth.user_id() AND role = 'tutor') $$;

CREATE OR REPLACE FUNCTION balance() RETURNS numeric LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT COALESCE(SUM(CASE WHEN kind = 'debit' THEN -amount ELSE amount END), 0)
   FROM wallet_ledger WHERE user_id = auth.user_id() $$;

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

-- ── the only write paths for the browser ────────────────────────────────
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

-- Atomic: price from the catalog, balance checked under a per-user lock, ledger + entitlement together.
CREATE OR REPLACE FUNCTION purchase(p_item text) RETURNS numeric
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE uid text := auth.user_id(); it catalog%ROWTYPE; bal numeric;
BEGIN
  IF uid IS NULL OR NOT EXISTS (SELECT 1 FROM profiles WHERE user_id = uid) THEN RAISE EXCEPTION 'sign in required'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(uid));
  SELECT * INTO it FROM catalog WHERE id = p_item AND active;
  IF NOT FOUND THEN RAISE EXCEPTION 'item not available'; END IF;
  IF it.price = 0 AND coalesce(it.parent,'') <> '' THEN RAISE EXCEPTION 'not sold separately'; END IF;
  IF it.kind = 'class' AND it.starts_at IS NOT NULL AND it.starts_at <= now() THEN RAISE EXCEPTION 'class already started'; END IF;
  IF it.access_hours IS NULL AND NOT it.repeatable AND EXISTS (SELECT 1 FROM entitlements WHERE user_id = uid AND item_id = it.id) THEN RAISE EXCEPTION 'already owned'; END IF;
  IF it.capacity IS NOT NULL AND (SELECT count(*) FROM entitlements WHERE item_id = it.id) >= it.capacity THEN RAISE EXCEPTION 'class is full'; END IF;
  SELECT balance() INTO bal;
  IF bal < it.price THEN RAISE EXCEPTION 'insufficient credits'; END IF;
  IF it.price > 0 THEN INSERT INTO wallet_ledger(user_id, kind, amount, reason) VALUES (uid, 'debit', it.price, 'Bought ' || it.id); END IF;
  IF it.access_hours IS NOT NULL THEN
    INSERT INTO entitlements(user_id, item_id, expires_at) VALUES (uid, it.id, now() + make_interval(hours => it.access_hours))
    ON CONFLICT (user_id, item_id) DO UPDATE SET expires_at = greatest(entitlements.expires_at, now()) + make_interval(hours => it.access_hours);
  ELSIF NOT it.repeatable THEN INSERT INTO entitlements(user_id, item_id) VALUES (uid, it.id); END IF;
  RETURN bal - it.price;
END $$;

-- Decryption key, released only to someone who owns the item (or its course).
CREATE OR REPLACE FUNCTION get_key(p_item text) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT key_b64 FROM content_keys WHERE item_id = p_item AND has_access(p_item) $$;

-- ── operational rows: classes, bookings, together-tests, duels, grades, ... ──
-- One generic table, like the old Sheets tabs; RLS below replaces the old POLICY map.
CREATE TABLE IF NOT EXISTS records (
  seq BIGSERIAL, tbl TEXT NOT NULL, id TEXT NOT NULL, data JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), PRIMARY KEY (tbl, id)
);
CREATE INDEX IF NOT EXISTS records_student ON records (tbl, (data->>'student_code'));

CREATE OR REPLACE FUNCTION my_code() RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT code FROM profiles WHERE user_id = auth.user_id() $$;

-- read: public = anyone, auth = signed in, scoped = own rows (or tutor). Classes: class_list().
CREATE OR REPLACE FUNCTION can_read(t text, d jsonb) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN t IN ('availability','lectures','notes','cohort_quizzes') THEN true
    WHEN auth.user_id() IS NULL THEN false
    WHEN is_tutor() THEN true
    WHEN t IN ('cohort_results','together_sessions','together_answers','whiteboards','duels') THEN true
    WHEN t IN ('responses','progress_snapshots','bookings','attendance','grades','scholarships','support_messages','wallet_requests')
      THEN d->>'student_code' = my_code()
    ELSE false END $$;
-- write: tutor = tutor only, self = own student_code, auth = any signed-in user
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

ALTER TABLE records ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rec_read ON records;   CREATE POLICY rec_read ON records FOR SELECT TO anonymous, authenticated USING (can_read(tbl, data));
DROP POLICY IF EXISTS rec_ins ON records;    CREATE POLICY rec_ins ON records FOR INSERT TO authenticated WITH CHECK (can_write(tbl, data));
DROP POLICY IF EXISTS rec_upd ON records;    CREATE POLICY rec_upd ON records FOR UPDATE TO authenticated USING (can_write(tbl, data)) WITH CHECK (can_write(tbl, data));
DROP POLICY IF EXISTS rec_del ON records;    CREATE POLICY rec_del ON records FOR DELETE TO authenticated USING (is_tutor());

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

-- Does an active scholarship cover this session type for this student? Used wherever a class is charged.
CREATE OR REPLACE FUNCTION scholarship_covers(p_code text, p_type text) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM records r WHERE r.tbl = 'scholarships' AND r.data->>'student_code' = p_code AND r.data->>'active' = '1'
    AND p_type = ANY (string_to_array(replace(coalesce(r.data->>'session_types', ''), ' ', ''), ','))
    AND (coalesce(r.data->>'expires', '') = '' OR r.data->>'expires' >= to_char(now() AT TIME ZONE 'Asia/Kolkata', 'YYYY-MM-DD'))) $$;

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
  IF scholarship_covers(stu, cl->>'type') THEN price := 0; END IF;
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

-- A student books a seat in a scheduled group, together or trial class: balance check, charge and seat
-- happen together or not at all. The price comes from the class row. One free trial per student.
CREATE OR REPLACE FUNCTION book_class(p_class text) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE uid text := auth.user_id(); me text := my_code(); cl jsonb; codes text[]; price numeric; bal numeric;
BEGIN
  IF me IS NULL OR is_tutor() THEN RAISE EXCEPTION 'sign in as a student to book'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(uid));
  SELECT data INTO cl FROM records WHERE tbl = 'classes' AND id = p_class FOR UPDATE;
  IF cl IS NULL OR cl->>'status' IS DISTINCT FROM 'scheduled' OR coalesce(cl->>'type', '') NOT IN ('group', 'together', 'trial')
    THEN RAISE EXCEPTION 'that class is not open for booking'; END IF;
  IF ((cl->>'date') || ' ' || (cl->>'start_time'))::timestamp AT TIME ZONE 'Asia/Kolkata' <= now() THEN RAISE EXCEPTION 'that class has already started'; END IF;
  SELECT coalesce(array_agg(trim(c)), '{}') INTO codes FROM unnest(string_to_array(coalesce(cl->>'student_codes', ''), ',')) c WHERE trim(c) <> '';
  IF me = ANY (codes) THEN RAISE EXCEPTION 'you already have a seat in this class'; END IF;
  IF cardinality(codes) >= (SELECT c.capacity FROM catalog c WHERE c.id = cl->>'type') THEN RAISE EXCEPTION 'that class is full'; END IF;
  IF cl->>'type' = 'trial' AND EXISTS (SELECT 1 FROM records r WHERE r.tbl = 'classes' AND r.data->>'type' = 'trial'
       AND coalesce(r.data->>'status', '') <> 'cancelled' AND me = ANY (string_to_array(replace(coalesce(r.data->>'student_codes', ''), ' ', ''), ',')))
    THEN RAISE EXCEPTION 'you have already had your free trial class'; END IF;

  -- a class with no price saved is refused, never given away
  price := nullif(cl->>'cost', '')::numeric;
  IF price IS NULL THEN RAISE EXCEPTION 'this class has no price yet; message your tutor'; END IF;
  IF scholarship_covers(me, cl->>'type') THEN price := 0; END IF;
  bal := balance();
  IF price > 0 THEN
    IF bal < price THEN RAISE EXCEPTION 'insufficient credits'; END IF;
    INSERT INTO wallet_ledger(user_id, kind, amount, reason) VALUES (uid, 'debit', price,
      left(coalesce(nullif(cl->>'title', ''), 'Class') || ' — ' || coalesce(cl->>'date', ''), 200));
    cl := cl || jsonb_build_object('paid', coalesce(cl->'paid', '{}'::jsonb) || jsonb_build_object(me, price));
  END IF;
  UPDATE records SET data = cl || jsonb_build_object('student_codes', array_to_string(codes || me, ',')), updated_at = now() WHERE tbl = 'classes' AND id = p_class;
  -- an older request for the same class is now settled
  UPDATE records SET data = data || '{"status":"confirmed"}'::jsonb, updated_at = now()
    WHERE tbl = 'bookings' AND data->>'student_code' = me AND data->>'class_id' = p_class AND data->>'status' = 'pending';
  RETURN jsonb_build_object('class_id', p_class, 'charged', price, 'balance', bal - price);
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
    IF p_charge AND price > 0 AND NOT scholarship_covers(s.code, p_class->>'type') THEN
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

-- Tutor-only money/access actions (replace /admin/credit): is_tutor() is checked inside.
CREATE OR REPLACE FUNCTION tutor_credit(p_code text, p_amount numeric, p_kind text, p_reason text) RETURNS numeric
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE u text;
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  IF p_kind NOT IN ('scholarship','refund','recharge') OR p_amount <= 0 OR p_amount > 100000 THEN RAISE EXCEPTION 'bad credit'; END IF;
  SELECT user_id INTO u FROM profiles WHERE code = upper(trim(p_code));
  IF u IS NULL THEN RAISE EXCEPTION 'no such student'; END IF;
  INSERT INTO wallet_ledger(user_id, kind, amount, reason) VALUES (u, p_kind, p_amount, left(coalesce(p_reason,'Tutor credit'), 200));
  RETURN (SELECT COALESCE(SUM(CASE WHEN kind='debit' THEN -amount ELSE amount END),0) FROM wallet_ledger WHERE user_id = u);
END $$;
CREATE OR REPLACE FUNCTION tutor_grant(p_code text, p_item text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT is_tutor() THEN RAISE EXCEPTION 'tutor only'; END IF;
  INSERT INTO entitlements(user_id, item_id) SELECT user_id, p_item FROM profiles WHERE code = upper(trim(p_code)) ON CONFLICT DO NOTHING;
END $$;

-- Merge-update rows (RLS applies: SECURITY INVOKER). p_match is a JSON object of exact string matches.
CREATE OR REPLACE FUNCTION rec_merge(p_tbl text, p_match jsonb, p_patch jsonb) RETURNS int
LANGUAGE plpgsql SECURITY INVOKER SET search_path = public AS $$
DECLARE n int;
BEGIN
  UPDATE records SET data = data || p_patch, updated_at = now() WHERE tbl = p_tbl AND data @> p_match;
  GET DIAGNOSTICS n = ROW_COUNT; RETURN n;
END $$;

-- The caller's own profile + whether they own anything paid (drives the legacy "tier").
CREATE OR REPLACE FUNCTION me() RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object('code', p.code, 'name', p.name, 'email', p.email, 'role', p.role,
    'tier', CASE WHEN p.role = 'tutor' OR EXISTS (SELECT 1 FROM entitlements e WHERE e.user_id = p.user_id AND e.expires_at IS NULL) THEN 'paid' ELSE 'student' END)
  FROM profiles p WHERE p.user_id = auth.user_id() $$;

-- Every key the caller may use, in one round trip (rentals expire inside has_access).
CREATE OR REPLACE FUNCTION my_keys() RETURNS TABLE(item_id text, key_b64 text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT k.item_id, k.key_b64 FROM content_keys k WHERE has_access(k.item_id) $$;

-- ── RLS + grants ─────────────────────────────────────────────────────────
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;      ALTER TABLE catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE content_keys ENABLE ROW LEVEL SECURITY;  ALTER TABLE wallet_ledger ENABLE ROW LEVEL SECURITY;
ALTER TABLE entitlements ENABLE ROW LEVEL SECURITY;  ALTER TABLE attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE unmatched_payments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS own_profile ON profiles;   CREATE POLICY own_profile ON profiles FOR SELECT TO authenticated USING (user_id = auth.user_id() OR is_tutor());
DROP POLICY IF EXISTS read_catalog ON catalog;   CREATE POLICY read_catalog ON catalog FOR SELECT TO anonymous, authenticated USING (active);
DROP POLICY IF EXISTS own_ledger ON wallet_ledger; CREATE POLICY own_ledger ON wallet_ledger FOR SELECT TO authenticated USING (user_id = auth.user_id() OR is_tutor());
DROP POLICY IF EXISTS own_ent ON entitlements;   CREATE POLICY own_ent ON entitlements FOR SELECT TO authenticated USING (user_id = auth.user_id() OR is_tutor());
DROP POLICY IF EXISTS own_attempts ON attempts;  CREATE POLICY own_attempts ON attempts FOR ALL TO authenticated USING (user_id = auth.user_id() OR is_tutor()) WITH CHECK (user_id = auth.user_id());
-- content_keys / unmatched_payments: no policy for browser roles = no access.

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anonymous, authenticated;
GRANT SELECT ON catalog TO anonymous, authenticated;
GRANT SELECT ON profiles, wallet_ledger, entitlements TO authenticated;
GRANT SELECT, INSERT ON attempts TO authenticated;
GRANT SELECT ON records TO anonymous;
GRANT SELECT, INSERT, UPDATE, DELETE ON records TO authenticated;
GRANT USAGE ON SEQUENCE attempts_id_seq, records_seq_seq TO authenticated;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
GRANT EXECUTE ON FUNCTION is_tutor(), balance(), has_access(text), create_profile(text,text), purchase(text), get_key(text) TO authenticated;
GRANT EXECUTE ON FUNCTION has_access(text) TO anonymous;
GRANT EXECUTE ON FUNCTION my_code(), can_read(text,jsonb), can_write(text,jsonb), directory(), tutor_credit(text,numeric,text,text), tutor_grant(text,text), rec_merge(text,jsonb,jsonb), me(), my_keys(), class_list(), cancel_spot(text), set_my_name(text), confirm_booking(text,jsonb,text), cancel_class(text), create_class(jsonb,text,boolean), settle_request(text,text,numeric), book_class(text) TO authenticated;
GRANT EXECUTE ON FUNCTION can_read(text,jsonb), can_write(text,jsonb) TO anonymous;
REVOKE ALL ON FUNCTION scholarship_covers(text,text) FROM anonymous, authenticated;   -- internal check: students can't look up each other's scholarships

-- In-site content editor (tutor-content.html). Idempotent; run once in the Neon SQL editor.
-- Rows here override/extend the git TSVs by id. The site merges them at runtime, so edits
-- are live immediately for signed-in users; the deploy also bakes them into the static files.
-- Reads follow the same access as the encrypted packs: free = any signed-in user,
-- otherwise only someone with has_access(pack) (or the tutor). Writes: tutor only.
CREATE TABLE IF NOT EXISTS cms_content (
  kind       TEXT NOT NULL CHECK (kind IN ('lecture','question')),
  id         TEXT NOT NULL,
  access     TEXT NOT NULL CHECK (access IN ('free','members','paid')),
  pack       TEXT,                     -- catalog id that unlocks it: lectures-members | qb-<domain>
  data       JSONB NOT NULL,           -- the TSV row as an object
  hidden     BOOLEAN NOT NULL DEFAULT false,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (kind, id),
  CHECK (access = 'free' OR pack IS NOT NULL)
);
ALTER TABLE cms_content ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS cms_read ON cms_content;
CREATE POLICY cms_read ON cms_content FOR SELECT TO authenticated USING (access = 'free' OR is_tutor() OR has_access(pack));
DROP POLICY IF EXISTS cms_write ON cms_content;
CREATE POLICY cms_write ON cms_content FOR ALL TO authenticated USING (is_tutor()) WITH CHECK (is_tutor());
REVOKE ALL ON cms_content FROM anonymous, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON cms_content TO authenticated;

NOTIFY pgrst, 'reload schema';
