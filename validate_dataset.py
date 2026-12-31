"""Rebuild the credit data in memory and compare it with the published CSV."""
from pathlib import Path
import argparse
import pandas as pd


def clean(raw):
    df = raw.dropna(how="all").copy()
    for col in ["Credit Score", "Annual Income"]:
        df[col] = df[col].fillna(df[col].median())
    job = "Years in current job"
    df[job] = df[job].fillna(df[job].mode().iloc[0])
    for col in ["Months since last delinquent", "Bankruptcies", "Tax Liens"]:
        df[col] = df[col].fillna(0)
    score = "Credit Score"
    mask = df[score] > 850
    df.loc[mask, score] = df.loc[mask, score] / 10
    loan = "Current Loan Amount"
    df[loan] = df[loan].replace(99999999, df.loc[df[loan] < 99999999, loan].median())
    return df.reset_index(drop=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export", type=Path, help="Write a new CSV without overwriting files")
    args = parser.parse_args()
    raw = pd.read_csv("credit_test.csv")
    rebuilt = clean(raw)
    expected = pd.read_csv("cleaned_credit_test.csv")
    pd.testing.assert_frame_equal(rebuilt, expected, check_dtype=False, check_exact=True)
    print(f"Verified {len(rebuilt):,} rows × {len(rebuilt.columns)} columns. "
          f"Missing values: {rebuilt.isna().sum().sum()}")
    if args.export:
        rebuilt.to_csv(args.export, index=False, mode="x")
