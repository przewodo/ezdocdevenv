-- EzDoc - restore verification for database "audience" (container audience-postgres).
--
-- Expected values were extracted from
--   dump-audience-management-db-202612161411-STAGING.dump
-- (PostgreSQL 17.12 plain SQL dump: 43 tables, 446498 rows, 37 sequences, 51 foreign keys).
--
-- Usage (inside the container):
--   docker exec -i audience-postgres psql -U root -d audience -v ON_ERROR_STOP=1 -f /tmp/ezdoc-verify.sql
-- Or from the host:  .\verify_restore.ps1

\set ON_ERROR_STOP on
\pset pager off

CREATE TEMP TABLE _verify (
    section  text NOT NULL,
    item     text NOT NULL,
    actual   text NOT NULL,
    expected text NOT NULL,
    status   text NOT NULL
) ON COMMIT PRESERVE ROWS;

-- 1. Schema objects ---------------------------------------------------------
WITH expected(item, expected) AS (
    VALUES
        ('tables',             43::bigint),
        ('sequences',          37::bigint),
        ('indexes',           112::bigint),
        ('primary keys',       43::bigint),
        ('unique constraints', 20::bigint),
        ('foreign keys',       51::bigint),
        ('triggers',            2::bigint),
        ('extensions',          2::bigint)
),
actual(item, actual) AS (
    SELECT 'tables', count(*)
      FROM pg_class c
     WHERE c.relkind = 'r' AND c.relnamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'sequences', count(*)
      FROM pg_class c
     WHERE c.relkind = 'S' AND c.relnamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'indexes', count(*)
      FROM pg_indexes
     WHERE schemaname = 'public'
    UNION ALL
    SELECT 'primary keys', count(*)
      FROM pg_constraint
     WHERE contype = 'p' AND connamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'unique constraints', count(*)
      FROM pg_constraint
     WHERE contype = 'u' AND connamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'foreign keys', count(*)
      FROM pg_constraint
     WHERE contype = 'f' AND connamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'triggers', count(*)
      FROM pg_trigger
     WHERE NOT tgisinternal
    UNION ALL
    SELECT 'extensions', count(*)
      FROM pg_extension
     WHERE extname IN ('unaccent', 'uuid-ossp')
)
INSERT INTO _verify (section, item, actual, expected, status)
SELECT 'objects', e.item, a.actual::text, e.expected::text,
       CASE WHEN a.actual = e.expected THEN 'PASS' ELSE 'FAIL' END
  FROM expected e
  JOIN actual a USING (item);

INSERT INTO _verify (section, item, actual, expected, status)
SELECT 'objects', 'function update_updated_at_column()', count(*)::text, '1',
       CASE WHEN count(*) = 1 THEN 'PASS' ELSE 'FAIL' END
  FROM pg_proc p
 WHERE p.proname = 'update_updated_at_column'
   AND p.pronamespace = 'public'::regnamespace;

-- 2. Row count per table ----------------------------------------------------
WITH expected(tbl, expected) AS (
    VALUES
  ('advogado', 1707),
  ('anexo', 29663),
  ('anexo_categoria', 9),
  ('auto_orientacao', 4),
  ('cliente', 148),
  ('cliente_bookmark', 3),
  ('cliente_contato_pessoa', 0),
  ('cliente_contrato', 1160),
  ('cliente_email', 413),
  ('cliente_endereco', 0),
  ('cliente_identificador', 209),
  ('configuracao_sistema', 0),
  ('correspondente', 1538),
  ('correspondente_comarca', 6013),
  ('correspondente_feedback', 0),
  ('diligencia', 14355),
  ('diligencia_advogado', 18821),
  ('diligencia_bulk_config', 1),
  ('diligencia_comentario', 28273),
  ('diligencia_preposto', 31772),
  ('diligencia_status', 54492),
  ('email_queue', 0),
  ('equipe', 153),
  ('equipe_membro', 507),
  ('estado', 27),
  ('log', 243105),
  ('municipio', 5570),
  ('municipio_regiao', 5),
  ('pessoa', 5601),
  ('preposto', 2356),
  ('sendpulse_contato', 0),
  ('sendpulse_contato_status', 5),
  ('tipo_audiencia', 5),
  ('tipo_diligencia_categoria', 6),
  ('tipo_diligencia_categoria_tipo', 48),
  ('tipo_pessoa', 3),
  ('tipos_diligencia', 22),
  ('tribunal_municipio', 92),
  ('usuario', 222),
  ('usuario_cliente', 190),
  ('waba_checkin', 0),
  ('waba_config', 0),
  ('waba_message', 0)
),
actual AS (
    SELECT c.relname AS tbl,
           (xpath('/row/cnt/text()',
                  query_to_xml(format('SELECT count(*) AS cnt FROM public.%I', c.relname), false, true, '')
           ))[1]::text::bigint AS actual
      FROM pg_class c
     WHERE c.relkind = 'r' AND c.relnamespace = 'public'::regnamespace
)
INSERT INTO _verify (section, item, actual, expected, status)
SELECT 'rows', e.tbl,
       CASE WHEN a.actual IS NULL THEN 'missing' ELSE a.actual::text END,
       e.expected::text,
       CASE WHEN a.actual = e.expected THEN 'PASS' ELSE 'FAIL' END
  FROM expected e
  LEFT JOIN actual a USING (tbl);

INSERT INTO _verify (section, item, actual, expected, status)
SELECT 'rows', a.tbl, a.actual::text, '0', 'FAIL'
  FROM (
    SELECT c.relname AS tbl,
           (xpath('/row/cnt/text()',
                  query_to_xml(format('SELECT count(*) AS cnt FROM public.%I', c.relname), false, true, '')
           ))[1]::text::bigint AS actual
      FROM pg_class c
     WHERE c.relkind = 'r' AND c.relnamespace = 'public'::regnamespace
  ) a
  LEFT JOIN (
    SELECT tbl FROM (VALUES
  ('advogado', 1707),
  ('anexo', 29663),
  ('anexo_categoria', 9),
  ('auto_orientacao', 4),
  ('cliente', 148),
  ('cliente_bookmark', 3),
  ('cliente_contato_pessoa', 0),
  ('cliente_contrato', 1160),
  ('cliente_email', 413),
  ('cliente_endereco', 0),
  ('cliente_identificador', 209),
  ('configuracao_sistema', 0),
  ('correspondente', 1538),
  ('correspondente_comarca', 6013),
  ('correspondente_feedback', 0),
  ('diligencia', 14355),
  ('diligencia_advogado', 18821),
  ('diligencia_bulk_config', 1),
  ('diligencia_comentario', 28273),
  ('diligencia_preposto', 31772),
  ('diligencia_status', 54492),
  ('email_queue', 0),
  ('equipe', 153),
  ('equipe_membro', 507),
  ('estado', 27),
  ('log', 243105),
  ('municipio', 5570),
  ('municipio_regiao', 5),
  ('pessoa', 5601),
  ('preposto', 2356),
  ('sendpulse_contato', 0),
  ('sendpulse_contato_status', 5),
  ('tipo_audiencia', 5),
  ('tipo_diligencia_categoria', 6),
  ('tipo_diligencia_categoria_tipo', 48),
  ('tipo_pessoa', 3),
  ('tipos_diligencia', 22),
  ('tribunal_municipio', 92),
  ('usuario', 222),
  ('usuario_cliente', 190),
  ('waba_checkin', 0),
  ('waba_config', 0),
  ('waba_message', 0)
    ) AS v(tbl, expected)
  ) e USING (tbl)
 WHERE e.tbl IS NULL;

-- 3. Sequence values (setval after restore) ---------------------------------
WITH expected(seq, last_value, is_called) AS (
    VALUES
        ('advogado_id_seq', 1741, true),
        ('anexo_categoria_id_seq', 9, true),
        ('anexo_id_seq', 29743, true),
        ('auto_orientacao_id_seq', 4, true),
        ('cliente_bookmark_id_seq', 3, true),
        ('cliente_contato_pessoa_id_seq', 1, false),
        ('cliente_contrato_id_seq', 1193, true),
        ('cliente_email_id_seq', 453, true),
        ('cliente_endereco_id_seq', 1, false),
        ('cliente_escritorio_id_seq', 209, true),
        ('cliente_id_seq', 184, true),
        ('configuracao_sistema_id_seq', 1, false),
        ('correspondente_comarca_id_seq', 6134, true),
        ('correspondente_feedback_id_seq', 1, false),
        ('correspondente_id_seq', 1611, true),
        ('diligencia_bulk_config_id_seq', 1, true),
        ('diligencia_comentario_id_seq', 28406, true),
        ('diligencia_id_seq', 14725, true),
        ('diligencia_status_id_seq', 54610, true),
        ('email_queue_id_seq', 1, false),
        ('equipe_id_seq', 154, true),
        ('equipe_membro_id_seq', 523, true),
        ('estado_id_seq', 40, true),
        ('municipio_id_seq', 5573, true),
        ('municipio_regiao_id_seq', 5, true),
        ('pessoa_id_seq', 5601, true),
        ('preposto_id_seq', 2395, true),
        ('sendpulse_contato_id_seq', 1, false),
        ('tipo_audiencia_id_seq', 5, true),
        ('tipo_diligencia_categoria_id_seq', 6, true),
        ('tipo_pessoa_id_seq', 3, true),
        ('tipos_diligencia_id_seq', 24, true),
        ('tribunal_municipio_id_seq', 92, true),
        ('usuario_cliente_id_seq', 226, true),
        ('waba_checkin_id_seq', 1, false),
        ('waba_config_id_seq', 1, false),
        ('waba_message_id_seq', 1, false)
),
actual AS (
    SELECT e.seq,
           (xpath('/row/last_value/text()', x.q))[1]::text::bigint AS last_value,
           (xpath('/row/is_called/text()', x.q))[1]::text::boolean AS is_called
      FROM expected e
      JOIN pg_class c
        ON c.relname = e.seq
       AND c.relkind = 'S'
       AND c.relnamespace = 'public'::regnamespace
     CROSS JOIN LATERAL (
        SELECT query_to_xml(format('SELECT last_value, is_called FROM public.%I', e.seq), false, true, '') AS q
     ) x
)
INSERT INTO _verify (section, item, actual, expected, status)
SELECT 'sequences', e.seq,
       coalesce(a.last_value::text, 'missing'),
       e.last_value::text || '/' || e.is_called::text,
       CASE WHEN a.last_value = e.last_value AND a.is_called = e.is_called THEN 'PASS' ELSE 'FAIL' END
  FROM expected e
  LEFT JOIN actual a USING (seq);

-- 4. Report -----------------------------------------------------------------
\echo ''
\echo '=== SUMMARY ==='
SELECT section,
       count(*)                                 AS checks,
       count(*) FILTER (WHERE status = 'PASS')  AS passed,
       count(*) FILTER (WHERE status <> 'PASS') AS failed
  FROM _verify
 GROUP BY section
 ORDER BY section;

\echo ''
\echo '=== FAILURES (empty means everything matches the dump) ==='
SELECT section, item, actual, expected
  FROM _verify
 WHERE status <> 'PASS'
 ORDER BY section, item;

\echo ''
\echo '=== SCHEMA OBJECTS ==='
SELECT item, actual AS restored, expected AS expected_from_dump
  FROM _verify
 WHERE section = 'objects'
 ORDER BY item;

\echo ''
\echo '=== ROW COUNTS (per table) ==='
SELECT item AS table_name, actual AS rows_restored, expected AS rows_in_dump
  FROM _verify
 WHERE section = 'rows'
 ORDER BY CASE WHEN actual ~ '^[0-9]+$' THEN actual::bigint ELSE -1 END DESC, item;

\echo ''
SELECT CASE WHEN count(*) FILTER (WHERE status <> 'PASS') = 0
            THEN 'RESTORE VERIFIED: all checks passed'
            ELSE 'RESTORE INCOMPLETE: ' || count(*) FILTER (WHERE status <> 'PASS') || ' check(s) failed'
       END AS verdict
  FROM _verify;
