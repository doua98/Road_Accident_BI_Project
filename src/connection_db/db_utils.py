
import os
from pathlib import Path

import psycopg2
from dotenv import load_dotenv


# Load environment variables from the project root.
PROJECT_ROOT = Path(__file__).resolve().parents[2]
load_dotenv(PROJECT_ROOT / ".env")


def get_connection():
    """
    Create and return a PostgreSQL database connection.
    """

    try:
        connection = psycopg2.connect(
            host=os.getenv("POSTGRES_HOST", "localhost"),
            port=os.getenv("POSTGRES_PORT", "5432"),
            database=os.getenv("POSTGRES_DB"),
            user=os.getenv("POSTGRES_USER"),
            password=os.getenv("POSTGRES_PASSWORD")
        )

        print("PostgreSQL connection successful!")
        return connection

    except psycopg2.Error as error:
        print(f"PostgreSQL connection failed: {error}")
        raise


def close_connection(connection):
    """
    Close the PostgreSQL connection safely.
    """

    if connection is not None and not connection.closed:
        connection.close()
        print("PostgreSQL connection closed.")
