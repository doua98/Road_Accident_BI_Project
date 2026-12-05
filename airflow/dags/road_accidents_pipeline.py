
import os
import urllib.request
import urllib.error
from datetime import datetime
from pathlib import Path

from airflow import DAG
from airflow.operators.python import PythonOperator

from src.extract.extract_csv import extract_csv
from src.transform.clean_data import main as clean_data
from src.load.load_postgres import load_data
from src.connection_db.db_utils import get_connection, close_connection
from src.quality.validate_data import validate_accidents


def run_dbt():
    """Trigger dbt run and dbt test through the authenticated analytics API."""

    api_url = os.environ.get("ANALYTICS_API_URL")
    api_token = os.environ.get("ANALYTICS_API_TOKEN")

    if not api_url or not api_token:
        raise ValueError("Analytics API configuration is missing.")

    request = urllib.request.Request(
        f"{api_url}/dbt/run-and-test",
        data=b"{}",
        headers={
            "X-API-Token": api_token,
            "Content-Type": "application/json",
        },
        method="POST",
    )

    try:
        with urllib.request.urlopen(request, timeout=7500) as response:
            result = response.read().decode("utf-8")
            print("dbt run and dbt test completed successfully.")
            print(result)

    except urllib.error.HTTPError as error:
        details = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(
            f"dbt API failed with HTTP {error.code}: {details}"
        ) from error

    except urllib.error.URLError as error:
        raise RuntimeError(
            f"Could not reach analytics API: {error}"
        ) from error


def publish_dbt_gold():
    """Publish dbt results while preserving existing Gold dimension IDs."""

    project_root = Path(__file__).resolve().parents[1]
    sql_path = project_root / "sql" / "03_publish_dbt_gold.sql"

    if not sql_path.exists():
        raise FileNotFoundError(f"Publishing SQL not found: {sql_path}")

    sql_content = sql_path.read_text(encoding="utf-8")

    connection = None

    try:
        connection = get_connection()

        # One transaction: temporary table, checks, delete and insert.
        # Any failure rolls back the complete publication.
        with connection.cursor() as cursor:
            cursor.execute(sql_content)

        connection.commit()
        print("dbt results published successfully into Gold.")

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
            raise ValueError(
                "Some accidents have missing dimension relationships."
            )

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
    description="ETL and dbt pipeline for Road Traffic Accidents BI project",
    default_args=default_args,
    start_date=datetime(2026, 12, 1),
    schedule=None,
    catchup=False,
    tags=["road-accidents", "ETL", "BI", "dbt"],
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

    dbt_task = PythonOperator(
        task_id="run_dbt",
        python_callable=run_dbt,
        execution_timeout=None,
    )

    publish_task = PythonOperator(
        task_id="publish_dbt_gold",
        python_callable=publish_dbt_gold,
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
        >> dbt_task
        >> publish_task
        >> validate_task
        >> great_expectations_task
    )
