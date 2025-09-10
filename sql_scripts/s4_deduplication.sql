-- ANALYSIS
-- The main goal of this step is to identify and delete duplicated entries in 'meta' and ngrams tables.
-- We also will keep only those documents that have an authorship i.e. 'creator' fields is not NULL.

-- Step 0
-- check for the unique id in 'meta_raw' table
-- If total_rows == distinct_ids, every row has a unique id (we have only unique id).
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS distinct_ids
FROM 'clarivate-datapipline-project.lg_jstor.meta_raw';

-- Step 1
-- In 'meta_raw' table we group by title, publicationYear, and creator. Within each group, we can pick one
-- “primary” id to keep (for example, the lexicographically smallest, or earliest, or whichever rule).
-- The other ids in that group become “duplicate” – we want to remove them from the n-gram tables.
-- We select documents with authorship only.
WITH duplicates AS (
  SELECT
    title,
    publicationYear,
    docType,
    creator,
    -- "keep_id" is the single ID you will keep
    ARRAY_AGG(id ORDER BY id LIMIT 1) AS keep_id,
    -- "other_ids" are the remaining IDs (duplicates)
    ARRAY_AGG(id ORDER BY id)[OFFSET(1)] AS other_ids,
    COUNT(*) AS cnt
  FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
  WHERE creator IS NOT NULL
  GROUP BY title, publicationYear, docType, creator
  HAVING COUNT(*) > 1
)
SELECT
  title,
  publicationYear,
  docType,
  creator,
  keep_id[SAFE_OFFSET(0)] AS keep_id,
  other_ids AS duplicates,
  cnt
FROM duplicates;

-- Step 2: Remove duplicate ids from ngram tables (unigrams_raw, bigrams_raw, trigrams_raw).
-- Step 3: Remove duplicates from meta_raw itself.

--########################################################################################################
-- EXECUTION
-- Step 1 Recap: Identify duplicates & store them
-- This picks a single 'keep_id' per group and gathers the rest in 'other_ids'
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.duplicate_ids` AS
WITH duplicates AS (
  SELECT
    title,
    publicationYear,
    docType,
    creator,
    -- All IDs in ascending order
    ARRAY_AGG(id ORDER BY id) AS all_ids,
    COUNT(*) AS cnt
  FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
  WHERE creator IS NOT NULL
  GROUP BY title, publicationYear, docType, creator
  HAVING COUNT(*) > 1
)
SELECT DISTINCT duplicate_id
FROM duplicates,
-- Re-UNNEST all_ids, skipping the first element
UNNEST(
  (SELECT ARRAY_AGG(x)
     FROM UNNEST(duplicates.all_ids) x WITH OFFSET pos
     WHERE pos > 0)
) AS duplicate_id
WHERE duplicate_id IS NOT NULL;

-- add to duplicated those 'id's where creator is not known
INSERT INTO `clarivate-datapipline-project.lg_jstor.duplicate_ids`
SELECT DISTINCT id AS duplicate_id
FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
WHERE creator IS NULL;

-- use the query to detect the most frequent titles in the documents to identify the unwanted id's and possible
-- additional duplicates
INSERT INTO `clarivate-datapipline-project.lg_jstor.duplicate_ids`
SELECT DISTINCT id AS duplicate_id
FROM (SELECT DISTINCT
  id
FROM
  `clarivate-datapipline-project.lg_jstor.meta_deduplicated`
WHERE
  LOWER(title) IN (
    SELECT
      LOWER(title)
    FROM
      `clarivate-datapipline-project.lg_jstor.meta_deduplicated`
    GROUP BY
      LOWER(title)
    HAVING
      COUNT(*) > 2
  )
ORDER BY
  id);


-- add to the duplicated id's table the entries identified from the unwanted titles selected from above
INSERT INTO `clarivate-datapipline-project.lg_jstor.duplicate_ids`
SELECT DISTINCT id AS duplicate_id
FROM (SELECT id
  FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
WHERE LOWER(title) LIKE 'acknowledgments'
   OR LOWER(title) LIKE 'acknowledgments:'
   OR LOWER(title) LIKE 'epilogue'
      OR LOWER(title) LIKE 'epilogue:'
   OR LOWER(title) LIKE 'preface'
   OR LOWER(title) LIKE '%introduction%'
   OR LOWER(title) LIKE 'preface and acknowledgements'
   OR LOWER(title) LIKE '%conclusion%'
   OR LOWER(title) LIKE 'abbreviations and acronyms'
   OR LOWER(title) LIKE 'bibliography'
   OR LOWER(title) LIKE 'list of acronyms'
   OR LOWER(title) LIKE 'figures'
   OR LOWER(title) LIKE 'index'
   OR LOWER(title) LIKE 'back matter'
   OR LOWER(title) LIKE 'review article'
   OR LOWER(title) LIKE 'afterword:'
   OR LOWER(title) LIKE 'afterword'
   OR LOWER(title) LIKE 'front matter'
   OR LOWER(title) LIKE 'acknowledgements'
   OR LOWER(title) LIKE 'resources'
   OR LOWER(title) LIKE 'health care'
   OR LOWER(title) LIKE 'contributors'
   OR LOWER(title) LIKE 'discussion'
   OR LOWER(title) LIKE 'abbreviations'
   OR LOWER(title) LIKE '%table%'
   OR LOWER(title) LIKE 'list of abbreviations and acronyms'
   OR LOWER(title) LIKE 'about the author'
   OR LOWER(title) LIKE 'author biographies'
   OR LOWER(title) LIKE 'acronyms and abbreviations'
   OR LOWER(title) LIKE 'list of contributors'
   OR LOWER(title) LIKE '%appendix%'
   OR LOWER(title) LIKE 'conclusions'
   OR LOWER(title) LIKE 'conclusions:'
   OR LOWER(title) LIKE 'overview'
   OR LOWER(title) LIKE 'review'
   OR LOWER(title) LIKE 'list of figures'
   OR LOWER(title) LIKE 'references'
   OR LOWER(title) LIKE 'governance'
   OR LOWER(title) LIKE 'illustrations'
   OR LOWER(title) LIKE '[illustrations]'
   OR LOWER(title) LIKE 'summary'
   OR LOWER(title) LIKE 'further reading'
   OR LOWER(title) LIKE 'recommendations'
   OR LOWER(title) LIKE 'victoria'
   OR LOWER(title) LIKE 'conclusion and recommendations'
   OR LOWER(title) LIKE 'about the authors'
   OR LOWER(title) LIKE 'prologue'
      OR LOWER(title) LIKE 'prologue:'
   OR LOWER(title) LIKE 'biographies'
   OR LOWER(title) LIKE 'list of abbreviations'
   OR LOWER(title) LIKE '%chapter%'
   OR LOWER(title) LIKE 'foreword'
      OR LOWER(title) LIKE 'foreword:'
   OR LOWER(title) LIKE 'postscript'
   OR LOWER(title) LIKE 'japan'
   OR LOWER(title) LIKE 'acronyms'
   OR LOWER(title) LIKE 'list of maps'
   OR LOWER(title) LIKE 'list of illustrations'
   OR LOWER(title) LIKE 'notes on contributors'
   OR LOWER(title) LIKE 'abstract'
   OR LOWER(title) LIKE 'manuscript sources'
   OR LOWER(title) LIKE 'photographs'
   OR LOWER(title) LIKE 'volume information'
   OR LOWER(title) LIKE 'publications received'
   OR LOWER(title) LIKE 'academic entrepreneurship'
   OR LOWER(title) LIKE 'from the editor'
   OR LOWER(title) LIKE 'letter'
   OR LOWER(title) LIKE '%editor%'
   OR LOWER(title) LIKE 'untitled'
   OR LOWER(title) LIKE '%corner'
   OR LOWER(title) LIKE 'annual report'
   OR LOWER(title) LIKE 'erratum'
   OR LOWER(title) LIKE 'editorial'
   OR LOWER(title) LIKE 'reviews'
   OR LOWER(title) LIKE 'recent publications'
   OR LOWER(title) LIKE 'full circle'
   OR LOWER(title) LIKE 'books received'
   OR LOWER(title) LIKE 'editorial note'
   OR LOWER(title) LIKE 'title page'
   OR LOWER(title) LIKE 'back cover'
   OR LOWER(title) LIKE 'cover'
   OR LOWER(title) LIKE 'contents'
   OR LOWER(title) LIKE 'appendices'
   OR LOWER(title) LIKE 'list of acronyms and abbreviations'
   OR LOWER(title) LIKE 'endnotes'
   OR LOWER(title) LIKE '1'
   OR LOWER(title) LIKE '2'
   OR LOWER(title) LIKE '3'
   OR LOWER(title) LIKE '4'
   OR LOWER(title) LIKE '5'
   OR LOWER(title) LIKE '6'
   OR LOWER(title) LIKE '7'
   OR LOWER(title) LIKE '9'
   OR LOWER(title) LIKE '10'
   OR LOWER(title) LIKE '%introduction%'
   OR LOWER(title) LIKE 'methodology'
   OR LOWER(title) LIKE 'executive summary'
   OR LOWER(title) LIKE 'biographical information'
   OR LOWER(title) LIKE 'title page, copyright'
   OR LOWER(title) LIKE '%author%'
      OR LOWER(title) LIKE '%note%'
   OR LOWER(title) LIKE 'annex'
   OR LOWER(title) LIKE 'reference list'
   OR LOWER(title) LIKE 'end notes'
   OR LOWER(title) LIKE 'table of statutes'
   OR LOWER(title) LIKE 'preface to the first edition'
   OR LOWER(title) LIKE '%editor%'
   OR LOWER(title) LIKE 'about the contributors'
   OR LOWER(title) LIKE 'authors'
   OR LOWER(title) LIKE 'front cover'
   OR LOWER(title) LIKE 'sources'
   OR LOWER(title) LIKE '%copyright%'
   OR LOWER(title) LIKE '%annex%'
   OR LOWER(title) LIKE 'list of tables and figures'
   OR LOWER(title) LIKE 'preface to the second edition'
   OR LOWER(title) LIKE 'from the president'
   OR LOWER(title) LIKE 'book reviews'
);


-- Step 2 and 3. We create a new tables with no duplicates.
-- Create meta_deduplicated from meta_raw
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.meta_deduplicated` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
WHERE id NOT IN (
  SELECT duplicate_id FROM `clarivate-datapipline-project.lg_jstor.duplicate_ids`
);

-- we still have entries with duplicated titles. We will delete single id in each group
INSERT INTO `clarivate-datapipline-project.lg_jstor.duplicate_ids` (duplicate_id)
SELECT id
FROM (
  SELECT
    id,
    ROW_NUMBER() OVER (
      PARTITION BY LOWER(title)     -- group by case-insensitive title
      ORDER BY id                   -- sort within each group
    ) AS rn
  FROM
    `clarivate-datapipline-project.lg_jstor.meta_deduplicated`
)
WHERE rn = 2;

-- repeat the query to delete entries from the updated 'duplicate_ids' table
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.meta_deduplicated` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.meta_raw`
WHERE id NOT IN (
  SELECT duplicate_id FROM `clarivate-datapipline-project.lg_jstor.duplicate_ids`
);



-- Create unigrams_deduplicated from unigrams_raw
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.unigrams_deduplicated` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.unigrams_raw`
WHERE id NOT IN (
  SELECT duplicate_id FROM `clarivate-datapipline-project.lg_jstor.duplicate_ids`
);

-- Create bigrams_deduplicated from bigrams_raw
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.bigrams_deduplicated` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.bigrams_raw`
WHERE id NOT IN (
  SELECT duplicate_id FROM `clarivate-datapipline-project.lg_jstor.duplicate_ids`
);

-- Create trigrams_deduplicated from trigrams_raw
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.trigrams_deduplicated` AS
SELECT *
FROM `clarivate-datapipline-project.lg_jstor.trigrams_raw`
WHERE id NOT IN (
  SELECT duplicate_id FROM `clarivate-datapipline-project.lg_jstor.duplicate_ids`
);

