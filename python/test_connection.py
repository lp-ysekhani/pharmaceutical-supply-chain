from config import get_snowflake_connection

conn = None 

try:
    conn = get_snowflake_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT CURRENT_VERSION()")

    result = cursor.fetchone()

    print("Connected to Snowflake sucessfully")
    print("Snowflake Version:", result[0])

except Exception as e:
    print("Connection failed:", e)

finally:
    if conn is not None:
        conn.close()