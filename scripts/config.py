# config.py

# #"/Volumes/X9Pro/JSTOR/AI/meta"
# "/Volumes/X9Pro/JSTOR/AI/cleaned/meta"
RAW_META_DATA_PATH = "/Volumes/X9Pro/JSTOR/AI/raw/meta"
CLEANED_META_DATA_PATH = "/Volumes/X9Pro/JSTOR/AI/cleaned/meta"

# "/Users/macbook/Documents/GitHub/AI_project/data/raw_data"
# "/Users/macbook/Documents/GitHub/AI_project/data/cleaned_data"
RAW_DATA_PATH = "/Volumes/X9Pro/JSTOR/AI/raw/bigrams"
CLEANED_DATA_PATH = "/Volumes/X9Pro/JSTOR/AI/cleaned/bigrams_cleaned"

CLEANED_DATA_PATH_ROOT = "/Volumes/X9Pro/JSTOR/AI/cleaned"

# Google Cloud Storage bucket name
BUCKET_NAME = "ai-data-csv"

# BigQuery dataset and table names
PROJECT_ID = "clarivate-datapipline-project"
DATASET_ID = "ai_jstor"

# BigQuery tables cleaning
DEDUPLICATION_SQL ="/Users/macbook/Documents/GitHub/AI_project/sql_scripts/s4_deduplication.sql"

UNIGRAMS_DD_TABLE = "unigrams_deduplicated"
BIGRAMS_DD_TABLE = "bigrams_deduplicated"
TRIGRAMS_DD_TABLE = "trigrams_deduplicated"

UNIGRAMS_CLEANED_TABLE = "unigrams_cleaned"
BIGRAMS_CLEANED_TABLE = "bigrams_cleaned"
TRIGRAMS_CLEANED_TABLE = "trigrams_cleaned"

PUBLISHER_LOOKUP = "/Users/macbook/Documents/GitHub/international_sequrity_jstor/data/publishers/publisher_abbreviations_merged.csv"
# MySQL connection settings
DB_CONFIG = {
    "host": "127.0.0.1",             # Connect to local proxy
    "port": 3306,                    # Proxy port
    "user": "root",       # MySQL username (Cloud SQL)
    "password": "your_password",     # MySQL password (Cloud SQL)
    "database": "your_database_name",
    "local_infile": 1                # Required for LOAD DATA LOCAL INFILE
}
