import pymysql
from config import PUBLISHER_LOOKUP, DB_CONFIG

# SQL to create the table
CREATE_TABLE_SQL = """
CREATE TABLE IF NOT EXISTS publisher_lookup (
    publisher VARCHAR(512),
    abbreviation VARCHAR(255)
);
"""

# SQL to load CSV into the table
LOAD_CSV_SQL = f"""
LOAD DATA LOCAL INFILE %s
INTO TABLE publisher_lookup
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS
(publisher, abbreviation);
"""


def main():
    # Connect with LOCAL INFILE enabled
    connection = pymysql.connect(
        **DB_CONFIG,
        cursorclass=pymysql.cursors.Cursor
    )

    try:
        with connection.cursor() as cursor:
            print("Creating table if not exists...")
            cursor.execute(CREATE_TABLE_SQL)

            print(f"Loading data from: {PUBLISHER_LOOKUP}")
            cursor.execute(LOAD_CSV_SQL, (PUBLISHER_LOOKUP,))

        connection.commit()
        print("✅ CSV successfully loaded into 'publisher_lookup'.")

    except Exception as e:
        print("❌ Error:", e)

    finally:
        connection.close()


if __name__ == "__main__":
    main()
