-- Hide the "TEST ..." class and quiz that students can see. Nothing is deleted: rows are renamed to
-- trash_*, which students cannot read. Run STEP 1, check that only test rows are listed, then run STEP 2.

-- STEP 1: look
SELECT tbl, id, data->>'title' AS title, data->>'date' AS date, data->>'student_codes' AS students, data->'paid' AS paid
FROM records WHERE tbl IN ('classes', 'cohort_quizzes') AND data->>'title' LIKE 'TEST %';

-- STEP 2: hide them, with the sessions, answers, results and attendance that belong to them
WITH t AS (SELECT tbl, id FROM records WHERE tbl IN ('classes', 'cohort_quizzes') AND data->>'title' LIKE 'TEST %'),
     s AS (SELECT r.id FROM records r WHERE r.tbl = 'together_sessions'
             AND (r.data->>'quiz_id' IN (SELECT id FROM t WHERE tbl = 'cohort_quizzes') OR r.data->>'class_id' IN (SELECT id FROM t WHERE tbl = 'classes')))
UPDATE records r SET tbl = 'trash_' || r.tbl
WHERE (r.tbl, r.id) IN (SELECT tbl, id FROM t)
   OR (r.tbl = 'together_sessions' AND r.id IN (SELECT id FROM s))
   OR (r.tbl IN ('together_answers', 'whiteboards') AND r.data->>'session_id' IN (SELECT id FROM s))
   OR (r.tbl = 'cohort_results' AND r.data->>'quiz_id' IN (SELECT id FROM t WHERE tbl = 'cohort_quizzes'))
   OR (r.tbl = 'attendance' AND r.data->>'class_id' IN (SELECT id FROM t WHERE tbl = 'classes'));

-- UNDO, if ever needed:
-- UPDATE records SET tbl = substr(tbl, 7) WHERE tbl LIKE 'trash\_%';
