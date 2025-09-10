-- for topic analysis we create an aggregated tables that was produces at s7 step (s7_ngrams_selection.sql)

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_mysql` AS
SELECT
    CAST(A.id AS STRING) AS jstor_id,
    CAST(A.ref_id AS STRING) AS wos_id,
    CAST(B.conceptid AS STRING) AS conceptid,
    CAST(B.ngram AS STRING) AS ngram,
    SAFE_CAST(B.totaltf AS INT64) AS totaltf,  -- ensure integer
    CAST(A.country AS STRING) AS country,
    CAST(A.jstor_publisher AS STRING) AS publisher,
    PARSE_DATE('%Y-%m-%d', A.jstor_date) AS datesubmitted  -- convert to DATE type
FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned` AS A
INNER JOIN `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update` AS B
ON A.id = B.articleid
WHERE SAFE_CAST(B.totaltf AS INT64) IS NOT NULL
  AND SAFE_CAST(B.totaltf AS INT64) >= 0
  AND PARSE_DATE('%Y-%m-%d', A.jstor_date) IS NOT NULL;

-- create an aggregated table with incremential number of documents published yearly
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_cumulative` AS
WITH date_checkpoints AS (
  SELECT DATE '2001-04-25' + INTERVAL n YEAR AS lastdate
  FROM UNNEST(GENERATE_ARRAY(0, 23)) AS n  -- 2001 + 0 → 2024 + 23 years
)
SELECT
  COUNT(DISTINCT a.jstor_id) AS totalsid,
  d.lastdate
FROM date_checkpoints d
LEFT JOIN `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_mysql` a
ON a.datesubmitted <= d.lastdate
GROUP BY d.lastdate
ORDER BY d.lastdate;


-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% TESTS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-- surface any duplicate (id, ref_id)
WITH dup_keys AS (
  SELECT
    conceptid,
    jstor_id,
    wos_id,
    COUNT(*) AS cnt
  FROM
    `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_mysql`
  GROUP BY
    conceptid, jstor_id, wos_id
  HAVING
    cnt > 1
)

SELECT
  t.*
FROM
  `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_mysql` AS t
JOIN
  dup_keys AS d
  USING (conceptid, jstor_id, wos_id)
ORDER BY
  d.cnt DESC,
  t.conceptid, t.jstor_id, t.wos_id;

-- delete a bad entry if its surface (FIXED - reason the duplication in WOS_addresses for same addr_id)
DELETE FROM
  `clarivate-datapipline-project.lg_jstor.lg_articleconcepts_mysql`
WHERE
  jstor_id = 'ark://27927/phw1t8zfcnr';

-- %%%%%%%%%%%%%%--TEST2 %%%%%%%%%%%%%%%%%%%
-- catch articles linked to multiple WOS IDs
SELECT
  id,
  COUNT(DISTINCT ref_id) AS distinct_wos_ids
FROM
  `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned`
GROUP BY
  id
HAVING
  distinct_wos_ids > 1;

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- creating a table on mysql server

drop table lg_articleconcepts;
drop table lg_articleidtotals;

CREATE TABLE lg_articleconcepts (
    jstor_id VARCHAR(255),
    wos_id VARCHAR(255),
    conceptid VARCHAR(255),
    ngram VARCHAR(255),
    totaltf INT,
    country VARCHAR(255),
    publisher VARCHAR(255),
    date DATE
);

CREATE TABLE lg_articleidtotals (
    totalsid INT,
    lastdate DATE
);

-- use native cloud sql server import to populate tables

-- create a unique id column

ALTER TABLE lg_articleconcepts
  ADD COLUMN id BIGINT UNSIGNED NOT NULL
              AUTO_INCREMENT PRIMARY KEY FIRST;

-- add indexes to lg_articleconcepts table

ALTER TABLE lg_articleconcepts
  ADD INDEX idx_conceptid_jstor_totaltf (conceptid, jstor_id, totaltf);

ALTER TABLE lg_articleconcepts
  ADD INDEX idx_conceptid_date_cover (conceptid, `date`, jstor_id, totaltf);

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% tests %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-- we still have a duplicates and will remove them on this stage. Query below shows the % of duplicated rows
-- which in the present case is 12% of total rows of the table
WITH
  -- 1) total rows in the table
  total AS (
      SELECT COUNT(*) AS total_rows
      FROM   lg_articleconcepts
  ),

  -- 2) rows that would survive de‑duplication
  distinct_pairs AS (
      SELECT COUNT(*) AS surviving_rows
      FROM  (
              SELECT 1
              FROM   lg_articleconcepts
              GROUP  BY conceptid , jstor_id    -- one row per unique pair
            ) AS x
  )

SELECT
    total_rows,                                   -- current size of the table
    total_rows - surviving_rows AS rows_to_remove,
    surviving_rows            AS rows_after_cleanup,
    ROUND(
        100 * (total_rows - surviving_rows) / total_rows
      , 2
    ) AS pct_of_table_to_delete
FROM total
CROSS JOIN distinct_pairs;


-- detect and explain duplicates
SELECT *
FROM (
  SELECT
    *,
    COUNT(*) OVER (PARTITION BY conceptid, jstor_id) AS occurrences
  FROM lg_articleconcepts
) AS t
WHERE occurrences > 1
ORDER BY conceptid, jstor_id;


-- another test for duplicates
SELECT
  conceptid,
  totaltf,
  jstor_id,
  COUNT(*) AS dup_count
FROM
  lg_articleconcepts
GROUP BY
  conceptid,
  jstor_id,
  totaltf
HAVING
  dup_count > 1
ORDER BY
  dup_count DESC;

-- we will reupdate the indexes for the table
ALTER TABLE lg_articleconcepts DROP INDEX idx_conceptid_jstor_totaltf;
ALTER TABLE lg_articleconcepts DROP INDEX idx_conceptid_date_cover;
ALTER TABLE lg_articleconcepts
  ADD INDEX idx_conceptid_jstor_totaltf (conceptid, jstor_id, totaltf);
ALTER TABLE lg_articleconcepts
  ADD INDEX idx_conceptid_date_cover (conceptid, `date`, jstor_id, totaltf);


