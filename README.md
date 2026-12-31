# BPI Challenge 2019 — Purchase-to-Pay SQL Analysis

## Business Question

How long do purchase order items take from creation to invoice clearing, how are payment blocks associated with delays, and which vendors show the highest rework rates?

## Dataset

- **Source:** [BPI Challenge 2019 (ICPM 2019)](https://icpmconference.org/2019/icpm-2019/contests-challenges/bpi-challenge-2019/)
- **Scope:** 1,595,923 events across 251,734 purchase order line items and 76,349 purchase orders.
- **Tools:** Microsoft SQL Server and T-SQL only.

## Key Findings

### 1. Cycle Time by Purchasing Category
- **Number:** On cleared 2018–2019 items, `2-way match` averages **19.80 days** (median **7.00**, 303 cleared of 1,044 items). `3-way match, invoice before GR` averages **81.25 days** (median **77.00**, 173,698 cleared of 221,010). `3-way match, invoice after GR` averages **89.17 days** (median **80.00**, 9,676 cleared of 15,182). `Consignment` has **0 cleared items** (14,498 total).
- **Caveat:** Cycle time covers only cleared items and measures from `Create Purchase Order Item` to the last `Clear Invoice`.
- **Suggested Action:** Investigate the slowest steps within each category. Categories follow different rules, so their totals are not directly comparable.

### 2. Payment Blocks and Longer Cycle Times
- **Number:** Overall, cleared items with `Remove Payment Block` average **90.88 days** (median **87.0**, 50,551 items) versus **78.03 days** (median **73.0**, 133,126 items) without it. In `3-way match, invoice before GR`, blocked items average **90.12 days** (median **87.0**, 48,514 items) versus **77.82 days** (median **73.0**, 125,184 items).
- **Caveat:** This is an observed association, not proof of causation; other factors such as vendor delays or rework may contribute.
- **Suggested Action:** Review why blocked items take longer, starting with invoice and goods receipt timing.

### 3. Vendors to Review First for Rework
- **Number:** Across all items, **41,080 items (16.32%)** have at least one rework or cancellation event (`Change Quantity`, `Change Price`, `Cancel Goods Receipt`, `Cancel Invoice Receipt`, or `Delete Purchase Order Item`). Among vendors with > 500 items, `vendorID_0316` (**89.11%**, 630/707 items) and `vendorID_0197` (**77.45%**, 2,366/3,055 items) have the highest rates.
- **Caveat:** Quantity changes and item deletions may reflect normal business adjustments rather than errors.
- **Suggested Action:** Review quantity changes for vendorID_0316, and quantity and price changes for vendorID_0197.

## Limitations

- No invoice due dates are available to measure late-payment penalties.
- Company, vendor, document, and user identifiers are anonymized.
- No reason codes explain why changes, blocks, or cancellations occurred.
- Unfinished cases without `Clear Invoice` are excluded from cycle-time averages.
- 235,032 events are stamped 23:59, including all vendor invoice events, so do not measure hours from them.

## How to Run

1. Place `BPI_Challenge_2019.csv` in `data/raw/`.
2. Run `sql/01_create_database.sql`, `sql/02_create_staging_table.sql`, and `sql/03_import_raw_data.sql`.
3. Run `sql/04_validate_raw_data.sql` to verify the load.
4. Run the scripts in `sql/03_exploratory_data_analysis/`, `sql/04_process_analysis/`, and `sql/05_business_analysis/`.
