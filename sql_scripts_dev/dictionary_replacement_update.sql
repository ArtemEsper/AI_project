-- here we implement several updates to the prod table dictionary

-- use the selection of relevant lines as

SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%service%';

-- update the table
UPDATE lg_articleconcepts
SET
  ngram = CASE
    WHEN ngram     = 'public services'  AND conceptid = 'SB-122' THEN 'public service'
    WHEN ngram     = 'social services'  AND conceptid = 'SB_150' THEN 'social service'
    WHEN ngram     = 'social service provision'  AND conceptid = 'ST_349' THEN 'social service delivery'
    WHEN ngram     = 'social service providers'  AND conceptid = 'ST_348' THEN 'public service providers'
    WHEN ngram     = 'federal civil service'  AND conceptid = 'ST_99' THEN 'federal public service'
    WHEN ngram     = 'public service provision'  AND conceptid = 'ST_301' THEN 'social service delivery'
    WHEN ngram     = 'civil service commission'  AND conceptid = 'ST_24' THEN 'public service commission'
    WHEN ngram     = 'public service broadcaster'  AND conceptid = 'ST_289' THEN 'public service broadcasters'
    WHEN ngram     = 'local service provision'  AND conceptid = 'ST_207' THEN 'local service delivery'
    WHEN ngram     = 'senior civil service'  AND conceptid = 'ST_323' THEN 'senior public service'
    WHEN ngram     = 'public service contracts'  AND conceptid = 'ST_293' THEN 'public service agreements'
    WHEN ngram     = 'civil service employees'  AND conceptid = 'ST_25' THEN 'public service employees'
      WHEN ngram     = 'public service employment'  AND conceptid = 'ST_296' THEN 'public service employees'
      WHEN ngram     = 'public employment service'  AND conceptid = 'ST_272' THEN 'public service employees'
    WHEN ngram     = 'civil service reforms'  AND conceptid = 'ST_31' THEN 'civil service reform'
    WHEN ngram     = 'civil service examinations'  AND conceptid = 'ST_27' THEN 'civil service examination'
    WHEN ngram     = 'government service provision'  AND conceptid = 'ST_109' THEN 'government service delivery'
    WHEN ngram     = 'effective service delivery'  AND conceptid = 'ST_69' THEN 'efficient service delivery'
    WHEN ngram     = 'improved service delivery'  AND conceptid = 'ST_122' THEN 'improve service delivery'
    WHEN ngram     = 'public service commissioner'  AND conceptid = 'ST_292' THEN 'public service commission'
    WHEN ngram     = 'state civil service'  AND conceptid = 'ST_362' THEN 'national civil service'
    ELSE ngram
  END,
  conceptid = CASE
    WHEN ngram     = 'public services'  AND conceptid = 'SB-122' THEN 'SB-121'
    WHEN ngram     = 'social services'  AND conceptid = 'SB_150' THEN 'SB_149'
    WHEN ngram     = 'social service provision'  AND conceptid = 'ST_349' THEN 'ST_347'
    WHEN ngram     = 'social service providers'  AND conceptid = 'ST_348' THEN 'ST_300'
    WHEN ngram     = 'federal civil service'  AND conceptid = 'ST_99' THEN 'ST_101'
    WHEN ngram     = 'public service provision'  AND conceptid = 'ST_301' THEN 'ST_347'
    WHEN ngram     = 'civil service commission'  AND conceptid = 'ST_24' THEN 'ST_291'
    WHEN ngram     = 'public service broadcaster'  AND conceptid = 'ST_289' THEN 'ST_290'
    WHEN ngram     = 'local service provision'  AND conceptid = 'ST_207' THEN 'ST_205'
    WHEN ngram     = 'senior civil service'  AND conceptid = 'ST_323' THEN 'ST_326'
    WHEN ngram     = 'public service contracts'  AND conceptid = 'ST_293' THEN 'ST_287'
    WHEN ngram     = 'civil service employees'  AND conceptid = 'ST_25' THEN 'ST_295'
      WHEN ngram     = 'public service employment'  AND conceptid = 'ST_296' THEN 'ST_295'
      WHEN ngram     = 'public employment service'  AND conceptid = 'ST_272' THEN 'ST_295'
    WHEN ngram     = 'civil service reforms'  AND conceptid = 'ST_31' THEN 'ST_30'
    WHEN ngram     = 'civil service examinations'  AND conceptid = 'ST_27' THEN 'ST_26'
    WHEN ngram     = 'government service provision'  AND conceptid = 'ST_109' THEN 'ST_108'
    WHEN ngram     = 'effective service delivery'  AND conceptid = 'ST_69' THEN 'ST_70'
    WHEN ngram     = 'improved service delivery'  AND conceptid = 'ST_122' THEN 'ST_121'
    WHEN ngram     = 'public service commissioner'  AND conceptid = 'ST_292' THEN 'ST_291'
    WHEN ngram     = 'state civil service'  AND conceptid = 'ST_362' THEN 'ST_219'
    ELSE conceptid
  END
WHERE
  (ngram = 'public services'  AND conceptid = 'SB-122')
  OR
  (ngram = 'social services'  AND conceptid = 'SB_150')
  OR
  (ngram = 'social service provision'  AND conceptid = 'ST_349')
  OR
  (ngram = 'social service providers'  AND conceptid = 'ST_348')
  OR
  (ngram = 'federal civil service'  AND conceptid = 'ST_99')
  OR
  (ngram = 'public service provision'  AND conceptid = 'ST_301')
  OR
  (ngram = 'civil service commission'  AND conceptid = 'ST_24')
  OR
  (ngram = 'public service broadcaster'  AND conceptid = 'ST_289')
  OR
  (ngram = 'local service provision'  AND conceptid = 'ST_207')
  OR
  (ngram = 'senior civil service'  AND conceptid = 'ST_323')
  OR
  (ngram = 'public service contracts'  AND conceptid = 'ST_293')
  OR
  (ngram = 'civil service employees'  AND conceptid = 'ST_25')
  OR
  (ngram = 'civil service reforms'  AND conceptid = 'ST_31')
  OR
  (ngram = 'government service provision'  AND conceptid = 'ST_109')
  OR
  (ngram = 'effective service delivery'  AND conceptid = 'ST_69')
  OR
  (ngram = 'improved service delivery'  AND conceptid = 'ST_122')
  OR
  (ngram = 'public service employment'  AND conceptid = 'ST_296')
  OR
  (ngram = 'public employment service'  AND conceptid = 'ST_272')
  OR
  (ngram = 'state civil service'  AND conceptid = 'ST_362');

-- and followup since id's are not changed correctly
UPDATE lg_articleconcepts
SET
  ngram     = 'civil service examinations',
  conceptid = 'ST_27'
WHERE
  ngram     = 'civil service examination'
  AND conceptid = 'ST_26';

UPDATE lg_articleconcepts
SET conceptid = 'ST_30'
WHERE
  ngram     = 'civil service reform'
  AND conceptid = 'ST_31';

UPDATE lg_articleconcepts
SET conceptid = 'ST_69'
WHERE
  ngram     = 'efficient service delivery'
  AND conceptid = 'ST_70';

UPDATE lg_articleconcepts
SET conceptid = 'ST_101'
WHERE
  ngram     = 'federal public service'
  AND conceptid = 'ST_99';

UPDATE lg_articleconcepts
SET conceptid = 'ST_108'
WHERE
  ngram     = 'government service delivery'
  AND conceptid = 'ST_109';


UPDATE lg_articleconcepts
SET conceptid = 'ST_122'
WHERE
  ngram     = 'improve service delivery'
  AND conceptid = 'ST_121';

UPDATE lg_articleconcepts
SET conceptid = 'ST_207'
WHERE
  ngram     = 'local service delivery'
  AND conceptid = 'ST_205';

UPDATE lg_articleconcepts
SET conceptid = 'ST_362'
WHERE
  ngram     = 'national civil service'
  AND conceptid = 'ST_219';

UPDATE lg_articleconcepts
SET conceptid = 'ST_287'
WHERE
  ngram     = 'public service agreements'
  AND conceptid = 'ST_293';

UPDATE lg_articleconcepts
SET conceptid = 'ST_290'
WHERE
  ngram     = 'public service broadcasters'
  AND conceptid = 'ST_289';

UPDATE lg_articleconcepts
SET conceptid = 'ST_291'
WHERE
  ngram     = 'public service commission'
  AND conceptid = 'ST_24';

UPDATE lg_articleconcepts
SET conceptid = 'ST_296'
WHERE
  (ngram     = 'public service employees' AND conceptid = 'ST_295')
  OR
    (ngram     = 'public service employees' AND conceptid = 'ST_25')
  OR
    (ngram     = 'public service employees' AND conceptid = 'ST_272');

UPDATE lg_articleconcepts
SET conceptid = 'ST_300'
WHERE
  ngram     = 'public service providers'
  AND conceptid = 'ST_348';

UPDATE lg_articleconcepts
SET conceptid = 'ST_323'
WHERE
  ngram     = 'senior public service'
  AND conceptid = 'ST_326';

UPDATE lg_articleconcepts
SET conceptid = 'SB_150'
WHERE
  ngram     = 'social service'
  AND conceptid = 'SB_149';

UPDATE lg_articleconcepts
SET conceptid = 'ST_347'
WHERE
  (ngram     = 'social service delivery'  AND conceptid = 'ST_349')
  OR
    (ngram     = 'social service delivery' AND conceptid = 'ST_301');

-- granular changes
UPDATE lg_articleconcepts
SET
  ngram     = 'public service',
  conceptid = 'SB_121'
WHERE
  ngram     = 'public services'
  AND conceptid = 'SB_122';

UPDATE lg_articleconcepts
SET
  ngram     = 'public service commission',
  conceptid = 'ST_291'
WHERE
  ngram     = 'public service commissioner'
  AND conceptid = 'ST_292';

UPDATE lg_articleconcepts
SET
  ngram     = 'public service reform',
  conceptid = 'ST_302'
WHERE
  ngram     = 'civil service reform'
  AND conceptid = 'ST_30';

UPDATE lg_articleconcepts
SET
  ngram     = 'public service delivery',
  conceptid = 'ST_294'
WHERE
  ngram     = 'social service delivery'
  AND conceptid = 'ST_347';

UPDATE lg_articleconcepts
SET
  ngram     = 'public service',
  conceptid = 'SB_121'
WHERE
  ngram     = 'social service'
  AND conceptid = 'SB_150';

-- -

UPDATE lg_articleconcepts
SET
  ngram     = 'public service',
  conceptid = 'SB_121'
WHERE
  ngram     = 'civil service'
  AND conceptid = 'SB_16';


UPDATE lg_articleconcepts
SET
  ngram     = 'public service improvement',
  conceptid = 'ST_297'
WHERE
  ngram     = 'improve service delivery'
  AND conceptid = 'ST_122';

-- combined query with fixed logic (not tested)

START TRANSACTION;

UPDATE lg_articleconcepts AS t
JOIN (
  SELECT 'civil service'               AS old_ngram,        'SB_16'   AS old_cid, 'public service'               AS new_ngram, 'SB-121' AS new_cid
  UNION ALL
  SELECT 'civil service commission',   'ST_24',            'public service commission',  'ST_291'
  UNION ALL
  SELECT 'civil service employees',    'ST_25',            'public service employees',   'ST_296'
  UNION ALL
  SELECT 'civil service examination',  'ST_26',            'civil service examinations', 'ST_27'
  UNION ALL
  SELECT 'civil service reform',       'ST_30',            'public service reform',      'ST_302'
  UNION ALL
  SELECT 'civil service reforms',      'ST_31',            'public service reform',      'ST_302'
  UNION ALL
  SELECT 'effective service delivery','ST_69',            'efficient service delivery', 'ST_69'
  UNION ALL
  SELECT 'efficient service delivery','ST_70',            'efficient service delivery', 'ST_69'
  UNION ALL
  SELECT 'federal civil service',      'ST_99',            'federal public service',     'ST_101'
  UNION ALL
  SELECT 'government service provision','ST_109',         'government service delivery','ST_108'
  UNION ALL
  SELECT 'improved service delivery', 'ST_122',           'public service improvement', 'ST_297'
  UNION ALL
  SELECT 'local service delivery',    'ST_205',           'local service delivery',     'ST_207'
  UNION ALL
  SELECT 'local service provision',   'ST_207',           'local service delivery',     'ST_207'
  UNION ALL
  SELECT 'national civil service',    'ST_219',           'national civil service',     'ST_362'
  UNION ALL
  SELECT 'public employment service', 'ST_272',           'public service employees',   'ST_296'
  UNION ALL
  SELECT 'public service broadcaster','ST_289',           'public service broadcasters','ST_290'
  UNION ALL
  SELECT 'public service commissioner','ST_292',          'public service commission',  'ST_291'
  UNION ALL
  SELECT 'public service contracts',  'ST_293',           'public service agreements',  'ST_287'
  UNION ALL
  SELECT 'public service employment','ST_296',           'public service employees',   'ST_296'
  UNION ALL
  SELECT 'public service provision',  'ST_301',           'public service delivery',    'ST_294'
  UNION ALL
  SELECT 'public services',           'SB-122',           'public service',            'SB-121'
  UNION ALL
  SELECT 'public service broadcaster','ST_289',           'public service broadcasters','ST_290'
  UNION ALL
  SELECT 'senior civil service',      'ST_323',           'senior public service',     'ST_323'
  UNION ALL
  SELECT 'social service',            'SB_149',           'public service',            'SB-121'
  UNION ALL
  SELECT 'social service delivery',   'ST_347',           'public service delivery',   'ST_294'
  UNION ALL
  SELECT 'social service provision',  'ST_349',           'public service delivery',   'ST_294'
  UNION ALL
  SELECT 'social service providers',  'ST_348',           'public service providers',  'ST_300'
  UNION ALL
  SELECT 'social services',           'SB_150',           'public service',            'SB-121'
  UNION ALL
  SELECT 'state civil service',       'ST_362',           'national civil service',    'ST_362'
) AS m
  ON t.ngram     = m.old_ngram
 AND t.conceptid = m.old_cid
SET
  t.ngram     = m.new_ngram,
  t.conceptid = m.new_cid
;

-- use another selection for 'reform' variations
SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%reform%';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government reform',
  conceptid = 'ST_184'
WHERE
  ngram     = 'local government reforms'
  AND conceptid = 'ST_185';


UPDATE lg_articleconcepts
SET
  ngram     = 'public administration reform',
  conceptid = 'ST_267'
WHERE
  ngram     = 'public administration reforms'
  AND conceptid = 'ST_268';


-- search for 'spending' and 'expenditure'
SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%pend%';

UPDATE lg_articleconcepts
SET
  ngram     = 'government spending multipliers',
  conceptid = 'ST_111'
WHERE
  ngram     = 'government spending multiplier'
  AND conceptid = 'ST_110';

UPDATE lg_articleconcepts
SET
  ngram     = 'independent regulatory agencies',
  conceptid = 'ST_125'
WHERE
  ngram     = 'independent regulatory commissions'
  AND conceptid = 'ST_126';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government spending',
  conceptid = 'ST_189'
WHERE
  (ngram     = 'local government expenditure' AND conceptid = 'ST_170')
   OR
  (ngram     = 'local government expenditures' AND conceptid = 'ST_171');


-- search for 'government' variations

SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%govern%';


UPDATE lg_articleconcepts
SET
  ngram     = 'central government policy',
  conceptid = 'ST_18'
WHERE
  ngram     = 'central government policies'
  AND conceptid = 'ST_17';

UPDATE lg_articleconcepts
SET
  ngram     = 'democratically elected government',
  conceptid = 'ST_58'
WHERE
  ngram     = 'democratically elected governments'
  AND conceptid = 'ST_59';

UPDATE lg_articleconcepts
SET
  ngram     = 'governance structure',
  conceptid = 'SB_43'
WHERE
  ngram     = 'governance structures'
  AND conceptid = 'SB_44';

UPDATE lg_articleconcepts
SET
  ngram     = 'state government',
  conceptid = 'SB_153'
WHERE
  ngram     = 'state governments'
  AND conceptid = 'SB_154';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government structure',
  conceptid = 'ST_190'
WHERE
  ngram     = 'local government structures'
  AND conceptid = 'ST_191';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government officials',
  conceptid = 'ST_180'
WHERE
  ngram     = 'local government official'
  AND conceptid = 'ST_179';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government council',
  conceptid = 'ST_165'
WHERE
  ngram     = 'local government councils'
  AND conceptid = 'ST_166';

UPDATE lg_articleconcepts
SET
  ngram     = 'local governments',
  conceptid = 'SBN_001'
WHERE
  ngram     = 'local govern ments'
  AND conceptid = 'ST_154';

UPDATE lg_articleconcepts
SET
  ngram     = 'local government agencies',
  conceptid = 'ST_158'
WHERE
  (ngram     = 'local government authorities' AND conceptid = 'ST_160')
   OR
  (ngram     = 'local government entities' AND conceptid = 'ST_169')
   OR
  (ngram     = 'local government units' AND conceptid = 'ST_192');

UPDATE lg_articleconcepts
SET
  ngram     = 'local government bodies',
  conceptid = 'ST_162'
WHERE
  ngram     = 'local governing bodies' AND conceptid = 'ST_156';


UPDATE lg_articleconcepts
SET
  ngram     = 'central government spending',
  conceptid = 'ST_12'
WHERE
  ngram     = 'central government expenditure'
  AND conceptid = 'ST_12';

-- check for variations of 'intermunicipal' TODO: add these from raw tables
SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%intermunicipal%';

-- check for variations of 'cooperation' - 'collaboration' TODO: add these from raw tables
SELECT distinct conceptid, ngram
FROM lg_articleconcepts
WHERE ngram LIKE '%collaboration%';


-- %%%%%%%%%%%%%%%%%%%%%
-- The operation above creates an duplicates in the final table
-- we detect them using

SELECT distinct dup.conceptid FROM(
SELECT *
FROM (
  SELECT
    *,
    COUNT(*) OVER (PARTITION BY conceptid, jstor_id) AS occurrences
  FROM lg_articleconcepts
) AS t
WHERE occurrences > 1
ORDER BY conceptid, jstor_id) AS dup;

-- we now tabe a sum over totaltf for duplicated entries with distinct conceptid

WITH cte AS (
  SELECT
    id,
    ROW_NUMBER() OVER (
      PARTITION BY conceptid, jstor_id
      ORDER BY id
    ) AS rn,
    SUM(totaltf) OVER (
      PARTITION BY conceptid, jstor_id
    ) AS sum_tf
  FROM lg_articleconcepts
  WHERE conceptid IN (
    'ST_189',
    'ST_190',
    'ST_207',
    'ST_267',
    'ST_27',
    'ST_290',
    'ST_291',
    'ST_294',
    'ST_296',
    'ST_297',
    'ST_302',
    'ST_323',
    'ST_362',
    'ST_58',
    'ST_69'
  )
)
UPDATE lg_articleconcepts AS t
JOIN cte AS c
  ON t.id = c.id
SET
  t.totaltf = c.sum_tf
WHERE
  c.rn = 1;


WITH cte AS (
  SELECT
    id,
    ROW_NUMBER() OVER (
      PARTITION BY conceptid, jstor_id
      ORDER BY id
    ) AS rn
  FROM lg_articleconcepts
  WHERE conceptid IN (
    'ST_189',
    'ST_190',
    'ST_207',
    'ST_267',
    'ST_27',
    'ST_290',
    'ST_291',
    'ST_294',
    'ST_296',
    'ST_297',
    'ST_302',
    'ST_323',
    'ST_362',
    'ST_58',
    'ST_69'
  )
)
DELETE t
FROM lg_articleconcepts AS t
JOIN cte AS c
  ON t.id = c.id
WHERE
  c.rn > 1;

