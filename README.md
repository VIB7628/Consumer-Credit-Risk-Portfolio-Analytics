# Consumer Credit Risk & Portfolio Analytics

How does a portfolio change when missing values and unusual loan amounts are handled consistently? This project follows 10,000 credit records from a raw CSV through a Python cleaning pipeline to a Power BI report and 15 SQL exercises.

**Verified result** — Rebuilding the data from the raw file reproduced all 10,000 rows and 18 columns of the published CSV, with zero missing values. This checks the transformation. The data contains no default outcome for evaluating a credit model.

## Workflow

```mermaid
flowchart LR
    A[Raw CSV] --> B[Clean with pandas]
    B --> C[Compare with saved CSV]
    C --> D[Power BI report]
    C --> E[SQL exercises]
```

## Data quality audit

| Raw input | Count | Treatment |
| --- | ---: | --- |
| Entirely empty rows | 353 | Drop before computing statistics |
| Missing credit score / annual income | 1,981 each | Fill each column with its median |
| Missing job tenure | 427 | Fill with the most frequent category |
| Missing months since delinquency | 5,306 | Fill with zero |
| Missing bankruptcies / tax liens | 22 / 1 | Fill with zero |
| Credit score above 850 | 453 | Divide by ten |
| Loan amount equal to 99,999,999 | 1,133 | Replace with median below that value |

Zero months since delinquency can also mean a recent event. Preserve a missingness flag for any analysis that needs to distinguish those cases. The score and loan rules are assumptions specific to this project.

## Reproduce the analysis

From the repository root with Python 3.11, run the following commands.

```bash
python -m pip install -r requirements.txt
python validate_dataset.py --export rebuilt.csv
```

The [validator](validate_dataset.py) reads [credit_test.csv](credit_test.csv), checks every value against [cleaned_credit_test.csv](cleaned_credit_test.csv) and writes a new file only after a match. Omit `--export rebuilt.csv` to check without writing.

- **Notebook** — [Open the original Colab analysis](Cleaned_Credit_testipynb.ipynb). Update the Drive path to the raw CSV and skip the alternate `my_data.csv` example so it cannot replace the loaded table.
- **Power BI** — Open [credit_visual.pbix](credit_visual.pbix) in Power BI Desktop. In Data source settings, change the CSV source to your local cleaned file and refresh. Explore the utilization gauge, interest-rate scenario and narrative summary. Treat the 30% reference line as a dashboard assumption.
- **SQL** — [Open the 15 exercises](queries.sql). Load the cleaned CSV into SQLite as `Credit_Portfolio`, replacing spaces in headers with underscores and importing amounts as numbers. The exercises cover filtering, aggregation, window functions and a self-join. The running total uses loan ID order because the data has no issue date.
