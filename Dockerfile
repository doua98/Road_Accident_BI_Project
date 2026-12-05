
FROM apache/airflow:2.10.5-python3.12

USER airflow

RUN pip install --no-cache-dir \
    "apache-airflow==2.10.5" \
    "pandas==2.1.4" \
    "psycopg2-binary==2.9.10" \
    "python-dotenv==1.0.1" \
    "great-expectations==1.3.5" \
    --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-2.10.5/constraints-3.12.txt"
