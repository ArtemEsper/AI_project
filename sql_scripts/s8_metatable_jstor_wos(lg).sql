-- Step 1 deduplicate reference table and extract only unique entries

CREATE OR REPLACE TABLE clarivate-datapipline-project.lg_jstor.lg_references_uniq AS (
WITH preprocessed_references AS (
  SELECT
    ref_id,
    REGEXP_REPLACE(TRIM(LOWER(cited_title)), r'[^\w\s]', '') AS normalized_cited_title,
    SAFE_CAST(REGEXP_EXTRACT(year, r'(19[0-9]{2}|20[0-9]{2})') AS INT64) AS extracted_year,
    REGEXP_REPLACE(
      REGEXP_REPLACE(TRIM(LOWER(cited_author)), r'[^\w\s]', ''),  -- Remove non-word characters
      r'\b\w{1,2}\b',  -- Match whole words of 1 or 2 letters
      ''  -- Replace with empty string
    ) AS cited_author
  FROM `clarivate-datapipline-project.bq_wos_2024_data_fix.wos_references`
  WHERE ref_id IS NOT NULL
  AND REGEXP_CONTAINS(ref_id, r'^WOS:\d{15}$')
),
ranked_references AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY normalized_cited_title ORDER BY extracted_year DESC, ref_id ASC) AS row_num
  FROM preprocessed_references
  WHERE extracted_year >= 2000
  AND extracted_year IS NOT NULL
),
filtered_references AS (
  SELECT *
  FROM ranked_references
  WHERE row_num = 1  -- Keep only the first entry for each normalized_cited_title
)
SELECT * from filtered_references);

-- create the combined table with jstor and WOS document metadata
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
    full_address
  FROM
    `clarivate-datapipline-project.bq_wos_2024_data_fix.wos_addresses`
  WHERE
    addr_id = 1
  QUALIFY
    ROW_NUMBER() OVER (
      PARTITION BY id
      ORDER BY full_address
    ) = 1                          -- ← only keep the first address per id
) AS woss
  ON woss.id = nr.ref_id
);


-- Step 3 cleaning the title entries

CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor`
WHERE ARRAY_LENGTH(SPLIT(title, ' ')) = ARRAY_LENGTH(SPLIT(cited_title, ' '));

-- to clean the metatable from irrelevant documents we use stopwords on titles and manual id selection (49828+ docs removed)
CREATE OR REPLACE TABLE clarivate-datapipline-project.lg_jstor.lg_unwanted_doc_id AS
WITH combined_ids AS (
  SELECT id -- use stopwords to select unwanted document id's
  FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned`
WHERE LOWER(cited_title) LIKE '%untitled%'
   OR LOWER(cited_title) LIKE '%editorial%'
   OR (LOWER(title) LIKE '%foreword%' AND LOWER(cited_title) LIKE '%foreword%')
   OR (LOWER(title) LIKE 'introduction' AND LOWER(cited_title) LIKE 'introduction')
   OR (LOWER(title) LIKE 'editors note' AND LOWER(cited_title) LIKE 'editors note')
   OR (LOWER(title) LIKE 'from the editor' AND LOWER(cited_title) LIKE 'from the editor')
   OR (LOWER(title) LIKE 'preface' AND LOWER(cited_title) LIKE 'preface')
   OR (LOWER(title) LIKE 'book reviews' AND LOWER(cited_title) LIKE 'book reviews')
   OR (LOWER(title) LIKE 'editors notes' AND LOWER(cited_title) LIKE 'editors notes')
   OR LOWER(cited_title) LIKE 'editors preface'
   OR LOWER(cited_title) LIKE 'in this issue'
   OR LOWER(cited_title) LIKE 'commentary'
   OR LOWER(cited_title) LIKE '%medical%'
      OR LOWER(cited_title) LIKE '%medication%'
   OR LOWER(cited_title) LIKE 'special issue'
   OR LOWER(cited_title) LIKE 'climate change'
   OR LOWER(cited_title) LIKE 'conclusion'
   OR LOWER(cited_title) LIKE 'interview'
   OR LOWER(cited_title) LIKE 'forget me not'
   OR LOWER(cited_title) LIKE 'book review'
   OR LOWER(cited_title) LIKE 'call for papers'
   OR LOWER(cited_title) LIKE 'comment'
   OR LOWER(cited_title) LIKE 'abstracts'
   OR LOWER(cited_title) LIKE 'qa'
   OR LOWER(cited_title) LIKE 'review article'
   OR LOWER(cited_title) LIKE 'review'
   OR LOWER(cited_title) LIKE 'books in brief'
   OR LOWER(cited_title) LIKE 'reply'
   OR LOWER(cited_title) LIKE '%drug%'
      OR LOWER(cited_title) LIKE '%drugs%'
   OR LOWER(cited_title) LIKE '%pediatric%'
      OR LOWER(cited_title) LIKE '%pediatrics%'
   OR LOWER(cited_title) LIKE '%psychiatry%'
   OR LOWER(cited_title) LIKE '%clinical%'
   OR LOWER(cited_title) LIKE '%urinary%'
   OR LOWER(cited_title) LIKE '%nursing%'
      OR LOWER(cited_title) LIKE '%nurse%'
         OR LOWER(cited_title) LIKE '%nurses%'
   OR LOWER(cited_title) LIKE '%patient%'
      OR LOWER(cited_title) LIKE '%patients%'
   OR LOWER(cited_title) LIKE '%geriatrics%'
   OR LOWER(cited_title) LIKE '%biomedical%'
   OR LOWER(cited_title) LIKE '%breweries%'
      OR LOWER(cited_title) LIKE '%brewery%'
   OR LOWER(cited_title) LIKE '%disabilities%'
   OR LOWER(cited_title) LIKE '%medical%'
   OR LOWER(cited_title) LIKE '%tobacco%'
   OR LOWER(cited_title) LIKE '%glycol%'
   OR LOWER(cited_title) LIKE '%musculoskeletal%'
   OR LOWER(cited_title) LIKE '%cell%'
   OR LOWER(cited_title) LIKE '%homelessness%'
   OR LOWER(cited_title) LIKE '%urinary%'
      OR LOWER(cited_title) LIKE '%tract%'
         OR LOWER(cited_title) LIKE '%infections%'
   OR LOWER(cited_title) LIKE '%medicine%'
   OR LOWER(cited_title) LIKE '%hospitals%'
      OR LOWER(cited_title) LIKE '%hospital%'
   OR LOWER(cited_title) LIKE '%psychiatric%'
         OR LOWER(cited_title) LIKE '%psychology%'
   OR LOWER(cited_title) LIKE '%health%'
      OR LOWER(cited_title) LIKE '%ehealth%'
         OR LOWER(cited_title) LIKE '%healthseeking%'
            OR LOWER(cited_title) LIKE '%healthcare%'
               OR LOWER(cited_title) LIKE '%health care%'
   OR LOWER(cited_title) LIKE '%physicians%'
   OR LOWER(cited_title) LIKE '%medicares%'
      OR LOWER(cited_title) LIKE '%medicare%'
   OR LOWER(cited_title) LIKE '%presentation in seminars%'
   OR LOWER(cited_title) LIKE '%flu%'
   OR LOWER(cited_title) LIKE '%internet publishing%'
   OR LOWER(cited_title) LIKE '%benzodiazepine%'
   OR LOWER(cited_title) LIKE '%birth%'
   OR LOWER(cited_title) LIKE '%pharmaceuticals%'
      OR LOWER(cited_title) LIKE '%pharma%'
   OR LOWER(cited_title) LIKE '%mentally%'
   OR LOWER(cited_title) LIKE '%sleepiness%'
   OR LOWER(cited_title) LIKE '%asthma%'
      OR LOWER(cited_title) LIKE '%infection%'
   OR LOWER(cited_title) LIKE '%analgesic%'
   OR LOWER(cited_title) LIKE '%psychotropic%'
   OR LOWER(cited_title) LIKE '%pain%'
   OR LOWER(cited_title) LIKE '%alcohol%'
   OR LOWER(cited_title) LIKE '%child%'
      OR LOWER(cited_title) LIKE '%children%'
   OR LOWER(cited_title) LIKE '%illness%'
   OR LOWER(cited_title) LIKE '%telemedicine%'
   OR LOWER(cited_title) LIKE '%allergy%'
   OR LOWER(cited_title) LIKE '%occupational%'
   OR LOWER(cited_title) LIKE '%diagnosis%'
   OR LOWER(cited_title) LIKE '%adolescents%'
   OR LOWER(cited_title) LIKE '%immunization%'
   OR LOWER(cited_title) LIKE '%vaccination%'
   OR LOWER(cited_title) LIKE '%medicinal%'
   OR LOWER(cited_title) LIKE '%chemicals%'
   OR LOWER(cited_title) LIKE '%sleeping%'
   OR LOWER(cited_title) LIKE '%deaf%'
   OR LOWER(cited_title) LIKE '%smoking%'
   OR LOWER(cited_title) LIKE '%antidepressant%'
   OR LOWER(cited_title) LIKE '%endoflife%'
   OR LOWER(cited_title) LIKE '%care%'
)
SELECT DISTINCT id
FROM combined_ids;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- Check matches in lg_articlemeta_jstor_cleaned
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned`
WHERE id IN (SELECT id FROM `clarivate-datapipline-project.lg_jstor.lg_unwanted_doc_id`);

-- Check matches in all_ngrams_tokenized_update
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update`
WHERE articleid IN (SELECT id FROM `clarivate-datapipline-project.lg_jstor.lg_unwanted_doc_id`);


-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- Delete from lg_articlemeta_jstor_cleaned
DELETE FROM `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned`
WHERE id IN (SELECT id FROM `clarivate-datapipline-project.lg_jstor.lg_unwanted_doc_id`);

-- Delete from all_ngrams_tokenized_update
DELETE FROM `clarivate-datapipline-project.lg_jstor.all_ngrams_tokenized_update`
WHERE articleid IN (SELECT id FROM `clarivate-datapipline-project.lg_jstor.lg_unwanted_doc_id`);

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-- we have a NULL values when wos_address do not contain any records about the wos id.
-- we will set country= 'unknown' for these records (7941 records affected from 187111 documents in total)

UPDATE `clarivate-datapipline-project.lg_jstor.lg_articlemeta_jstor_cleaned`
SET country = 'unknown'
WHERE country IS NULL;