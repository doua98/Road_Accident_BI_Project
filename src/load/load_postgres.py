
from pathlib import Path

import pandas as pd
from psycopg2.extras import execute_values

from src.connection_db.db_utils import get_connection, close_connection


def load_data():
    """
    Load cleaned road accident data into PostgreSQL.
    """

    project_root = Path(__file__).resolve().parents[2]
    csv_path = project_root / "data" / "processed" / "accidents_clean.csv"

    if not csv_path.exists():
        raise FileNotFoundError(f"Cleaned dataset not found: {csv_path}")

    df = pd.read_csv(csv_path)

    # Replace pandas missing values with Python None.
    df = df.astype(object).where(pd.notna(df), None)

    columns = list(df.columns)
    column_names = ", ".join(f'"{column}"' for column in columns)

    connection = None

    try:
        connection = get_connection()

        with connection.cursor() as cursor:

            # Create the Silver schema.
            cursor.execute("""
                CREATE SCHEMA IF NOT EXISTS silver;
            """)

            # Create the accidents table.
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS silver.accidents_clean (
                    accident_id BIGINT PRIMARY KEY,
                    "Time" TEXT,
                    "Day_of_week" TEXT,
                    "Age_band_of_driver" TEXT,
                    "Sex_of_driver" TEXT,
                    "Educational_level" TEXT,
                    "Vehicle_driver_relation" TEXT,
                    "Driving_experience" TEXT,
                    "Type_of_vehicle" TEXT,
                    "Owner_of_vehicle" TEXT,
                    "Service_year_of_vehicle" TEXT,
                    "Defect_of_vehicle" TEXT,
                    "Area_accident_occured" TEXT,
                    "Lanes_or_Medians" TEXT,
                    "Road_allignment" TEXT,
                    "Types_of_Junction" TEXT,
                    "Road_surface_type" TEXT,
                    "Road_surface_conditions" TEXT,
                    "Light_conditions" TEXT,
                    "Weather_conditions" TEXT,
                    "Type_of_collision" TEXT,
                    "Number_of_vehicles_involved" INTEGER,
                    "Number_of_casualties" INTEGER,
                    "Vehicle_movement" TEXT,
                    "Casualty_class" TEXT,
                    "Sex_of_casualty" TEXT,
                    "Age_band_of_casualty" TEXT,
                    "Casualty_severity" TEXT,
                    "Work_of_casuality" TEXT,
                    "Fitness_of_casuality" TEXT,
                    "Pedestrian_movement" TEXT,
                    "Cause_of_accident" TEXT,
                    "Accident_severity" TEXT
                );
            """)

            # Remove previous rows before reloading.
            cursor.execute("""
                TRUNCATE TABLE silver.accidents_clean;
            """)

            # Insert all cleaned records.
            insert_query = f"""
                INSERT INTO silver.accidents_clean ({column_names})
                VALUES %s
            """

            rows = [tuple(row) for row in df.itertuples(index=False, name=None)]

            execute_values(
                cursor,
                insert_query,
                rows,
                page_size=1000
            )

        connection.commit()

        print("Data successfully loaded into PostgreSQL!")
        print(f"Rows inserted: {len(df)}")
        print("Target table: silver.accidents_clean")

    except Exception:
        if connection is not None:
            connection.rollback()
        raise

    finally:
        close_connection(connection)


if __name__ == "__main__":
    load_data()
