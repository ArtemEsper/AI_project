-- This script covers the selection process for ngrams from the unigram, bigram, and trigram tables.
-- We intentionally exclude the document’s keyword section and any ngrams extracted from that section.
-- Instead, we focus on selecting and tokenizing the top frequent ngrams separately.

-- Major challenge at this stage:
-- We cannot guarantee that selected unigrams and bigrams are not counted multiple times
-- when they also appear as components inside selected trigrams.
-- For example, if the trigram 'local government system' is selected,
-- the bigram 'local government' or the unigram 'government' might also be selected and counted separately.
-- This can lead to overlap, redundancy, or inflated importance of some terms.

-- updating the tables with selected ngrams
CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.bigrams_lookup` AS

-- Take every existing bigram, de-duplicate,
-- then union in two new entries:
SELECT DISTINCT
  string_field_0 AS string_field_0
FROM
  `clarivate-datapipline-project.lg_jstor.bigrams_lookup`
--
UNION DISTINCT
SELECT 'local democracy'  AS string_field_0

UNION DISTINCT
SELECT 'local government'  AS string_field_0

UNION DISTINCT
SELECT 'local governance'  AS string_field_0

UNION DISTINCT
SELECT 'fiscal sustainability'  AS string_field_0

UNION DISTINCT
SELECT 'cultural services'  AS string_field_0

UNION DISTINCT
SELECT 'local capacity'  AS string_field_0

-- merge these later
UNION DISTINCT
SELECT 'inter-municipal cooperation'  AS string_field_0

UNION DISTINCT
SELECT 'ter-municipal cooperation'  AS string_field_0

UNION DISTINCT
SELECT 'intermunicipal cooperation'  AS string_field_0

UNION DISTINCT
SELECT 'termunicipal cooperation'  AS string_field_0

UNION DISTINCT
SELECT 'municipal cooperation'  AS string_field_0

-- merge cooperation and collaboration

UNION DISTINCT
SELECT 'territorial reforms' AS string_field_0;


-- Relevant unigrams are selected as part of the cleaning process (see s5_uni_cleaning.sql).
-- Relevant bigrams are selected using the expert opinion.

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.bigrams_selected` AS
SELECT bc.*
FROM `clarivate-datapipline-project.lg_jstor.bigrams_cleaned` AS bc
WHERE EXISTS (
  SELECT 1
  FROM (SELECT DISTINCT string_field_0 AS string_field_0
        FROM `clarivate-datapipline-project.lg_jstor.bigrams_lookup`) AS lu
  WHERE LOWER(bc.ngram) = LOWER(lu.string_field_0)
);
-- we leave only unique 'id'<->'ngram' pair by taking a SUM over count frequency.

CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.bigrams_selected_unique` AS

SELECT
  id,
  LOWER(ngram) as ngram,
  SUM(count) AS count
FROM
  `clarivate-datapipline-project.lg_jstor.bigrams_selected`
GROUP BY
  id,
  ngram;

-- Relevant trigrams are selected as top 400 most frequent concepts after cleaning and some additional
-- expert selected trigrams.

CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.trigrams_top400` AS

WITH base AS (
  SELECT
    LOWER(ngram)   AS ngram,
    SUM(count)     AS sumcount
  FROM
    `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
  GROUP BY
    ngram
  ORDER BY
    sumcount DESC
  LIMIT 400
),
extras AS (
  SELECT 'local service provision'  AS ngram, 1 AS sumcount
  UNION ALL
  SELECT 'local political parties', 1 AS sumcount
)

SELECT
  ngram,
  sumcount
FROM
  base

UNION ALL

SELECT
  e.ngram,
  e.sumcount
FROM
  extras e
LEFT JOIN
  base b
USING (ngram)
WHERE
  b.ngram IS NULL
ORDER BY
  sumcount DESC;

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.trigrams_selected` AS
SELECT bc.*
FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned` AS bc
WHERE EXISTS (
  SELECT 1
  FROM `clarivate-datapipline-project.lg_jstor.trigrams_top400` AS lu
  WHERE LOWER(bc.ngram) = LOWER(lu.ngram)
);

-- we leave only unique 'id'<->'ngram' pair by taking a SUM over count frequency.

CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.trigrams_selected_unique` AS

SELECT
  id,
  LOWER(ngram) as ngram,
  SUM(count) AS count
FROM
  `clarivate-datapipline-project.lg_jstor.trigrams_selected`
GROUP BY
  id,
  ngram;

--%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% TOKENIZATION %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- To tokenize ngrams we use SU, SB and ST prefix and unique number for each selected ngram.
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.unigrams_tokenized` AS
WITH cleaned AS (
  SELECT
    id,
    LOWER(TRIM(ngram)) AS ngram,
    count AS totaltf
  FROM
    `clarivate-datapipline-project.lg_jstor.unigrams_cleaned_unique`
)

SELECT
  id                            AS articleid,
  CONCAT(
    'SU_',
    CAST(
      DENSE_RANK() OVER (ORDER BY ngram)
      AS STRING
    )
  )                             AS conceptid,
  ngram,
  totaltf
FROM
  cleaned;


CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.bigrams_tokenized` AS
WITH cleaned AS (
  SELECT
    id,
    LOWER(TRIM(ngram)) AS ngram,
    count AS totaltf
  FROM
    `clarivate-datapipline-project.lg_jstor.bigrams_selected_unique`
)

SELECT
  id                            AS articleid,
  CONCAT(
    'SB_',
    CAST(
      DENSE_RANK() OVER (ORDER BY ngram)
      AS STRING
    )
  )                             AS conceptid,
  ngram,
  totaltf
FROM
  cleaned;

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.trigrams_tokenized` AS
WITH cleaned AS (
  SELECT
    id,
    LOWER(TRIM(ngram)) AS ngram,
    count AS totaltf
  FROM
    `clarivate-datapipline-project.lg_jstor.trigrams_selected_unique`
)

SELECT
  id                            AS articleid,
  CONCAT(
    'ST_',
    CAST(
      DENSE_RANK() OVER (ORDER BY ngram)
      AS STRING
    )
  )                             AS conceptid,
  ngram,
  totaltf
FROM
  cleaned;

-- to address the ngram redundancy issue we will adjust the ngrams frequency counts

-- this query joins the bigram and trigram tables and calculates the adjusted bigram count if there
-- is a match between bigrams and trigrams for the same document
-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% test check %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SELECT
  b.articleid,
  b.ngram           AS bigram,
  t.ngram          AS trigram,
  b.totaltf         AS bigram_count,
  COALESCE(SUM(t.totaltf), 0) AS total_trigram_count,
  GREATEST(b.totaltf - COALESCE(SUM(t.totaltf), 0), 0)
    AS adjusted_bigram_count
FROM
  `clarivate-datapipline-project.lg_jstor.bigrams_tokenized` AS b
LEFT JOIN
  `clarivate-datapipline-project.lg_jstor.trigrams_tokenized` AS t
    ON b.articleid = t.articleid
   AND t.ngram LIKE CONCAT('%', b.ngram, '%')
GROUP BY
  b.articleid,
  b.ngram,
  t.ngram,
  b.totaltf;
-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- this query joins the unigrams to the table with adjusted bigram frequencies
CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.unigrams_bigrams_trigrams` AS

WITH

bigram_trigram AS (
  SELECT
    b.articleid,
    b.conceptid       AS bigramid,
    b.ngram           AS bigram,
    b.totaltf         AS bigram_count,
    t.conceptid       AS trigramid,
    t.ngram           AS trigram,
    t.totaltf         AS trigram_count,
    GREATEST(
      b.totaltf - COALESCE(t.totaltf, 0),
      0
    )                  AS adjusted_bigram_count
  FROM
    `clarivate-datapipline-project.lg_jstor.bigrams_tokenized` AS b
  LEFT JOIN
    `clarivate-datapipline-project.lg_jstor.trigrams_tokenized` AS t
      ON b.articleid = t.articleid
     AND t.ngram LIKE CONCAT('%', b.ngram, '%')
),

unigram_bigram_trigram AS (
  SELECT
    u.articleid,
    u.conceptid       AS unigramid,
    u.ngram           AS unigram,
    u.totaltf         AS unigram_count,

    ARRAY_AGG(DISTINCT bt.bigramid     IGNORE NULLS) AS bigramid_list,
    ARRAY_AGG(DISTINCT bt.trigramid    IGNORE NULLS) AS trigramid_list,

    COALESCE(SUM(bt.adjusted_bigram_count), 0) AS total_adjusted_bigram_count,
    COALESCE(SUM(bt.trigram_count),         0) AS total_trigram_count,

    GREATEST(
      u.totaltf
      - COALESCE(SUM(bt.adjusted_bigram_count), 0)
      - COALESCE(SUM(bt.trigram_count),         0),
      0
    ) AS adjusted_unigram_count

  FROM
    `clarivate-datapipline-project.lg_jstor.unigrams_tokenized` AS u
  LEFT JOIN
    bigram_trigram AS bt
      ON u.articleid = bt.articleid
     AND bt.bigram LIKE CONCAT('%', u.ngram, '%')
  GROUP BY
    u.articleid,
    u.conceptid,
    u.ngram,
    u.totaltf
)

SELECT
  articleid,
  unigramid,
  unigram,
  unigram_count,
  bigramid_list,
  trigramid_list,
  total_adjusted_bigram_count,
  total_trigram_count,
  adjusted_unigram_count
FROM
  unigram_bigram_trigram
ORDER BY
  articleid,
  unigram;


-- to update the tokenized tables with correct adjusted frequencies we use the queries where we mach
-- results on conceptid and articleid expecting only nonzero frequencies for the unigrams and bigrams

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.uni_tokenized_update` AS
SELECT
  u.articleid,
  u.conceptid,
  u.ngram,
  COALESCE(adj.adjusted_unigram_count, u.totaltf) AS totaltf
FROM `clarivate-datapipline-project.lg_jstor.unigrams_tokenized` u
LEFT JOIN (
  SELECT articleid, unigramid, adjusted_unigram_count
  FROM `clarivate-datapipline-project.lg_jstor.unigrams_bigrams_trigrams`
) AS adj
ON u.articleid = adj.articleid
AND u.conceptid = adj.unigramid
WHERE COALESCE(adj.adjusted_unigram_count, u.totaltf) > 0;

CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.bi_tokenized_update` AS

WITH bigram_trigram AS (
  SELECT
    b.articleid,
    b.conceptid       AS bigramid,
    GREATEST(
      b.totaltf - COALESCE(SUM(t.totaltf), 0),
      0
    )                  AS adjusted_bigram_count
  FROM
    `clarivate-datapipline-project.lg_jstor.bigrams_tokenized` AS b
  LEFT JOIN
    `clarivate-datapipline-project.lg_jstor.trigrams_tokenized` AS t
      ON b.articleid = t.articleid
     AND t.ngram LIKE CONCAT('%', b.ngram, '%')
  GROUP BY
    b.articleid,
    b.conceptid,
    b.totaltf
)

SELECT
  b.articleid,
  b.conceptid,
  b.ngram,
  COALESCE(bt.adjusted_bigram_count, b.totaltf) AS totaltf
FROM
  `clarivate-datapipline-project.lg_jstor.bigrams_tokenized` AS b
LEFT JOIN
  bigram_trigram AS bt
  ON b.articleid = bt.articleid
 AND b.conceptid = bt.bigramid
WHERE
  COALESCE(bt.adjusted_bigram_count, b.totaltf) > 0;



CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.tri_tokenized_update` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.trigrams_tokenized`;


-- join the tokenized updated tables into a single table

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update` AS
SELECT
  articleid,
  conceptid,
  ngram,
  totaltf
FROM `clarivate-datapipline-project.lg_jstor.uni_tokenized_update`

UNION ALL

SELECT
  articleid,
  conceptid,
  ngram,
  totaltf
FROM `clarivate-datapipline-project.lg_jstor.bi_tokenized_update`

UNION ALL

SELECT
  articleid,
  conceptid,
  ngram,
  totaltf
FROM `clarivate-datapipline-project.lg_jstor.tri_tokenized_update`;


-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%% duplicates test %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    -- 1) List every (id, ngram) whose rows disagree on count
SELECT
  articleid,
  ngram,
  ARRAY_AGG(DISTINCT totaltf ORDER BY totaltf) AS distinct_counts,
  COUNT(*)                             AS total_rows,
  COUNT(DISTINCT totaltf)               AS distinct_count_values
FROM
  `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update`
GROUP BY
  articleid, ngram
HAVING
  DISTINCT_COUNT_VALUES > 1;

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%