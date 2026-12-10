import os
import getpass
import snowflake.connector

def get_snowflake_connection():
    conn = snowflake.connector.connect(
        account = os.environ["SNOWFLAKE_ACCOUNT"],
        user = os.environ["SNOWFLAKE_USER"],
        password = getpass.getpass("Enter your Snowflake password: "),
        warehouse = "COMPUTE_WH",
        database = "PHARMATRACE_DB",
        schema = "RAW",
        enable_server_session_keep_alive_auto_detection=False
    )

    return conn