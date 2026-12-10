from pathlib import Path
import pandas as pd
from snowflake.connector.pandas_tools import write_pandas
from config import get_snowflake_connection

BASE_DIR = Path(__file__).resolve().parent.parent
FILE_PATH = BASE_DIR / "data" / "raw" / "manufacturers.csv"

df = pd.read_csv(FILE_PATH)
df.columns = df.columns.str.upper()

conn = None

try:
    conn = get_snowflake_connection()

    success, chunks, rows, output = write_pandas(
        conn = conn,
        df = df,
        table_name = "MANUFACTURERS",
        database = "PHARMATRACE_DB",
        schema = "RAW",
        auto_create_table=False
    )

    if not success or rows != len(df):
        raise RuntimeError(
            f"Load failed or incomplete.",
            f"Expected {len(df)} rows, loaded {rows}."
        )

    print("Data loaded sucessfully.")
    print("Rows loaded:", rows)

except Exception as e:
    print("Error loading data:", e)

finally:
    if conn is not None:
        conn.close()
