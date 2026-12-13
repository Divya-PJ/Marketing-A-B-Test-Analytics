import pandas as pd
import numpy as np
from pathlib import Path

INTEGER_COLUMNS = [
    "impressions",
    "clicks",
    "converted",
    "eligible_for_test"
]

CURRENCY_COLUMNS = [
    "revenue_gbp",
    "campaign_cost_gbp"
]

CATEGORY_VALUES = {
    "experiment_group": ["Control", "Treatment"],
    "channel": ["Email", "Paid Search", "Social", "Display", "SMS"],
    "customer_segment": ["New", "Returning", "Loyal", "At Risk"],
    "device_type": ["Mobile", "Desktop", "Tablet"],
    "country": ["UK", "France", "Germany", "Ireland"],
    "campaign_name": [
        "Campaign A", "Campaign B", "Campaign C", "Campaign D"
    ]
}


def prepare_data(raw_df):
    working_df = raw_df.copy()

    working_df["source_row_number"] = np.arange(
        2, len(working_df) + 2
    )

    working_df["original_event_date"] = working_df["event_date"]

    working_df["participant_id"] = (
        working_df["participant_id"].str.strip()
    )

    working_df["event_date"] = pd.to_datetime(
        working_df["event_date"],
        format="%Y-%m-%d",
        errors="coerce"
    )

    for col in INTEGER_COLUMNS + CURRENCY_COLUMNS:
        working_df[col] = pd.to_numeric(
            working_df[col],
            errors="coerce"
        )

    for col in CURRENCY_COLUMNS:
        working_df[col] = working_df[col].round(2)

    return working_df


def standardise_categories(data):
    data = data.copy()

    for col, valid_values in CATEGORY_VALUES.items():
        mapping = {
            value.lower(): value
            for value in valid_values
        }

        normalised = (
            data[col].astype("string")
            .str.strip()
            .str.lower()
        )

        data[col] = normalised.map(mapping).fillna(normalised)

    return data


def validate(data):
    rules = pd.DataFrame(index=data.index)

    participant_id = data["participant_id"].astype("string").str.strip()

    rules["INVALID_DATE"] = data["event_date"].isna()

    rules["INVALID_PARTICIPANT_ID"] = (
        participant_id.isna()
        | participant_id.eq("")
        | participant_id.duplicated(keep=False)
    )

    rules["INVALID_NUMERIC_VALUE"] = (
        data[INTEGER_COLUMNS + CURRENCY_COLUMNS]
        .isna().any(axis=1)
    )

    rules["INVALID_INTEGER_VALUE"] = (
        (data[INTEGER_COLUMNS] % 1 != 0)
        .fillna(False).any(axis=1)
    )

    rules["NEGATIVE_IMPRESSIONS"] = data["impressions"] < 0
    rules["NEGATIVE_CLICKS"] = data["clicks"] < 0

    rules["CLICKS_EXCEED_IMPRESSIONS"] = (
        data["clicks"] > data["impressions"]
    )

    rules["NEGATIVE_CAMPAIGN_COST"] = (
        data["campaign_cost_gbp"] < 0
    )

    rules["INVALID_CONVERSION_FLAG"] = (
        ~data["converted"].isin([0, 1])
    )

    rules["INVALID_ELIGIBILITY_FLAG"] = (
        ~data["eligible_for_test"].isin([0, 1])
    )

    rules["INELIGIBLE_PARTICIPANT"] = (
        data["eligible_for_test"].eq(0)
    )

    rules["INVALID_CURRENCY_PRECISION"] = (
        (
            data[CURRENCY_COLUMNS] * 100
            - (data[CURRENCY_COLUMNS] * 100).round()
        ).abs().gt(1e-6).fillna(False).any(axis=1)
    )

    for col, valid_values in CATEGORY_VALUES.items():
        rule_name = f"INVALID_{col.upper()}"
        rules[rule_name] = ~data[col].isin(valid_values)

    return rules.fillna(False).astype(bool)


def classify_records(data):
    data = data.copy()

    validation_matrix = validate(data)

    data["rejection_reason"] = ""

    for reason in validation_matrix.columns:
        data.loc[
            validation_matrix[reason], "rejection_reason"
        ] += reason + "; "

    data["rejection_reason"] = (
        data["rejection_reason"].str.rstrip("; ")
    )

    data["review_reason"] = np.where(
        data["revenue_gbp"] < 0,
        "NEGATIVE_REVENUE",
        ""
    )

    hard_failure = validation_matrix.any(axis=1)

    review_flag = (
        data["review_reason"].ne("")
        & ~hard_failure
    )

    accepted_flag = ~hard_failure & ~review_flag

    data["conversion_without_click_flag"] = (
        (data["converted"] == 1)
        & (data["clicks"] == 0)
    ).astype(int)

    accepted = data.loc[accepted_flag].copy()
    rejected = data.loc[hard_failure].copy()
    review = data.loc[review_flag].copy()

    return accepted, rejected, review


def export_datasets(accepted, rejected, review, output_root):
    output_root = Path(output_root)

    processed_dir = output_root / "processed"
    rejected_dir = output_root / "rejected"

    processed_dir.mkdir(parents=True, exist_ok=True)
    rejected_dir.mkdir(parents=True, exist_ok=True)

    accepted_export = accepted.drop(
        columns=["rejection_reason"],
        errors="ignore"
    )

    accepted_path = processed_dir / "clean_marketing_ab.csv"
    rejected_path = rejected_dir / "rejected_marketing_ab.csv"
    review_path = rejected_dir / "review_marketing_ab.csv"

    accepted_export.to_csv(
        accepted_path,
        index=False,
        date_format="%Y-%m-%d"
    )

    rejected.to_csv(
        rejected_path,
        index=False,
        date_format="%Y-%m-%d"
    )

    review.to_csv(
        review_path,
        index=False,
        date_format="%Y-%m-%d"
    )

    return {
        "accepted": accepted_path,
        "rejected": rejected_path,
        "review": review_path
    }


def main():
    import argparse

    parser = argparse.ArgumentParser(
        description="Marketing A/B Test Data Cleaning Pipeline"
    )

    parser.add_argument(
        "--input",
        required=True,
        help="Path to raw marketing CSV"
    )

    parser.add_argument(
        "--output",
        required=True,
        help="Directory for cleaned pipeline outputs"
    )

    args = parser.parse_args()

    raw_data = pd.read_csv(
        args.input,
        dtype=str,
        keep_default_na=False
    )

    prepared_data = prepare_data(raw_data)

    standardised_data = standardise_categories(prepared_data)

    accepted, rejected, review = classify_records(
        standardised_data
    )

    total_records = (
        len(accepted) + len(rejected) + len(review)
    )

    if total_records != len(raw_data):
        raise ValueError("Record reconciliation failed")

    paths = export_datasets(
        accepted,
        rejected,
        review,
        args.output
    )

    print("Original Records:", len(raw_data))
    print("Accepted Records:", len(accepted))
    print("Rejected Records:", len(rejected))
    print("Review Records:", len(review))
    print("Reconciliation Passed:", total_records == len(raw_data))

    for name, path in paths.items():
        print(f"{name.title()} CSV: {path}")


if __name__ == "__main__":
    main()
