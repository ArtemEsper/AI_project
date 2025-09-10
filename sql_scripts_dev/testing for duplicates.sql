-- 1) List every (id, ngram) whose rows disagree on count
SELECT
  articleid,
  conceptid,
  ARRAY_AGG(DISTINCT totaltf ORDER BY totaltf) AS distinct_counts,
  COUNT(*)                             AS total_rows,
  COUNT(DISTINCT totaltf)               AS distinct_count_values
FROM
  `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update`
GROUP BY
  articleid, conceptid
HAVING
  DISTINCT_COUNT_VALUES > 1;

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% JSTOR-WOS meta create %%%%%%%%%%%%%%%%%%%%%%
CREATE OR REPLACE TABLE clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor AS (
WITH normalized_meta AS (
  SELECT
    id,
    REGEXP_REPLACE(TRIM(LOWER(title)), r'[^\w\s]', '') AS normalized_title,
    datePublished as jstor_date,
    EXTRACT(YEAR FROM PARSE_DATE('%Y-%m-%d', datePublished)) AS jstor_year,
    publisher,
    REGEXP_REPLACE(
      REGEXP_REPLACE(TRIM(LOWER(creator)), r'[^\w\s]', ''),  -- Remove non-word characters
      r'\b\w{1,2}\b',  -- Match whole words of 1 or 2 letters
      ''  -- Replace with empty string
    ) AS creator,
  FROM `clarivate-datapipline-project.lg_jstor.meta_deduplicated`
)
SELECT
  nm.id,
  nr.ref_id,
  nm.normalized_title AS title,
  nr.normalized_cited_title AS cited_title,
  woss.country,
  woss.city,
  woss.addr_id,
  woss.full_address,
  nm.jstor_date as jstor_date,
  nr.extracted_year as wos_year,
  nm.publisher as jstor_publisher,
  nm.creator as jstor_creator,
  nr.cited_author as wos_creator
FROM normalized_meta AS nm
LEFT JOIN `clarivate-datapipline-project.lg_jstor.lg_references_uniq` AS nr
  ON LEFT(nm.normalized_title, 100) = LEFT(nr.normalized_cited_title, 100)
         AND RIGHT(nm.normalized_title, 100) = RIGHT(nr.normalized_cited_title, 100)
  AND REGEXP_CONTAINS(
       nm.creator,
       CONCAT(r'\b', REPLACE(nr.cited_author, ' ', r'\b|\b'), r'\b')
     )
  AND nm.jstor_year = nr.extracted_year
LEFT JOIN (
  SELECT
    id,
    country,
    city,
    addr_id,
    full_address,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY full_address) AS rn
  FROM
    `clarivate-datapipline-project.bq_wos_2024_data_fix.wos_addresses`
  WHERE
    addr_id = 1
) AS woss
  ON woss.id = nr.ref_id
  AND woss.addr_id = 1
);
-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% META CLEANING %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- Meta table duplicates tests
-- 1) Find which (id, ref_id) combos repeat
WITH bad_id AS(
SELECT
  id,
  ref_id,
  COUNT(*) AS dup_count
FROM
  `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor`
GROUP BY
  id,
  ref_id
HAVING
  dup_count > 1
ORDER BY
  dup_count DESC)
  SELECT * FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor`
  WHERE id IN (SELECT distinct id from bad_id);

SELECT ref_id
FROM (
  SELECT
    ref_id,
    ROW_NUMBER() OVER (
      PARTITION BY LOWER(normalized_cited_title)     -- group by case-insensitive title
      ORDER BY ref_id                   -- sort within each group
    ) AS rn
  FROM
    `clarivate-datapipline-project.lg_jstor.lg_references_uniq`
)
WHERE rn = 2;

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- catch articles linked to multiple WOS IDs (SOLVED with left and right title match)
WITH bad_id AS(
SELECT
  id,
  COUNT(DISTINCT ref_id) AS distinct_wos_ids
FROM
  `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor`
GROUP BY
  id
HAVING
  distinct_wos_ids > 1
) SELECT * FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor`
  WHERE id IN (SELECT distinct id from bad_id);

