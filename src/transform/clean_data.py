
from pathlib import Path
import pandas as pd


def clean_data(df):
    """
    Clean the Road Traffic Accidents dataset
    without deleting accident records or inventing values.
    """

    df = df.copy()

    # 1. Create a unique ID for each original CSV row.
    # We preserve all records, including identical-looking rows.
    df.insert(0, "accident_id", range(1, len(df) + 1))

    # 2. Remove unnecessary spaces from text values.
    text_columns = df.select_dtypes(include=["object", "string"]).columns

    for column in text_columns:
        df[column] = df[column].astype("string").str.strip()

    # 3. Convert common missing-value labels into proper NULL values.
    missing_values = ["na", "n/a", ""]

    for column in text_columns:
        df[column] = df[column].mask(
            df[column].str.lower().isin(missing_values),
            pd.NA
        )

    # 4. Convert accident counts into numeric integer columns.
    numeric_columns = [
        "Number_of_vehicles_involved",
        "Number_of_casualties"
    ]

    for column in numeric_columns:
        df[column] = pd.to_numeric(
            df[column],
            errors="coerce"
        ).astype("Int64")

    # 5. Keep the original number of accident records.
    print("Data cleaning completed!")
    print(f"Rows after cleaning: {len(df)}")
    print(f"Columns after cleaning: {len(df.columns)}")

    print("\nMissing values after cleaning:")
    print(df.isna().sum().to_string())

    return df


def main():
    project_root = Path(__file__).resolve().parents[2]

    input_path = project_root / "data" / "raw" / "RTA Dataset.csv"
    output_folder = project_root / "data" / "processed"
    output_path = output_folder / "accidents_clean.csv"

    if not input_path.exists():
        raise FileNotFoundError(f"Dataset not found: {input_path}")

    # Read the original dataset.
    df = pd.read_csv(input_path)

    # Clean the data.
    cleaned_df = clean_data(df)

    # Save the cleaned dataset separately.
    output_folder.mkdir(parents=True, exist_ok=True)
    cleaned_df.to_csv(output_path, index=False)

    print(f"\nCleaned dataset saved to: {output_path}")


if __name__ == "__main__":
    main()
