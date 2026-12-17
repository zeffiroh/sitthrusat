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

CREATE OR REPLACE FUNCTION has_access(p_item text) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT EXISTS (SELECT 1 FROM catalog c WHERE c.id = p_item AND ((c.price = 0 AND coalesce(c.parent,'') = '') OR is_tutor()
        OR EXISTS (SELECT 1 FROM entitlements e WHERE e.user_id = auth.user_id() AND (e.expires_at IS NULL OR e.expires_at > now())
          AND e.item_id = ANY (string_to_array(c.id || ',' || coalesce(c.parent, ''), ',')))))  $$;

-- ── the only write paths for the browser ────────────────────────────────
CREATE OR REPLACE FUNCTION create_profile(p_name text, p_email text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_code text;
BEGIN
  IF auth.user_id() IS NULL THEN RAISE EXCEPTION 'sign in required'; END IF;
  SELECT code INTO v_code FROM profiles WHERE user_id = auth.user_id();
  IF v_code IS NOT NULL THEN RETURN v_code; END IF;
  v_code := 'STS' || upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6));
  INSERT INTO profiles(user_id, code, name, email) VALUES (auth.user_id(), v_code, left(p_name, 100), lower(left(p_email, 200)));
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

-- read: public = anyone, auth = signed in, scoped = own rows (or tutor)
CREATE OR REPLACE FUNCTION can_read(t text, d jsonb) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN t IN ('classes','availability','lectures','notes','cohort_quizzes') THEN true
    WHEN auth.user_id() IS NULL THEN false
    WHEN is_tutor() THEN true
    WHEN t IN ('cohort_results','together_sessions','together_answers','whiteboards','duels','responses','progress_snapshots','bookings') THEN true
    WHEN t IN ('attendance','grades','scholarships','support_messages','wallet_requests') THEN d->>'student_code' = my_code()
    ELSE false END $$;
-- write: tutor = tutor only, self = own student_code, auth = any signed-in user
CREATE OR REPLACE FUNCTION can_write(t text, d jsonb) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN auth.user_id() IS NULL THEN false
    WHEN is_tutor() THEN true
    WHEN t IN ('cohort_results','together_answers','responses','progress_snapshots','bookings','wallet_requests')
      THEN d->>'student_code' = my_code()
    WHEN t = 'support_messages' THEN d->>'student_code' = my_code() AND d->>'sender' = 'student'
    WHEN t = 'duels' THEN true
    ELSE false END $$;

ALTER TABLE records ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rec_read ON records;   CREATE POLICY rec_read ON records FOR SELECT TO anonymous, authenticated USING (can_read(tbl, data));
DROP POLICY IF EXISTS rec_ins ON records;    CREATE POLICY rec_ins ON records FOR INSERT TO authenticated WITH CHECK (can_write(tbl, data));
DROP POLICY IF EXISTS rec_upd ON records;    CREATE POLICY rec_upd ON records FOR UPDATE TO authenticated USING (can_write(tbl, data)) WITH CHECK (can_write(tbl, data));
DROP POLICY IF EXISTS rec_del ON records;    CREATE POLICY rec_del ON records FOR DELETE TO authenticated USING (is_tutor());

-- Leaderboard / roster: names + codes only, never emails.
CREATE OR REPLACE FUNCTION directory() RETURNS TABLE(code text, name text, enrolled_since date)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS
$$ SELECT code, name, created_at::date FROM profiles WHERE role = 'student' AND auth.user_id() IS NOT NULL $$;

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
GRANT EXECUTE ON FUNCTION my_code(), can_read(text,jsonb), can_write(text,jsonb), directory(), tutor_credit(text,numeric,text,text), tutor_grant(text,text), rec_merge(text,jsonb,jsonb), me(), my_keys() TO authenticated;
GRANT EXECUTE ON FUNCTION can_read(text,jsonb), can_write(text,jsonb) TO anonymous;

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
