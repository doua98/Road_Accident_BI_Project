
from pathlib import Path

import great_expectations as gx
import pandas as pd


def validate_accidents():
    """Validate the cleaned road accident dataset."""

    project_root = Path(__file__).resolve().parents[2]
    csv_path = project_root / "data" / "processed" / "accidents_clean.csv"

    if not csv_path.exists():
        raise FileNotFoundError(f"Dataset not found: {csv_path}")

    df = pd.read_csv(csv_path)

    print("Dataset loaded successfully.")
    print(f"Number of rows: {len(df)}")

    # Create a Great Expectations Data Context.
    context = gx.get_context(mode="ephemeral")

    # Create a Pandas Data Source.
    data_source = context.data_sources.add_pandas(
        name="road_accidents_source"
    )

    # Register the DataFrame as a Data Asset.
    data_asset = data_source.add_dataframe_asset(
        name="accidents_clean"
    )

    # Create a Batch Definition.
    batch_definition = data_asset.add_batch_definition_whole_dataframe(
        name="accidents_batch"
    )

    # Create a Batch from the DataFrame.
    batch = batch_definition.get_batch(
        batch_parameters={"dataframe": df}
    )

    # Define data quality expectations.
    expectations = [
        gx.expectations.ExpectTableRowCountToEqual(value=12316),

        gx.expectations.ExpectColumnValuesToNotBeNull(
            column="accident_id"
        ),

        gx.expectations.ExpectColumnValuesToBeUnique(
            column="accident_id"
        ),

        gx.expectations.ExpectColumnValuesToNotBeNull(
            column="Accident_severity"
        ),

        gx.expectations.ExpectColumnValuesToBeInSet(
            column="Accident_severity",
            value_set=[
                "Slight Injury",
                "Serious Injury",
                "Fatal injury"
            ] 
        ),
    ]

    # Execute all expectations.
    results = []

    for expectation in expectations:
        result = batch.validate(expectation)
        results.append(result)

        print(
            f"{'PASS' if result.success else 'FAIL'}: "
            f"{expectation.__class__.__name__}"
        )

    passed = sum(result.success for result in results)
    total = len(results)

    print("\nGreat Expectations Summary")
    print(f"Passed: {passed}/{total}")
    print(f"Failed: {total - passed}/{total}")

    if passed != total:
        raise ValueError("Great Expectations validation failed.")

    print("All Great Expectations checks passed!")


if __name__ == "__main__":
    validate_accidents()
