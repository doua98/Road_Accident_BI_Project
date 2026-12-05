
from datetime import datetime
from pathlib import Path

from airflow import DAG
from airflow.operators.python import PythonOperator

from src.extract.extract_csv import extract_csv
from src.transform.clean_data import main as clean_data
from src.load.load_postgres import load_data
from src.connection_db.db_utils import get_connection, close_connection
from src.quality.validate_data import validate_accidents

def rebuild_gold():
    """Rebuild the Gold warehouse using the project SQL scripts."""

    project_root = Path(__file__).resolve().parents[1]
    sql_folder = project_root / "sql"

    sql_files = [
        "04_rebuild_gold.sql",
        "01_create_gold_schema.sql",
        "02_populate_gold.sql",
    ]

    connection = None

    try:
        connection = get_connection()

        with connection.cursor() as cursor:
            for filename in sql_files:
                sql_path = sql_folder / filename

                if not sql_path.exists():
                    raise FileNotFoundError(
                        f"SQL file not found: {sql_path}"
                    )

                print(f"Executing {filename}...")

                sql_content = sql_path.read_text(encoding="utf-8")
                cursor.execute(sql_content)

        connection.commit()
        print("Gold warehouse rebuilt successfully!")

    except Exception:
        if connection is not None:
            connection.rollback()
        raise

    finally:
        close_connection(connection)


def validate_gold():
    """Check Gold row counts and dimension relationships."""

    connection = None

    try:
        connection = get_connection()

        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    (SELECT COUNT(*)
                     FROM silver.accidents_clean),

                    COUNT(*),

                    COUNT(DISTINCT accident_id),

                    COUNT(*) FILTER (
                        WHERE location_id IS NULL
                           OR road_id IS NULL
                           OR vehicle_id IS NULL
                           OR time_id IS NULL
                    )

                FROM gold.fact_accidents;
            """)

            silver_count, gold_count, unique_count, missing_links = (
                cursor.fetchone()
            )

        print(f"Silver records: {silver_count}")
        print(f"Gold records: {gold_count}")
        print(f"Unique accidents: {unique_count}")
        print(f"Missing dimension relationships: {missing_links}")

        if silver_count != gold_count:
            raise ValueError("Silver and Gold record counts do not match.")

        if gold_count != unique_count:
            raise ValueError("Duplicate accident IDs found in Gold.")

        if missing_links != 0:
            raise ValueError("Some accidents have missing dimension relationships.")

        print("Gold warehouse validation successful!")

    finally:
        close_connection(connection)


default_args = {
    "owner": "road_accidents_bi",
    "depends_on_past": False,
    "retries": 1,
}


with DAG(
    dag_id="road_accidents_pipeline",
    description="ETL pipeline for Road Traffic Accidents BI project",
    default_args=default_args,
    start_date=datetime(2026, 12, 1),
    schedule=None,
    catchup=False,
    tags=["road-accidents", "ETL", "BI"],
) as dag:

    extract_task = PythonOperator(
        task_id="extract_data",
        python_callable=extract_csv,
        do_xcom_push=False,
    )

    clean_task = PythonOperator(
        task_id="clean_data",
        python_callable=clean_data,
    )

    load_silver_task = PythonOperator(
        task_id="load_silver",
        python_callable=load_data,
    )

    rebuild_gold_task = PythonOperator(
        task_id="rebuild_gold",
        python_callable=rebuild_gold,
    )

    validate_task = PythonOperator(
        task_id="validate_gold",
        python_callable=validate_gold,
    )

    great_expectations_task = PythonOperator(
    task_id="great_expectations_validation",
    python_callable=validate_accidents,
    )

    (
    extract_task
    >> clean_task
    >> load_silver_task
    >> rebuild_gold_task
    >> validate_task
    >> great_expectations_task
    )
