-- create a publisher_lookup table with abbreviations for publishers titles

CREATE TABLE publisher_lookup (
    publisher VARCHAR(512),
    abbreviation VARCHAR(255)
);

DROP TABLE publisher_lookup;

DELETE FROM publisher_lookup
WHERE publisher = 'Publisher';

ALTER TABLE lg_articleconcepts
drop COLUMN publisher_abbreviation;

LOAD DATA LOCAL INFILE '/Users/macbook/Documents/GitHub/international_sequrity_jstor/data/publishers/publisher_abbreviations_merged.csv'
INTO TABLE publisher_lookup
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS (publisher, abbreviation);

ALTER TABLE lg_articleconcepts
ADD COLUMN publisher_abbreviation VARCHAR(255);

UPDATE lg_articleconcepts AS a
SET a.publisher_abbreviation = (
  SELECT l.abbreviation
  FROM publisher_lookup AS l
  WHERE LOWER(l.publisher) = LOWER(a.publisher)
  LIMIT 1
)
WHERE EXISTS (
  SELECT 1
  FROM publisher_lookup AS l
  WHERE LOWER(l.publisher) = LOWER(a.publisher)
);

DELETE FROM lg_articleconcepts
WHERE publisher = 'Publisher';


