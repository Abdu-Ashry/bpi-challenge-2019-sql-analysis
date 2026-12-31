# BPI Challenge 2019 — Purchase-to-Pay SQL Analysis

This project analyzes 1.6 million purchase-to-pay (P2P) events in **Microsoft SQL Server (T-SQL)**. It covers dataset setup, validation, exploratory analysis, process variants, cycle times, payment blocks, and vendor rework.

## Business Questions

1. What are the most common process paths in `3-way match, invoice before GR`?
2. How long do cleared purchase order items take from creation to invoice clearing?
3. How are payment blocks associated with cycle time?
4. Which high-volume vendors show the highest rework and cancellation rates?

## Key Findings

### 1. Top Process Variants (`3-way match, invoice before GR`)
- **Top 3 paths** (out of 221,010 items; **88,223 items / 39.92%** combined):
  1. `Create Purchase Order Item -> Vendor creates invoice -> Record Goods Receipt -> Record Invoice Receipt -> Clear Invoice` — **47,959 items (21.70%)**
  2. `Create Purchase Order Item -> Record Goods Receipt -> Vendor creates invoice -> Record Invoice Receipt -> Clear Invoice` — **29,410 items (13.31%)**
  3. `Create Purchase Order Item -> Vendor creates invoice -> Record Goods Receipt -> Record Invoice Receipt -> Remove Payment Block -> Clear Invoice` — **10,854 items (4.91%)**
- **Caveat:** Tied timestamps can affect path order (`event_id` is used as a tie-breaker).

### 2. Cycle Time by Purchasing Category

| Category | Total Items | Cleared | Mean Days | Median Days |
|---|---:|---:|---:|---:|
| `3-way match, invoice before GR` | 221,010 | 173,698 | 81.25 | 77.00 |
| `3-way match, invoice after GR` | 15,182 | 9,676 | 89.17 | 80.00 |
| `Consignment` | 14,498 | 0 | — | — |
| `2-way match` | 1,044 | 303 | 19.80 | 7.00 |

- **Caveat:** Cycle time covers only cleared 2018–2019 items. It measures from `Create Purchase Order Item` to the last `Clear Invoice`.
- **Suggested Action:** Investigate the slowest steps within each category. Categories follow different rules, so their totals are not directly comparable.

### 3. Payment Blocks and Longer Cycle Times
- **Overall:** Cleared items with `Remove Payment Block` average **90.88 days** (median **87.0**, 50,551 items) versus **78.03 days** (median **73.0**, 133,126 items) without it.
- **`3-way match, invoice before GR`:** Blocked items average **90.12 days** (median **87.0**, 48,514 items) versus **77.82 days** (median **73.0**, 125,184 items) without it.
- **Caveat:** This is an observed association, not proof of causation. Other factors such as vendor delays or rework may contribute.
- **Suggested Action:** Review why blocked items take longer, starting with invoice and goods receipt timing.

### 4. Vendors to Review First for Rework
- **Number:** Across all items, **41,080 items (16.32%)** have at least one rework or cancellation event (`Change Quantity`, `Change Price`, `Cancel Goods Receipt`, `Cancel Invoice Receipt`, or `Delete Purchase Order Item`). Among vendors with > 500 items, `vendorID_0316` (**89.11%**, 630/707 items) and `vendorID_0197` (**77.45%**, 2,366/3,055 items) have the highest rates.
- **Caveat:** Quantity changes and item deletions may reflect normal business adjustments rather than errors.
- **Suggested Action:** Review quantity changes for `vendorID_0316`, and quantity and price changes for `vendorID_0197`.

## Data Quality

- **Encoding:** The source CSV uses **Windows-1252** (`CODEPAGE = '1252'`).
- **Date range:** Event timestamps span **1948 to 2020** (99.98% fall in 2018–2019).
- **Date-only timestamps:** **235,032 events** are stamped `23:59`, including all `219,919` `Vendor creates invoice` events.
- **Scientific notation:** 11 rows store `event_cumulative_net_worth` in scientific notation (e.g., `1.1475875E7`). `04b_create_typed_view.sql` handles these via `TRY_CONVERT(FLOAT, ...)`.

## Repository Structure

```text
bpi-challenge-2019-sql-analysis/
├── README.md
├── .gitignore
├── docs/
│   └── data_dictionary.md
└── sql/
    ├── 01_create_database.sql
    ├── 02_create_staging_table.sql
    ├── 03_import_raw_data.sql
    ├── 04_validate_raw_data.sql
    ├── 04b_create_typed_view.sql
    ├── 03_exploratory_data_analysis/
    │   ├── 01_dataset_scale_and_categories.sql
    │   ├── 02_activity_frequencies.sql
    │   ├── 03_timeline_and_date_outliers.sql
    │   └── 04_company_and_document_types.sql
    ├── 04_process_analysis/
    │   └── 01_top_process_variants.sql
    └── 05_business_analysis/
        ├── 01_po_to_payment_cycle_time.sql
        ├── 02_payment_block_impact.sql
        ├── 03_rework_and_cancellations.sql
        └── 04_vendor_rework.sql
```

## How to Run

1. Download the CSV ZIP from the [official BPI Challenge 2019 page](https://icpmconference.org/2019/icpm-2019/contests-challenges/bpi-challenge-2019/).
2. Create `data/raw/` and unzip `BPI_Challenge_2019.csv` into it.
3. Open `sql/03_import_raw_data.sql` and replace `<PATH_TO_REPO>` with your local repository path.
4. Run the setup scripts in order in SSMS:
   - `sql/01_create_database.sql`
   - `sql/02_create_staging_table.sql`
   - `sql/03_import_raw_data.sql`
   - `sql/04_validate_raw_data.sql`
   - `sql/04b_create_typed_view.sql`
5. Run the analysis scripts under `sql/03_exploratory_data_analysis/`, `sql/04_process_analysis/`, and `sql/05_business_analysis/`.

## Limitations

- No invoice due dates are available to measure late-payment penalties.
- Company, vendor, document, and user identifiers are anonymized.
- No reason codes explain why changes, blocks, or cancellations occurred.
- Unfinished cases without `Clear Invoice` are excluded from cycle-time averages.
- 235,032 events are stamped 23:59, including all vendor invoice events, so do not measure hours from them.

## Dataset

- **Source:** [BPI Challenge 2019 (ICPM 2019)](https://icpmconference.org/2019/icpm-2019/contests-challenges/bpi-challenge-2019/)
- **Scale:** 1,595,923 events, 251,734 purchase order line items, 76,349 purchase orders.
