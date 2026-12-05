
from pathlib import Path
import pandas as pd


def extract_csv():
    """
    Read the original Road Traffic Accidents CSV dataset.
    """
    project_root = Path(__file__).resolve().parents[2]

    csv_path = project_root / "data" / "raw" / "RTA Dataset.csv"

    if not csv_path.exists():
        raise FileNotFoundError(
            f"Dataset not found: {csv_path}"
        )

    df = pd.read_csv(csv_path)

    print("Dataset successfully extracted!")
    print(f"Number of rows: {len(df)}")
    print(f"Number of columns: {len(df.columns)}")
    print("\nColumn names:")
    print(df.columns.tolist())

    return df


if __name__ == "__main__":
    extract_csv()
