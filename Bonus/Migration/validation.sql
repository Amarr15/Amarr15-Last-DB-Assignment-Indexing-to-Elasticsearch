CREATE TEMP TABLE expected_row_counts (
    schema_name text NOT NULL,
    table_name text NOT NULL,
    expected_count bigint NOT NULL,
    actual_count bigint
);

INSERT INTO expected_row_counts (schema_name, table_name, expected_count) VALUES
    ('academic', 'courseprerequisites', 179),
    ('academic', 'courses', 318),
    ('academic', 'departments', 19),
    ('academic', 'programcourses', 639),
    ('academic', 'programs', 30),
    ('assessment', 'assessmentattempts', 9444854),
    ('assessment', 'assessmentquestions', 679655),
    ('assessment', 'assessments', 137792),
    ('assessment', 'attemptanswers', 45801937),
    ('assessment', 'questionchoices', 13200),
    ('assessment', 'questions', 4800),
    ('attendance', 'attendancerecords', 33568752),
    ('attendance', 'attendancesessions', 486506),
    ('communication', 'announcements', 114632),
    ('content', 'coursemodules', 1884),
    ('content', 'learningresources', 18968),
    ('content', 'learningresourceversions', 46394),
    ('content', 'lessons', 8844),
    ('content', 'lessonversions', 32227),
    ('dbo', 'courseregistrations', 30),
    ('dbo', 'tickets', 250503),
    ('delivery', 'academicterms', 13),
    ('delivery', 'enrollments', 2444224),
    ('delivery', 'sectioninstructors', 44639),
    ('delivery', 'sectionmeetingslots', 86218),
    ('delivery', 'sections', 42671),
    ('finance', 'invoiceitems', 4515766),
    ('finance', 'invoices', 717780),
    ('finance', 'payments', 989985),
    ('identity', 'instructorprofiles', 800),
    ('identity', 'programmemberships', 203523),
    ('identity', 'roles', 5),
    ('identity', 'studentprofiles', 203523),
    ('identity', 'userroles', 204326),
    ('identity', 'users', 204329),
    ('operations', 'auditlogs', 13857670),
    ('ref', 'assessmenttypes', 6),
    ('ref', 'attendancestatuses', 4),
    ('ref', 'enrollmentstatuses', 7),
    ('ref', 'paymentmethods', 5);

DO $$
DECLARE
    r record;
    n bigint;
BEGIN
    FOR r IN SELECT schema_name, table_name FROM expected_row_counts LOOP
        EXECUTE format('SELECT count(*) FROM %I.%I', r.schema_name, r.table_name) INTO n;
        UPDATE expected_row_counts
        SET actual_count = n
        WHERE schema_name = r.schema_name AND table_name = r.table_name;
    END LOOP;
END $$;

SELECT schema_name, table_name, expected_count, actual_count,
       actual_count - expected_count AS difference,
       actual_count = expected_count AS matches
FROM expected_row_counts
ORDER BY schema_name, table_name;

SELECT count(*) AS tables_checked,
       count(*) FILTER (WHERE actual_count = expected_count) AS tables_matching,
       sum(expected_count) AS expected_total_rows,
       sum(actual_count) AS actual_total_rows
FROM expected_row_counts;

SELECT count(*) FILTER (WHERE is_identity = 'YES') AS identity_columns,
       count(*) FILTER (WHERE is_generated = 'ALWAYS') AS generated_columns
FROM information_schema.columns
WHERE table_schema NOT IN ('pg_catalog', 'information_schema');

SELECT count(*) FILTER (WHERE contype = 'p') AS primary_keys,
       count(*) FILTER (WHERE contype = 'f') AS foreign_keys,
       count(*) FILTER (WHERE contype = 'c') AS check_constraints,
       count(*) FILTER (WHERE contype = 'u') AS unique_constraints,
       count(*) FILTER (WHERE contype = 'c' AND convalidated) AS validated_checks
FROM pg_constraint c
JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema');

SELECT count(*) AS user_indexes
FROM pg_indexes
WHERE schemaname NOT IN ('pg_catalog', 'information_schema');

WITH required_indexes (index_name) AS (
    VALUES
        ('ix_enrollments_studentid'),
        ('ix_invoices_due_status'),
        ('ix_users_email'),
        ('ix_payments_invoiceid_status'),
        ('ix_attendancesessions_sectionid'),
        ('ix_attendancerecords_attendancesessionid'),
        ('ix_enrollments_id'),
        ('ix_users_email_active'),
        ('ix_enrollments_waitlist'),
        ('ix_invoiceitems_invoiceid'),
        ('ix_payments_paymentmethodid_paidatutc'),
        ('ix_auditlogs_actoruserid_occurredatutc'),
        ('ix_assessmentattempts_enrollmentid_status'),
        ('ux_announcements_id'),
        ('ix_announcements_search'),
        ('ix_tickets_createdatutc_id')
)
SELECT required.index_name,
       EXISTS (
           SELECT 1 FROM pg_indexes actual
           WHERE actual.schemaname NOT IN ('pg_catalog', 'information_schema')
             AND actual.indexname = required.index_name
       ) AS exists_in_postgres
FROM required_indexes required
ORDER BY required.index_name;

SELECT 'primary_keys' AS object_name, 1 AS source_count,
       count(*) AS postgres_count
FROM pg_constraint c
JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema') AND c.contype = 'p'
UNION ALL
SELECT 'foreign_keys', 0, count(*)
FROM pg_constraint c
JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema') AND c.contype = 'f'
UNION ALL
SELECT 'check_constraints', 72, count(*)
FROM pg_constraint c
JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema') AND c.contype = 'c'
;

SELECT table_schema, table_name, column_name,
       pg_get_serial_sequence(format('%I.%I', table_schema, table_name), column_name) AS sequence_name
FROM information_schema.columns
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND is_identity = 'YES'
ORDER BY table_schema, table_name, ordinal_position;

WITH source_sequences (schema_name, sequence_name, source_last_value) AS (
    VALUES
        ('academic', 'courseprerequisites_id_seq', 179::bigint),
        ('academic', 'courses_id_seq', 322::bigint),
        ('academic', 'departments_id_seq', 1056::bigint),
        ('academic', 'programcourses_id_seq', 639::bigint),
        ('academic', 'programs_id_seq', 32::bigint),
        ('assessment', 'assessmentattempts_id_seq', 9444854::bigint),
        ('assessment', 'assessmentquestions_id_seq', 679655::bigint),
        ('assessment', 'assessments_id_seq', 137792::bigint),
        ('assessment', 'attemptanswers_id_seq', 45801937::bigint),
        ('assessment', 'questionchoices_id_seq', 14000::bigint),
        ('assessment', 'questions_id_seq', 4800::bigint),
        ('attendance', 'attendancerecords_id_seq', 33568752::bigint),
        ('attendance', 'attendancesessions_id_seq', 486506::bigint),
        ('communication', 'announcements_id_seq', 114632::bigint),
        ('content', 'coursemodules_id_seq', 1889::bigint),
        ('content', 'learningresources_id_seq', 18968::bigint),
        ('content', 'learningresourceversions_id_seq', 46394::bigint),
        ('content', 'lessons_id_seq', 8844::bigint),
        ('content', 'lessonversions_id_seq', 32227::bigint),
        ('delivery', 'academicterms_id_seq', 15::bigint),
        ('delivery', 'enrollments_id_seq', 2444224::bigint),
        ('delivery', 'sectioninstructors_id_seq', 44639::bigint),
        ('delivery', 'sectionmeetingslots_id_seq', 86218::bigint),
        ('delivery', 'sections_id_seq', 42677::bigint),
        ('finance', 'invoiceitems_id_seq', 4515766::bigint),
        ('finance', 'invoices_id_seq', 717780::bigint),
        ('finance', 'payments_id_seq', 989985::bigint),
        ('identity', 'instructorprofiles_id_seq', 800::bigint),
        ('identity', 'programmemberships_id_seq', 435658::bigint),
        ('identity', 'roles_id_seq', 5::bigint),
        ('identity', 'studentprofiles_id_seq', 419599::bigint),
        ('identity', 'userroles_id_seq', 420400::bigint),
        ('identity', 'users_id_seq', 420411::bigint),
        ('operations', 'auditlogs_id_seq', 13857670::bigint)
)
SELECT expected.schema_name, expected.sequence_name,
       expected.source_last_value, actual.last_value,
       actual.last_value = expected.source_last_value AS matches_source
FROM source_sequences expected
LEFT JOIN pg_sequences actual
  ON actual.schemaname = expected.schema_name
 AND actual.sequencename = expected.sequence_name
ORDER BY expected.schema_name, expected.sequence_name;

BEGIN;
INSERT INTO ref.attendancestatuses
    (id, code, name, countsaspresent, isactive, sortorder, requiresreason)
VALUES
    (32000, 'VALIDATION', 'Migration validation', false, true, 999, false);
UPDATE ref.attendancestatuses SET name = 'CRUD verified' WHERE id = 32000;
DELETE FROM ref.attendancestatuses WHERE id = 32000;
ROLLBACK;

DO $$
BEGIN
    BEGIN
        INSERT INTO ref.attendancestatuses
            (id, code, name, countsaspresent, isactive, sortorder, requiresreason)
        VALUES
            (32001, 'BAD_SORT', 'Invalid sort order test', false, true, -1, false);
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'Expected CHECK constraint rejection confirmed';
        RETURN;
    END;
    RAISE EXCEPTION 'CHECK validation failed: invalid sort order was accepted';
END $$;

SELECT invoicenumber, studentid, totalamount, dueatutc
FROM finance.invoices
WHERE status = 2 AND dueatutc < DATE '2026-01-01';

SELECT id, passwordhash, status
FROM identity.users
WHERE email = 'it.admin@northbridge.edu' AND isdeleted = false;

SELECT amount, paidatutc
FROM finance.payments
WHERE invoiceid = 5000 AND status = 1;
