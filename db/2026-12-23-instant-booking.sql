-- Instant class booking (2026-12-23). Safe to run more than once. Already included in db/schema.sql;
-- run this file once in the Neon SQL editor. Until then, "Book" sends the tutor a request, as before.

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
REVOKE ALL ON FUNCTION book_class(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION book_class(text) TO authenticated;
NOTIFY pgrst, 'reload schema';
