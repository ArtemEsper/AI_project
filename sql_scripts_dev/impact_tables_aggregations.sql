-- In this file we are creating the aggregation tables needed to calculate impact of the countries as
-- agents on the local government topics.

-- %%%%%%%%%%%%%%%%%%%%%%%%%  table with country level aggregation  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- 0) Drop the table if it already exists
DROP TABLE IF EXISTS docs_by_country_lg;

-- 1) Create the new table from your aggregated results
CREATE TABLE docs_by_country_lg AS
SELECT
  country,
  COUNT(DISTINCT jstor_id)                               AS total_by_country,
  ( (SELECT COUNT(DISTINCT jstor_id) FROM lg_articleconcepts)
    - COUNT(DISTINCT jstor_id)
  )                                                      AS total_no_country
FROM lg_articleconcepts
WHERE country IS NOT NULL    -- optional: skip NULL countries
GROUP BY country;

-- %%%%%%%%%%%%%%%%%%%%%%%%%  table with publisher level aggregation  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-- 0) Drop the table if it already exists
DROP TABLE IF EXISTS docs_by_publisher_lg;

CREATE TABLE docs_by_publisher_lg AS
SELECT
  publisher_abbreviation,
  COUNT(DISTINCT jstor_id)                               AS total_by_publisher,
  ( (SELECT COUNT(DISTINCT jstor_id) FROM lg_articleconcepts)
    - COUNT(DISTINCT jstor_id)
  )                                                      AS total_no_publisher
FROM lg_articleconcepts
WHERE lg_articleconcepts.publisher_abbreviation IS NOT NULL    -- optional: skip NULL countries
GROUP BY publisher_abbreviation;

-- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% table with continent level aggregation %%%%%%%%%%%%%%%%%%%%%%%%%%%%
DROP TABLE IF EXISTS docs_by_continent_lg;

CREATE TABLE docs_by_continent_lg AS
SELECT
  continent,
  COUNT(DISTINCT jstor_id) AS total_by_continent,
  (
    (SELECT COUNT(DISTINCT jstor_id) FROM lg_articleconcepts)
    - COUNT(DISTINCT jstor_id)
  ) AS total_no_continent
FROM lg_articleconcepts
WHERE lg_articleconcepts.continent IS NOT NULL  -- optional: skip NULL continents
GROUP BY continent;
